#!/usr/bin/env python3
"""Secure, fail-closed Meshy task -> validated GLB -> GitHub main ingestion."""
from __future__ import annotations
import hashlib, json, os, re, subprocess, sys, urllib.error, urllib.parse, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LIMIT = 15
MAX_BYTES = 40 * 1024 * 1024
API_BASE = "https://api.meshy.ai/openapi/v1/image-to-3d"
CATEGORIES = {"characters", "enemies", "bosses", "weapons", "environment"}
TASK_RE = re.compile(r"^[A-Za-z0-9_-]{8,128}$")
NAME_RE = re.compile(r"^[a-z0-9][a-z0-9_-]{0,63}$")
REGISTRY = ROOT / "assets" / "registry.json"

class IngestError(RuntimeError):
    pass

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None

OPENER = urllib.request.build_opener(NoRedirect)

def request_bytes(url, headers, limit):
    req = urllib.request.Request(url, headers=headers, method="GET")
    try:
        with OPENER.open(req, timeout=45) as response:
            if response.status != 200:
                raise IngestError(f"Unexpected HTTP status: {response.status}")
            length = response.headers.get("Content-Length")
            if length and int(length) > limit:
                raise IngestError("Remote file exceeds configured size limit")
            chunks, total = [], 0
            while True:
                part = response.read(min(1024 * 1024, limit + 1 - total))
                if not part:
                    break
                total += len(part)
                if total > limit:
                    raise IngestError("Remote file exceeds configured size limit")
                chunks.append(part)
            return b"".join(chunks)
    except urllib.error.HTTPError as exc:
        raise IngestError(f"Remote request failed with HTTP {exc.code}") from None
    except urllib.error.URLError:
        raise IngestError("Remote request failed; URL details intentionally suppressed") from None

def validate_glb(data):
    if len(data) < 20 or data[:4] != b"glTF":
        raise IngestError("Invalid or truncated GLB header")
    if int.from_bytes(data[4:8], "little") != 2:
        raise IngestError("Only GLB version 2 is accepted")
    if int.from_bytes(data[8:12], "little") != len(data):
        raise IngestError("GLB declared length does not match actual length")
    offset, index, json_doc, bin_length = 12, 0, None, None
    while offset < len(data):
        if offset + 8 > len(data):
            raise IngestError("Truncated GLB chunk header")
        chunk_length = int.from_bytes(data[offset:offset+4], "little")
        chunk_type = data[offset+4:offset+8]
        offset += 8
        if chunk_length == 0 or chunk_length % 4:
            raise IngestError("Invalid GLB chunk length/alignment")
        end = offset + chunk_length
        if end > len(data):
            raise IngestError("GLB chunk exceeds file boundary")
        if index == 0 and chunk_type != b"JSON":
            raise IngestError("First GLB chunk must be JSON")
        if chunk_type == b"JSON":
            if index != 0 or json_doc is not None:
                raise IngestError("GLB must contain exactly one leading JSON chunk")
            try:
                json_doc = json.loads(data[offset:end].rstrip(b" \t\r\n\x00").decode("utf-8"))
            except (UnicodeDecodeError, json.JSONDecodeError):
                raise IngestError("GLB JSON chunk is invalid") from None
        elif chunk_type == b"BIN\x00":
            if index == 0 or bin_length is not None:
                raise IngestError("Invalid or duplicate GLB BIN chunk")
            bin_length = chunk_length
        offset, index = end, index + 1
    if offset != len(data) or json_doc is None:
        raise IngestError("Incomplete GLB chunk structure")
    asset = json_doc.get("asset") if isinstance(json_doc, dict) else None
    if not isinstance(asset, dict) or asset.get("version") != "2.0":
        raise IngestError("glTF asset.version must be 2.0")
    buffers = json_doc.get("buffers", [])
    if buffers:
        if not isinstance(buffers, list) or not isinstance(buffers[0], dict):
            raise IngestError("Invalid glTF buffers declaration")
        declared = buffers[0].get("byteLength")
        if not isinstance(declared, int) or declared < 0 or bin_length is None or declared > bin_length:
            raise IngestError("GLB BIN chunk missing or shorter than declared buffer")
    return {"version": 2, "chunks": index}

def get_task(task_id, api_key):
    url = f"{API_BASE}/{urllib.parse.quote(task_id, safe='')}"
    raw = request_bytes(url, {"Authorization": f"Bearer {api_key}", "Accept": "application/json"}, 2*1024*1024)
    try:
        task = json.loads(raw)
    except json.JSONDecodeError:
        raise IngestError("Meshy returned invalid task JSON") from None
    if not isinstance(task, dict) or task.get("status") != "SUCCEEDED":
        raise IngestError("Meshy task is not SUCCEEDED")
    expected_model = os.environ.get("MESHY_EXPECTED_MODEL", "").strip()
    if expected_model != "meshy-6-lite":
        raise IngestError("Expected model must be explicitly verified as meshy-6-lite before publication")
    api_model = task.get("ai_model")
    if api_model is not None and api_model != expected_model:
        raise IngestError("Meshy API model metadata conflicts with the pre-verified model; refusing publication")
    return task

def mcp_download_url(task_id, api_key):
    endpoint = "https://mcp.meshy.ai/mcp"
    common = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "Accept": "application/json, text/event-stream",
    }

    def post(payload, session_id=None, allow_empty=False):
        headers = dict(common)
        headers["Mcp-Protocol-Version"] = "2025-03-26"
        if session_id:
            headers["Mcp-Session-Id"] = session_id
        body = json.dumps(payload).encode("utf-8")
        req = urllib.request.Request(endpoint, data=body, headers=headers, method="POST")
        try:
            with OPENER.open(req, timeout=45) as response:
                raw = response.read(2 * 1024 * 1024 + 1)
                if len(raw) > 2 * 1024 * 1024:
                    raise IngestError("Meshy MCP response exceeds size limit")
                content_type = response.headers.get("Content-Type", "")
                sid = response.headers.get("Mcp-Session-Id") or session_id
        except urllib.error.HTTPError as exc:
            raise IngestError(f"Meshy MCP request failed with HTTP {exc.code}") from None
        except urllib.error.URLError:
            raise IngestError("Meshy MCP request failed; connection details suppressed") from None
        if not raw and allow_empty:
            return None, sid
        try:
            if "text/event-stream" in content_type:
                payloads = []
                for line in raw.decode("utf-8").splitlines():
                    if line.startswith("data:"):
                        value = line[5:].strip()
                        if value and value != "[DONE]":
                            payloads.append(json.loads(value))
                if not payloads:
                    raise IngestError("Meshy MCP returned no JSON-RPC result")
                return payloads[-1], sid
            return json.loads(raw.decode("utf-8")), sid
        except (UnicodeDecodeError, json.JSONDecodeError):
            raise IngestError("Meshy MCP returned invalid JSON") from None

    init, session_id = post({
        "jsonrpc": "2.0", "id": 1, "method": "initialize",
        "params": {
            "protocolVersion": "2025-03-26",
            "capabilities": {},
            "clientInfo": {"name": "astrea-github-actions", "version": "1.0.0"},
        },
    })
    if not isinstance(init, dict) or "error" in init:
        raise IngestError("Meshy MCP initialization failed")
    post({"jsonrpc": "2.0", "method": "notifications/initialized"}, session_id, allow_empty=True)
    result, _ = post({
        "jsonrpc": "2.0", "id": 2, "method": "tools/call",
        "params": {"name": "download_model", "arguments": {"task_id": task_id, "format": "glb"}},
    }, session_id)
    if not isinstance(result, dict) or "error" in result:
        raise IngestError("Meshy MCP download_model call failed")
    tool_result = result.get("result", {})
    if tool_result.get("isError"):
        raise IngestError("Meshy MCP refused the GLB download request")

    def find_asset_url(value):
        if isinstance(value, dict):
            for key, item in value.items():
                if key == "url" and isinstance(item, str) and item.startswith("https://assets.meshy.ai/") and ".glb" in item:
                    return item
                found = find_asset_url(item)
                if found:
                    return found
        elif isinstance(value, list):
            for item in value:
                found = find_asset_url(item)
                if found:
                    return found
        elif isinstance(value, str) and value.startswith("https://assets.meshy.ai/") and ".glb" in value:
            return value
        elif isinstance(value, str) and value.startswith("{"):
            try:
                return find_asset_url(json.loads(value))
            except json.JSONDecodeError:
                return None
        return None

    url = find_asset_url(tool_result)
    if not url:
        raise IngestError("Meshy MCP did not return a usable GLB URL")
    return url

def download_glb(url, hosts):
    parsed = urllib.parse.urlsplit(url)
    host = (parsed.hostname or "").lower().rstrip(".")
    try:
        port = parsed.port
    except ValueError:
        raise IngestError("Malformed download URL authority") from None
    if parsed.scheme != "https" or not host or host not in hosts:
        raise IngestError("Download host is not in the explicitly configured allowlist")
    if parsed.username or parsed.password or port not in (None, 443) or parsed.fragment:
        raise IngestError("Unsafe download URL authority")
    return request_bytes(url, {"Accept": "model/gltf-binary, application/octet-stream"}, MAX_BYTES)

def read_registry():
    if not REGISTRY.exists():
        return {"schema_version":"1.0","project":"ASTREA REBORN 5.2","glb_limit":LIMIT,"assets":[]}
    try:
        obj = json.loads(REGISTRY.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        raise IngestError("Asset registry unreadable; refusing publication") from None
    if not isinstance(obj, dict) or not isinstance(obj.get("assets"), list) or obj.get("glb_limit") != LIMIT:
        raise IngestError("Asset registry schema or GLB limit is invalid")
    return obj

def git(*args):
    result = subprocess.run(["git", *args], cwd=ROOT, text=True, capture_output=True)
    if result.returncode:
        raise IngestError(f"Git operation failed: {args[0]}")
    return result

def main():
    api_key = os.environ.get("MESHY_API_KEY", "").strip()
    task_id = os.environ.get("MESHY_TASK_ID", "").strip()
    category = os.environ.get("ASSET_CATEGORY", "").strip()
    filename = os.environ.get("ASSET_FILENAME", "").strip()
    raw_hosts = os.environ.get("MESHY_DOWNLOAD_HOSTS", "").strip()
    expected_model = os.environ.get("MESHY_EXPECTED_MODEL", "").strip()
    if not api_key: raise IngestError("Missing GitHub Actions secret MESHY_API_KEY")
    if not TASK_RE.fullmatch(task_id): raise IngestError("Invalid Meshy task ID")
    if category not in CATEGORIES: raise IngestError("Invalid asset category")
    if not NAME_RE.fullmatch(filename): raise IngestError("Invalid filename")
    hosts = {x.strip().lower().rstrip(".") for x in raw_hosts.split(",") if x.strip()}
    if not hosts or any("/" in x or ":" in x or "@" in x for x in hosts):
        raise IngestError("Configure MESHY_DOWNLOAD_HOSTS with exact verified hostnames")
    task = get_task(task_id, api_key)
    fresh_url = mcp_download_url(task_id, api_key)
    glb = download_glb(fresh_url, hosts)
    info = validate_glb(glb)
    digest = hashlib.sha256(glb).hexdigest()
    relative = f"assets/models/{category}/{filename}.glb"
    destination = ROOT / relative
    registry = read_registry()
    records = registry["assets"]
    if any(not isinstance(x, dict) for x in records):
        raise IngestError("Registry contains malformed records")
    if destination.exists():
        existing = hashlib.sha256(destination.read_bytes()).hexdigest()
        if existing == digest and any(x.get("path")==relative and x.get("sha256")==digest and x.get("status")=="PUBLISHED" for x in records):
            print("Identical asset already published; idempotent no-op.")
            return 0
        raise IngestError("Destination exists with different or unregistered content")
    paths = {p.as_posix() for p in (ROOT/"assets"/"models").rglob("*.glb")}
    paths.update(x["path"] for x in records if x.get("status")=="PUBLISHED" and isinstance(x.get("path"),str))
    if len(paths) >= LIMIT: raise IngestError(f"GLB limit reached ({LIMIT}); publication refused")
    if any(x.get("path")==relative for x in records): raise IngestError("Registry already contains destination")
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(glb)
    records.append({"path":relative,"category":category,"filename":filename+".glb","sha256":digest,
                    "size_bytes":len(glb),"status":"PUBLISHED","meshy_task_id":task_id,
                    "model":expected_model,"glb_version":info["version"]})
    REGISTRY.write_text(json.dumps(registry,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    git("config","user.name","github-actions[bot]")
    git("config","user.email","41898282+github-actions[bot]@users.noreply.github.com")
    git("add","--",relative,"assets/registry.json")
    staged=set(git("diff","--cached","--name-only").stdout.splitlines())
    if staged != {relative,"assets/registry.json"}: raise IngestError("Unexpected staged files; refusing commit")
    git("commit","-m",f"Add validated GLB asset: {filename}")
    git("push","origin","HEAD:main")
    git("fetch","--no-tags","origin","main")
    remote=subprocess.run(["git","show",f"origin/main:{relative}"],cwd=ROOT,capture_output=True)
    if remote.returncode or hashlib.sha256(remote.stdout).hexdigest()!=digest:
        raise IngestError("Post-push verification failed; inspect repository before retrying; no auto-delete")
    print(f"Published and verified {relative}; SHA-256={digest}; size={len(glb)} bytes")
    return 0

if __name__ == "__main__":
    try: raise SystemExit(main())
    except IngestError as exc:
        print(f"INGEST REFUSED/FAILED: {exc}",file=sys.stderr)
        raise SystemExit(1)
