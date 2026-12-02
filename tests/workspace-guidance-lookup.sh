#!/bin/sh
set -eu

script_dir=$(dirname "$0")
repo_root=$(CDPATH= cd "$script_dir/.." && pwd -P)
locator="$repo_root/scripts/find-pugi-workspace-agents.sh"
real_git=$(command -v git)
test_root=$(mktemp -d "${TMPDIR:-/tmp}/cursor workspace guidance.XXXXXX")
trap 'rm -rf "$test_root"' 0 HUP INT TERM

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

# A primary Pugi checkout and a linked worktree outside the workspace. Both
# paths contain spaces to catch unquoted path handling.
pugi_root="$test_root/Pugi workspace"
primary_checkout="$pugi_root/cursor plugin"
linked_checkout="$test_root/linked checkout with spaces"
mkdir -p "$primary_checkout" "$pugi_root/docs"
printf '# Pugi workspace instructions\nshared-policy-marker\n' > "$pugi_root/AGENTS.md"
: > "$pugi_root/docs/CODEX-NAVIGATION-GUIDE.md"
git -C "$primary_checkout" init -q
git -C "$primary_checkout" -c user.name='Fixture' -c user.email='fixture@example.invalid' commit --allow-empty -qm 'fixture'
git -C "$primary_checkout" worktree add --detach "$linked_checkout" HEAD >/dev/null

output=$(cd "$linked_checkout" && sh "$locator")
case "$output" in
  *shared-policy-marker*) ;;
  *) fail 'linked worktree did not find the Pugi workspace policy' ;;
esac

# Force Git to report the common directory relative to the linked worktree.
# The wrapper delegates every other Git operation to the real executable.
mkdir -p "$test_root/git shim"
cat > "$test_root/git shim/git" <<'SH'
#!/bin/sh
if [ "$1" = rev-parse ] && [ "$2" = --git-common-dir ]; then
  printf '%s\n' "$FIXTURE_RELATIVE_COMMON_DIR"
  exit 0
fi
exec "$FIXTURE_REAL_GIT" "$@"
SH
chmod +x "$test_root/git shim/git"
relative_common_dir='../Pugi workspace/cursor plugin/.git'
output=$(cd "$linked_checkout" && PATH="$test_root/git shim:$PATH" FIXTURE_REAL_GIT="$real_git" FIXTURE_RELATIVE_COMMON_DIR="$relative_common_dir" sh "$locator")
case "$output" in
  *shared-policy-marker*) ;;
  *) fail 'relative --git-common-dir was not resolved from the linked worktree' ;;
esac

# An unrelated organization's AGENTS.md must not be mistaken for Pugi policy.
foreign_root="$test_root/Other organization"
foreign_repo="$foreign_root/project"
mkdir -p "$foreign_repo"
printf '# Other organization policy\nforeign-policy-marker\n' > "$foreign_root/AGENTS.md"
git -C "$foreign_repo" init -q
output=$(cd "$foreign_repo" && sh "$locator")
case "$output" in
  *'No Pugi workspace policy found'*) ;;
  *) fail 'standalone checkout under a foreign AGENTS.md did not use fallback' ;;
esac
case "$output" in
  *foreign-policy-marker*) fail 'foreign organization policy was returned as Pugi policy' ;;
  *) ;;
esac

printf 'PASS: linked worktree with spaces finds Pugi policy\n'
printf 'PASS: relative common-dir resolves from linked worktree\n'
printf 'PASS: standalone checkout ignores unrelated ancestor AGENTS.md\n'
