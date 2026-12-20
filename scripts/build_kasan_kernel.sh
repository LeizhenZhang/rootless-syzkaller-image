#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
JOBS="${JOBS:-4}"
[[ "$JOBS" =~ ^[1-8]$ ]] || { echo 'JOBS must be between 1 and 8' >&2; exit 2; }
export TMPDIR="$ROOT/tmp"
mkdir -p "$TMPDIR" "$ROOT/logs" "$ROOT/build_kasan"
[[ -d linux ]] || { echo 'Run scripts/setup_tools.sh first, or clone Linux into linux/' >&2; exit 2; }
make -C linux O="$ROOT/build_kasan" defconfig
make -C linux O="$ROOT/build_kasan" kvm_guest.config
linux/scripts/config --file "$ROOT/build_kasan/.config" \
  -e KCOV -e KCOV_INSTRUMENT_ALL -e KCOV_ENABLE_COMPARISONS -e DEBUG_FS \
  -e KASAN -e KASAN_INLINE -e UBSAN -e UBSAN_BOUNDS -e LOCKDEP -e PROVE_LOCKING \
  -e DEBUG_INFO_DWARF4 -e KALLSYMS -e KALLSYMS_ALL -e NAMESPACES -e USER_NS \
  -e NET_NS -e PID_NS -e IPC_NS -e UTS_NS -e CGROUP_PIDS -e MEMCG \
  -e BLK_DEV_LOOP -e EXT4_FS -e DEVTMPFS -e DEVTMPFS_MOUNT \
  -e USB -e USB_GADGET -e USB_RAW_GADGET -e USB_DUMMY_HCD -e UHID \
  -e NTFS3_FS -e HFS_FS -e HFSPLUS_FS -e UDF_FS -e EXFAT_FS -e SQUASHFS \
  -e SCTP -e TIPC -e RDS -e L2TP -e MPTCP -e VSOCKETS -e TUN
make -C linux O="$ROOT/build_kasan" olddefconfig
for option in KCOV KASAN UBSAN DEBUG_FS LOCKDEP EXT4_FS; do
  grep -q "^CONFIG_${option}=y" "$ROOT/build_kasan/.config" || {
    echo "Required kernel option was not enabled: $option" >&2; exit 1;
  }
done
nice -n 10 make -C linux O="$ROOT/build_kasan" -j"$JOBS" > "$ROOT/logs/kernel.log" 2>&1
printf 'Kernel ready: %s\n' "$ROOT/build_kasan/arch/x86/boot/bzImage"
