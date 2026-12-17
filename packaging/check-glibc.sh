#!/usr/bin/env bash
# Fail if any given ELF binary needs a newer glibc than MAX (e.g. 2.35).
# A Linux binary runs only where the system glibc is at least the newest
# GLIBC_x.y symbol version it references.
# Usage: check-glibc.sh MAX BINARY...
set -euo pipefail
max="$1"; shift
status=0
for bin in "$@"; do
  need=$(objdump -T "$bin" | grep -o 'GLIBC_[0-9][0-9.]*' | sed 's/GLIBC_//' | sort -uV | tail -1)
  if [ "$(printf '%s\n%s\n' "$need" "$max" | sort -V | tail -1)" != "$max" ]; then
    echo "::error::$bin needs glibc $need, newer than the supported minimum $max"
    status=1
  else
    echo "$bin: needs glibc $need (limit $max) - ok"
  fi
done
exit $status
