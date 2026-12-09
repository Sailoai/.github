#!/usr/bin/env bash
# Fails if a tracked file names the product by a retired name. Allowed: CHANGELOG.md (history),
# lines marked "legacy-name" (read-only compatibility with installs from before the rename), and
# the files listed in .legacy-names. Rule: Sailoai/handbook engineering/contributing.md.
set -euo pipefail
cd "$(dirname "$0")/.."
pat='seh''aa|سِحاء|سحاء|سايلو|سيلو'
excl=(':!CHANGELOG.md' ':!tools/check_names.sh' ':!.legacy-names')
if [ -f .legacy-names ]; then
  while read -r f _; do [ -z "$f" ] || [ "${f#\#}" != "$f" ] || excl+=(":!$f"); done < .legacy-names
fi
found=$(git grep -n -I -i -E "$pat" -- . "${excl[@]}" \
  | awk -F: '{ rest = substr($0, length($1) + length($2) + 3) } rest !~ /legacy-name/' || true)
if [ -n "$found" ]; then
  echo "$found"
  echo "Retired product name found above. Use SailoAI / sailo (Sailoai/handbook engineering/contributing.md)." >&2
  exit 1
fi
echo "No retired product names."
