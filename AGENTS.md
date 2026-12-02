# Pugi workspace guidance

A linked worktree may live outside the Pugi workspace, so `../AGENTS.md` is not a reliable way to locate shared policy. From a Git checkout, run this POSIX shell locator; it handles linked worktrees, relative Git common-directory paths, and checkout paths with spaces:

```sh
sh "$(git rev-parse --show-toplevel)/scripts/find-pugi-workspace-agents.sh"
```

The locator accepts an ancestor policy only when it has the `# Pugi workspace instructions` marker and `docs/CODEX-NAVIGATION-GUIDE.md`. An unrelated ancestor's `AGENTS.md` is ignored. If no Pugi workspace policy is found, continue with this repository's instructions for a standalone checkout. Derive workflow and validation details from current repository files and preserve existing local changes.
