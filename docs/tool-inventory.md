# Tool Inventory

This inventory is based on the Codex environment visible from this machine on `2026-05-14`.

## 1. MCP Servers

| Name | Status | Source | Config surface | Notes |
| --- | --- | --- | --- | --- |
| `matlab` | configured | local MATLAB Agentic Toolkit install | `~/.codex/config.toml` | Current source environment used `matlab-mcp-core-server.exe` and MATLAB `R2024b`; Linux hosts should point the installer at their local `matlab-mcp-core-server` and MATLAB root |

## 2. MCP Resources

These are currently exposed by the `matlab` server:

| Server | Resource URI | Name | Purpose |
| --- | --- | --- | --- |
| `matlab` | `guidelines://coding` | `matlab_coding_guidelines` | MATLAB coding standards |
| `matlab` | `guidelines://plain-text-live-code` | `plain_text_live_code_guidelines` | Rules for plain-text Live Script generation |

## 3. Plugins

| Plugin | Status | Source | Skills exposed | Notes |
| --- | --- | --- | --- | --- |
| `Browser` | enabled | `openai-bundled` cached plugin | `browser` | In-app browser automation plugin |
| `codex-toolbox` | repo-local | this repository | `codex-toolbox` | Repo-local plugin shell for toolbox docs and optional MCP wiring |

## 4. System Skills

These are preinstalled or bundled system skills visible in the current Codex session.

| Skill | Source class | Main purpose |
| --- | --- | --- |
| `imagegen` | system | Raster image generation and editing |
| `openai-docs` | system | Official OpenAI docs lookup and guidance |
| `plugin-creator` | system | Scaffold Codex plugins and marketplace entries |
| `skill-creator` | system | Create and update Codex skills |
| `skill-installer` | system | Install skills from curated or GitHub sources |

## 5. User / Global Skills

| Skill | Status | Local path class | Upstream status | Notes |
| --- | --- | --- | --- | --- |
| `ppt-master` | installed | `~/.codex/skills/ppt-master` | local/manual | Public source not resolved in this repo yet |
| `vibe` | installed | `~/.codex/skills/vibe` | public | Official repo recorded as `https://github.com/foryourhealth111-pixel/Vibe-Skills.git` |
| `vibe-upgrade` | installed | `~/.codex/skills/vibe-upgrade` | tied to `vibe` | Upgrade entry for Vibe |

## 6. Plugin-provided Skills

| Skill | Provider | Purpose |
| --- | --- | --- |
| `browser` | `Browser` plugin | Open, inspect, navigate, click, type, and verify pages in the Codex in-app browser |

## 7. Document Skills Visible In Session

| Skill | Source class | Purpose |
| --- | --- | --- |
| `docx` | bundled in visible skill catalog | DOCX create/edit/comment workflows |
| `pdf` | bundled in visible skill catalog | PDF extraction and manipulation |
| `pptx` | bundled in visible skill catalog | PPTX create/edit workflows |

## 8. MATLAB Agentic Toolkit Skills

These are present under the local MATLAB Agentic Toolkit installation and are also exposed in this session.

### Core and Setup

| Skill |
| --- |
| `matlab-agentic-toolkit:matlab-agentic-toolkit-setup` |
| `matlab-agentic-toolkit:matlab-create-live-script` |
| `matlab-agentic-toolkit:matlab-debugging` |
| `matlab-agentic-toolkit:matlab-install-products` |
| `matlab-agentic-toolkit:matlab-list-products` |
| `matlab-agentic-toolkit:matlab-review-code` |
| `matlab-agentic-toolkit:matlab-testing` |
| `matlab-agentic-toolkit:matlab-modernize-code` |

### App / UI / Display

| Skill |
| --- |
| `matlab-agentic-toolkit:matlab-build-app` |
| `matlab-agentic-toolkit:matlab-display-image` |

### Signal / Wireless / RF

| Skill |
| --- |
| `matlab-agentic-toolkit:matlab-design-digital-filter` |
| `matlab-agentic-toolkit:matlab-add-awgn` |
| `matlab-agentic-toolkit:matlab-model-serdes-systems` |

### Database / Data Access

| Skill |
| --- |
| `matlab-agentic-toolkit:matlab-map-database-objects` |
| `matlab-agentic-toolkit:matlab-read-database` |
| `matlab-agentic-toolkit:matlab-use-duckdb` |
| `matlab-agentic-toolkit:matlab-write-database` |

### Simulink / Model-Based Design

| Skill |
| --- |
| `building-simulink-models` |
| `filing-bug-reports` |
| `generate-requirement-drafts` |
| `simulating-simulink-models` |
| `specifying-mbd-algorithms` |
| `specifying-plant-models` |
| `testing-simulink-models` |

## 9. Native Tool Surfaces Used By These Skills

These are not user-installed skills, but they are part of the actual usable tool stack and matter for the connection map.

| Surface | Class | Typical consumers |
| --- | --- | --- |
| `web` | built-in tool | web lookup flows, docs skills |
| `image_generation` | built-in tool | `imagegen`, `ppt-master` image workflows |
| `shell_command` | developer tool | installation, repo inspection, scripting |
| `node_repl` | MCP-backed execution surface | `browser` skill |
| `matlab` MCP tools | MCP-backed execution surface | MATLAB and Simulink toolkit skills |
| `automation_update` | app automation tool | reminders / recurring tasks |

## 10. Installability Summary

| Component class | Auto-visible when repo is opened | Can be installed by this repo | Notes |
| --- | --- | --- | --- |
| Repo-local skill `codex-toolbox` | yes | yes | Shipped directly in this repo |
| Repo-local plugin `codex-toolbox` | yes | yes | Shipped directly in this repo |
| `matlab` global MCP block | no | partial | `scripts/install.sh` and `scripts/install.ps1` can wire config if local toolkit paths exist or are provided |
| Browser bundled plugin | no | no | Documented only; supplied by Codex/OpenAI bundle |
| System skills | no | no | Documented only; supplied by Codex |
| `vibe` / `vibe-upgrade` | no | documented | Upstream known, not vendored here |
| `ppt-master` | no | manual | Local/manual source at present |
