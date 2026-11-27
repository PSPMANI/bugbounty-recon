#!/usr/bin/env bash
# recon.sh — authorized recon + scan pipeline with a hard scope guard.
#
# Usage:   ./recon.sh scope.txt
#
# scope.txt holds one authorized ROOT domain per line (# = comment).
# Any discovered host not ending in one of those roots is DROPPED before
# any active traffic (httpx/katana/nuclei) is sent.
set -euo pipefail

SCOPE_FILE="${1:-scope.txt}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NUCLEI_CONFIG="$HERE/config/nuclei-config.yaml"

# ---- preflight -------------------------------------------------------------
if [[ ! -f "$SCOPE_FILE" ]]; then
  echo "ERROR: scope file '$SCOPE_FILE' not found. Copy scope.example.txt to scope.txt first." >&2
  exit 1
fi
# Resolve each tool directly from Go's bin dir first, so we never pick up a
# same-named binary from PATH (e.g. the Python 'httpx' library shadowing ours).
GOBIN="$(go env GOPATH 2>/dev/null)/bin"
declare -A TOOL
resolve_tool() {
  local name="$1"
  if [[ -n "$GOBIN" ]]; then
    if [[ -x "$GOBIN/$name" ]];     then echo "$GOBIN/$name";     return; fi
    if [[ -x "$GOBIN/$name.exe" ]]; then echo "$GOBIN/$name.exe"; return; fi
  fi
  if command -v "$name" >/dev/null 2>&1; then command -v "$name"; return; fi
  echo "ERROR: '$name' not found. Run ./install.sh" >&2; exit 1
}
for t in subfinder dnsx httpx katana nuclei; do TOOL[$t]="$(resolve_tool "$t")"; done
echo "==> Using httpx: ${TOOL[httpx]}"

# Normalize scope: strip comments/blank lines/whitespace, lowercase.
mapfile -t ROOTS < <(grep -vE '^\s*#' "$SCOPE_FILE" | tr -d '\r' | awk '{$1=$1};1' | grep -v '^$' | tr 'A-Z' 'a-z')
if [[ ${#ROOTS[@]} -eq 0 ]]; then
  echo "ERROR: no root domains in '$SCOPE_FILE'." >&2
  exit 1
fi

RUN="$HERE/output/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$RUN"
echo "==> Run folder: $RUN"
echo "==> Authorized roots: ${ROOTS[*]}"
printf '%s\n' "${ROOTS[@]}" > "$RUN/scope-used.txt"

# ---- scope guard -----------------------------------------------------------
# Reads hosts on stdin, prints only those ending in ".<root>" or equal to <root>.
in_scope() {
  awk -v roots="$(printf '%s,' "${ROOTS[@]}")" '
    BEGIN { n = split(roots, R, ","); }
    {
      host = tolower($0); keep = 0;
      for (i = 1; i <= n; i++) {
        r = R[i]; if (r == "") continue;
        if (host == r || host ~ ("\\." r "$")) { keep = 1; break; }
      }
      if (keep) print host;
    }'
}

# ---- 1. passive subdomain enumeration -------------------------------------
echo "==> [1/5] subfinder (passive subdomain enum)"
: > "$RUN/subs-raw.txt"
for root in "${ROOTS[@]}"; do
  "${TOOL[subfinder]}" -silent -d "$root" >> "$RUN/subs-raw.txt" || true
done
# always include the roots themselves
printf '%s\n' "${ROOTS[@]}" >> "$RUN/subs-raw.txt"
sort -u "$RUN/subs-raw.txt" -o "$RUN/subs-raw.txt"

# ---- 2. SCOPE GUARD --------------------------------------------------------
echo "==> [2/5] scope guard (dropping out-of-scope hosts)"
in_scope < "$RUN/subs-raw.txt" | sort -u > "$RUN/subs-inscope.txt"
RAW=$(wc -l < "$RUN/subs-raw.txt"); KEPT=$(wc -l < "$RUN/subs-inscope.txt")
echo "    discovered: $RAW   in-scope: $KEPT   dropped: $((RAW - KEPT))"
if [[ "$KEPT" -eq 0 ]]; then echo "    nothing in scope; stopping."; exit 0; fi

# ---- 3. resolve ------------------------------------------------------------
echo "==> [3/5] dnsx (resolving live DNS)"
"${TOOL[dnsx]}" -silent -l "$RUN/subs-inscope.txt" -o "$RUN/resolved.txt" || true

# ---- 4. probe + crawl ------------------------------------------------------
echo "==> [4/5] httpx (probing live web services)"
"${TOOL[httpx]}" -silent -l "$RUN/resolved.txt" \
      -title -tech-detect -status-code -no-color \
      -o "$RUN/httpx.txt" || true
# extract bare URLs for crawling/scanning
awk '{print $1}' "$RUN/httpx.txt" | sort -u > "$RUN/live-urls.txt"

echo "==> [4b] katana (crawling for endpoints)"
"${TOOL[katana]}" -silent -list "$RUN/live-urls.txt" -d 2 -jc -o "$RUN/endpoints.txt" || true

# ---- 5. scan ---------------------------------------------------------------
echo "==> [5/5] nuclei (vulnerability scan)"
"${TOOL[nuclei]}" -silent -l "$RUN/live-urls.txt" \
       -config "$NUCLEI_CONFIG" \
       -o "$RUN/nuclei-findings.txt" \
       -je "$RUN/nuclei-findings.json" || true

# ---- summary ---------------------------------------------------------------
FIND=$( [[ -f "$RUN/nuclei-findings.txt" ]] && wc -l < "$RUN/nuclei-findings.txt" || echo 0 )
echo ""
echo "==================== SUMMARY ===================="
echo "  in-scope hosts : $KEPT"
echo "  live web URLs  : $(wc -l < "$RUN/live-urls.txt")"
echo "  nuclei findings: $FIND"
echo "  all output in  : $RUN"
echo "================================================="
echo "Review $RUN/nuclei-findings.txt — triage, verify manually, then report."
