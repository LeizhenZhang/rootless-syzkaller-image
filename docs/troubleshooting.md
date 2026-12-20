# Troubleshooting

## KCOV is unavailable

Use a compatible KCOV-enabled kernel and verify debugfs in the guest.

## The toolchain build needs a host dependency

Review the Buildroot prerequisite diagnostics and keep the combined JOBS allocation within the machine budget.

## syz-manager rejects focus_areas

Place focus_areas under experimental in the syzkaller configuration and render the example configuration again.

For a reproducible issue, include the installed version, relevant options, expected behavior and a small synthetic input.
