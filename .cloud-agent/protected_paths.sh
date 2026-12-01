#!/usr/bin/env bash
# Fail when merging HEAD into BASE changes a protected path. Usage: protected_paths.sh <base-sha> <head-sha>
# It diffs BASE against the tree the merge would land, not BASE...HEAD: with a criss-cross history, BASE...HEAD uses one
# merge base, and a PR can pick the one that hides its change to a protected file.
# --no-renames lists both sides of a rename, so moving tests/x.py to src/x.py is caught.
# protected-paths.yml runs the same lines between the markers; test_protected_paths.sh checks that they match.
set -euo pipefail
BASE=$1 HEAD=$2
# --- shared with protected-paths.yml ---
export LC_ALL=C # bytes, not characters: a name that is not UTF-8 still matches
shopt -s nocasematch # as guard.py: Tests/ and Claude.md match too
PROTECTED='^(\.git|\.github|\.codex|\.agents|\.cloud-agent|infra)(/|$)|(^|/)\.claude(/|$)|^\.mcp\.json$|^\.gitmodules$|(^|/)(CLAUDE|AGENTS)(\.override|\.local)?\.md$|(^|/)REVIEW\.md$|(^|/)CODEOWNERS$|(^|/)(tests?|spec|__tests__|__snapshots__|testdata|cypress|migrations)(/|$)|(^|/)[^/]*(\.Test|Tests)(/|$)|(^|/)src/[^/]*Test(/|$)|(^|/)\.env|(^|/)test[^/]*\.py$|(^|/)conftest\.py$|(^|/)(\.pytest\.ini|\.?pytest\.toml)$|^(_?pytest|unittest)(\.py$|/|$)|_test\.(py|go|[cm]?[jt]sx?)$|\.(test|spec|cy)\.[cm]?[jt]sx?$|\.snap$|(^|/)(package-lock\.json|npm-shrinkwrap\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|deno\.lock|uv\.lock|poetry\.lock|pdm\.lock|pixi\.lock|Pipfile\.lock|requirements[^/]*\.txt|Cargo\.lock|go\.sum|Gemfile\.lock|composer\.lock|mix\.lock|pubspec\.lock|Podfile\.lock|Package\.resolved|packages\.lock\.json|gradle\.lockfile|flake\.lock)$'
list=$(mktemp)
trap 'rm -f "$list"' EXIT
tree=$(git merge-tree --write-tree "$BASE" "$HEAD") || { echo "::error::No merge result: a conflict or a git error"; exit 1; } # the tree the merge would land
git diff --raw --no-renames -z "$BASE" "$tree" > "$list" # -z: raw paths, never quoted
count=0 hits=''
while IFS= read -r -d '' meta && IFS= read -r -d '' path; do # meta: ":<old mode> <new mode> <old id> <new id> <status>"
  count=$((count + 1))
  if [[ $path =~ $PROTECTED ]]; then hits+="$path"$'\n'
  elif [[ $meta == :160000\ * || $meta == :??????\ 160000\ * ]]; then hits+="$path (a submodule: the review cannot see its commits)"$'\n'; fi
done < "$list"
git ls-tree -r -z "$tree" > "$list" # a protected name that is a symlink hands its protection to the target
while IFS= read -r -d '' entry; do
  path=${entry#*$'\t'}
  if [[ $entry == 120000\ * && $path =~ $PROTECTED ]]; then hits+="$path (a symlink: make it a regular file)"$'\n'; fi
done < "$list"
# --- end shared ---
if [ -n "$hits" ]; then
  printf '::error::Protected paths changed:\n%s' "$hits"
  exit 1
fi
echo "No protected paths changed ($count files)."
