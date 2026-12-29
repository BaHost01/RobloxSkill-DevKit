"""Behavioral tests use real temporary projects, including Windows-friendly names."""

import contextlib
import io
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from xml.etree import ElementTree as ET

import devkit
from kit import doctor, library, project

GENRES = {"sandbox", "obby", "tycoon", "rpg", "simulator", "horror", "battle-royale"}


def invoke(*args, expected=0):
    out, err = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
        status = devkit.main([*map(str, args), "--json"])
    if status != expected:
        raise AssertionError((args, status, out.getvalue(), err.getvalue()))
    return json.loads((err if status == 2 else out).getvalue())


class ProjectTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)

    def test_every_starter_is_a_standalone_place(self):
        self.assertEqual(set(invoke("list")), GENRES)
        for genre in GENRES:
            with self.subTest(genre=genre):
                dest = self.root / ("São Paulo " + genre)
                preview = invoke("new", genre, dest, "--dry-run")
                self.assertFalse(dest.exists())
                created = invoke("new", genre, dest)
                self.assertEqual(created["files"], preview["files"])
                self.assertEqual(invoke("doctor", dest, "--strict")["issues"], [])
                config = json.loads((dest / "default.project.json").read_bytes())
                self.assertEqual(config["name"], dest.name)
                self.assertIn(project.CATALOG[genre][0], (dest / "PLAYTEST.md").read_text(encoding="utf8"))
                place = ET.parse(dest / "Play.rbxlx")
                self.assertEqual(len(place.findall(".//Item[@class='LocalScript']")), 1)
                self.assertEqual(len(place.findall(".//Item[@class='Script']")), 1)
                for folder, parent in [
                    ("server", "ServerScriptService"),
                    ("client", "StarterPlayerScripts"),
                    ("shared", "ReplicatedStorage"),
                ]:
                    mount = place.find(f".//Item[@class='{parent}']/Item[@class='Folder']")
                    self.assertEqual(mount.findtext("./Properties/string[@name='Name']"), "DevKit")
                    scripts = {
                        (obj.findtext("./Properties/string[@name='Name']"), obj.get("class")):
                        obj.findtext("./Properties/string[@name='Source']") for obj in mount.findall("Item")
                    }
                    expected = {project.script_kind(p.name): p.read_text(encoding="utf8")
                                for p in (dest / "src" / folder).glob("*.luau")}
                    self.assertTrue(expected)
                    self.assertEqual(scripts, expected)
                self.assertIn(project.CATALOG[genre][0],
                              (dest / "src/server/Game.luau").read_text(encoding="utf8"))

    def test_build_edits_and_rejects_lossy_layouts(self):
        game = self.root / "Test"
        invoke("new", "rpg", game)
        output = game / "New.rbxlx"
        extra = game / "src/server/Extra.luau"
        extra.write_text("return 7 < 9")
        invoke("build", game, "-o", output, "--dry-run")
        self.assertFalse(output.exists())
        invoke("build", game, "-o", output)
        self.assertIn("return 7 < 9", [p.text for p in ET.parse(output).iter("string")])
        invoke("build", game, "-o", output, expected=2)
        for bad in ("Extra.server.lua", "init.lua", "Meta.json"):
            path = extra.parent / bad
            path.write_text("return 5")
            invoke("build", game, "-o", game / "Bad.rbxlx", expected=2)
            path.unlink()
        self.assertFalse((game / "Bad.rbxlx").exists())

    def test_no_overwrite_or_partial_write(self):
        target = self.root / "game"
        target.mkdir()
        (target / "custom").write_text("mine")
        invoke("new", "obby", target, expected=2)
        self.assertEqual([p.name for p in target.iterdir()], ["custom"])
        self.assertEqual((target / "custom").read_text(), "mine")
        with self.assertRaises(OSError):
            project.write_new(self.root / "new", {"a": b"one", "a/b": b"two"}, False)
        self.assertFalse((self.root / "new").exists())

    def test_path_collisions(self):
        with self.assertRaises(ValueError):
            project.project_files("../base", "bad")
        try:
            (self.root / "linked").symlink_to(self.root / "absent", target_is_directory=True)
        except OSError:
            self.skipTest("Cannot create symlinks on this host")
        invoke("new", "horror", self.root / "linked", expected=2)
        self.assertFalse((self.root / "absent").exists())

    def test_portable_install_runs_outside_checkout(self):
        dest = self.root / ".claude/skills/roblox-game"
        invoke("install", "claude", "--project", self.root, "--dry-run")
        self.assertFalse(dest.exists())
        invoke("install", "claude", "--project", self.root)
        self.assertTrue((dest / "SKILL.md").is_file())
        self.assertFalse((dest / "docs").exists())
        self.assertFalse((dest / ".git").exists())
        self.assertFalse((dest / "tests").exists())
        for command in (["list"], ["search", "Luau"], ["new", "tycoon", "Demo"]):
            run = subprocess.run([sys.executable, "-B", str(dest / "devkit.py"), *command, "--json"],
                                 cwd=self.root, capture_output=True, text=True)
            self.assertEqual(run.returncode, 0, run.stderr)
            self.assertTrue(json.loads(run.stdout))
        self.assertTrue((self.root / "Demo/Play.rbxlx").is_file())
        invoke("install", "claude", "--project", self.root, expected=2)

    def test_client_locations(self):
        for name, parent in (("codex", ".agents/skills"), ("antigravity", ".agents/skills"),
                             ("gemini", ".gemini/skills"), ("claude", ".claude/skills")):
            self.assertEqual(library.skill_path(name, self.root), self.root / parent / "roblox-game")
        with patch("pathlib.Path.home", return_value=self.root):
            invoke("install", "antigravity", "--user")
            self.assertTrue((self.root / ".gemini/config/skills/roblox-game/SKILL.md").exists())
        invoke("install", "codex", "--project", self.root / "missing", expected=2)

    def test_diagnostics_are_located_and_read_only(self):
        config = self.root / "x.project.json"
        config.write_text(json.dumps({"name": "X", "tree": {
            "A": {"$path": "missing"}, "B": {"$path": {"optional": "maybe"}},
            "C": {"$path": "../other"}, "D": {"$path": "src"}}}))
        src = self.root / "src"
        src.mkdir()
        script = src / "Bad.client.luau"
        content = ('-- wait()\nlocal s = "GetDataStore(42)"\n--[=[\nspawn()\n]=]\n'
                   'task.wait()\nwait()\nstore:GetDataStore("X")\nrequire(123)\n')
        script.write_text(content)
        (src / "Other.server.lua").write_text("m.ProcessReceipt = a\nn.ProcessReceipt = b")
        (src / "Ignored").mkdir()
        (src / "Packages").mkdir()
        (src / "Packages/Hidden.lua").write_text("wait()")
        result = invoke("doctor", self.root, expected=1)
        findings = [(i["code"], i["line"]) for i in result["issues"]]
        self.assertCountEqual(findings, [("MISSING_PATH", 1), ("EXTERNAL_PATH", 1),
                                        ("LEGACY_TASK", 7), ("CLIENT_STORE", 8),
                                        ("EXTERNAL_MODULE", 9), ("RECEIPT", 1), ("RECEIPT", 2)])
        self.assertEqual(script.read_text(), content)
        self.assertEqual(len(result["mounts"]), 4)

    def test_invalid_project_and_exit_codes(self):
        self.assertTrue(invoke("doctor", self.root)["issues"])
        invoke("doctor", self.root, "--strict", expected=1)
        invoke("doctor", self.root / "missing", expected=2)
        for raw in ("[", "{}", '{"name":"demo","tree":[]}', '{"name":"demo","tree":{"$path":3}}'):
            (self.root / "bad.project.json").write_text(raw)
            self.assertEqual(doctor.inspect(self.root)["issues"][0]["severity"], "error")

    def test_search_returns_real_sections(self):
        for query in ["UpdateAsync", "proximityprompt", "RemoteEvent", "Studio", "tycoon"]:
            hits = invoke("search", query, "--limit", "2")
            self.assertTrue(0 < len(hits) <= 2)
            for hit in hits:
                lines = (project.ROOT / hit["path"]).read_text(encoding="utf8").splitlines()
                self.assertIn(hit["heading"], lines[hit["line"] - 1])
        self.assertEqual(invoke("search", "UnlikelyTokenxyz123"), [])
        invoke("search", "?", expected=2)
        invoke("search", "anything", "--limit", "0", expected=2)
