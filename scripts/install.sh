#!/usr/bin/env bash
set -euo pipefail

CODEX_HOME_DEFAULT="${CODEX_HOME:-$HOME/.codex}"
CODEX_HOME_DIR="$CODEX_HOME_DEFAULT"
CONFIGURE_MATLAB_MCP=1
MATLAB_MCP_SERVER="${MATLAB_MCP_SERVER:-}"
MATLAB_ROOT="${MATLAB_ROOT:-}"
MATLAB_DISPLAY_MODE="${MATLAB_DISPLAY_MODE:-desktop}"
TOOL_TIMEOUT_SEC="${TOOL_TIMEOUT_SEC:-600}"

usage() {
  cat <<'USAGE'
Usage: scripts/install.sh [options]

Verifies repo-local Codex toolbox surfaces and optionally writes a matlab MCP
block to ~/.codex/config.toml when MATLAB paths are provided or detected.

Options:
  --codex-home PATH          Codex home directory (default: $CODEX_HOME or ~/.codex)
  --matlab-mcp-server PATH   Path to matlab-mcp-core-server executable
  --matlab-root PATH         MATLAB installation root
  --matlab-display-mode MODE MATLAB display mode (default: desktop)
  --no-matlab-mcp           Only verify repo-local surfaces; do not edit config.toml
  -h, --help                Show this help

Environment variables:
  CODEX_HOME, MATLAB_MCP_SERVER, MATLAB_ROOT, MATLAB_DISPLAY_MODE, TOOL_TIMEOUT_SEC
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --codex-home)
      CODEX_HOME_DIR="${2:?Missing value for --codex-home}"
      shift 2
      ;;
    --matlab-mcp-server)
      MATLAB_MCP_SERVER="${2:?Missing value for --matlab-mcp-server}"
      shift 2
      ;;
    --matlab-root)
      MATLAB_ROOT="${2:?Missing value for --matlab-root}"
      shift 2
      ;;
    --matlab-display-mode)
      MATLAB_DISPLAY_MODE="${2:?Missing value for --matlab-display-mode}"
      shift 2
      ;;
    --no-matlab-mcp)
      CONFIGURE_MATLAB_MCP=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

log() {
  printf '[codex-toolbox] %s\n' "$1"
}

require_surface() {
  local path="$1"
  if [[ ! -e "$path" ]]; then
    echo "Missing required repo surface: $path" >&2
    exit 1
  fi
}

escape_toml_single_quoted() {
  printf "%s" "$1" | sed "s/'/''/g"
}

detect_matlab_mcp_server() {
  local candidates=(
    "$HOME/.matlab/agentic-toolkits/bin/matlab-mcp-core-server"
    "$HOME/.matlab/agentic-toolkits/bin/matlab-mcp-core-server.exe"
  )
  local candidate
  for candidate in "${candidates[@]}"; do
    if [[ -x "$candidate" || -f "$candidate" ]]; then
      printf '%s' "$candidate"
      return 0
    fi
  done
  return 1
}

detect_matlab_root() {
  local candidates=(
    "/usr/local/MATLAB/R2026a"
    "/usr/local/MATLAB/R2025b"
    "/usr/local/MATLAB/R2025a"
    "/usr/local/MATLAB/R2024b"
    "/opt/MATLAB/R2026a"
    "/opt/MATLAB/R2025b"
    "/opt/MATLAB/R2025a"
    "/opt/MATLAB/R2024b"
  )
  local candidate
  for candidate in "${candidates[@]}"; do
    if [[ -d "$candidate" ]]; then
      printf '%s' "$candidate"
      return 0
    fi
  done
  return 1
}

write_or_replace_matlab_block() {
  local config_path="$1"
  local server_exe="$2"
  local matlab_root="$3"
  local display_mode="$4"
  local timeout_sec="$5"
  local server_escaped root_escaped display_escaped
  server_escaped="$(escape_toml_single_quoted "$server_exe")"
  root_escaped="$(escape_toml_single_quoted "$matlab_root")"
  display_escaped="$(escape_toml_single_quoted "$display_mode")"

  local block
  block="$(cat <<BLOCK
[mcp_servers.matlab]
command = '$server_escaped'
args = [
  '--matlab-root',
  '$root_escaped',
  '--matlab-display-mode',
  '$display_escaped',
]
tool_timeout_sec = $timeout_sec
BLOCK
)"

  mkdir -p "$(dirname "$config_path")"

  if [[ ! -f "$config_path" ]]; then
    printf '%s\n' "$block" > "$config_path"
    printf 'created'
    return 0
  fi

  python3 - "$config_path" "$block" <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
block = sys.argv[2]
content = path.read_text(encoding="utf-8")
pattern = re.compile(r"(?ms)^\[mcp_servers\.matlab\]\r?\n.*?(?=^\[|\Z)")
if pattern.search(content):
    updated = pattern.sub(block + "\n", content)
    action = "updated"
else:
    separator = "" if not content else ("" if content.endswith("\n") else "\n") + "\n"
    updated = content + separator + block + "\n"
    action = "appended"
path.write_text(updated, encoding="utf-8")
print(action, end="")
PY
}

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"

log "Verifying repo-local Codex surfaces"
require_surface "$REPO_ROOT/.agents/skills/codex-toolbox/SKILL.md"
require_surface "$REPO_ROOT/.agents/plugins/marketplace.json"
require_surface "$REPO_ROOT/plugins/codex-toolbox/.codex-plugin/plugin.json"
log "Repo-local skill and plugin surfaces are present"

if [[ "$CONFIGURE_MATLAB_MCP" -eq 1 ]]; then
  if [[ -z "$MATLAB_MCP_SERVER" ]]; then
    MATLAB_MCP_SERVER="$(detect_matlab_mcp_server || true)"
  fi
  if [[ -z "$MATLAB_ROOT" ]]; then
    MATLAB_ROOT="$(detect_matlab_root || true)"
  fi

  if [[ -n "$MATLAB_MCP_SERVER" && -n "$MATLAB_ROOT" && -e "$MATLAB_MCP_SERVER" && -d "$MATLAB_ROOT" ]]; then
    config_path="$CODEX_HOME_DIR/config.toml"
    result="$(write_or_replace_matlab_block "$config_path" "$MATLAB_MCP_SERVER" "$MATLAB_ROOT" "$MATLAB_DISPLAY_MODE" "$TOOL_TIMEOUT_SEC")"
    log "MATLAB MCP block $result at $config_path"
  else
    log "Skipped MATLAB MCP wiring. Set MATLAB_MCP_SERVER and MATLAB_ROOT to enable it on this machine."
  fi
else
  log "Skipped MATLAB MCP wiring by request"
fi

log "Done"
