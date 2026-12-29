#!/usr/bin/env python3
"""RobloxSkill-DevKit CLI. Requires Python 3.10+ and no third-party packages."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from kit import doctor, library, project


def arguments(argv):
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    listing = sub.add_parser("list", help="show all game starters")
    new = sub.add_parser("new", help="create a Studio place, Rojo source tree and Luau tests")
    new.add_argument("genre", choices=project.CATALOG)
    new.add_argument("folder", type=Path, help="new destination, never overwritten")
    build = sub.add_parser("build", help="rebuild a flat DevKit starter after editing Luau")
    build.add_argument("folder", type=Path, help="generated starter folder")
    build.add_argument("-o", "--output", type=Path, required=True, help="fresh .rbxlx output path")
    install = sub.add_parser("install", help="copy the portable roblox-game skill")
    install.add_argument("client", choices=library.LOCATIONS)
    scope = install.add_mutually_exclusive_group(required=True)
    scope.add_argument("--project", type=Path, help="existing project root")
    scope.add_argument("--user", action="store_true", help="install for the current user")
    for cmd in (new, build, install):
        cmd.add_argument("--dry-run", action="store_true", help="preview files without writing")
    search = sub.add_parser("search", help="rank local guide sections by topic or API")
    search.add_argument("query")
    search.add_argument("--limit", default=5, type=int)
    scan = sub.add_parser("doctor", help="inspect local tools, Luau sources and Rojo mounts")
    scan.add_argument("folder", nargs="?", type=Path, default=Path("."))
    scan.add_argument("--strict", action="store_true", help="return 1 for warnings as well as errors")
    for cmd in (listing, new, build, install, search, scan):
        cmd.add_argument("--json", action="store_true", help="machine-readable output")
    return parser.parse_args(argv)


def summary(report):
    lines = ["Projects: " + (", ".join(report["projects"]) or "none")]
    lines += [m["instance"] + " <- " + m["path"] for m in report["mounts"]]
    lines.append("Sources: " + ", ".join(f"{v} {k}" for k, v in report["scripts"].items()))
    lines.append("Optional tools: " + ", ".join(
        f"{k} {'found' if v else 'missing'}" for k, v in report["tools"].items()))
    for item in report["issues"]:
        lines.append("{severity} {code}  {path}:{line}  {message}".format(**item))
    lines.append(f"{len(report['issues'])} findings. Static checks only.")
    return lines


def main(argv=None):
    args = arguments(argv)
    exit_code = 0
    try:
        if args.command == "list":
            result = project.CATALOG
            lines = [f"{k:15} {v[0]}  |  {v[1]}" for k, v in result.items()]
        elif args.command == "search":
            if not 1 <= args.limit <= 100:
                raise ValueError("Choose a limit between 1 and 100.")
            result = library.search(args.query, args.limit)
            lines = ["{path}:{line}  {heading}\n  {excerpt}".format(**hit) for hit in result]
            if not result:
                lines = ["No matches. Try fewer words or an API name."]
        elif args.command == "build":
            destination = args.output.expanduser().absolute()
            files = project.build(args.folder.expanduser(), destination, args.dry_run)
            result = dict(destination=str(destination), dry_run=args.dry_run, files=files)
            verb = "Would pack" if args.dry_run else "Packed"
            lines = [f"{verb} {len(files)} scripts into {destination}"]
            if args.dry_run:
                lines.extend(files)
        elif args.command == "doctor":
            result = doctor.inspect(args.folder.expanduser())
            lines = summary(result)
            exit_code = int(any(i["severity"] == "error" or args.strict for i in result["issues"]))
        else:
            if args.command == "new":
                destination = args.folder.expanduser().absolute()
                files = project.project_files(args.genre, destination.name)
            else:
                base = args.project.expanduser().absolute() if args.project is not None else None
                destination = library.skill_path(args.client, base)
                files = library.payload()
            project.write_new(destination, files, args.dry_run)
            result = dict(destination=str(destination), dry_run=args.dry_run, files=sorted(files))
            verb = "Would write" if args.dry_run else "Wrote"
            lines = [f"{verb} {len(files)} files in {destination}"]
            if args.dry_run:
                lines.extend(sorted(files))
            elif args.command == "new":
                lines.append(f"Open {destination / 'Play.rbxlx'} in Studio, then press Play.")
            else:
                lines.append("Reload your client and select roblox-game.")
        print(json.dumps(result, indent=2) if args.json else "\n".join(lines))
        return exit_code
    except (ValueError, OSError) as exc:
        message = {"error": str(exc)}
        print(json.dumps(message) if args.json else f"DevKit: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    # Some Windows terminals use a legacy code page for redirected output.
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(errors="replace")
    sys.exit(main())
