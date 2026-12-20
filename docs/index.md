# rootless-syzkaller-image

<picture>
  <source media="(max-width: 600px)" srcset="assets/banner-mobile.svg">
  <img src="assets/banner.svg" alt="rootless-syzkaller-image">
</picture>

Build a local guest for instrumented kernel testing..

<div class="grid cards" markdown>

- **Purpose**

    Build an ext4 guest with OpenSSH and debugfs.

- **Evidence**

    Prepare a KASAN/KCOV kernel and syzkaller tools.

- **Workflow**

    Smoke-test guest SSH and KCOV with scoped cleanup.

</div>

[Get started](getting-started.md){ .md-button .md-button--primary }
[Read the guide](guide.md){ .md-button }

## The workflow

<picture>
  <source media="(max-width: 600px)" srcset="assets/workflow-mobile.svg">
  <img src="assets/workflow.svg" alt="Project workflow">
</picture>

## Choose your next step

- [Getting started](getting-started.md): install and run the first example.
- [User guide](guide.md): understand the supported contract and options.
- [Examples](examples.md): try the existing examples and recipes.
- [API and CLI reference](reference.md): inspect the source-derived interfaces.
- [Validation](validation.md): check evidence and compatibility boundaries.
- [Troubleshooting](troubleshooting.md): interpret incomplete or failed results.
- [Release history](changelog.md): follow versioned changes.

## Release status

Distributed as a GitHub source project. This project builds local filesystem and kernel artifacts.

These pages describe the current main branch. Use the version-tagged source when reproducing a published release.
