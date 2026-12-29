"""Optional locally, mandatory in CI. Verify real builds, Luau syntax and rule behavior."""

import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from xml.etree import ElementTree as ET

from kit import project

TOOLS = ("luau", "luau-analyze", "luau-compile", "rojo", "stylua")
MISSING = [name for name in TOOLS if not shutil.which(name)]


def run(*args, cwd=project.ROOT):
    child = subprocess.run(args, cwd=cwd, capture_output=True, text=True, encoding="utf8", timeout=60)
    if child.returncode:
        raise AssertionError(f"{args}\n{child.stdout}\n{child.stderr}")


def tree(filename):
    def normalize(obj):
        props = {node.get("name"): node.text for node in obj.find("Properties")}
        children = [normalize(c) for c in obj.findall("Item")]
        return obj.get("class"), sorted(props.items()), sorted(children)
    return sorted(normalize(item) for item in ET.parse(filename).getroot().findall("Item"))


@unittest.skipIf(MISSING and not os.getenv("DEVKIT_REQUIRE_TOOLS"), "missing " + ", ".join(MISSING))
class ToolchainTests(unittest.TestCase):
    def test_format_and_compile_sources(self):
        self.assertFalse(MISSING, MISSING)
        run("stylua", "--check", "starters", "recipes")
        files = [str(p) for folder in ("starters", "recipes")
                 for p in (project.ROOT / folder).rglob("*.luau")]
        run("luau-compile", "--null", *files)

    def test_rojo_matches_every_first_run_place(self):
        for genre in project.CATALOG:
            with self.subTest(genre=genre), tempfile.TemporaryDirectory() as temp:
                root = Path(temp) / "New World"
                project.write_new(root, project.project_files(genre, root.name), False)
                run("rojo", "build", "-o", "Actual.rbxlx", cwd=root)
                self.assertEqual(tree(root / "Actual.rbxlx"), tree(root / "Play.rbxlx"))
                project.build(root, root / "Rebuilt.rbxlx", False)
                self.assertEqual(tree(root / "Actual.rbxlx"), tree(root / "Rebuilt.rbxlx"))
                definitions = os.environ.get("DEVKIT_ROBLOX_DEFS")
                if definitions:
                    self.assertTrue(Path(definitions).is_file())
                    run("rojo", "sourcemap", "default.project.json", "-o", "map.json", cwd=root)
                    run("luau-lsp", "analyze", "--platform=roblox", "--sourcemap=map.json",
                        "--definitions=@roblox=" + str(Path(definitions).resolve()), "src", cwd=root)
                for spec in (root / "tests").glob("*.luau"):
                    run("luau-analyze", spec, cwd=root)
                    run("luau", spec, cwd=root)

    def test_recipes(self):
        for spec in (project.ROOT / "recipes").glob("*.spec.luau"):
            with self.subTest(spec=spec):
                run("luau-analyze", spec)
                run("luau", spec)

    def test_markdown_luau_syntax(self):
        blocks = re.compile(r"^\x60{3}luau?[ \t]*\n(.*?)^\x60{3}[ \t]*$", re.M | re.S)
        with tempfile.TemporaryDirectory() as temp:
            for folder in ("references", "templates", "workflows"):
                for path in (project.ROOT / folder).glob("*.md"):
                    text = path.read_text(encoding="utf8")
                    files = []
                    for hit in blocks.finditer(text):
                        line = text.count("\n", 0, hit.start()) + 1
                        script = Path(temp) / f"{path.stem}-line-{line}.luau"
                        script.write_text(hit[1], encoding="utf8")
                        files.append(script)
                    if files:
                        with self.subTest(document=path):
                            run("luau-compile", "--null", *files)
