"""Assemble first-run places from the same sources used by Rojo."""

from __future__ import annotations

import json
import shutil
from pathlib import Path
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
STARTERS = ROOT / "starters"
CATALOG = json.loads((STARTERS / "catalog.json").read_text(encoding="utf-8"))


def write_new(destination: Path, files: dict[str, bytes], dry_run: bool) -> None:
    if destination.exists() or destination.is_symlink():
        raise ValueError(f"Destination already exists. Choose a new folder: {destination}")
    if dry_run:
        return
    # Reserve the directory before writing. Never merge into an existing tree.
    destination.mkdir(parents=True)
    try:
        for relative, data in files.items():
            path = destination / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            with path.open("xb") as stream:
                stream.write(data)
    except BaseException:
        shutil.rmtree(destination, ignore_errors=True)
        raise


def script_kind(filename: str) -> tuple[str, str]:
    stem = Path(filename).stem
    for suffix, kind in ((".client", "LocalScript"), (".server", "Script")):
        if stem.endswith(suffix):
            return stem.removesuffix(suffix), kind
    return stem, "ModuleScript"


def serialize_place(tree: dict, files: dict[str, bytes]) -> bytes:
    """Serialize the kit’s fixed service, folder and script layout."""
    root = ET.Element("roblox", version="4")
    serial = 0

    def item(parent, kind, name, source=None):
        nonlocal serial
        obj = ET.SubElement(parent, "Item", {"class": kind, "referent": str(serial)})
        serial += 1
        props = ET.SubElement(obj, "Properties")
        ET.SubElement(props, "string", name="Name").text = name
        if kind == "Script":
            ET.SubElement(props, "token", name="RunContext").text = "0"
        if source is not None:
            ET.SubElement(props, "string", name="Source").text = source
        return obj

    def add_children(parent, node):
        for name, child in node.items():
            if name == "$className":
                continue
            if name.startswith("$"):
                raise ValueError(f"Unsupported starter property: {name}")
            obj = item(parent, child.get("$className", "Folder"), name)
            if "$path" in child:
                sources = [p for p in files if Path(p).parent.as_posix() == child["$path"]]
                if not sources:
                    raise ValueError(f"Empty starter mount: {child['$path']}")
                for path in sorted(sources):
                    script, kind = script_kind(path)
                    item(obj, kind, script, files[path].decode("utf-8"))
            else:
                add_children(obj, child)

    add_children(root, tree)
    ET.indent(root)
    return ET.tostring(root, encoding="utf-8", xml_declaration=False)


def project_files(genre: str, name: str) -> dict[str, bytes]:
    if genre not in CATALOG:
        raise ValueError(f"Unknown starter: {genre}")
    base = STARTERS / "base"
    mode = STARTERS / genre
    files = {
        source.relative_to(base).as_posix(): source.read_bytes()
        for source in sorted(base.rglob("*.luau"))
    }
    for module in ("Game", "Rules"):
        files[f"src/server/{module}.luau"] = (mode / f"{module}.luau").read_bytes()
    files["tests/Rules.spec.luau"] = (mode / "Rules.spec.luau").read_bytes()
    config = json.loads((base / "default.project.json").read_text(encoding="utf-8"))
    config["name"] = name
    files["default.project.json"] = (json.dumps(config, indent=2) + "\n").encode()
    files["Play.rbxlx"] = serialize_place(config["tree"], files)
    files[".gitignore"] = b"*.rbxl\n*.rbxlx\n*.rbxl.lock\n*.rbxlx.lock\nsourcemap.json\n"
    title, description = CATALOG[genre]
    guide = "game-scaffold" if genre == "sandbox" else "genre-" + genre
    files["PLAYTEST.md"] = (ROOT / "templates" / f"{guide}.md").read_bytes()
    readme = f"""# {title}

{description}

Open `Play.rbxlx` in Roblox Studio and press **Play**. The world is created by the server
at runtime. This first-run snapshot uses session-only state. No API access or plugins are required.

## Choose your editing workflow

- In Studio, save edits as a **new** place. Changes stay in that copy.
- In a code editor, change `src/`, then run `rojo build -o Edited.rbxlx` here.
  For the original flat layout you can also use the kit’s `build` command from its directory.
  Open the new file or use `rojo serve` and the Studio plugin on a test copy.
  The original snapshot does not sync automatically.

## Where to start

| Source | Destination under DevKit | Purpose |
| --- | --- | --- |
| src/server | ServerScriptService | Main, World, Guard, Game and Rules |
| src/client | StarterPlayer → StarterPlayerScripts | HUD and input |
| src/shared | ReplicatedStorage | Public palette |

Tune values in `src/server/Rules.luau`. Layout and gameplay bindings live in
`src/server/Game.luau`. With the standalone Luau CLI, run `luau tests/Rules.spec.luau`
and `luau tests/Guard.spec.luau`. Test with two players in Studio using [the checklist](PLAYTEST.md).
"""
    files["README.md"] = readme.encode()
    return files


def build(folder: Path, output: Path, dry_run: bool) -> list[str]:
    """Repack edits to a starter without invoking Rojo. Reject unsupported inputs explicitly."""
    if output.suffix.lower() != ".rbxlx":
        raise ValueError("Choose an output ending in .rbxlx")
    if output.exists() or output.is_symlink():
        raise ValueError(f"Output already exists. Choose a new file: {output}")
    config = folder / "default.project.json"
    if config.is_symlink() or not config.is_file():
        raise ValueError("Expected a DevKit project with default.project.json.")
    data = json.loads(config.read_text(encoding="utf-8-sig"))
    expected = json.loads((STARTERS / "base/default.project.json").read_bytes())
    if not isinstance(data, dict) or data.keys() != expected.keys() or data["tree"] != expected["tree"]:
        raise ValueError("Custom project configuration. Build this project with Rojo.")
    sources = {}
    root = folder / "src"
    if root.is_symlink() or not root.is_dir() or {p.name for p in root.iterdir()} != {"server", "shared", "client"}:
        raise ValueError("Expected only src/server, src/shared and src/client. Use Rojo for custom layouts.")
    for mount in sorted(root.iterdir()):
        if mount.is_symlink() or not mount.is_dir():
            raise ValueError(f"Expected a source directory: {mount}")
        names = set()
        for source in sorted(mount.iterdir()):
            name, _ = script_kind(source.name)
            if (source.is_symlink() or not source.is_file() or source.suffix not in (".luau", ".lua")
                    or name.casefold() in ("", "init") or name.casefold() in names):
                raise ValueError(f"Unsupported or colliding source: {source}. Use Rojo for custom layouts.")
            names.add(name.casefold())
            text = source.read_text(encoding="utf-8-sig")
            sources[source.relative_to(folder).as_posix()] = text.encode()
    content = serialize_place(data["tree"], sources)
    try:
        ET.fromstring(content)
    except ET.ParseError as exc:
        raise ValueError(f"Source contains invalid XML characters: {exc}") from exc
    if not dry_run:
        with output.open("xb") as stream:
            stream.write(content)
    return sorted(sources)
