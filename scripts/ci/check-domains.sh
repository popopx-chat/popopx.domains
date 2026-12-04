#!/usr/bin/env bash
#
# Public-repository leak gate for the POPOPX domains site.
#
# Fails when a reference to the internal service-domain suffix appears in the
# working tree, including HTML-split and entity-encoded spellings. Patterns use
# bracket escaping so this file passes its own scan; keep it that way.
#
set -Eeuo pipefail
umask 022

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
cd -- "$REPO_ROOT"

PATTERNS=(
  'popopx[.]im'
  'popopx[[:space:]]*<[^>]*>[[:space:]]*[.]?im([^[:alnum:]_-]|$)'
  'popopx[.]?[[:space:]]*<[^>]*>[[:space:]]*im([^[:alnum:]_-]|$)'
  'popopx(&#0*46;|&#[xX]0*2[eE];|%2[eE])[.]?im([^[:alnum:]_-]|$)'
)

report="$(
  git ls-files -z --cached --others --exclude-standard |
    while IFS= read -r -d '' file; do
      [[ -f "$file" ]] || continue
      for pattern in "${PATTERNS[@]}"; do
        LC_ALL=C grep -HnEai -- "$pattern" "$file" || true
      done
    done | LC_ALL=C sort -u
)"

if [[ -n "$report" ]]; then
  printf '%s\n' "$report" >&2
  count="$(printf '%s\n' "$report" | wc -l | tr -d ' ')"
  printf 'check-domains: FAIL: %s forbidden reference(s) found\n' "$count" >&2
  exit 1
fi

file_count="$(git ls-files --cached --others --exclude-standard | wc -l | tr -d ' ')"
printf 'check-domains: OK: 0 forbidden references across %s files\n' "$file_count"
