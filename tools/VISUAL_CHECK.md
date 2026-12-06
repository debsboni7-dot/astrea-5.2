# ASTREA visual QA and automatic repair

## Pipeline

On pushes to `main` or `feature/game-foundation`, GitHub Actions:

1. Checks the Godot project in headless mode.
2. Opens `game/world/test_astrea.tscn` with a virtual display.
3. Saves a screenshot under `artifacts/astrea-preview.png`.
4. Uploads the visual evidence as the `astrea-visual-preview` artifact.
5. Starts a Claude Code visual review job (pushes only, not pull requests).
6. Claude inspects the screenshot and project, fixes concrete defects, reruns validation, and commits verified changes with `[visual-agent]` in the commit message.
7. The report is uploaded as `astrea-visual-repair-report`.

The `[visual-agent]` guard prevents an endless workflow loop. Claude is instructed not to change workflows or secrets and not to delete project files. Pull requests receive visual evidence but are not automatically modified.

## Enable automatic repair

In the GitHub repository, open **Settings → Secrets and variables → Actions → New repository secret**.

Add:

- `ANTHROPIC_API_KEY`: an API key accepted by the Claude Code action.
- `ANTHROPIC_BASE_URL` (optional): an Anthropic-compatible API base URL if using a compatible gateway.

The action uses the official Claude Code GitHub Action. Mammouth can be used only if the user's Mammouth plan/API provides an Anthropic-compatible endpoint and credentials accepted by Claude Code. Do not paste API keys into source files, workflow YAML, issues, or chat. If Mammouth does not provide that compatibility, use an Anthropic API key or configure a separate Mammouth-specific adapter before enabling automatic edits.

Without `ANTHROPIC_API_KEY`, screenshots and validation still run, but automatic repair is skipped.

## Read results

Open the GitHub Actions run for the commit. Download:

- `astrea-visual-preview` for the screenshot(s)
- `astrea-visual-repair-report` for Claude's findings and changes

## Local run

With Godot 4.4.1 installed and a graphical display:

```sh
godot --path . --script res://tools/capture_scene.gd
```

On CI, Xvfb and Mesa provide a software renderer. This is automated visual evidence, not a live desktop stream and not a replacement for testing on a real Android device or PC. Automated visual review can miss defects; review commits before merging them into `main`.
