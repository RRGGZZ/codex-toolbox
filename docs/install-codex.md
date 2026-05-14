# Install For Codex

This repository is designed for a `Codex-agent-facing` workflow: connect the repo to Codex, and Codex immediately gets a repo-local toolbox entry plus the docs needed to understand the rest of the environment.

## What becomes available immediately

When Codex opens this repository, these repo-local surfaces are intended to be discoverable:

- `.agents/skills/codex-toolbox`
- `.agents/plugins/marketplace.json`
- `plugins/codex-toolbox`

That means the repo itself can serve as:

- a toolbox catalog
- an environment explainer
- a guided installer entry

## What still requires host-side wiring

Some capabilities are not purely repo-local:

- `matlab` MCP server
  This is normally configured in `~/.codex/config.toml`
- bundled system skills and bundled plugins
  These come from Codex itself, not from this repo
- local/manual skills such as the currently installed `ppt-master`
  These require a separate source or manual copy path

## Linux/macOS install

From the repository root:

```bash
./scripts/install.sh
```

To wire MATLAB MCP on a Linux host when auto-detection is not enough, provide the local paths explicitly:

```bash
MATLAB_MCP_SERVER="$HOME/.matlab/agentic-toolkits/bin/matlab-mcp-core-server" \
MATLAB_ROOT="/usr/local/MATLAB/R2024b" \
./scripts/install.sh
```

To only verify repo-local Codex surfaces without editing `~/.codex/config.toml`:

```bash
./scripts/install.sh --no-matlab-mcp
```

## PowerShell install

From the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
```

For custom MATLAB locations, set `MATLAB_MCP_SERVER` and `MATLAB_ROOT`, or pass `-MatlabMcpServer` and `-MatlabRoot`.

The PowerShell installer is saved as UTF-8 with BOM and sets the console and file output encoding to UTF-8. This prevents Chinese paths or localized output from becoming mojibake on Windows PowerShell 5.1 and newer PowerShell versions.

What the scripts do:

1. Verifies the repo-local toolbox surfaces exist.
2. Detects the local MATLAB toolkit installation.
3. Optionally writes or refreshes the `matlab` MCP block in `~/.codex/config.toml`.
4. Prints a summary of what was enabled and what still remains manual.

## Suggested usage in Codex

After connecting this repo, ask Codex one of:

- `Use $codex-toolbox and tell me what is installed here`
- `Use $codex-toolbox and verify my MATLAB MCP setup`
- `Use $codex-toolbox and show the skill/MCP/plugin connection map`

## Installation philosophy

This repo intentionally avoids fake claims of full one-click redistribution.

It separates:

- `documented and auto-visible`
- `installable from this repo`
- `globally configured on this machine`
- `manual / upstream-dependent`

That keeps the repo honest and makes it easier to maintain.
