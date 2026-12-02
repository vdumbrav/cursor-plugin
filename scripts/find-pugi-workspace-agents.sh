#!/bin/sh
# Locate and print shared Pugi workspace policy from a primary checkout.
# POSIX shell; supports linked worktrees outside the workspace and paths with spaces.

git_common_dir=$(git rev-parse --git-common-dir 2>/dev/null) || git_common_dir=""
case "$git_common_dir" in
  /*) ;;
  "") ;;
  *) git_common_dir=$(CDPATH= cd "./$git_common_dir" 2>/dev/null && pwd -P) || git_common_dir="" ;;
esac

primary_checkout=""
if [ -n "$git_common_dir" ]; then
  primary_checkout=$(git --git-dir="$git_common_dir" worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p')
fi

shared_agents=""
if [ -n "$primary_checkout" ]; then
  search_dir=$(dirname "$primary_checkout")
  while :; do
    if [ -f "$search_dir/AGENTS.md" ] &&
      grep -F -x '# Pugi workspace instructions' "$search_dir/AGENTS.md" >/dev/null 2>&1 &&
      [ -f "$search_dir/docs/CODEX-NAVIGATION-GUIDE.md" ]; then
      shared_agents="$search_dir/AGENTS.md"
      break
    fi
    [ "$search_dir" = "/" ] && break
    parent_dir=$(dirname "$search_dir")
    [ "$parent_dir" = "$search_dir" ] && break
    search_dir="$parent_dir"
  done
fi

if [ -n "$shared_agents" ]; then
  cat "$shared_agents"
else
  printf '%s\n' 'No Pugi workspace policy found; follow this repository’s instructions for a standalone checkout.'
fi
