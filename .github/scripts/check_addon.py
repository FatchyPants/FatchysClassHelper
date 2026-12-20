"""Safety check run before every release. Any problem stops the release (nothing is published)."""
import os, re, sys
from lupa.lua51 import LuaRuntime

ROOT = "FatchysClassHelper"
TOC = os.path.join(ROOT, "FatchysClassHelper.toc")
problems = []

toc = open(TOC, encoding="utf-8").read().splitlines()
listed = [l.strip() for l in toc if l.strip() and not l.startswith("#")]
meta = {m.group(1).lower(): m.group(2).strip() for l in toc for m in [re.match(r"##\s*([A-Za-z-]+):\s*(.*)", l)] if m}
for need in ("interface", "title", "version", "savedvariables"):
    if not meta.get(need):
        problems.append("toc is missing ## %s" % need)

# every file named in the toc must exist (the local-only Preview file is allowed to be missing)
for f in listed:
    if not os.path.exists(os.path.join(ROOT, f)) and "Preview" not in f:
        problems.append("toc lists %s but the file is not in the repo" % f)
# every .lua file in the folder must be in the toc
for f in sorted(os.listdir(ROOT)):
    if f.endswith(".lua") and f not in listed:
        problems.append("%s is not listed in the toc" % f)

# things that must never ship
for dp, dn, fn in os.walk(ROOT):
    for f in fn:
        low = f.lower()
        if low.endswith((".bak", ".tmp")) or "xylr" in low or "_nightly" in dp.lower() or "preview" in low:
            problems.append("must not be in the release: %s" % os.path.join(dp, f))

# Lua syntax of every file, plus the rules of this client
lua = LuaRuntime()
check = lua.eval("function(s) local fn, e = loadstring(s) return e end")
CLASS = {"GearExport": "PALADIN", "MageHelper": "MAGE", "PriestHelper": "PRIEST", "WarriorHelper": "WARRIOR",
         "RogueHelper": "ROGUE", "WarlockHelper": "WARLOCK", "ShamanHelper": "SHAMAN", "DruidHelper": "DRUID",
         "HunterHelper": "HUNTER"}
count = 0
for f in sorted(os.listdir(ROOT)):
    if not f.endswith(".lua"):
        continue
    src = open(os.path.join(ROOT, f), encoding="utf-8").read()
    err = check(src)
    count += 1
    if err:
        problems.append("syntax error in %s: %s" % (f, err))
    if re.search(r'Register(Unit)?Event\(\s*"COMBAT_LOG_EVENT_UNFILTERED"', src):
        problems.append("%s registers COMBAT_LOG_EVENT_UNFILTERED (blocked on this client)" % f)
    m = re.match(r"(%s)(Data|Enchants|QuestData|RaidLoot|Extras|Quests)?\.lua$" % "|".join(CLASS), f)
    if m and (m.group(2) or "") != "":
        want = 'select(2, UnitClass("player")) ~= "%s"' % CLASS[m.group(1)]
        if want not in src[:400]:
            problems.append("%s is missing its class guard" % f)

print("checked %d Lua files, %d toc entries" % (count, len(listed)))
if problems:
    print("RELEASE BLOCKED:")
    for p in problems:
        print(" -", p)
    sys.exit(1)
print("All checks passed.")
