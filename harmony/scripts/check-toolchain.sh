#!/bin/sh
set -eu

missing=0

for tool in ohpm hvigorw hdc; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf 'ok   %s\n' "$tool"
  else
    printf 'miss %s\n' "$tool"
    missing=1
  fi
done

if [ -d "/Applications/DevEco-Studio.app" ]; then
  printf 'ok   DevEco Studio\n'
else
  printf 'miss DevEco Studio\n'
  missing=1
fi

if command -v node >/dev/null 2>&1; then
  printf 'ok   node %s\n' "$(node --version)"
fi

if command -v java >/dev/null 2>&1; then
  printf 'ok   java %s\n' "$(java -version 2>&1 | head -1)"
fi

exit "$missing"
