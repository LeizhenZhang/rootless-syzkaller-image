# Examples

## First invocation

```sh
JOBS=4 scripts/build_image.sh
JOBS=4 scripts/setup_tools.sh
JOBS=4 scripts/build_kasan_kernel.sh
scripts/smoke_vm.sh
```

Run from the checkout on a compatible x86_64 Linux host. These are full builds; prepare the host prerequisites first.

More command recipes are explained in the [user guide](guide.md).
