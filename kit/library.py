"""Select a portable installation and query Markdown without a background index."""

from __future__ import annotations

import re
from pathlib import Path

from .project import ROOT

LOCATIONS = {
    "claude": (".claude/skills", ".claude/skills"),
    "codex": (".agents/skills", ".agents/skills"),
    "gemini": (".gemini/skills", ".gemini/skills"),
    "antigravity": (".agents/skills", ".gemini/config/skills"),
}


def skill_path(client: str, project: Path | None) -> Path:
    if project is not None and not project.is_dir():
        raise ValueError(f"Project directory does not exist: {project}")
    base = project if project is not None else Path.home()
    return base / LOCATIONS[client][int(project is None)] / "roblox-game"


def payload() -> dict[str, bytes]:
    files = {}
    for pattern in (
        "SKILL.md", "devkit.py", "kit/*.py", "references/*.md", "templates/*.md",
        "workflows/*.md", "starters/**/*.luau", "starters/**/*.json", "recipes/**/*.luau",
    ):
        for path in sorted(ROOT.glob(pattern)):
            if path.is_symlink() or ROOT not in path.resolve().parents:
                raise ValueError(f"Unexpected linked skill file: {path}")
            files[path.relative_to(ROOT).as_posix()] = path.read_bytes()
    return files


def sections(path: Path):
    heading, start, content = path.stem, 1, []
    fence = False
    for line, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if raw.lstrip().startswith("```"):
            fence = not fence
        if not fence and re.match(r"^#{1,4} ", raw):
            if content:
                yield start, heading, content
            heading, start, content = raw.lstrip("# "), line, []
        elif raw.strip():
            content.append(raw.strip())
    yield start, heading, content


def search(query: str, limit: int) -> list[dict]:
    words = set(re.findall(r"[\w]+", query.casefold()))
    if not words:
        raise ValueError("Use at least one search word.")
    hits = []
    for folder in ("references", "workflows", "templates"):
        for path in sorted((ROOT / folder).glob("*.md")):
            for line, heading, content in sections(path):
                label = heading.casefold()
                text = " ".join(content).casefold()
                if not all(w in label or w in text for w in words):
                    continue
                score = 8 * (query.casefold() in label)
                score += sum(4 * (w in label) + min(text.count(w), 3) for w in words)
                excerpt = max(content, key=lambda s: sum(w in s.casefold() for w in words), default="")
                result = dict(path=path.relative_to(ROOT).as_posix(), line=line,
                              heading=heading, excerpt=excerpt[:200])
                hits.append((score, result))
    hits.sort(key=lambda hit: -hit[0])
    return [result for _, result in hits[:limit]]
