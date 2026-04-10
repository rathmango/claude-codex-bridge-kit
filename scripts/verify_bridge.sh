#!/usr/bin/env bash
set -euo pipefail

# Claude 정본 기반 Codex 브리지가 기대한 최소 상태인지 확인한다.

TARGET_DIR="${1:-.}"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

STATUS=0

check_exists() {
  local path="$1"
  if [[ -e "$path" ]]; then
    echo "ok: ${path#$TARGET_DIR/}"
  else
    echo "missing: ${path#$TARGET_DIR/}" >&2
    STATUS=1
  fi
}

check_contains() {
  local path="$1"
  local pattern="$2"
  if grep -Fq "$pattern" "$path"; then
    echo "ok: ${path#$TARGET_DIR/} contains '$pattern'"
  else
    echo "mismatch: ${path#$TARGET_DIR/} missing '$pattern'" >&2
    STATUS=1
  fi
}

check_exists "$TARGET_DIR/CLAUDE.md"
check_exists "$TARGET_DIR/.codex/config.toml"
check_exists "$TARGET_DIR/.codex/rules/project.rules"

if [[ -L "$TARGET_DIR/AGENTS.md" ]]; then
  TARGET="$(readlink "$TARGET_DIR/AGENTS.md")"
  if [[ "$TARGET" == "CLAUDE.md" ]]; then
    echo "ok: AGENTS.md -> CLAUDE.md"
  else
    echo "mismatch: AGENTS.md symlink target is '$TARGET'" >&2
    STATUS=1
  fi
elif [[ -f "$TARGET_DIR/AGENTS.md" ]]; then
  check_contains "$TARGET_DIR/AGENTS.md" "CLAUDE.md"
else
  echo "missing: AGENTS.md" >&2
  STATUS=1
fi

if [[ -L "$TARGET_DIR/.agents/skills" ]]; then
  TARGET="$(readlink "$TARGET_DIR/.agents/skills")"
  if [[ "$TARGET" == "../.claude/skills" ]]; then
    echo "ok: .agents/skills -> ../.claude/skills"
  else
    echo "mismatch: .agents/skills symlink target is '$TARGET'" >&2
    STATUS=1
  fi
elif [[ -e "$TARGET_DIR/.agents/skills" ]]; then
  echo "mismatch: .agents/skills exists but is not a symlink" >&2
  STATUS=1
else
  echo "missing: .agents/skills" >&2
  STATUS=1
fi

check_contains "$TARGET_DIR/.codex/config.toml" "project_doc_fallback_filenames = [\"CLAUDE.md\"]"

exit "$STATUS"

