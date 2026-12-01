"""Audit Corpo's Mod Settings page: is every setting a whole block, and does each one reach the game?

Run from anywhere:  python -I tools/audit_settings.py
Exits 1 on any problem.

  - A setting is its annotations and then its field, with nothing between: Mod Settings binds an annotation to the next
    field declared. Each block names the page ("CyberBane Corpo"), a category with its order, a display name and a
    description.
  - A setting nobody reads outside Settings/Settings.reds does nothing: every field must be read somewhere as `.name`
    (an assignment does not count).
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "src" / "r6" / "scripts" / "CyberbaneCorpo"
SETTINGS = SRC / "Settings" / "Settings.reds"
PAGE = "CyberBane Corpo"
NEEDED = ["ModSettings.mod", "ModSettings.category", "ModSettings.category.order", "ModSettings.displayName",
          "ModSettings.description"]

ANNOTATION = re.compile(r'^\s*@runtimeProperty\("([^"]+)",\s*"([^"]*)"\)\s*$')
FIELD = re.compile(r"^\s*public let (\w+)\s*:\s*(\w+)")


def main() -> int:
    problems = []
    fields = []
    block = {}
    for no, line in enumerate(SETTINGS.read_text(encoding="utf-8").splitlines(), 1):
        a = ANNOTATION.match(line)
        if a:
            block[a.group(1)] = a.group(2)
            continue
        f = FIELD.match(line)
        if f:
            name = f.group(1)
            missing = [k for k in NEEDED if k not in block]
            if missing:
                problems.append(f"{name} (line {no}): its block lacks {', '.join(missing)}")
            if block.get("ModSettings.mod") != PAGE:
                problems.append(f"{name} (line {no}): is not on the page {PAGE!r}")
            fields.append((name, f.group(2), block.get("ModSettings.category", "?")))
            block = {}
            continue
        if block and line.strip():
            problems.append(f"line {no}: something between a setting's annotations and its field: {line.strip()}")
            block = {}

    others = {p: p.read_text(encoding="utf-8") for p in SRC.rglob("*.reds") if p != SETTINGS}
    print(f"{'CATEGORY':<40} {'SETTING':<18} {'TYPE':<6} READ IN")
    for name, typ, category in fields:
        sites = []
        for path, text in others.items():
            # Read off the settings themselves: CCS(game).name, or s.name where s = CCS(game). A part of the core that
            # shares a setting's name (c.asset, c.posts) is not a read.
            for m in re.finditer(r"(?:CCS\([^)]*\)|\bs)\." + name + r"\b(?!\s*=[^=])", text):
                sites.append(path.relative_to(SRC).as_posix())
        sites = sorted(set(sites))
        print(f"{category:<40} {name:<18} {typ:<6} {', '.join(sites) if sites else '-'}")
        if not sites:
            problems.append(f"{name}: nothing outside the settings file reads it, so it does nothing")
    for p in problems:
        print(p)
    print(f"{len(fields)} settings, {len(problems)} problem(s).")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
