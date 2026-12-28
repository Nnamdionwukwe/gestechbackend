#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-.}"
cd "$ROOT"

echo "=========================================="
echo "1. TOP-LEVEL STRUCTURE"
echo "=========================================="
find . -maxdepth 2 -not -path '*/node_modules*' -not -path '*/.git*' | sort

echo
echo "=========================================="
echo "2. PACKAGE.JSON"
echo "=========================================="
if [ -f package.json ]; then
  cat package.json
else
  echo "No package.json found"
fi

echo
echo "=========================================="
echo "3. MIGRATION / SCHEMA / SEED FILES"
echo "=========================================="
find . -not -path '*/node_modules*' -not -path '*/.git*' \
  \( -iname '*migrat*' -o -iname '*schema*' -o -iname '*seed*' -o -iname '*.sql' \) \
  | sort

echo
echo "=========================================="
echo "4. SRC DIRECTORY TREE"
echo "=========================================="
find ./src -maxdepth 4 -not -path '*/node_modules*' 2>/dev/null | sort || echo "No src directory"

echo
echo "=========================================="
echo "5. DATABASE CONFIG"
echo "=========================================="
for f in src/config/database.js src/config/db.js src/db.js config/database.js; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    cat "$f"
  fi
done

echo
echo "=========================================="
echo "6. ROUTE FILES (TABLE NAMES / SQL)"
echo "=========================================="
if [ -d src/routes ]; then
  for f in src/routes/*; do
    if [ -f "$f" ]; then
      echo "--- $f ---"
      grep -nE "FROM|INTO|UPDATE|DELETE|CREATE TABLE|SELECT" "$f" || true
    fi
  done
fi

echo
echo "=========================================="
echo "7. ALL JS FILES REFERENCING DB QUERIES"
echo "=========================================="
grep -rnE "db\.query|pool\.query|\.query\(" src 2>/dev/null | head -200 || true

echo
echo "=========================================="
echo "8. ENV EXAMPLE FILES"
echo "=========================================="
for f in .env.example .env.sample example.env; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    cat "$f"
  fi
done

echo
echo "=========================================="
echo "DONE"
echo "=========================================="