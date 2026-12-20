# Rootless syzkaller image

Build an x86_64 Linux guest filesystem for local kernel testing on a shared
machine. Buildroot produces an ext4 image with OpenSSH, DHCP, public-key root
login and debugfs mounted at boot. Host root privileges are unnecessary.

## Requirements

Use an x86_64 Linux host with GCC, G++, make, git, curl, tar, xz, unzip, Python 3,
OpenSSH tools and the usual Buildroot build prerequisites. QEMU is needed for the
VM smoke test. KVM access accelerates the guest; the smoke script falls back to
software emulation when KVM is unavailable. Buildroot itself checks missing host
tools before building. Reserve disk space for a toolchain and kernel build.

## Build

```sh
git clone https://github.com/LeizhenZhang/rootless-syzkaller-image.git
cd rootless-syzkaller-image
JOBS=4 scripts/build_image.sh
JOBS=4 scripts/setup_tools.sh
JOBS=4 scripts/build_kasan_kernel.sh
scripts/smoke_vm.sh
python3 scripts/render_config.py
tools/syzkaller/bin/syz-manager -config workdir/syz.cfg
```

Scripts use at most the requested `JOBS` value, between 1 and 8, and run builds at
reduced priority. If running multiple builds, keep their combined CPU allocation
within the budget of your machine. Progress and compiler output go to `logs/`.

The image build pins Buildroot 2026.11 and its SHA256 value. It checks that value
against the official `.sign` manifest and verifies the downloaded source bytes.
The script compares the manifest text; it does not perform PGP signature
verification. `setup_tools.sh` downloads Go 1.26.12 and verifies the SHA256
published by go.dev. Later syzkaller revisions may require a newer Go release.

Linux, sparse, smatch and syzkaller are cloned from their official repositories.
Their revision IDs remain available in the local git checkouts. Pin a revision
for reproducible campaigns. Go and all build products stay under this project.

The first image build includes a compiler toolchain and can take tens of minutes.
An overlay-only rebuild reuses that toolchain. Re-run `scripts/build_image.sh`
after editing `overlay/`. Set `RESET_CONFIG=1` to regenerate the default Buildroot
configuration, which replaces local configuration edits.

## Guest access and configuration

`image/key` is generated locally and its public key is placed in the guest. Keep
that private key local. The repository excludes all of `image/` from git. SSH
password and keyboard-interactive login are disabled. The VM smoke test forwards
SSH only on host loopback and uses a disposable filesystem snapshot.

`configs/syz.cfg.example` uses `${ROOT}` placeholders. The rendering script parses
the JSON and expands string values into the current checkout location. Its
default output is the ignored `workdir/syz.cfg`. Review VM and process counts
before starting a campaign on shared hardware.

The optional `KERNEL` environment variable lets the smoke script use an existing
compatible kernel with KCOV enabled. `SSH_PORT` selects a host forwarding port.
The script stops only the QEMU process it launched.

## Common setup problems

- smatch needs SQLite headers. The setup script compiles the SQLite amalgamation
  locally and passes its include and library directories through the environment.
  Keep smatch's own compiler flags intact, including `__CHECKNAME__`.
- `focus_areas` belongs under `experimental` in the syzkaller JSON configuration.
  Putting it at the top level causes an unknown-field error.
- A missing debugfs mount makes KCOV unavailable at `/sys/kernel/debug/kcov`.
  The guest overlay mounts it during boot.
- With the default x86_64 disk setup, syzkaller uses the `hda` image as `/dev/sda`.
  The smoke command uses `root=/dev/sda`.
- Existing binary wheels and the guest kernel are separate concerns. Build and
  validate a kernel compatible with the guest's disk and network devices.

## Validation

```sh
bash -n scripts/build_image.sh scripts/setup_tools.sh scripts/build_kasan_kernel.sh scripts/smoke_vm.sh
python3 scripts/render_config.py --output tmp/syz.cfg
scripts/smoke_vm.sh
```

A successful smoke test prints the guest kernel version and `SSH_AND_KCOV_OK`.
Full kernel and tool builds depend on the host prerequisites and upstream
revisions. The release notes state which commands were actually run.

MIT license. Copyright (c) 2026 Leizhen Zhang.
