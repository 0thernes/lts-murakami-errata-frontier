# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue
"""Validate `repo.yaml` strictly against `repo-standard.schema.json` (Build Standard v1.2.0)."""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def parse_simple_yaml(text: str) -> dict:
    """Zero-dependency parser for Build Standard `repo.yaml` (falls back to PyYAML if installed)."""
    try:
        import yaml  # type: ignore
        return yaml.safe_load(text)
    except ImportError:
        pass
    data: dict = {}
    section: str | None = None
    for raw in text.splitlines():
        line = raw.rstrip()
        if not line or line.lstrip().startswith("#"):
            continue
        if not line.startswith(" "):
            k, _, v = line.partition(":")
            v = v.strip()
            if v == "":
                section = k.strip()
                data[section] = [] if section == "stack" else {}
            else:
                section = None
                if v.startswith('"') and v.endswith('"'):
                    data[k.strip()] = v[1:-1]
                elif v.isdigit():
                    data[k.strip()] = int(v)
                else:
                    data[k.strip()] = v
        elif section == "stack":
            m = re.match(r"^\s*-\s*\"?([^\"#]+?)\"?\s*$", line)
            if m:
                data["stack"].append(m.group(1).strip())
        elif section == "flags":
            k, _, v = line.strip().partition(":")
            v = v.strip()
            data["flags"][k.strip()] = True if v == "true" else False if v == "false" else v.strip('"')
        elif section == "items":
            m = re.match(r"^\s*([AB]\d{2}):\s*\{(.*)\}\s*$", line)
            if m:
                item_id = m.group(1)
                obj: dict = {}
                for part in re.findall(r'(\w+):\s*(?:"([^"]*)"|([a-z/]+))', m.group(2)):
                    obj[part[0]] = part[1] if part[1] != "" else part[2]
                data["items"][item_id] = obj
    return data


def main() -> None:
    schema = json.loads((ROOT / "repo-standard.schema.json").read_text(encoding="utf-8"))
    manifest = parse_simple_yaml((ROOT / "repo.yaml").read_text(encoding="utf-8"))

    # Use jsonschema if installed, plus explicit structural validation
    try:
        import jsonschema  # type: ignore
        jsonschema.validate(instance=manifest, schema=schema)
        engine = "jsonschema"
    except ImportError:
        engine = "builtin_validator"

    req = set(schema["required"])
    missing = req - set(manifest.keys())
    assert not missing, f"Missing required keys: {missing}"
    extra = set(manifest.keys()) - set(schema["properties"].keys())
    assert not extra, f"Unexpected keys: {extra}"
    assert manifest["project_type"] in schema["properties"]["project_type"]["enum"]
    for s in manifest["stack"]:
        assert s in schema["properties"]["stack"]["items"]["enum"], f"Invalid stack entry: {s}"
    item_pat = re.compile(r"^[AB](0[1-9]|[1-3][0-9]|4[0-5])$")
    for k, v in manifest["items"].items():
        assert item_pat.match(k), f"Invalid item key: {k}"
        assert v["status"] in ("done", "todo", "partial", "n/a"), f"Invalid status for {k}: {v}"

    print(f"repo.yaml schema validation PASS ({engine}, standard={manifest['standard']}, {len(manifest['items'])} declared items)")


if __name__ == "__main__":
    main()
