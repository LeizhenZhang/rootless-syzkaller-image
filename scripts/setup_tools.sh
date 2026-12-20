#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
JOBS="${JOBS:-4}"
[[ "$JOBS" =~ ^[1-8]$ ]] || { echo 'JOBS must be between 1 and 8' >&2; exit 2; }
export TMPDIR="$ROOT/tools/tmp" GOPATH="$ROOT/tools/gopath" GOCACHE="$ROOT/tools/gocache"
export GOTOOLCHAIN=local
export GOMAXPROCS="$JOBS" GOFLAGS="-p=$JOBS"
mkdir -p "$TMPDIR" "$ROOT/logs" "$ROOT/tools/downloads"
GO_VERSION=1.26.12
GO_SHA256=625e6b3f7170876645a980a9c5813c1bba8b3182ba2d06f002b8dcbb599b9f1f
if [[ ! -x "$ROOT/tools/go/bin/go" ]]; then
  [[ "$(uname -m)" == x86_64 ]] || { echo 'This setup script supports x86_64 Linux' >&2; exit 2; }
  FILE="$ROOT/tools/downloads/go$GO_VERSION.linux-amd64.tar.gz"
  curl -fL --retry 3 -o "$FILE.part" "https://go.dev/dl/go$GO_VERSION.linux-amd64.tar.gz"
  printf '%s  %s\n' "$GO_SHA256" "$FILE.part" | sha256sum -c -
  mv "$FILE.part" "$FILE"
  tar -xzf "$FILE" -C "$ROOT/tools"
fi
export PATH="$ROOT/tools/go/bin:$PATH"
go version
[[ -d "$ROOT/linux" ]] || git clone --depth 1 https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git "$ROOT/linux"
[[ -d "$ROOT/tools/sparse" ]] || git clone --depth 1 https://git.kernel.org/pub/scm/devel/sparse/sparse.git "$ROOT/tools/sparse"
nice -n 10 make -C "$ROOT/tools/sparse" -j"$JOBS" PREFIX="$ROOT/tools/inst" install > "$ROOT/logs/sparse.log" 2>&1
if [[ ! -f "$ROOT/tools/sqlite/libsqlite3.a" ]]; then
  mkdir -p "$ROOT/tools/sqlite"
  curl -fL --retry 3 -o "$ROOT/tools/downloads/sqlite.zip" https://www.sqlite.org/2024/sqlite-amalgamation-3460100.zip
  unzip -oq "$ROOT/tools/downloads/sqlite.zip" -d "$ROOT/tools/sqlite"
  cp "$ROOT/tools/sqlite/sqlite-amalgamation-3460100/"sqlite3.[ch] "$ROOT/tools/sqlite/"
  (cd "$ROOT/tools/sqlite"; gcc -O2 -fPIC -c sqlite3.c -o sqlite3.o; ar rcs libsqlite3.a sqlite3.o)
fi
[[ -d "$ROOT/tools/smatch" ]] || git clone --depth 1 https://repo.or.cz/smatch.git "$ROOT/tools/smatch"
C_INCLUDE_PATH="$ROOT/tools/sqlite${C_INCLUDE_PATH:+:$C_INCLUDE_PATH}" \
LIBRARY_PATH="$ROOT/tools/sqlite${LIBRARY_PATH:+:$LIBRARY_PATH}" \
  nice -n 10 make -C "$ROOT/tools/smatch" -j"$JOBS" smatch > "$ROOT/logs/smatch.log" 2>&1
[[ -d "$ROOT/tools/syzkaller" ]] || git clone --depth 1 https://github.com/google/syzkaller.git "$ROOT/tools/syzkaller"
nice -n 10 make -C "$ROOT/tools/syzkaller" -j"$JOBS" > "$ROOT/logs/syzkaller.log" 2>&1
printf 'Tools ready under %s\n' "$ROOT/tools"
