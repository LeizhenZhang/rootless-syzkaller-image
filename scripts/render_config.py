#!/usr/bin/env python3
"""Expand the configuration template with this checkout's location."""
import argparse
import json
from pathlib import Path


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    root = Path(__file__).resolve().parent.parent
    def expand(value):
        if isinstance(value, dict):
            return {key: expand(item) for key, item in value.items()}
        if isinstance(value, list):
            return [expand(item) for item in value]
        return value.replace("${ROOT}", str(root)) if isinstance(value, str) else value
    data = expand(json.loads((root / "configs/syz.cfg.example").read_text()))
    output = args.output or root / "workdir/syz.cfg"
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(data, indent=2) + "\n")
    print(output)


if __name__ == "__main__":
    main()
