#!/usr/bin/env bash
set -euo pipefail

version="${1#v}"
if [[ -z "$version" ]]; then
  echo "usage: $0 <version>" >&2
  exit 2
fi

notes="$(
  awk -v heading="## [$version]" '
    index($0, heading) == 1 { found = 1; next }
    found && /^## \[/ { exit }
    found { print }
  ' CHANGELOG.md
)"

if [[ -z "${notes//[[:space:]]/}" ]]; then
  echo "No CHANGELOG.md section found for version $version" >&2
  exit 1
fi

printf '%s\n' "$notes"
