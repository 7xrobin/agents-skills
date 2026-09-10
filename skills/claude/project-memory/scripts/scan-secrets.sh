#!/usr/bin/env bash
# Scan a memory file for secret values that must never be written down.
# Usage: scan-secrets.sh <file> [...]
# Exit 0 = clean. Exit 1 = hit, do not write the file as-is.
#
# This is a net, not a guarantee. A clean exit does not mean "safe to include" —
# it means "no known pattern matched". Judgement still applies.

set -uo pipefail

[ $# -ge 1 ] || { echo "usage: $(basename "$0") <file> [...]" >&2; exit 2; }

hits=0

flag() { # <file> <label> <pattern> ; set FILTER_OUT to drop matching lines
  local file="$1" label="$2" pattern="$3"
  local out
  out=$(grep -nEi "$pattern" "$file" 2>/dev/null) || return 0
  if [ -n "${FILTER_OUT:-}" ]; then
    out=$(printf '%s\n' "$out" | grep -vEi "$FILTER_OUT")
  fi
  [ -n "$out" ] || return 0
  printf '\n  [%s]\n' "$label"
  printf '%s\n' "$out" | sed 's/^/    /'
  hits=$((hits + 1))
}

for file in "$@"; do
  [ -f "$file" ] || { echo "skip (not a file): $file" >&2; continue; }
  before=$hits
  printf '=== %s ===\n' "$file"

  # Assignment of a value to a secret-ish name.
  # Lines that name a storage location instead of a value are pointers, and are exempt.
  FILTER_OUT='env(ironment)? var|1password|bitwarden|lastpass|keychain|vault|secrets? manager|\.env|gitignored|stored in|granted by|ask [a-z]|\bsso\b|see <|<[a-z-]+>' \
  flag "$file" "credential assigned a value" \
    '(^|[^[:alnum:]])(pass(word|wd)?|secret|token|api[_-]?key|apikey|keys?|auth|bearer|credential|private[_-]?key|passphrase)[[:alnum:]_-]*[[:space:]]*[:=][[:space:]]*[^[:space:]`<[({]'
  unset FILTER_OUT

  # Known key shapes
  flag "$file" "known key/token format" \
    '(sk-[A-Za-z0-9_-]{16,}|sk_(live|test)_[A-Za-z0-9]{16,}|pk_(live|test)_[A-Za-z0-9]{16,}|rk_live_[A-Za-z0-9]{16,}|ghp_[A-Za-z0-9]{30,}|gho_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{50,}|xox[baprs]-[A-Za-z0-9-]{10,}|AKIA[0-9A-Z]{16}|ASIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|ya29\.[0-9A-Za-z_-]{20,}|glpat-[A-Za-z0-9_-]{16,}|npm_[A-Za-z0-9]{30,}|dop_v1_[a-f0-9]{50,}|SG\.[A-Za-z0-9_-]{16,}\.[A-Za-z0-9_-]{16,})'

  # PEM blocks and SSH private keys
  flag "$file" "private key block" \
    '(-----BEGIN [A-Z ]*PRIVATE KEY-----|PuTTY-User-Key-File)'

  # JWTs
  flag "$file" "JWT" \
    '\beyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}'

  # Connection strings carrying inline credentials
  flag "$file" "connection string with credentials" \
    '[a-z][a-z0-9+.-]*://[^/[:space:]:@]+:[^/[:space:]@]+@'

  # Basic auth / cookie headers with a value
  flag "$file" "auth header or cookie value" \
    '(authorization[[:space:]]*:[[:space:]]*(bearer|basic)[[:space:]]+[[:alnum:]]|set-cookie[[:space:]]*:|(session|sid|jsessionid|connect\.sid)[[:space:]]*=[[:space:]]*[[:alnum:]]{12,})'

  # High-entropy blobs: long unbroken base64/hex runs.
  # Git SHAs, checksums and fingerprints are legitimate here, so those lines are exempt.
  FILTER_OUT='commit|\bshas?[0-9-]*\b|hash|checksum|digest|fingerprint|integrity' \
  flag "$file" "high-entropy string (possible key)" \
    '(^|[^[:alnum:]/_.-])[A-Za-z0-9+/]{40,}={0,2}([^[:alnum:]/_.-]|$)|(^|[^[:alnum:]])[a-f0-9]{40,}([^[:alnum:]]|$)'
  unset FILTER_OUT

  [ $hits -eq $before ] && echo "  clean"
done

if [ $hits -gt 0 ]; then
  cat >&2 <<'EOF'

FAIL: potential secret material found (see above).
Do not write this content. Replace each hit with a pointer, e.g.:
  - <NAME>: env var FOO_API_KEY, value in 1Password -> "Project / Service"
  - Admin panel: https://... -- SSO, access granted by <person>
Then re-run this scanner.
EOF
  exit 1
fi

echo
echo "OK: no secret patterns matched (net, not a guarantee -- still use judgement)."
exit 0
