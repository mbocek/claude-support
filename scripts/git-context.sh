#!/usr/bin/env bash
# Prints the git state a skill starts from, for one repository or a directory that holds several.
# Always exits 0: a failing injected command aborts the whole skill.
set -uo pipefail

print_repo_state() {
  local repo="$1" commit_count="$2"
  echo "- branch: $(git -C "$repo" branch --show-current)"
  echo "- HEAD: $(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo '(no commits yet)')"
  echo "- status:"
  git -C "$repo" status --short
  echo "- recent commits:"
  git -C "$repo" log --oneline "-$commit_count" 2>/dev/null
}

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  print_repo_state . 10
  exit 0
fi

changed_repos=()
clean_repos=()
for git_entry in */.git; do
  [ -e "$git_entry" ] || continue
  repo="${git_entry%/.git}"
  if [ -n "$(git -C "$repo" status --porcelain 2>/dev/null)" ]; then
    changed_repos+=("$repo")
  else
    clean_repos+=("$repo")
  fi
done

if [ $((${#changed_repos[@]} + ${#clean_repos[@]})) -eq 0 ]; then
  echo "(not a git repo)"
  exit 0
fi

cat <<'RULES'
**Multi-repo workspace**: this directory is not a git repository, each one listed below is its own.

- Work out which repositories the task belongs to; ask when that is unclear.
- Run git as `git -C <repo> …`, and build, test and lint commands inside the repository.
- Read `<repo>/CLAUDE.md` before changing a repository: its commands and rules apply there, over the workspace's.
- HEAD, diff, base ref and commit exist per repository.
RULES
echo
echo "Without uncommitted changes: ${clean_repos[*]:-(none)}"
for repo in ${changed_repos[@]+"${changed_repos[@]}"}; do
  echo
  echo "Uncommitted changes in \`$repo\`:"
  print_repo_state "$repo" 5
done
exit 0
