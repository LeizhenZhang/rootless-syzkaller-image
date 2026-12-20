# Script reference

| Script | Purpose |
|---|---|
| `scripts/build_image.sh` | Build the pinned Buildroot filesystem and local SSH setup |
| `scripts/setup_tools.sh` | Build sparse, smatch and syzkaller prerequisites locally |
| `scripts/build_kasan_kernel.sh` | Prepare and build an instrumented Linux kernel |
| `scripts/smoke_vm.sh` | Boot a disposable QEMU snapshot and verify SSH/KCOV |
| `scripts/render_config.py` | Render the example syzkaller configuration for the checkout |

The guide explains `JOBS`, `RESET_CONFIG`, `KERNEL` and `SSH_PORT`. Review generated configurations and local revision IDs before running a campaign.
