"""Check the rules of the CyberBane family that a script can check in Corpo's code (CyberBane/expansions.md 3).

Run from anywhere:  python -I tools/check_rules.py
Exits 1 on any break, so build.ps1 and validate.ps1 stop on it.

  1. Every file is in module CyberbaneCorpo.
  2. Nothing outside an @if(ModuleExists("Cyberbane.Api2")) (or Api3) declaration names Cyberbane (CyberbaneAPI, or any CB name):
     on an install without Cyberbane that one name would stop every script mod from compiling.
  3. Corpo hooks nothing in the game: no @wrapMethod, @replaceMethod, @addMethod or @addField. Everything it does
     goes through Cyberbane's API. The one exception is the Partner Net site (Site/Site.reds): it may wrap the
     browser controller's own start and stop (BrowserGameController, @addField and @wrapMethod only), under
     @if(ModuleExists("BrowserExtension.System")), and a wrapped event calls wrappedMethod() as a statement, never
     returns its value, and returns its own.
  4. Corpo touches no NPC, vehicle or entity itself, and never the police or prevention system: Cyberbane places,
     sets up and removes everything, through its own gates.
  5. No ability is granted to anybody.
  6. Persistent fields hold no String, ResRef or Variant.
  7. No array straight from a call into ArrayContains or ArraySize.
  8. A global function is declared once, apart from an @if pair.
  9. No negative literal as a field's default.
 10. Event kinds never start with "Cyberbane", which Cyberbane keeps for its own and refuses.
 11. Mod Settings is called only from Core/Bridge.reds, and only to register or unregister Corpo's own listener. Its
     other calls take a mod's name, and Mod Settings 0.2.24 and older crash when asked about a mod they have no page
     for (CyberBane 3.0.6 crashed every 2.31 player that way); a compile cannot catch it.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "src" / "r6" / "scripts" / "CyberbaneCorpo"

GUARD = '@if(ModuleExists("Cyberbane.Api2"))'
# A higher level implies the lower: code that names Cyberbane may sit under either.
GUARDS = (GUARD, '@if(ModuleExists("Cyberbane.Api3"))', '@if(ModuleExists("Cyberbane.Api5"))', '@if(ModuleExists("Cyberbane.Api6"))', '@if(ModuleExists("Cyberbane.Api7"))', '@if(ModuleExists("Cyberbane.Api8"))')
DECL = re.compile(r"^(?:public |private |protected )?(?:abstract |final |static )*(class|func|enum|struct)\s+(\w+)")
CYBERBANE_NAME = re.compile(r"\bCyberbaneAPI\b|\bCB[A-Z][A-Za-z0-9_]*\b")
HOOKS = re.compile(r"@(wrapMethod|replaceMethod|addMethod|addField|replaceGlobal|wrapGlobal)\b")
# The site's file, and the only hooks it may make (rule 3).
SITE_FILE = "Site/Site.reds"
SITE_GUARD = '@if(ModuleExists("BrowserExtension.System"))'
SITE_HOOK = re.compile(r"^@(wrapMethod|addField)\(BrowserGameController\)$")
WRAPPED_CALL = re.compile(r"^wrappedMethod\(.*\);$")
OWN_ANSWER = re.compile(r"^return (true|false);$")
HANDS_ON = re.compile(r"\b(ScriptedPuppet|NPCPuppet|VehicleObject|DynamicEntitySystem|DynamicEntitySpec|FindEntityByID|"
                      r"PreventionSystem|PreventionSpawnSystem|GetPreventionSpawnSystem|AIVehicle\w*Command|"
                      r"AttitudeAgent|SetAttitudeTowards)\b")
ABILITY = re.compile(r"\bGrantAbility\b|\bAddAbility\b|t\"Ability\.")
PERSISTENT_BAD = re.compile(r"persistent\s+let\s+\w+\s*:\s*(?:array<\s*)?(String|ResRef|Variant)\b")
ARRAY_FROM_CALL = re.compile(r"\b(ArrayContains|ArraySize)\(\s*[A-Za-z_][\w.]*\s*\(")
NEGATIVE_DEFAULT = re.compile(r"^\s*(?:public |private |protected )?(?:persistent )?let\s+\w+\s*:\s*\w+\s*=\s*-")
EVENT_KIND = re.compile(r"func CCEvent\w*\(\)\s*->\s*CName\s*=\s*n\"(\w+)\"")
# Rule 11: where Mod Settings may be called, and which of its calls.
MOD_SETTINGS_CALL = re.compile(r"\bModSettings\.(\w+)\s*\(")
MOD_SETTINGS_FILE = "Core/Bridge.reds"
MOD_SETTINGS_ALLOWED = {"RegisterListenerToClass", "RegisterListenerToModifications",
                        "UnregisterListenerToClass", "UnregisterListenerToModifications"}


def without_comments(text: str) -> str:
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


def strip_strings(line: str) -> str:
    return re.sub(r'"(?:[^"\\]|\\.)*"', '""', line)


def declarations(lines):
    """Top-level declarations: (name, kind, guard line or "", first line index, last line index)."""
    out = []
    i = 0
    n = len(lines)
    while i < n:
        m = DECL.match(lines[i])
        if not m:
            i += 1
            continue
        guard = ""
        j = i - 1
        while j >= 0 and lines[j].strip().startswith("@"):
            if lines[j].strip().startswith("@if("):
                guard = lines[j].strip()
            j -= 1
        # A one-line declaration (func F() -> T = value) or a braced body.
        end = i
        if "{" in lines[i] or (i + 1 < n and lines[i + 1].strip().startswith("{")):
            depth = 0
            k = i
            started = False
            while k < n:
                code = strip_strings(lines[k])
                depth += code.count("{") - code.count("}")
                if "{" in code:
                    started = True
                if started and depth <= 0:
                    break
                k += 1
            end = k
        out.append((m.group(2), m.group(1), guard, i, end))
        i = end + 1
    return out


def wrapped_events(where, lines):
    """A wrapped method calls wrappedMethod() as a statement, never returns its value, and a cb func returns its own."""
    out = []
    i = 0
    while i < len(lines):
        if lines[i].strip().startswith("@wrapMethod("):
            head = lines[i + 1] if i + 1 < len(lines) else ""
            depth = 0
            body = []
            k = i + 1
            while k < len(lines):
                code = strip_strings(lines[k])
                depth += code.count("{") - code.count("}")
                body.append(code.strip())
                if "{" in "".join(body) and depth <= 0:
                    break
                k += 1
            calls = [b for b in body if "wrappedMethod(" in b]
            if not calls:
                out.append(f"{where}:{i + 1}: a wrapped method that never calls wrappedMethod()")
            for b in calls:
                if not WRAPPED_CALL.match(b):
                    out.append(f"{where}:{i + 1}: wrappedMethod() not called as a statement ({b})")
            if " cb func " in f" {head.strip()} " and not any(OWN_ANSWER.match(b) for b in body):
                out.append(f"{where}:{i + 1}: a wrapped event that does not return its own answer")
            i = k
        i += 1
    return out


def main() -> int:
    problems = []
    globals_seen = {}
    files = sorted(SRC.rglob("*.reds"))
    for path in files:
        raw = path.read_text(encoding="utf-8")
        where = str(path.relative_to(SRC))
        text = without_comments(raw)
        lines = text.splitlines()
        first = next((l.strip() for l in lines if l.strip()), "")
        if first != "module CyberbaneCorpo":
            problems.append(f"{where}: does not start with 'module CyberbaneCorpo'")
        for no, line in enumerate(lines, 1):
            code = strip_strings(line)
            if HOOKS.search(code):
                hook = HOOKS.search(code).group(0)
                if where.replace("\\", "/") != SITE_FILE:
                    problems.append(f"{where}:{no}: hooks the game ({hook})")
                elif not SITE_HOOK.match(code.strip()):
                    problems.append(f"{where}:{no}: the site may only wrap or add a field to BrowserGameController ({code.strip()})")
                elif no < 2 or lines[no - 2].strip() != SITE_GUARD:
                    problems.append(f"{where}:{no}: the site's hook is not under {SITE_GUARD}")
            if HANDS_ON.search(code):
                problems.append(f"{where}:{no}: touches the world itself ({HANDS_ON.search(code).group(0)})")
            if ABILITY.search(line):
                problems.append(f"{where}:{no}: grants an ability")
            if PERSISTENT_BAD.search(code):
                problems.append(f"{where}:{no}: a persistent {PERSISTENT_BAD.search(code).group(1)}")
            if ARRAY_FROM_CALL.search(code):
                problems.append(f"{where}:{no}: an array straight from a call into {ARRAY_FROM_CALL.search(code).group(1)}")
            if NEGATIVE_DEFAULT.search(code):
                problems.append(f"{where}:{no}: a negative literal as a field's default")
            for call in MOD_SETTINGS_CALL.findall(code):
                if where.replace("\\", "/") != MOD_SETTINGS_FILE:
                    problems.append(f"{where}:{no}: calls Mod Settings ({call}) outside {MOD_SETTINGS_FILE}")
                elif call not in MOD_SETTINGS_ALLOWED:
                    problems.append(f"{where}:{no}: calls Mod Settings' {call}, which can crash it for a mod it lacks")
        problems += wrapped_events(where, lines)
        for kind_name in EVENT_KIND.findall(text):
            if kind_name.startswith("Cyberbane"):
                problems.append(f"{where}: event kind {kind_name} starts with Cyberbane, which Cyberbane refuses")
        for name, kind, guard, start, end in declarations(lines):
            body = "\n".join(strip_strings(l) for l in lines[start:end + 1])
            if guard not in GUARDS and CYBERBANE_NAME.search(body):
                hit = CYBERBANE_NAME.search(body).group(0)
                if guard:
                    problems.append(f"{where}:{start + 1}: {kind} {name} names {hit} under {guard}, not {GUARD}")
                else:
                    problems.append(f"{where}:{start + 1}: {kind} {name} names {hit} without {GUARD}")
            if kind == "func" and not lines[start].startswith(" "):
                globals_seen.setdefault(name, []).append((where, start + 1, guard))
    for name, seen in globals_seen.items():
        if len(seen) > 1:
            guards = sorted(g for _, _, g in seen)
            paired = len(seen) == 2 and guards[0].startswith("@if(!") != guards[1].startswith("@if(!") \
                and guards[0].replace("@if(!", "@if(") == guards[1].replace("@if(!", "@if(")
            if not paired:
                places = ", ".join(f"{w}:{l}" for w, l, _ in seen)
                problems.append(f"global func {name} is declared more than once: {places}")
    for p in problems:
        print(p)
    print(f"{len(files)} files checked, {len(problems)} rule break(s).")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
