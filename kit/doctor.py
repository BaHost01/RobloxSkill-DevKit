"""Read-only local diagnostics. No project code or toolchain binaries are executed."""

from __future__ import annotations

import json
import os
import re
import shutil
from collections import Counter
from pathlib import Path

from .project import script_kind

IGNORE = {
    ".git", ".agents", ".claude", ".gemini", ".venv", "node_modules",
    "Packages", "DevPackages", "ServerPackages", "_Index", "dist", "build",
}
# Mask comments and strings while keeping newlines for actionable locations.
LITERALS = re.compile(
    r'--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|'
    r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|\x60(?:\\.|[^\x60\\])*\x60', re.S
)
RULES = [
    ("LEGACY_TASK", re.compile(r"(?<![\w.:])(?:wait|spawn|delay)\s*\("),
     "Check scheduling semantics before migrating this global to task.*."),
    ("CLIENT_STORE", re.compile(r"\b(?:GetDataStore|GetOrderedDataStore)\s*\("),
     "Move data store access into a server script."),
    ("RECEIPT", re.compile(r"\.\s*ProcessReceipt\s*=(?!=)"),
     "Check for multiple ProcessReceipt owners. Centralize developer product handling."),
    ("EXTERNAL_MODULE", re.compile(r"\brequire\s*\(\s*\d+"),
     "Review and pin the external module source before running it."),
]


def inspect(root: Path) -> dict:
    root = root.resolve()
    if not root.is_dir():
        raise ValueError(f"Project folder does not exist: {root}")
    issues, mounts, scripts = [], [], Counter()
    tools = {tool: shutil.which(tool) for tool in ("rojo", "luau", "luau-compile", "stylua", "selene")}
    receipts = []

    def issue(code, path, message, line=1, severity="warning"):
        issues.append(dict(code=code, severity=severity, path=path.relative_to(root).as_posix(),
                           line=line, message=message))

    def check_node(node, route, config):
        if not isinstance(node, dict):
            issue("TREE", config, f"{route} must be an object.", severity="error")
            return
        if "$path" in node:
            value = node["$path"]
            optional = isinstance(value, dict) and "optional" in value
            mount = value.get("optional") if optional else value
            if not isinstance(mount, str) or not mount:
                issue("MOUNT", config, f"{route} needs a path string.", severity="error")
            else:
                mounts.append({"instance": route, "path": mount, "project": config.name})
                target = (config.parent / mount).resolve()
                if not target.is_relative_to(root):
                    issue("EXTERNAL_PATH", config, f"{route} points outside the scan root. Inspect {mount}.")
                elif not optional and not target.exists():
                    issue("MISSING_PATH", config, f"{route} points to missing {mount}.", severity="error")
        for key, child in node.items():
            if not key.startswith("$"):
                check_node(child, route + "." + key, config)

    projects = []
    for path in sorted(root.glob("*.project.json")):
        if path.is_symlink() or not path.is_file():
            continue
        projects.append(path.name)
        try:
            config = json.loads(path.read_text(encoding="utf-8-sig"))
            if not isinstance(config, dict) or not isinstance(config.get("name"), str) or not config["name"].strip():
                issue("PROJECT", path, "Expected a Rojo project with a name and tree.", severity="error")
                continue
            check_node(config.get("tree"), "game", path)
        except (ValueError, OSError, RecursionError, RuntimeError) as exc:
            issue("PROJECT", path, str(exc), getattr(exc, "lineno", 1), "error")

    def read_error(exc):
        issue("READ", Path(exc.filename), str(exc), severity="error")

    for folder, dirs, names in os.walk(root, onerror=read_error):
        dirs[:] = sorted(d for d in dirs if d not in IGNORE and not (Path(folder) / d).is_symlink())
        for name in sorted(names):
            path = Path(folder) / name
            if path.suffix not in {".lua", ".luau"} or path.is_symlink() or not path.is_file():
                continue
            _, kind = script_kind(name)
            scripts[kind] += 1
            try:
                if path.stat().st_size > 2_000_000:
                    issue("LARGE", path, "File over 2 MB skipped. Inspect manually.")
                    continue
                raw = path.read_text(encoding="utf-8-sig")
            except (OSError, UnicodeError) as exc:
                issue("READ", path, str(exc), severity="error")
                continue
            code = LITERALS.sub(lambda m: " " + "\n" * m[0].count("\n"), raw)
            for line, content in enumerate(code.splitlines(), 1):
                for key, regex, message in RULES:
                    if key == "CLIENT_STORE" and kind != "LocalScript":
                        continue
                    if not regex.search(content):
                        continue
                    if key == "RECEIPT":
                        receipts.append((path, line, message))
                    else:
                        issue(key, path, message, line)
    if len(receipts) > 1:
        for path, line, message in receipts:
            issue("RECEIPT", path, message, line)
    if not projects:
        issue("NO_PROJECT", root, "No top-level Rojo project. Checking loose scripts only.")
    if not scripts:
        issue("NO_SCRIPTS", root, "No Lua or Luau sources found.")
    return dict(projects=projects, mounts=mounts, scripts=dict(scripts), tools=tools, issues=issues)
