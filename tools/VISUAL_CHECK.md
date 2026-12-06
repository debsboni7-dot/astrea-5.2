# ASTREA visual check

This repository includes a small Godot screenshot runner and a GitHub Actions workflow.

## What it does

- Opens `game/world/test_astrea.tscn` in Godot 4.4.1.
- Lets the scene render for 90 frames.
- Saves a PNG at `artifacts/astrea-preview.png`.
- Uploads the image as the `astrea-visual-preview` workflow artifact for 14 days.

## Run locally

From the repository root, with Godot 4.4.1 installed:

```sh
godot --path . --script res://tools/capture_scene.gd
```

The command requires a graphical renderer. On a Linux CI runner, the workflow supplies one through Xvfb and Mesa software rendering.

## Important limitation

This creates visual evidence; it does not give Claude or Mammouth a live desktop or automatically send screenshots into a chat. An agent with access to the GitHub Actions run can retrieve the artifact and inspect the PNG. The screenshot also does not replace manual gameplay testing on a real device.
