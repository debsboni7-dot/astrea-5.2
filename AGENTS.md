# ASTREA REBORN 5.2 - Instructions for coding agents

## Project identity
ASTREA REBORN 5.2 is the existing project in this repository. Continue the current codebase; never scaffold a replacement project or migrate engines without explicit approval.

## Source of truth
1. Read `README.md`, `docs/ARCHITECTURE.md`, `docs/AUDIT.md`, `docs/VISUAL_CHECK.md`, and `docs/ASTREA_PRODUCT_VISION.md` before major work.
2. Inspect the actual scenes, scripts, resources, tests, and Git history before making assumptions.
3. The current playable foundation is Godot 4.4.1. `project.godot` identifies the main scene and autoloads.
4. The current branch for development is `feature/game-foundation`. Do not push development directly to `main`.

## Working rules
- Preserve existing systems and save-data compatibility.
- Make the smallest coherent change that solves the task.
- Do not delete files, replace architecture, rewrite project configuration, or change engine version without explaining why and obtaining approval.
- Do not introduce paid services, paid assets, or API usage without checking cost and receiving explicit approval.
- Never expose, commit, print, or store API keys, tokens, passwords, or secrets in source files.
- Keep all in-game dialogue and narrative text-only. Do not add voice-over or narration.
- Respect the current asset budget and restrictions documented in README.md. Do not generate assets or spend credits without approval.
- Prefer mobile-friendly Godot Compatibility rendering, low-complexity geometry, responsive landscape UI, and touch controls.
- No polearms in the weapon design.
- Do not claim a feature is complete unless it exists and has been tested.

## Required workflow
1. Start in read-only/plan mode for unfamiliar tasks. Map the relevant files and report risks.
2. Before editing, state a short implementation plan and the files expected to change.
3. Work only on `feature/game-foundation` unless the user explicitly requests another branch.
4. Run the most relevant tests. For Godot changes, run headless project validation and the existing test runner when Godot is available.
5. Inspect the diff for accidental changes, secrets, generated clutter, and unrelated edits.
6. Commit focused changes with descriptive messages. Do not merge to `main` unless explicitly asked.
7. Report exactly what changed, what commands/tests ran, what passed or failed, and anything that still requires a real device test.

## Visual QA
Use the existing GitHub Actions workflow and `tools/VISUAL_CHECK.md` as the reference. A CI screenshot is evidence, not proof of correct gameplay or Android performance. Do not claim live visual monitoring. The existing Claude Action requires its configured API integration; Mammouth Code running in this Codespace is a separate interactive agent unless a real integration is implemented and tested.

## Autonomy
The user wants the agent to handle implementation with minimal back-and-forth. Be proactive within these safety boundaries. Ask only when a decision is irreversible, costs money, changes the product direction, or risks losing existing work.
