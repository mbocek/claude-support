#!/usr/bin/env bash
set -euo pipefail

# Installs the agent and skill set into ./.claude of the current directory.
#
#   ./install.sh
#   curl -fsSL https://raw.githubusercontent.com/mbocek/claude-support/main/install.sh | bash

REPO="mbocek/claude-support"
BRANCH="main"
TARBALL_URL="https://github.com/${REPO}/archive/refs/heads/${BRANCH}.tar.gz"
TARGET_DIR=".claude"

# What earlier versions installed as commands and a template; left in place they would answer to
# the same /name as the skills that replaced them. Add a skill's name here when it is dropped.
LEGACY_FILES=(
  "commands/bootstrap-project.md"
  "commands/brainstorm.md"
  "commands/build.md"
  "commands/commit.md"
  "commands/consult.md"
  "commands/debug.md"
  "commands/feature.md"
  "commands/poc.md"
  "commands/spec.md"
  "templates/project-guide-template.md"
)
LEGACY_DIRS=("commands" "templates")

locate_local_checkout() {
  local script="${BASH_SOURCE[0]:-}"
  [ -n "$script" ] && [ -f "$script" ] || return 0
  local script_dir
  script_dir="$(cd "$(dirname "$script")" && pwd)"
  if [ -d "$script_dir/agents" ] && [ -d "$script_dir/skills" ]; then
    echo "$script_dir"
  fi
}

download_source() {
  local tool
  for tool in curl tar; do
    command -v "$tool" >/dev/null 2>&1 || { echo "Error: '$tool' is required to download the source." >&2; exit 1; }
  done
  DOWNLOAD_DIR=$(mktemp -d)
  trap 'rm -rf "$DOWNLOAD_DIR"' EXIT
  echo "Downloading ${REPO}@${BRANCH}..." >&2
  curl -fsSL "$TARBALL_URL" | tar -xz -C "$DOWNLOAD_DIR"
  local extracted
  extracted=$(find "$DOWNLOAD_DIR" -mindepth 1 -maxdepth 1 -type d | head -1)
  if [ -z "$extracted" ] || [ ! -d "$extracted/agents" ] || [ ! -d "$extracted/skills" ]; then
    echo "Error: agents/ and skills/ not found in the downloaded archive." >&2
    exit 1
  fi
  SRC_ROOT="$extracted"
}

# Replaced wholesale so upstream deletions propagate; agent-memory/ is user-owned and never touched.
replace_agents() {
  rm -rf "${TARGET_DIR:?}/agents"
  mkdir -p "$TARGET_DIR/agents"
  cp "$SRC_ROOT/agents"/*.md "$TARGET_DIR/agents/"
}

# Only the skills this repo ships are replaced: .claude/skills/ also holds the project's own.
replace_shipped_skills() {
  mkdir -p "$TARGET_DIR/skills"
  local skill_dir skill_name
  for skill_dir in "$SRC_ROOT/skills"/*/; do
    skill_name="$(basename "$skill_dir")"
    rm -rf "${TARGET_DIR:?}/skills/${skill_name:?}"
    cp -R "$skill_dir" "$TARGET_DIR/skills/$skill_name"
  done
}

# Copied by name: .claude/scripts/ may also hold the project's own.
replace_shipped_scripts() {
  mkdir -p "$TARGET_DIR/scripts"
  cp "$SRC_ROOT/scripts"/*.sh "$TARGET_DIR/scripts/"
}

remove_legacy_install() {
  local legacy_file legacy_dir
  for legacy_file in "${LEGACY_FILES[@]}"; do
    if [ -f "$TARGET_DIR/$legacy_file" ]; then
      rm -f "$TARGET_DIR/$legacy_file"
      echo "Removed legacy $TARGET_DIR/$legacy_file"
    fi
  done
  for legacy_dir in "${LEGACY_DIRS[@]}"; do
    rmdir "$TARGET_DIR/$legacy_dir" 2>/dev/null || true
  done
}

SRC_ROOT="$(locate_local_checkout)"
[ -n "$SRC_ROOT" ] || download_source

replace_agents
replace_shipped_skills
replace_shipped_scripts
remove_legacy_install

echo "Installed into $(pwd)/$TARGET_DIR"
