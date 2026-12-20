# Contributing

Start with the user guide and the supported input contract. Keep a proposed change focused and include a synthetic reproducer when behavior changes. Check current issues before opening a duplicate report.

## Local package checks

```sh
bash -n scripts/build_image.sh scripts/setup_tools.sh scripts/build_kasan_kernel.sh scripts/smoke_vm.sh
python3 scripts/render_config.py --output tmp/syz.cfg
```

Full image and kernel builds require the host prerequisites described in the guide.

## Documentation

Documentation builds use Python 3.12 and a separate dependency file. They do not add runtime dependencies to the package.

```sh
python -m pip install -r requirements-docs.txt
python -m zensical build --strict
python -m zensical serve
```

Review the generated pages, links, code blocks and SVG text before submitting a documentation change. Describe observed results and compatibility limits explicitly. Do not include credentials, local machine identifiers or real private input in examples.

## Versioned changes

Add a user-facing note to the Unreleased section of the release history. Published package versions and release tags remain immutable.
