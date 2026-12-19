#!/usr/bin/env python3
"""Build clean release notes from the 'changes' lines the nightly check adds to the Data files."""
import re, subprocess, sys, os

version, tag, date, repo, prev = sys.argv[1:6]
CLASSES = {
    "GearExport": "Paladin", "MageHelper": "Mage", "PriestHelper": "Priest",
    "WarriorHelper": "Warrior", "RogueHelper": "Rogue", "WarlockHelper": "Warlock", "ShamanHelper": "Shaman",
}
ORDER = list(CLASSES.values())

def git(*a):
    return subprocess.run(["git", *a], capture_output=True, text=True).stdout

diff = git("diff", "HEAD~1", "HEAD", "--unified=0", "--", "FatchysClassHelper") if prev else ""
by_class, seen = {}, set()
cur = None
code_changed = set()
for line in diff.splitlines():
    m = re.match(r"^diff --git a/\S*/(\w+?)(Data|Enchants|QuestData|RaidLoot|Extras|Quests)?\.lua ", line)
    if m:
        cur = CLASSES.get(m.group(1))
        if m.group(2) is None or m.group(2) in ("Extras", "Quests"):
            if cur:
                code_changed.add(cur)
        continue
    if line.startswith("+") and not line.startswith("+++") and cur:
        mm = re.search(r"(\d{4}-\d{2}-\d{2}):\s*([^\"]+)", line)
        if mm:
            text = mm.group(2).strip().rstrip(",")
            tm = re.match(r"^([A-Z][A-Za-z]{2,9}):\s+(.*)$", text)
            tag_, body = (tm.group(1), tm.group(2)) if tm else (None, text)
            key = (cur, tag_, body)
            if key not in seen:
                seen.add(key)
                by_class.setdefault(cur, []).append((tag_, body))

out = [f"# Fatchy's Class Helper {version}", f"*{date}*", ""]
if by_class:
    out += ["## Highlights", ""]
    for c in ORDER:
        for tag_, body in by_class.get(c, []):
            label = f"{c} {tag_}" if tag_ else c
            out.append(f"- **{label}:** {body}")
    out.append("")
else:
    out += ["## Highlights", "", "- Maintenance update. Data re-checked, no gear list changes.", ""]
if code_changed:
    out += ["## Fixes", ""]
    out += [f"- {c}: addon code updated" for c in ORDER if c in code_changed]
    out.append("")
out += [
    "## Classes",
    "",
    "Paladin, Mage, Priest, Warrior, Rogue, Warlock and Shaman, all three specs each. "
    "Best-in-slot gear, quest chains, enchants, talents and raid loot.",
    "",
    "## Install",
    "",
    "- **WowUp:** Install from URL, paste `https://github.com/" + repo + "`",
    "- **By hand:** unzip `FatchysClassHelper.zip` into `World of Warcraft/_forever_/Interface/AddOns/`",
    "- In game, type `/reload` to load new data, then `/fatchy` to open it.",
    "",
]
if prev:
    out.append(f"**Full Changelog:** https://github.com/{repo}/compare/{prev}...{tag}")
print("\n".join(out))
