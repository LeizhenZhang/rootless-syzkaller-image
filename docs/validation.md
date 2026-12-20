# Validation and limits

## Maintainer acceptance

The Buildroot 2026.11 source was downloaded, its pinned SHA256 was checked against the official manifest, and its filesystem was compiled in a fresh output directory. The final image script completed successfully on a subsequent invocation using the completed build. That invocation took 14.05 seconds.

The kernel script built a new KASAN/KCOV kernel from the Linux revision below. The setup script built sparse, smatch and syzkaller from source using checksum-verified Go 1.26.12. The syz-manager help command ran successfully.

The new image and new kernel booted in a disposable QEMU snapshot. Public-key SSH login and the guest KCOV file check passed with this output.

```text
7.4.0-rc7-gb40f3b020599
SSH_AND_KCOV_OK
```

| Source | Revision |
|---|---|
| linux | `b40f3b02059978d0628f383f24ce8f74e74d3a2b` |
| sparse | `56b9aef7e92602dceb11a8d9e4f17026405edb79` |
| smatch | `5189e3fb018b783a26dcb45c02c114c1d1aad290` |
| syzkaller | `95ed5931f9c825799cae8e43129b0f6f09c45cd7` |

The configuration rendering and shell syntax checks passed locally and in GitHub Actions. No long-running fuzzing campaign was started as part of this validation. Password and keyboard-interactive SSH login are disabled in the guest configuration. Build products and the local private key are excluded from the repository.


## Public validation

[Open the test workflow](https://github.com/LeizhenZhang/rootless-syzkaller-image/actions/workflows/test.yml) and [its source](https://github.com/LeizhenZhang/rootless-syzkaller-image/blob/main/.github/workflows/test.yml). The workflow status is independent from publishing and documentation deployment.

The full [user guide](guide.md) defines supported inputs and first-release limitations. A successful synthetic test or documentation build does not establish every third-party integration.
