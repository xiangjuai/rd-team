#!/usr/bin/env bash
#
# install.sh — Install rd-team (rd-team) agents & skills into Claude Code / Codex.
#
# Converts agent .md frontmatter to the target tool's format, then copies files
# to the appropriate config directory.  Runs standalone — no dependency on the
# agency-agents repo's scripts.
#
# Usage:
#   ./install.sh [--tool <name>] [--interactive] [--no-interactive] [--help]
#
# Tools:
#   claude-code  — Copy agents to ~/.claude/agents/rd-team/  and skill to ~/.claude/skills/rd-team/
#   codex        — Copy skills to ~/.codex/skills/rd-team/
#   all          — Install for all detected tools (default)
#
# What this script does for Codex:
#   1. Strips Claude-specific frontmatter fields (model, color)
#   2. Renames tools list to Codex-compatible names where needed
#   3. Converts the SKILL.md scheduler into a top-level agent file
#   4. Writes agent files to ~/.codex/skills/rd-team/

set -euo pipefail
if [[ -z "${BASH_VERSION:-}" ]]; then
  echo "Error: This script requires bash 3.2+. Run: bash install.sh ..." >&2
  exit 1
fi


# ---------------------------------------------------------------------------
# Colours
# ---------------------------------------------------------------------------
if [[ -t 1 && -z "${NO_COLOR:-}" && "${TERM:-}" != "dumb" ]]; then
  C_GREEN=$'\033[0;32m'
  C_YELLOW=$'\033[1;33m'
  C_RED=$'\033[0;31m'
  C_CYAN=$'\033[0;36m'
  C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'
  C_RESET=$'\033[0m'
else
  C_GREEN=''; C_YELLOW=''; C_RED=''; C_CYAN=''; C_BOLD=''; C_DIM=''; C_RESET=''
fi

ok()     { printf "${C_GREEN}[OK]${C_RESET}  %s\n" "$*"; }
warn()   { printf "${C_YELLOW}[!!]${C_RESET}  %s\n" "$*"; }
err()    { printf "${C_RED}[ERR]${C_RESET} %s\n" "$*" >&2; }
header() { printf "\n${C_BOLD}%s${C_RESET}\n" "$*"; }
dim()    { printf "${C_DIM}%s${C_RESET}\n" "$*"; }

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEAM_NAME="rd-team"
AGENTS_SRC="$SCRIPT_DIR/agents"
SKILL_SRC="$SCRIPT_DIR/skills/rd-team/SKILL.md"
TODAY="$(date +%Y-%m-%d)"
PLATFORM="$(uname -s 2>/dev/null || echo Unknown)"


# ---------------------------------------------------------------------------
# Frontmatter helpers
# ---------------------------------------------------------------------------
get_field() {
  local field="$1" file="$2"
  awk -v f="$field" '
    /^---$/ { fm++; next }
    fm == 1 && $0 ~ "^" f ":" {
      sub("^" f ":[[:space:]]*", ""); print; exit
    }
  ' "$file"
}

get_body() {
  awk 'BEGIN{fm=0} /^---$/{fm++; next} fm>=2{print}' "$1"
}

slugify() {
  echo "$1" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//;s/-$//'
}

# Map Claude tool names → Codex-equivalent notes
# Codex tools: bash, read, write, edit, glob, grep, web_search, web_fetch, etc.
map_tools_codex() {
  local tools="$1" agent_name="$2"
  local mapped="${tools}"
  if echo "$mapped" | grep -qi "Skill"; then
    warn "Agent '${agent_name}' uses 'Skill' tool — no Codex equivalent, stripped"
    mapped=$(echo "$mapped" | sed 's/Skill//g; s/,,*/,/g; s/^,//; s/,$//')
  fi
  if echo "$mapped" | grep -qi "Agent"; then
    warn "Agent '${agent_name}' uses 'Agent' tool — no Codex equivalent, stripped"
    mapped=$(echo "$mapped" | sed 's/Agent//g; s/,,*/,/g; s/^,//; s/,$//')
  fi
  echo "$mapped"
}

# ---------------------------------------------------------------------------
# Detection
# ---------------------------------------------------------------------------
detect_claude_code() { [[ -d "${HOME}/.claude" ]]; }
detect_codex()        { command -v codex >/dev/null 2>&1 || [[ -d "${HOME}/.codex" ]]; }

is_detected() {
  case "$1" in
    claude-code) detect_claude_code ;;
    codex)       detect_codex       ;;
    *)           return 1 ;;
  esac
}

tool_label() {
  case "$1" in
    claude-code) printf "%-14s  %s" "Claude Code"  "(~/.claude/agents/rd-team/)"  ;;
    codex)       printf "%-14s  %s" "Codex"         "(~/.codex/skills/rd-team/)"   ;;
  esac
}

# ---------------------------------------------------------------------------
# Convert & Install — Claude Code
# ---------------------------------------------------------------------------
install_claude_code() {
  local dest_agents="${HOME}/.claude/agents/${TEAM_NAME}"
  local dest_skill="${HOME}/.claude/skills/${TEAM_NAME}"
  local count=0

  # --- Agents ---
  mkdir -p "$dest_agents"
  local f
  while IFS= read -r -d '' f; do
    local first_line; first_line="$(head -1 "$f")"
    [[ "$first_line" == "---" ]] || continue
    local name; name="$(get_field "name" "$f")"
    [[ -n "$name" ]] || continue
    cp "$f" "$dest_agents/$(basename "$f")"
    (( count++ )) || true
  done < <(find "$AGENTS_SRC" -maxdepth 1 -name "*.md" -type f -print0)

  # Also copy templates
  if [[ -d "$AGENTS_SRC/templates" ]]; then
    mkdir -p "$dest_agents/templates"
    cp "$AGENTS_SRC/templates/"*.md "$dest_agents/templates/" 2>/dev/null || true
  fi

  ok "Claude Code: $count agents -> $dest_agents"

  # --- Skill ---
  if [[ -f "$SKILL_SRC" ]]; then
    mkdir -p "$dest_skill"
    cp "$SKILL_SRC" "$dest_skill/SKILL.md"
    ok "Claude Code: skill -> $dest_skill/SKILL.md"
  else
    warn "Claude Code: SKILL.md not found at $SKILL_SRC"
  fi
}

# ---------------------------------------------------------------------------
# Convert & Install — Codex
# ---------------------------------------------------------------------------

codex_skills_root() {
  # On WSL, use the Windows user profile (Codex is a Windows desktop app)
  if [[ -n "${WSL_DISTRO_NAME:-}" ]] || [[ "$(uname -r 2>/dev/null)" == *"icrosoft"* ]] || [[ "$(uname -r 2>/dev/null)" == *"WSL"* ]]; then
    local winhome
    winhome="$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r' | sed 's|\\|/|g; s|^C:|/mnt/c|')"
    if [[ -n "$winhome" && -w "$winhome/.codex" ]]; then
      echo "$winhome/.codex/skills"
      return
    fi
    # Windows .codex path not writable from WSL; install to WSL home
    warn "WSL: Windows .codex is not writable via /mnt/c. Installing to WSL home."
    dim  "    Run from Git Bash or set CODEX_HOME to target Windows Codex directly."
    printf "\n"
  fi
  # Standard path for macOS / Linux / Git Bash
  if [[ -n "${CODEX_HOME:-}" ]]; then
    echo "${CODEX_HOME}/skills"
  elif [[ -d "${HOME}/.codex" ]]; then
    echo "${HOME}/.codex/skills"
  else
    echo "${HOME}/.codex/skills"
  fi
}
install_codex() {
  local dest="$(codex_skills_root)/${TEAM_NAME}"
  local count=0
  mkdir -p "$dest"

  # --- Convert leaf agents to Codex skills ---
  local f
  while IFS= read -r -d '' f; do
    local first_line; first_line="$(head -1 "$f")"
    [[ "$first_line" == "---" ]] || continue

    local name;        name="$(get_field "name" "$f")"
    local desc;        desc="$(get_field "description" "$f")"
    local tools;       tools="$(get_field "tools" "$f")"
    [[ -n "$name" ]] || continue

    local slug; slug="$(slugify "$name")"
    local body; body="$(get_body "$f")"

    # Warn about unsupported tools (Agent, Skill); we do not write a tools field
    map_tools_codex "$tools" "$name" >/dev/null

    mkdir -p "$dest/${slug}"
    cat > "$dest/${slug}/SKILL.md" <<HEREDOC
---
name: "${name}"
description: "${desc}"
---

${body}
HEREDOC

    (( count++ )) || true
  done < <(find "$AGENTS_SRC" -maxdepth 1 -name "*.md" -type f -print0)

  ok "Codex: $count skills -> $dest/"

  # --- Convert SKILL.md to team meta-skill ---
  if [[ -f "$SKILL_SRC" ]]; then
    local skill_name; skill_name="$(get_field "name" "$SKILL_SRC")"
    local skill_desc; skill_desc="$(get_field "description" "$SKILL_SRC")"
    local skill_body; skill_body="$(get_body "$SKILL_SRC")"

    local agent_list=""
    while IFS= read -r -d '' af; do
      local an; an="$(get_field "name" "$af")"
      local ad; ad="$(get_field "description" "$af")"
      [[ -n "$an" ]] || continue
      agent_list="${agent_list}  - **${an}** : ${ad}\n"
    done < <(find "$AGENTS_SRC" -maxdepth 1 -name "*.md" -type f -print0)

    cat > "$dest/SKILL.md" <<HEREDOC
---
name: "${skill_name}"
description: "${skill_desc}"
---

> **Codex team skill**: This team contains ${count} specialized agents for 8-step full-stack development, each installed as an individual skill.
> The automated 8-step workflow is not supported on Codex (requires Agent tool).
> Use each agent manually in sequence: product-manager -> software-architect -> database-optimizer -> backend-architect -> frontend-developer -> testing -> security -> reality-checker

${skill_body}

---

## Available agents in this team

${agent_list}
HEREDOC

    ok "Codex: team meta-skill -> $dest/SKILL.md"
  fi

  # --- Copy templates (these are reference docs, not skills) ---
  if [[ -d "$AGENTS_SRC/templates" ]]; then
    mkdir -p "$dest/templates"
    cp "$AGENTS_SRC/templates/"*.md "$dest/templates/" 2>/dev/null || true
    ok "Codex: templates -> $dest/templates/"
  fi
}

main() {
  local tool="all"
  local interactive_mode="auto"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --tool)            tool="${2:?'--tool requires a value'}"; shift 2; interactive_mode="no" ;;
      --interactive)     interactive_mode="yes"; shift ;;
      --no-interactive)  interactive_mode="no"; shift ;;
      --help|-h)
        sed -n '3,24p' "$0" | sed 's/^# \{0,1\}//'
        exit 0 ;;
      *) err "Unknown option: $1"; exit 1 ;;
    esac
  done

  local ALL_TOOLS=(claude-code codex)
  local valid=false t
  for t in "${ALL_TOOLS[@]}"; do [[ "$t" == "$tool" ]] && valid=true && break; done
  if [[ "$tool" != "all" ]] && ! $valid; then
    err "Unknown tool '$tool'. Valid: ${ALL_TOOLS[*]} all"
    exit 1
  fi

  # Decide targets
  local SELECTED_TOOLS=()

  local use_interactive=false
  if   [[ "$interactive_mode" == "yes" ]]; then use_interactive=true
  elif [[ "$interactive_mode" == "auto" && -t 0 && -t 1 && "$tool" == "all" ]]; then use_interactive=true
  fi

  if $use_interactive; then
    # Simple interactive picker
    printf "\n"
    printf "  ${C_BOLD}rd-team installer${C_RESET}\n\n"
    printf "  ${C_DIM}Detected tools on this machine:${C_RESET}\n\n"

    local i=1
    declare -a detected_arr=()
    for t in "${ALL_TOOLS[@]}"; do
      local dot
      if is_detected "$t" 2>/dev/null; then
        dot="${C_GREEN}[*]${C_RESET}"; detected_arr+=(1)
      else
        dot="${C_DIM}[ ]${C_RESET}"; detected_arr+=(0)
      fi
      printf "  %s) %s  %s\n" "$i" "$dot" "$(tool_label "$t")"
      printf "  ${C_DIM}[a]${C_RESET} all  ${C_DIM}[q]${C_RESET} quit\n\n"
      (( i++ )) || true
    done
    printf "  >> "
    read -r input </dev/tty

    case "$input" in
      q|Q) printf "\n"; ok "Aborted."; exit 0 ;;
      a|A) SELECTED_TOOLS=("${ALL_TOOLS[@]}") ;;
      1)   SELECTED_TOOLS=(claude-code) ;;
      2)   SELECTED_TOOLS=(codex) ;;
      *)   SELECTED_TOOLS=("${ALL_TOOLS[@]}") ;; # default all
    esac

    # Filter to only detected if nothing explicitly chosen beyond all
  elif [[ "$tool" != "all" ]]; then
    SELECTED_TOOLS=("$tool")
  else
    # Non-interactive: auto-detect
    header "rd-team — Scanning for installed tools..."
    printf "\n"
    for t in "${ALL_TOOLS[@]}"; do
      if is_detected "$t" 2>/dev/null; then
        SELECTED_TOOLS+=("$t")
        printf "  ${C_GREEN}[*]${C_RESET}  %s  ${C_DIM}detected${C_RESET}\n" "$(tool_label "$t")"
      else
        printf "  ${C_DIM}[ ]  %s  not found${C_RESET}\n" "$(tool_label "$t")"
      fi
    done
  fi

  if [[ ${#SELECTED_TOOLS[@]} -eq 0 ]]; then
    warn "No tools detected. Use --tool <name> to force-install."
    dim "  Example: ./install.sh --tool codex"
    exit 0
  fi

  header "rd-team — Installing for: ${SELECTED_TOOLS[*]}"
  printf "  Source: %s\n" "$SCRIPT_DIR"
  printf "\n"

  for t in "${SELECTED_TOOLS[@]}"; do
    printf "  ${C_DIM}Installing for${C_RESET} %s\n" "$t"
    case "$t" in
      claude-code) install_claude_code ;;
      codex)       install_codex       ;;
    esac
  done

  # Done
  printf "\n"
  printf "  ${C_GREEN}+------------------------------------------------+${C_RESET}\n"
  printf "  ${C_GREEN}|${C_RESET}  ${C_BOLD}Done!  rd-team installed for: %-20s${C_RESET}${C_GREEN}|${C_RESET}\n" "${SELECTED_TOOLS[*]}"
  printf "  ${C_GREEN}+------------------------------------------------+${C_RESET}\n"
  printf "\n"

  if [[ " ${SELECTED_TOOLS[*]} " =~ " codex " ]]; then
    warn "Codex: skills installed to $(codex_skills_root)/${TEAM_NAME}/"
    dim  "       The full 8-step workflow requires manual sequencing on Codex."
    dim  "       Invoke skills by name in any Codex session."
  fi
  printf "\n"
}

main "$@"
