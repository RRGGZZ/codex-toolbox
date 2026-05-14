---
name: codex-toolbox
description: Inventory, explain, verify, and help install the Codex tools documented in this repository, including skills, plugins, MCP servers, repo-local discovery surfaces, and host-side Codex wiring such as ~/.codex/config.toml.
---

# Codex Toolbox

Use this skill when the user asks to:

- list installed Codex tools
- explain how local skills, plugins, and MCP servers connect
- verify whether this repository is exposing its repo-local surfaces correctly
- check or refresh the local MATLAB MCP wiring
- understand which capabilities are bundled, repo-local, upstream-installable, or manual

## Files to read first

- `README.md`
- `docs/tool-inventory.md`
- `docs/connections.md`
- `docs/install-codex.md`
- `catalog/toolbox-inventory.json`

## Workflow

1. Read the inventory and connection docs first.
2. Distinguish clearly between:
   - bundled Codex capabilities
   - repo-local capabilities
   - global host configuration
   - manual or source-unknown capabilities
3. If the user wants setup help on Windows, prefer `scripts/install.ps1`.
4. Do not claim that bundled OpenAI assets are redistributed by this repo.
5. If checking MATLAB MCP, verify both:
   - local toolkit path existence
   - `~/.codex/config.toml` contains a `mcp_servers.matlab` block

## Output expectations

- Be explicit about what is already active versus what is merely documented.
- Prefer the terms `repo-local`, `bundled`, `global`, and `manual` to reduce ambiguity.
- When relevant, cite the exact local file paths inside this repository.
