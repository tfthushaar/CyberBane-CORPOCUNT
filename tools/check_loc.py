"""Check Corpo's text: every key the code names has an English line, with the slots the code fills.

Run from anywhere:  python -I tools/check_loc.py
Exits 1 on any problem, so build.ps1 and validate.ps1 stop on it.

  - English lines are this.Text("Key", "value") in Localization/en-us/English.reds; a key defined twice is a problem.
  - Every n"CyberbaneCorpo-..." and "CyberbaneCorpo-..." literal in the other files must have a line.
  - CCKeyFor("Prefix", corp) builds Prefix-<Corporation> at run time: every corporation's suffix (CCCorpSuffix in
    Data/Corps.reds) must have a line under that prefix.
  - CCTf(n"Key", [a, b]) fills two slots, so the English must use {0} and {1} and nothing higher.
Lines no code names are listed at the end, for a look: a forgotten line is clutter, never an error.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "src" / "r6" / "scripts" / "CyberbaneCorpo"
ENGLISH = SRC / "Localization" / "en-us" / "English.reds"
CORPS = SRC / "Data" / "Corps.reds"

LINE = re.compile(r'this\.Text\(\s*"([^"]+)"\s*,\s*"((?:[^"\\]|\\.)*)"\s*\)')
LITERAL = re.compile(r'n?"(CyberbaneCorpo-[A-Za-z0-9-]+)"')
KEYFOR = re.compile(r'CCKeyFor\(\s*"(CyberbaneCorpo-[A-Za-z0-9-]+)"')
FILLED = re.compile(r'CCTf\(\s*n"(CyberbaneCorpo-[A-Za-z0-9-]+)"\s*,\s*\[')
SLOT = re.compile(r"\{(\d+)\}")


def without_comments(text: str) -> str:
    """Drop // comments, leaving string literals alone."""
    out = []
    for line in text.splitlines():
        in_str = False
        cut = len(line)
        i = 0
        while i < len(line):
            ch = line[i]
            if ch == '"' and (i == 0 or line[i - 1] != "\\"):
                in_str = not in_str
            elif not in_str and line.startswith("//", i):
                cut = i
                break
            i += 1
        out.append(line[:cut])
    return "\n".join(out)


def array_items(text: str, open_at: int) -> int:
    """How many items the array literal opening at text[open_at] == '[' holds, counting only its own commas."""
    depth = 0
    commas = 0
    anything = False
    in_str = False
    i = open_at
    while i < len(text):
        ch = text[i]
        if in_str:
            if ch == "\\":
                i += 2
                continue
            if ch == '"':
                in_str = False
        elif ch == '"':
            in_str = True
            anything = True
        elif ch in "[(":
            depth += 1
            if depth > 1:
                anything = True
        elif ch in "])":
            depth -= 1
            if depth == 0:
                return commas + 1 if anything else 0
        elif ch == "," and depth == 1:
            commas += 1
        elif not ch.isspace():
            anything = True
        i += 1
    return -1


def corp_suffixes() -> list:
    text = CORPS.read_text(encoding="utf-8")
    body = re.search(r"func CCCorpSuffix\(.*?\{(.*?)\n\}", text, re.S)
    if not body:
        return []
    return [s for s in re.findall(r'case \d+: return "([A-Za-z]+)";', body.group(1))]


def main() -> int:
    problems = 0
    english = {}
    for key, value in LINE.findall(ENGLISH.read_text(encoding="utf-8")):
        if key in english:
            print(f"TWICE    {key}")
            problems += 1
        english[key] = value

    suffixes = corp_suffixes()
    if len(suffixes) < 5:
        print(f"Could not read the corporations' suffixes from {CORPS.relative_to(ROOT)}.")
        return 1

    named = set()
    for path in sorted(SRC.rglob("*.reds")):
        if path == ENGLISH:
            continue
        text = without_comments(path.read_text(encoding="utf-8"))
        where = path.relative_to(ROOT)
        # A package of its own outside English (the translation loader's one-line test) defines its keys itself.
        own = {k for k, _ in LINE.findall(text)}
        prefixes = set(KEYFOR.findall(text))
        for prefix in prefixes:
            for suffix in suffixes:
                key = f"{prefix}-{suffix}"
                named.add(key)
                if key not in english:
                    print(f"MISSING  {key}  (built by CCKeyFor in {where})")
                    problems += 1
        for key in LITERAL.findall(text):
            if key in prefixes or key in own:
                continue
            named.add(key)
            if key not in english:
                print(f"MISSING  {key}  ({where})")
                problems += 1
        for m in FILLED.finditer(text):
            key = m.group(1)
            filled = array_items(text, m.end() - 1)
            value = english.get(key)
            if value is None or filled < 0:
                continue
            used = {int(s) for s in SLOT.findall(value)}
            wanted = max(used) + 1 if used else 0
            if wanted != filled:
                print(f"SLOTS    {key}: the code fills {filled}, the English uses {wanted}  ({where})")
                problems += 1

    unused = sorted(k for k in english if k not in named)
    for key in unused:
        print(f"unused   {key}")
    print(f"{len(english)} English lines, {len(named)} keys named in code, {problems} problem(s), {len(unused)} unused.")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
