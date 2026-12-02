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
  first_worktree=$(git --git-dir="$git_common_dir" worktree list --porcelain 2>/dev/null | sed -n '1,/^$/p')
  primary_checkout=$(printf '%s\n' "$first_worktree" | sed -n 's/^worktree //p')

  # A separate Git directory can be listed as the first worktree even though
  # it is only metadata. In that case Git records the actual checkout in
  # core.worktree. A bare repository has no checkout and must not be guessed.
  if printf '%s\n' "$first_worktree" | grep -F -x bare >/dev/null 2>&1; then
    primary_checkout=""
  elif [ -n "$primary_checkout" ] && [ "$primary_checkout" = "$git_common_dir" ]; then
    primary_checkout=$(git --git-dir="$git_common_dir" config --path --get core.worktree 2>/dev/null) || primary_checkout=""
    case "$primary_checkout" in
      /*) ;;
      "") ;;
      *) primary_checkout="$git_common_dir/$primary_checkout" ;;
    esac
  fi

  if [ -n "$primary_checkout" ]; then
    primary_checkout=$(CDPATH= cd "$primary_checkout" 2>/dev/null && pwd -P) || primary_checkout=""
  fi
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
  printf '%s\n' 'No verified Pugi workspace policy found; continue with repository-local instructions. If this checkout should be in the Pugi workspace, verify its primary-checkout location before treating it as standalone.'
fi
