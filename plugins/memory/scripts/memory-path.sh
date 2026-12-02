#!/usr/bin/env bash
# Prints ~/.bit/memory/<project key>/MEMORY.md for a directory (default: $PWD).
#
# The key comes from the repo's git remote "origin", normalized: strip the
# scheme, the "user@" part and a trailing ".git", turn ":" and "/" into "-",
# and keep only [A-Za-z0-9._-]. With no remote, the key is the git toplevel
# path (or the given directory), sanitized the same way. This gives the same
# key from any subfolder of a repo, and the commands and the hook both call
# this script so they never disagree.
set -u

sanitize() {
  # Replace every character outside [A-Za-z0-9._-] with "-".
  printf '%s' "$1" | tr -c 'A-Za-z0-9._-' '-'
}

target_dir="${1:-$PWD}"

if ! cd "$target_dir" 2>/dev/null; then
  echo "memory-path: not a directory: $target_dir" >&2
  exit 1
fi

git_top="$(git rev-parse --show-toplevel 2>/dev/null || true)"

remote=""
if [[ -n "$git_top" ]]; then
  remote="$(git -C "$git_top" remote get-url origin 2>/dev/null || true)"
fi

if [[ -n "$remote" ]]; then
  key="$remote"
  key="${key#*://}"   # strip scheme, e.g. https://
  key="${key#*@}"     # strip a leading user@ (ssh form, or https://user@host)
  key="${key%.git}"   # strip a trailing .git
else
  key="${git_top:-$target_dir}"
fi

key="$(sanitize "$key")"

printf '%s/.bit/memory/%s/MEMORY.md\n' "$HOME" "$key"
