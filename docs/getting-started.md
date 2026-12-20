# Getting started

## Install

```sh
git clone https://github.com/LeizhenZhang/rootless-syzkaller-image.git
cd rootless-syzkaller-image
```

Use a compatible x86_64 Linux host. See the guide for Buildroot, compiler, SSH and QEMU prerequisites.

## Run the first example

```sh
JOBS=4 scripts/build_image.sh
JOBS=4 scripts/setup_tools.sh
JOBS=4 scripts/build_kasan_kernel.sh
scripts/smoke_vm.sh
```

Run from the checkout on a compatible x86_64 Linux host. These are full builds; prepare the host prerequisites first.

## Continue

Read the [user guide](guide.md) for the full behavior contract and the [troubleshooting guide](troubleshooting.md) for incomplete or failed outcomes.
