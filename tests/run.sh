#!/bin/sh
# Runs the offline checks: a Lua 5.0 syntax check of every file, that every file
# listed in the .toc exists, then each tests/*.lua in its own process.
# Exit code is non-zero on any failure. Usage: sh tests/run.sh
set -u
cd "$(dirname "$0")/.."
LUA=${LUA:-lua50}
LUAC=${LUAC:-luac50}
status=0

echo "Syntax check"
for f in *.lua */*.lua */*/*.lua; do
  $LUAC -p "$f" || { echo "  FAIL $f"; status=1; }
done

echo "Files in aux-addon.toc"
for f in $(tr -d '\r' < aux-addon.toc | grep -v '^#' | tr '\\' '/'); do
  [ -f "$f" ] || { echo "  MISSING $f"; status=1; }
done

for t in tests/*.lua; do
  echo "$t"
  $LUA "$t" || { echo "  FAIL $t"; status=1; }
done
exit $status
