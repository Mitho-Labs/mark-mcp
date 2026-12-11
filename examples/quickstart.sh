#!/usr/bin/env bash
set -euo pipefail

FILE="${1:-README.md}"
if command -v sha256sum >/dev/null 2>&1; then
  HASH=$(sha256sum "$FILE" | awk '{print $1}')
else
  HASH=$(shasum -a 256 "$FILE" | awk '{print $1}')
fi

echo "File:   $FILE"
echo "SHA256: $HASH"

echo "Checking https://makemark.io/verify (free, no auth)..."
curl -sS -X POST https://makemark.io/verify \
  -H "content-type: application/json" \
  -d "{\"contentHash\":\"$HASH\"}"
echo ""

if [ -n "${MARK_API_KEY:-}" ]; then
  echo "Creating mark via POST https://makemark.io/proof..."
  curl -sS -X POST https://makemark.io/proof \
    -H "authorization: Bearer $MARK_API_KEY" \
    -H "content-type: application/json" \
    -d "{\"contentHash\":\"$HASH\",\"title\":\"$(basename "$FILE")\",\"visibility\":\"public\"}"
  echo ""
else
  echo "Set MARK_API_KEY (from POST https://makemark.io/keys or https://makemark.io/account) to create a mark."
fi
