#!/usr/bin/env python3
"""Build clean release notes from the 'changes' lines the nightly check adds to the Data files."""
import re, subprocess, sys, os

version, tag, date, repo, prev = sys.argv[1:6]
CLASSES = {
    "GearExport": "Paladin", "MageHelper": "Mage", "PriestHelper": "Priest",
    "WarriorHelper": "Warrior", "RogueHelper": "Rogue", "WarlockHelper": "Warlock", "ShamanHelper": "Shaman",
    "DruidHelper": "Druid", "HunterHelper": "Hunter",
}
ORDER = list(CLASSES.values())

def git(*a):
    return subprocess.run(["git", *a], capture_output=True, text=True).stdout

diff = git("diff", "HEAD~1", "HEAD", "--unified=0", "--", "FatchysClassHelper") if prev else ""
by_class, seen = {}, set()
app_lines = []
cur = None
code_changed = set()
for line in diff.splitlines():
    m = re.match(r"^diff --git a/\S*/(\w+?)(Data|Enchants|QuestData|RaidLoot|Extras|Quests)?\.lua ", line)
    if m:
        cur = "__app__" if m.group(1) == "FatchysClassHelper" and m.group(2) is None else CLASSES.get(m.group(1))
        if m.group(2) is None or m.group(2) in ("Extras", "Quests"):
            if cur and cur != "__app__":
                code_changed.add(cur)
        continue
    if line.startswith("+") and not line.startswith("+++") and cur:
        mm = re.search(r'(\d{4}-\d{2}-\d{2}):\s*((?:[^"\\]|\\.)+)', line)
        if mm:
            text = mm.group(2).strip().rstrip(",").replace('\\"', '"')
            if cur == "__app__":
                if text not in app_lines:
                    app_lines.append(text)
                continue
            tm = re.match(r"^([A-Z][A-Za-z]{2,9}):\s+(.*)$", text)
            tag_, body = (tm.group(1), tm.group(2)) if tm else (None, text)
            key = (cur, tag_, body)
            if key not in seen:
                seen.add(key)
                by_class.setdefault(cur, []).append((tag_, body))

out = [f"# Fatchy's Gear & Class Helper (Horde) {version}", f"*{date}*", ""]
if by_class:
    out += ["## Highlights", ""]
    for c in ORDER:
        for tag_, body in by_class.get(c, []):
            label = f"{c} {tag_}" if tag_ and tag_ != c else c
            out.append(f"- **{label}:** {body}")
    out.append("")
else:
    out += ["## Highlights", "", "- Maintenance update. Data re-checked, no gear list changes.", ""]
if app_lines:
    out += ["## App changes (all classes)", ""]
    out += [f"- {t}" for t in app_lines]
    out.append("")
if code_changed and not app_lines and not by_class:
    out += ["## Fixes", "", "- Addon code updated for: " + ", ".join(c for c in ORDER if c in code_changed), ""]
out += [
    "## Classes",
    "",
    "Paladin, Mage, Priest, Warrior, Rogue, Warlock, Shaman, Druid and Hunter, all three specs each. "
    "Horde only: every list is built for the Horde side. Best-in-slot gear, quest chains, enchants, talents and raid loot.",
    "",
    "## Install",
    "",
    "- **WowUp:** Install from URL, paste `https://github.com/" + repo + "`",
    "- **By hand:** unzip `FatchysClassHelper.zip` into `World of Warcraft/_forever_/Interface/AddOns/`",
    "- In game, type `/reload` to load new data, then `/fatchy` to open it. If a release adds new files (like a new class), fully restart WoW instead of reloading.",
    "",
]
if prev:
    out.append(f"**Full Changelog:** https://github.com/{repo}/compare/{prev}...{tag}")
print("\n".join(out))
