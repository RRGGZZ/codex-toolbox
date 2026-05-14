# codex-toolbox

`codex-toolbox` is a repo-local Codex toolbox index for the tools currently installed and reachable in this environment.

It has two goals:

1. Document the real `skills`, `plugins`, `MCP` servers, and native tool surfaces available in this Codex setup.
2. Provide a repo-local entry that another Codex session can connect to and use as an installation and reference surface.

## What this repo contains

- `docs/tool-inventory.md`
  A categorized inventory of the current Codex tool stack.
- `docs/connections.md`
  A connection map showing how skills, plugins, MCP servers, and native tools relate.
- `docs/install-codex.md`
  Installation notes for using this repo as a Codex-facing toolbox source.
- `catalog/toolbox-inventory.json`
  Machine-readable inventory data.
- `.agents/skills/codex-toolbox`
  A repo-local skill that explains and manages this toolbox.
- `plugins/codex-toolbox`
  A repo-local plugin shell with a marketplace entry.
- `scripts/install.sh`
  Linux/macOS installer for repo-local surfaces and optional MATLAB MCP wiring.
- `scripts/install.ps1`
  PowerShell installer for repo-local surfaces and optional MATLAB MCP wiring.

## Current scope

This repo distinguishes between four kinds of capability:

1. `Built-in / bundled`
   Capabilities already shipped by Codex or an enabled bundled plugin. These are documented here, but this repo does not pretend to repackage proprietary bundled assets.
2. `Repo-local`
   Capabilities that become visible when Codex opens this repository, mainly through `.agents/skills` and `.agents/plugins/marketplace.json`.
3. `Public upstream installable`
   Capabilities with an identifiable upstream source and a reproducible install path.
4. `Local-only / manual`
   Capabilities that exist on this machine but whose upstream source is not fully captured here. These are documented honestly and flagged for manual follow-up.

## Quick start

If you want Codex to use this repo as a toolbox source:

1. Connect or open this repository in Codex.
2. Use the repo-local skill: `$codex-toolbox`
3. Verify the repo-local surfaces and, optionally, add a MATLAB MCP global config block to `~/.codex/config.toml`.

Linux/macOS:

```bash
./scripts/install.sh
```

PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
```

For MATLAB MCP wiring on Linux, set `MATLAB_MCP_SERVER` and `MATLAB_ROOT` if auto-detection does not find your local installation.

## Main components covered

- `MCP`
  - `matlab`
- `Plugin`
  - `Browser` (`browser-use@openai-bundled`)
- `System skills`
  - `imagegen`
  - `openai-docs`
  - `plugin-creator`
  - `skill-creator`
  - `skill-installer`
- `User/global skills`
  - `ppt-master`
  - `vibe`
  - `vibe-upgrade`
- `Bundled document skills exposed in this session`
  - `docx`
  - `pdf`
  - `pptx`
- `MATLAB / Simulink toolkit skills`
  - MATLAB app, debugging, testing, database, signal, image, wireless, and model-based-design skills

See [docs/tool-inventory.md](docs/tool-inventory.md) for the full list.

## Installation model

This repository is intentionally split into:

- `Immediate repo-local discovery`
  Codex can discover `.agents/skills/codex-toolbox` and `.agents/plugins/marketplace.json` as soon as the repo is connected.
- `Optional global host wiring`
  The shell and PowerShell installers can add or refresh the `matlab` MCP block in `~/.codex/config.toml` when the local MATLAB toolkit is present.
- `Documented upstream installs`
  Public upstream items are listed with their source and install status.

## Important limitations

- This repo documents `Browser` as a bundled plugin but does not redistribute OpenAI bundled plugin contents.
- This repo documents Codex system skills but does not repackage them.
- `ppt-master` is present on this machine, but its public upstream source is not established in this repo yet; it is documented as a local/manual component.

## Files to read first

- [docs/tool-inventory.md](docs/tool-inventory.md)
- [docs/connections.md](docs/connections.md)
- [docs/install-codex.md](docs/install-codex.md)
