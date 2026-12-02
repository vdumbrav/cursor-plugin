# Pugi workspace guidance

A linked worktree may live outside the Pugi workspace, so `../AGENTS.md` is not a reliable way to locate the shared policy. From the current checkout, find the Git common directory and use Git's worktree list to locate the primary checkout. Keep paths quoted; they may contain spaces:

```sh
git_common_dir="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || git_common_dir=""
primary_checkout=""
if [ -n "$git_common_dir" ]; then
  primary_checkout="$(git --git-dir="$git_common_dir" worktree list --porcelain 2>/dev/null | sed -n '1s/^worktree //p')"
fi
```

Starting at the primary checkout's parent, search its ancestors for the shared `AGENTS.md` and read the first match:

```sh
shared_agents=""
if [ -n "$primary_checkout" ]; then
  search_dir="$(dirname "$primary_checkout")"
  while :; do
    if [ -f "$search_dir/AGENTS.md" ]; then
      shared_agents="$search_dir/AGENTS.md"
      break
    fi
    [ "$search_dir" = "/" ] && break
    parent_dir="$(dirname "$search_dir")"
    [ "$parent_dir" = "$search_dir" ] && break
    search_dir="$parent_dir"
  done
fi

if [ -n "$shared_agents" ]; then
  cat "$shared_agents"
else
  printf '%s\n' 'No shared workspace AGENTS.md found; follow this repository’s instructions for a standalone checkout.'
fi
```

For a standalone checkout, if Git cannot provide a common directory or no ancestor contains a shared `AGENTS.md`, continue with this repository's instructions. Derive workflow and validation details from current repository files and preserve existing local changes.
