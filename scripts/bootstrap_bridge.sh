#!/usr/bin/env bash
set -euo pipefail

# Claude 정본 프로젝트에 Codex 브리지를 최소 구성으로 붙인다.

TARGET_DIR="${1:-.}"
MODE="symlink"

if [[ "${1:-}" == "--pointer" ]]; then
  MODE="pointer"
  TARGET_DIR="${2:-.}"
fi

TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

if [[ ! -f "$TARGET_DIR/CLAUDE.md" ]]; then
  echo "CLAUDE.md 가 없는 프로젝트다: $TARGET_DIR" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR/.codex/rules"
mkdir -p "$TARGET_DIR/.agents"

if [[ "$MODE" == "symlink" ]]; then
  if [[ ! -e "$TARGET_DIR/AGENTS.md" ]]; then
    ln -s "CLAUDE.md" "$TARGET_DIR/AGENTS.md"
    echo "created: AGENTS.md -> CLAUDE.md"
  else
    echo "skipped: AGENTS.md already exists"
  fi
else
  if [[ ! -e "$TARGET_DIR/AGENTS.md" ]]; then
    cp "$(cd "$(dirname "$0")/.." && pwd)/templates/AGENTS.md" "$TARGET_DIR/AGENTS.md"
    echo "created: AGENTS.md pointer file"
  else
    echo "skipped: AGENTS.md already exists"
  fi
fi

if [[ -d "$TARGET_DIR/.claude/skills" ]]; then
  if [[ ! -e "$TARGET_DIR/.agents/skills" ]]; then
    ln -s "../.claude/skills" "$TARGET_DIR/.agents/skills"
    echo "created: .agents/skills -> ../.claude/skills"
  else
    echo "skipped: .agents/skills already exists"
  fi
else
  echo "warning: .claude/skills 가 없어 .agents/skills 연결을 건너뜀"
fi

if [[ ! -e "$TARGET_DIR/.codex/config.toml" ]]; then
  cp "$(cd "$(dirname "$0")/.." && pwd)/templates/.codex/config.toml" "$TARGET_DIR/.codex/config.toml"
  echo "created: .codex/config.toml"
else
  echo "skipped: .codex/config.toml already exists"
fi

if [[ ! -e "$TARGET_DIR/.codex/rules/project.rules" ]]; then
  cp "$(cd "$(dirname "$0")/.." && pwd)/templates/.codex/rules/project.rules" "$TARGET_DIR/.codex/rules/project.rules"
  echo "created: .codex/rules/project.rules"
else
  echo "skipped: .codex/rules/project.rules already exists"
fi

if [[ ! -e "$TARGET_DIR/.codex/hooks.json" ]]; then
  cp "$(cd "$(dirname "$0")/.." && pwd)/templates/.codex/hooks.json" "$TARGET_DIR/.codex/hooks.json"
  echo "created: .codex/hooks.json"
else
  echo "skipped: .codex/hooks.json already exists"
fi

echo "done: bridge bootstrap complete"

