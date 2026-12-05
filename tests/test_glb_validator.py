import json
import struct
import unittest
from tools.ingest_meshy_glb import IngestError, validate_glb

def make_glb(document=None, extra_chunks=()):
    doc = document or {"asset":{"version":"2.0"},"scene":0,"scenes":[{}]}
    payload = json.dumps(doc,separators=(",",":")).encode()
    payload += b" " * ((-len(payload)) % 4)
    chunks = [struct.pack("<I4s",len(payload),b"JSON")+payload]
    for kind,data in extra_chunks:
        data += b"\x00" * ((-len(data)) % 4)
        chunks.append(struct.pack("<I4s",len(data),kind)+data)
    body=b"".join(chunks)
    return b"glTF"+struct.pack("<II",2,12+len(body))+body

class GLBValidatorTests(unittest.TestCase):
    def test_valid_json_only(self):
        self.assertEqual(validate_glb(make_glb())["version"],2)
    def test_valid_json_and_bin(self):
        doc={"asset":{"version":"2.0"},"buffers":[{"byteLength":4}]}
        self.assertEqual(validate_glb(make_glb(doc,[(b"BIN\x00",b"1234")]))["version"],2)
    def test_bad_magic(self):
        with self.assertRaises(IngestError): validate_glb(b"NOPE"+make_glb()[4:])
    def test_wrong_version(self):
        data=bytearray(make_glb()); data[4:8]=struct.pack("<I",1)
        with self.assertRaises(IngestError): validate_glb(bytes(data))
    def test_wrong_total_length(self):
        data=bytearray(make_glb()); data[8:12]=struct.pack("<I",len(data)+4)
        with self.assertRaises(IngestError): validate_glb(bytes(data))
    def test_truncated_chunk(self):
        data=make_glb()[:-2]
        data=data[:8]+struct.pack("<I",len(data))+data[12:]
        with self.assertRaises(IngestError): validate_glb(data)
    def test_invalid_json(self):
        raw=b"{not-json}".ljust(12,b" ")
        data=b"glTF"+struct.pack("<II",2,20+len(raw))+struct.pack("<I4s",len(raw),b"JSON")+raw
        with self.assertRaises(IngestError): validate_glb(data)
    def test_wrong_gltf_asset_version(self):
        with self.assertRaises(IngestError): validate_glb(make_glb({"asset":{"version":"1.0"}}))
    def test_missing_bin(self):
        with self.assertRaises(IngestError):
            validate_glb(make_glb({"asset":{"version":"2.0"},"buffers":[{"byteLength":8}]}))

if __name__=="__main__": unittest.main()
