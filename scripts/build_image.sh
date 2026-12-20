#!/usr/bin/env bash
# Build the guest filesystem without host root privileges.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
VERSION=2026.11
SHA256=55ca95e9c864403ebd87e346110a68d8c079644e9922cd886872674e4797d616
JOBS="${JOBS:-4}"
[[ "$JOBS" =~ ^[1-8]$ ]] || { echo 'JOBS must be between 1 and 8' >&2; exit 2; }
export TMPDIR="$ROOT/tools/tmp"
mkdir -p "$TMPDIR" "$ROOT/image" "$ROOT/logs" "$ROOT/tools/downloads"
SOURCE="$ROOT/tools/buildroot-$VERSION"
OUTPUT="$ROOT/build_image"
TARBALL="$ROOT/tools/downloads/buildroot-$VERSION.tar.xz"
MANIFEST="$TARBALL.sign"
curl -fL --retry 3 -o "$MANIFEST" "https://buildroot.org/downloads/buildroot-$VERSION.tar.xz.sign"
grep -Fq "SHA256: $SHA256  buildroot-$VERSION.tar.xz" "$MANIFEST"
if [[ ! -f "$TARBALL" ]]; then
  curl -fL --retry 3 -o "$TARBALL.part" "https://buildroot.org/downloads/buildroot-$VERSION.tar.xz"
  mv "$TARBALL.part" "$TARBALL"
fi
printf '%s  %s\n' "$SHA256" "$TARBALL" | sha256sum -c -
if [[ ! -d "$SOURCE" ]]; then
  tar -xJf "$TARBALL" -C "$ROOT/tools"
fi
if [[ ! -f "$ROOT/image/key" ]]; then
  ssh-keygen -q -t ed25519 -N '' -f "$ROOT/image/key"
fi
if [[ ! -f "$ROOT/image/key.pub" ]]; then
  ssh-keygen -y -f "$ROOT/image/key" > "$ROOT/image/key.pub"
fi
mkdir -p "$ROOT/image/overlay/root/.ssh"
cp -a "$ROOT/overlay/." "$ROOT/image/overlay/"
cp "$ROOT/image/key.pub" "$ROOT/image/overlay/root/.ssh/authorized_keys"
chmod 700 "$ROOT/image/overlay/root/.ssh"
chmod 600 "$ROOT/image/overlay/root/.ssh/authorized_keys" "$ROOT/image/key"
chmod 755 "$ROOT/image/overlay/etc/init.d/S01debugfs"
if [[ ! -f "$OUTPUT/.config" || "${RESET_CONFIG:-0}" == 1 ]]; then
  make -C "$SOURCE" O="$OUTPUT" qemu_x86_64_defconfig
  cat >> "$OUTPUT/.config" <<CFG
BR2_JLEVEL=$JOBS
BR2_TARGET_GENERIC_GETTY_PORT="ttyS0"
BR2_SYSTEM_DHCP="eth0"
BR2_PACKAGE_OPENSSH=y
BR2_TARGET_ROOTFS_EXT2=y
BR2_TARGET_ROOTFS_EXT2_4=y
BR2_TARGET_ROOTFS_EXT2_SIZE="1G"
BR2_ROOTFS_OVERLAY="$ROOT/image/overlay"
# BR2_LINUX_KERNEL is not set
CFG
  make -C "$SOURCE" O="$OUTPUT" olddefconfig
fi
nice -n 10 make -C "$SOURCE" O="$OUTPUT" BR2_JLEVEL="$JOBS" -j"$JOBS" > "$ROOT/logs/buildroot.log" 2>&1
cp "$OUTPUT/images/rootfs.ext4" "$ROOT/image/rootfs.ext4"
printf 'Image ready: %s\n' "$ROOT/image/rootfs.ext4"
