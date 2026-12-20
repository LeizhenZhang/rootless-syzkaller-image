#!/usr/bin/env bash
# Boot a disposable snapshot and verify SSH plus KCOV availability.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
KERNEL="${KERNEL:-$ROOT/build_kasan/arch/x86/boot/bzImage}"
[[ -f "$KERNEL" ]] || { echo 'Set KERNEL to a compatible x86_64 bzImage' >&2; exit 2; }
[[ -f "$ROOT/image/rootfs.ext4" && -f "$ROOT/image/key" ]] || {
  echo 'Run scripts/build_image.sh first' >&2; exit 2;
}
mkdir -p "$ROOT/logs" "$ROOT/tmp"
export TMPDIR="$ROOT/tmp"
PORT="${SSH_PORT:-$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1]); s.close()')}"
[[ "$PORT" =~ ^[0-9]+$ ]] || { echo 'SSH_PORT must be numeric' >&2; exit 2; }
ACCEL=tcg
if [[ -r /dev/kvm && -w /dev/kvm ]]; then ACCEL=kvm; fi
CPU=qemu64
if [[ "$ACCEL" == kvm ]]; then CPU=host; fi
KNOWN_HOSTS="$(mktemp "$ROOT/image/smoke-known-hosts.XXXXXX")"
qemu-system-x86_64 -m 2G -smp 2 -accel "$ACCEL" -cpu "$CPU" \
  -kernel "$KERNEL" -append 'root=/dev/sda console=ttyS0 net.ifnames=0' \
  -drive "file=$ROOT/image/rootfs.ext4,format=raw,index=0,media=disk" -snapshot \
  -netdev "user,id=n0,hostfwd=tcp:127.0.0.1:$PORT-:22" \
  -device e1000,netdev=n0 -display none -serial stdio -monitor none -no-reboot \
  > "$ROOT/logs/smoke-console.log" 2>&1 &
qemu_pid=$!
cleanup() {
  if kill -0 "$qemu_pid" 2>/dev/null; then
    if ps -p "$qemu_pid" -o comm= | grep -q '^qemu-system'; then kill "$qemu_pid"; fi
    wait "$qemu_pid" || true
  fi
  rm -f "$KNOWN_HOSTS"
}
trap cleanup EXIT
for attempt in $(seq 1 180); do
  kill -0 "$qemu_pid" 2>/dev/null || { echo 'QEMU exited; inspect logs/smoke-console.log' >&2; exit 1; }
  if ssh -F /dev/null -i "$ROOT/image/key" -p "$PORT" -o BatchMode=yes -o ConnectTimeout=2 \
      -o StrictHostKeyChecking=accept-new -o "UserKnownHostsFile=$KNOWN_HOSTS" \
      root@127.0.0.1 'set -e; uname -r; test -e /sys/kernel/debug/kcov; echo SSH_AND_KCOV_OK' \
      > "$ROOT/logs/smoke-ssh.log" 2> "$ROOT/logs/smoke-ssh-error.log"; then
    cat "$ROOT/logs/smoke-ssh.log"
    exit 0
  fi
  sleep 1
done
echo 'SSH timeout; inspect logs/smoke-console.log and logs/smoke-ssh-error.log' >&2
exit 1
