# Pugi workspace guidance

A linked worktree may live outside the Pugi workspace, so `../AGENTS.md` is not a reliable way to locate shared policy. From a Git checkout, run this POSIX shell locator; it handles linked worktrees, relative Git common-directory paths, and checkout paths with spaces:

```sh
sh "$(git rev-parse --show-toplevel)/scripts/find-pugi-workspace-agents.sh"
```

The locator accepts an ancestor policy only when it has the `# Pugi workspace instructions` marker and `docs/CODEX-NAVIGATION-GUIDE.md`. An unrelated ancestor's `AGENTS.md` is ignored. A `--separate-git-dir` clone may not record the primary checkout path; in that case the locator reports that the workspace policy is unverified instead of guessing. If no Pugi workspace policy is verified, continue with this repository's instructions; do not infer that the checkout is standalone solely because no marker was found. If this checkout should belong to the Pugi workspace, verify the primary-checkout location and ancestor layout with the environment owner before treating it as standalone. Derive workflow and validation details from current repository files and preserve existing local changes.
