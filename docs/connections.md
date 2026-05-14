# Connections

## High-level map

```mermaid
flowchart TD
    A["Codex Host"] --> B["Repo-local skill: codex-toolbox"]
    A --> C["Repo-local plugin: codex-toolbox"]
    A --> D["Bundled plugin: Browser"]
    A --> E["Global MCP: matlab"]

    C --> F[".agents/plugins/marketplace.json"]
    C --> G["plugins/codex-toolbox/.codex-plugin/plugin.json"]
    C --> H["plugins/codex-toolbox/.mcp.json (template/placeholder)"]

    D --> I["browser skill"]
    I --> J["node_repl runtime"]
    J --> K["In-app browser"]

    E --> L["MATLAB MCP tools"]
    L --> M["MATLAB toolkit skills"]
    L --> N["MCP resources"]

    O["vibe / vibe-upgrade"] --> P["repo-owned runtime and installer logic"]
    Q["ppt-master"] --> R["document conversion, SVG, PPTX pipeline"]

    S["System skills"] --> T["native Codex capabilities"]
```

## Skill to backend relationships

| Skill / family | Depends on | Relationship |
| --- | --- | --- |
| `browser` | `Browser` plugin + `node_repl` | Skill instructions drive the browser client through the Node REPL surface |
| MATLAB toolkit skills | `matlab` MCP server | Skills provide domain workflow; execution happens through MATLAB MCP tools |
| `openai-docs` | official docs lookup flow | Documentation-oriented skill |
| `imagegen` | image generation tool | Skill-level routing for bitmap generation/editing |
| `plugin-creator` | filesystem + manifest conventions | Scaffolds Codex plugin surfaces |
| `skill-creator` | filesystem + skill conventions | Scaffolds Codex skills |
| `skill-installer` | network + GitHub | Installs additional skills into Codex |
| `vibe` | its own runtime/CLI packages | Governed execution system with internal routing |
| `ppt-master` | Python scripts + image generation + file conversion | Presentation pipeline |

## Configuration surfaces

| Surface | Scope | Purpose |
| --- | --- | --- |
| `.agents/skills/` | repo-local | Makes repo-shipped skills discoverable to Codex |
| `.agents/plugins/marketplace.json` | repo-local | Makes repo-shipped plugins visible to Codex |
| `plugins/*/.codex-plugin/plugin.json` | repo-local plugin | Declares plugin metadata, optional skills, apps, and MCP config |
| `plugins/*/.mcp.json` | repo-local plugin | Plugin-bundled MCP server definitions |
| `~/.codex/config.toml` | user-global | Global Codex config including `mcp_servers.*` blocks |

## Practical interpretation

1. `codex-toolbox` becomes useful immediately when this repo is opened, because the repo-local skill and plugin metadata live inside the repo.
2. The `matlab` MCP server still belongs to the user-global Codex host config, so this repo includes Linux/macOS and PowerShell helper installers for that wiring.
3. Bundled system skills and the bundled `Browser` plugin are documented here because they are part of the real working environment, but they are not republished from this repository.
