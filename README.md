# rootless-syzkaller-image

<picture>
  <source media="(max-width: 600px)" srcset="https://raw.githubusercontent.com/LeizhenZhang/rootless-syzkaller-image/main/docs/assets/banner-mobile.svg">
  <img src="https://raw.githubusercontent.com/LeizhenZhang/rootless-syzkaller-image/main/docs/assets/banner.svg" alt="rootless-syzkaller-image: Build a local guest for instrumented kernel testing.">
</picture>

[![Documentation Status](https://github.com/LeizhenZhang/rootless-syzkaller-image/actions/workflows/docs.yml/badge.svg)](https://leizhenzhang.github.io/rootless-syzkaller-image/) [![Tests](https://github.com/LeizhenZhang/rootless-syzkaller-image/actions/workflows/test.yml/badge.svg)](https://github.com/LeizhenZhang/rootless-syzkaller-image/actions/workflows/test.yml) [![GitHub release](https://img.shields.io/github/v/release/LeizhenZhang/rootless-syzkaller-image)](https://github.com/LeizhenZhang/rootless-syzkaller-image/releases) [![License](https://img.shields.io/github/license/LeizhenZhang/rootless-syzkaller-image)](https://github.com/LeizhenZhang/rootless-syzkaller-image/blob/main/LICENSE)

[![Release History](https://img.shields.io/badge/%E2%9C%8D%EF%B8%8F_Release_History%21--None.svg?style=social&logo=github)](https://github.com/LeizhenZhang/rootless-syzkaller-image/releases) [![GitHub stars](https://img.shields.io/github/stars/LeizhenZhang/rootless-syzkaller-image?style=social)](https://github.com/LeizhenZhang/rootless-syzkaller-image/stargazers)

[Documentation](https://leizhenzhang.github.io/rootless-syzkaller-image/) · [Quick start](#quick-start) · [User guide](https://leizhenzhang.github.io/rootless-syzkaller-image/guide/) · [API reference](https://leizhenzhang.github.io/rootless-syzkaller-image/reference/) · [Examples](https://leizhenzhang.github.io/rootless-syzkaller-image/examples/) · [Release history](https://github.com/LeizhenZhang/rootless-syzkaller-image/releases)

Build a local guest for instrumented kernel testing..

## What it does

- Build an ext4 guest with OpenSSH and debugfs.
- Prepare a KASAN/KCOV kernel and syzkaller tools.
- Smoke-test guest SSH and KCOV with scoped cleanup.

## Install

```sh
git clone https://github.com/LeizhenZhang/rootless-syzkaller-image.git
cd rootless-syzkaller-image
```

Use a compatible x86_64 Linux host. See the guide for Buildroot, compiler, SSH and QEMU prerequisites.

## Quick start

```sh
JOBS=4 scripts/build_image.sh
JOBS=4 scripts/setup_tools.sh
JOBS=4 scripts/build_kasan_kernel.sh
scripts/smoke_vm.sh
```

Run from the checkout on a compatible x86_64 Linux host. These are full builds; prepare the host prerequisites first.

## How it works

<picture>
  <source media="(max-width: 600px)" srcset="https://raw.githubusercontent.com/LeizhenZhang/rootless-syzkaller-image/main/docs/assets/workflow-mobile.svg">
  <img src="https://raw.githubusercontent.com/LeizhenZhang/rootless-syzkaller-image/main/docs/assets/workflow.svg" alt="rootless-syzkaller-image workflow">
</picture>

## Documentation

| Start here | What you will find |
|---|---|
| [Getting started](https://leizhenzhang.github.io/rootless-syzkaller-image/getting-started/) | Installation, first run and environment requirements |
| [User guide](https://leizhenzhang.github.io/rootless-syzkaller-image/guide/) | Project-specific behavior, options and supported inputs |
| [API and CLI reference](https://leizhenzhang.github.io/rootless-syzkaller-image/reference/) | Source-derived interfaces and command entry points |
| [Examples](https://leizhenzhang.github.io/rootless-syzkaller-image/examples/) | Runnable examples and configuration recipes |
| [Validation and limits](https://leizhenzhang.github.io/rootless-syzkaller-image/validation/) | Actual checks and compatibility boundaries |
| [Troubleshooting](https://leizhenzhang.github.io/rootless-syzkaller-image/troubleshooting/) | Common failure states and what to inspect |
| [Release history](https://github.com/LeizhenZhang/rootless-syzkaller-image/blob/main/CHANGELOG.md) | Published version history and unreleased changes |

## Release status

Distributed as a GitHub source project. This project builds local filesystem and kernel artifacts.

Documentation follows the current `main` branch. Version-tagged source is available from [GitHub Releases](https://github.com/LeizhenZhang/rootless-syzkaller-image/releases).

## Contributing

See [CONTRIBUTING.md](https://github.com/LeizhenZhang/rootless-syzkaller-image/blob/main/CONTRIBUTING.md) for local checks, documentation builds and issue guidance.

## License

[MIT License](https://github.com/LeizhenZhang/rootless-syzkaller-image/blob/main/LICENSE). Copyright (c) 2026 Leizhen Zhang.
