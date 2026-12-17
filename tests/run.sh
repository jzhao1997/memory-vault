#!/usr/bin/env bash
# Runs every test-*.sh beside it. Exits 1 if one fails.
cd "$(dirname "$0")/.." || exit 1
failed=0
for file in tests/test-*.sh; do
  echo "== $file"
  "${BASH:-bash}" "$file" || failed=1
done
[ "$failed" = 0 ] && echo "All tests passed." || echo "Some tests failed."
exit "$failed"
