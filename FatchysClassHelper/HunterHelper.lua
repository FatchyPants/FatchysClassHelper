if select(2, UnitClass("player")) ~= "HUNTER" and not FCH_PREVIEW then return end
-- Fatchy's Gear & Class Helper v1.0
-- /hunter : Beast Mastery / Marksmanship / Survival comparison window. Lists come from HunterHelperData.lua
-- /hunterdebug           : list which API functions exist in this client

local SLOTS = {
  {"Head", 1}, {"Neck", 2}, {"Shoulder", 3}, {"Back", 15}, {"Chest", 5},
  {"Wrist", 9}, {"Hands", 10}, {"Waist", 6}, {"Legs", 7}, {"Feet", 8},
  {"Ring 1", 11}, {"Ring 2", 12}, {"Trinket 1", 13}, {"Trinket 2", 14},
  {"Main Hand", 16}, {"Off Hand", 17}, {"Ranged", 18},
  {"Quiver", 100}, -- virtual slot: the quiver sits in one of your four bag slots (inventory ids vary by client)
}

local GX = {}
GX.VERSION = "1.2"
local DATA = HunterHelperData or { lists = {}, updated = "unknown", changes = {}, talentPlan = {} }
local SPECS = { bm = "Beast Mastery", mm = "Marksmanship", sv = "Survival" }
local spec = "bm"
local viewMode = "gear"
local function DB()
  HunterHelperCharDB = HunterHelperCharDB or {}
  return HunterHelperCharDB
end
local function getTargets()
  local db = DB()
  db.specTargets = db.specTargets or {}
  db.specTargets[spec] = db.specTargets[spec] or {}
  return db.specTargets[spec]
end

-- the game hides some numbers in combat/instances ("secret values"): they cannot be compared or formatted by
-- addons, so anything secret that comes back from a game call is treated as missing
local isSecret = _G.issecretvalue or function() return false end
local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c, d, e, f = pcall(fn, ...)
  if not ok then return nil end
  if isSecret(a) then a = nil end
  if isSecret(b) then b = nil end
  if isSecret(c) then c = nil end
  if isSecret(d) then d = nil end
  if isSecret(e) then e = nil end
  if isSecret(f) then f = nil end
  return a, b, c, d, e, f
end

local function pct(v)
  if type(v) == "number" then return string.format("%.2f%%", v) end
  return "n/a"
end

local function itemName(link)
  return link and link:match("%[(.-)%]") or "(empty)"
end

local function itemLevel(link)
  if not link then return nil end
  local getInfo = GetItemInfo or (C_Item and C_Item.GetItemInfo)
  local ilvl = select(4, try(getInfo, link))
  if ilvl and ilvl > 0 then return ilvl end
  if C_Item and C_Item.GetDetailedItemLevelInfo then
    ilvl = try(C_Item.GetDetailedItemLevelInfo, link)
  elseif GetDetailedItemLevelInfo then
    ilvl = try(GetDetailedItemLevelInfo, link)
  end
  if ilvl and ilvl > 0 then return ilvl end
  return nil
end

-- Read the stat lines off an equipped item's tooltip.
-- Quiver slot: slot id 100 is not a real inventory slot. It maps to whichever bag slot (20-23) holds a quiver or ammo pouch.
function GX.realInv(id)
  if id ~= 100 then return id end
  local gl = _G.GetInventoryItemLink
  if type(gl) ~= "function" then return nil end
  local f = (C_Item and C_Item.GetItemInfoInstant) or _G.GetItemInfoInstant
  -- bag slots are numbered 20-23 in older clients and 30-34 in newer ones; ContainerIDToInventoryID knows the right ones
  local cand, seen = {}, {}
  local c2i = _G.ContainerIDToInventoryID or (C_Container and C_Container.ContainerIDToInventoryID)
  if type(c2i) == "function" then
    for b = 1, 5 do local okc, v = pcall(c2i, b); if okc and type(v) == "number" and not seen[v] then seen[v] = true; cand[#cand + 1] = v end end
  end
  for i = 20, 39 do if not seen[i] then seen[i] = true; cand[#cand + 1] = i end end
  for _, i in ipairs(cand) do
    local ok, link = pcall(gl, "player", i)
    if ok and type(link) == "string" and not isSecret(link) then
      local iid = tonumber(link:match("item:(%d+)"))
      if iid and type(f) == "function" then
        local ok2, _, _, sub, _, _, cid = pcall(f, iid)
        if ok2 and (cid == 11 or (type(sub) == "string" and (sub:find("Quiver") or sub:find("Ammo Pouch")))) then return i end
      end
    end
  end
  return nil
end
function GX.invLink(u, i)
  i = GX.realInv(i)
  if not i then return nil end
  return _G.GetInventoryItemLink(u, i)
end
function GX.invID(u, i)
  i = GX.realInv(i)
  if not i then return nil end
  return _G.GetInventoryItemID(u, i)
end
function GX.invTex(u, i)
  i = GX.realInv(i)
  if not i then return nil end
  return _G.GetInventoryItemTexture(u, i)
end

local scanner
local function tooltipLines(slot)
  local out = {}
  if not scanner then
    local ok, tip = pcall(CreateFrame, "GameTooltip", "HunterHelperScanner", nil, "GameTooltipTemplate")
    if ok then scanner = tip end
  end
  if not scanner then return out end
  pcall(function()
    scanner:SetOwner(UIParent, "ANCHOR_NONE")
    scanner:ClearLines()
    scanner:SetInventoryItem("player", GX.realInv(slot))
    for i = 2, scanner:NumLines() do
      local fs = _G["HunterHelperScannerTextLeft" .. i]
      local t = fs and fs:GetText()
      if t and (t:find("^%+") or t:find("^Equip:") or t:find("^Use:")
          or t:find("^Chance") or t:find(" Armor$") or t:find(" Block$")) then
        out[#out + 1] = t
      end
    end
  end)
  return out
end

local function defenseFromTooltip(lines)
  local sum = 0
  for _, t in ipairs(lines) do
    local n = t:match("^%+(%d+) Defense") or t:match("Increased Defense %+(%d+)")
    if n then sum = sum + tonumber(n) end
  end
  return sum
end

-- Try several ways to read Defense skill.
local function getDefense()
  if type(UnitDefenseSkill) == "function" then
    local ok, v = pcall(function()
      local b, m = UnitDefenseSkill("player")
      if type(b) ~= "number" then return nil end
      return b + (m or 0)
    end)
    if ok and type(v) == "number" and not isSecret(v) and v > 0 then return v, "UnitDefenseSkill" end
  end
  local base, mod = try(UnitDefense, "player")
  if base then return base + (mod or 0), "UnitDefense" end

  local n = try(GetNumSkillLines)
  if n then
    for i = 1, n do
      local name, isHeader, _, rank, _, modifier = try(GetSkillLineInfo, i)
      if name == "Defense" and not isHeader then
        return (rank or 0) + (modifier or 0), "skill list"
      end
    end
  end

  local rating = try(GetCombatRating, 2)
  if type(rating) == "number" and rating > 0 then return rating, "combat rating 2" end
  return nil
end

local function spellNameFromID(id)
  if not id then return nil end
  if C_Spell and C_Spell.GetSpellInfo then
    local info = try(C_Spell.GetSpellInfo, id)
    if type(info) == "table" then return info.name end
    if type(info) == "string" then return info end
  end
  if GetSpellInfo then return (try(GetSpellInfo, id)) end
  return nil
end

-- Read talents through the newer trait-tree API.
local function traitsTalents(add)
  if not (C_ClassTalents and C_Traits) then return false end
  local configID = try(C_ClassTalents.GetActiveConfigID)
  if not configID then return false end
  local cfg = try(C_Traits.GetConfigInfo, configID)
  if type(cfg) ~= "table" or type(cfg.treeIDs) ~= "table" then return false end
  local any = false
  for _, treeID in ipairs(cfg.treeIDs) do
    local nodes = try(C_Traits.GetTreeNodes, treeID) or {}
    local total, list = 0, {}
    for _, nodeID in ipairs(nodes) do
      local node = try(C_Traits.GetNodeInfo, configID, nodeID)
      if type(node) == "table" and (node.currentRank or 0) > 0 then
        local entryID = (node.activeEntry and node.activeEntry.entryID)
          or (node.entryIDs and node.entryIDs[1])
        local nm
        if entryID then
          local ei = try(C_Traits.GetEntryInfo, configID, entryID)
          if type(ei) == "table" and ei.definitionID then
            local di = try(C_Traits.GetDefinitionInfo, ei.definitionID)
            if type(di) == "table" then nm = di.overrideName or spellNameFromID(di.spellID) end
          end
        end
        total = total + node.currentRank
        list[#list + 1] = string.format("  %s %d/%d", nm or ("node " .. tostring(nodeID)),
          node.currentRank, node.maxRanks or node.currentRank)
      end
    end
    add(string.format("Talent tree %s: %d points", tostring(treeID), total))
    for _, l in ipairs(list) do add(l) end
    any = true
  end
  return any
end

local function ratingsReport(add)
  local found = false
  for i = 1, 32 do
    local r = try(GetCombatRating, i)
    local b = try(GetCombatRatingBonus, i)
    if (type(r) == "number" and r ~= 0) or (type(b) == "number" and b ~= 0) then
      add(string.format("  rating[%d] = %s (bonus %s)", i, tostring(r), tostring(b)))
      found = true
    end
  end
  if not found then add("  none nonzero") end
end

local function keysOf(t)
  local k = {}
  if type(t) == "table" then for name in pairs(t) do k[#k + 1] = tostring(name) end end
  table.sort(k)
  return table.concat(k, ", ")
end

local function buildReport()
  local lines = {}
  local function add(s) lines[#lines + 1] = s end

  local level = try(UnitLevel, "player")
  add(string.format("%s - Level %s %s %s", try(UnitName, "player") or "?", tostring(level),
    try(UnitRace, "player") or "?", try(UnitClass, "player") or "?"))
  add("")

  add("== EQUIPPED GEAR ==")
  local current, gearDefense = {}, 0
  for _, s in ipairs(SLOTS) do
    local label, id = s[1], s[2]
    local link = try(GX.invLink, "player", id)
    local nm = itemName(link)
    current[label] = nm
    local ilvl = itemLevel(link)
    add(string.format("%s: %s%s", label, nm, ilvl and (" (ilvl " .. ilvl .. ")") or ""))
    if link then
      local tl = tooltipLines(id)
      gearDefense = gearDefense + defenseFromTooltip(tl)
      for _, t in ipairs(tl) do add("    " .. t) end
    end
  end
  add("")

  add("== STATS ==")
  local def, how = getDefense()
  if def then
    add(string.format("Defense skill: %d (read via %s)", def, how))
  else
    add("Defense skill: could not read")
  end
  add(string.format("Defense from gear tooltips: +%d", gearDefense))
  add(string.format("Estimated Defense (level x5 + gear): %d", (level or 0) * 5 + gearDefense))
  add("Armor: " .. tostring(select(2, try(UnitArmor, "player")) or "n/a"))
  add("Stamina: " .. tostring(select(2, try(UnitStat, "player", 3)) or "n/a"))
  add("Dodge: " .. pct(try(GetDodgeChance)))
  add("Parry: " .. pct(try(GetParryChance)))
  add("Block: " .. pct(try(GetBlockChance)))
  add("Spell power (Holy): " .. tostring(try(GetSpellBonusDamage, 2) or "n/a"))
  add("Melee hit bonus: " .. pct(try(GetHitModifier)))
  add("Spell hit bonus: " .. pct(try(GetSpellHitModifier)))
  add("Max health: " .. tostring(try(UnitHealthMax, "player") or "n/a"))
  add("Combat ratings (nonzero):")
  ratingsReport(add)
  add("")

  add("== STAT BREAKDOWN (1: what you wear now; 2: with your target gear and selected enchants) ==")
  local okP, projLines = pcall(GX.projectionLines)
  if okP and projLines then
    for _, ln in ipairs(projLines) do add(ln) end
  else
    add("Could not build the breakdown: " .. tostring(projLines))
  end
  add("")
  add("== TALENTS ==")
  local numTabs = try(GetNumTalentTabs)
  local okT, usedTraits = pcall(traitsTalents, add)
  if okT and usedTraits then
    -- talents were added by traitsTalents
  elseif numTabs and numTabs > 0 then
    for t = 1, numTabs do
      local tabName, _, points = try(GetTalentTabInfo, t)
      add(string.format("%s: %s points", tabName or ("Tab " .. t), tostring(points or "?")))
      for i = 1, (try(GetNumTalents, t) or 0) do
        local tName, _, _, _, rank, maxRank = try(GetTalentInfo, t, i)
        if tName and rank and rank > 0 then
          add(string.format("  %s %d/%d", tName, rank, maxRank or rank))
        end
      end
    end
  else
    add("Could not read talents. Run /hunterdebug and paste the output.")
  end
  add("")

  HunterHelperCharDB = HunterHelperCharDB or {}
  local prev = HunterHelperCharDB.last
  add("== RECENT GEAR AND TALENT CHANGES (auto-tracked) ==")
  local lg = HunterHelperCharDB and HunterHelperCharDB.log
  if lg and #lg > 0 then
    for i = math.max(1, #lg - 9), #lg do add(lg[i]) end
  else
    add("None recorded yet.")
  end
  add("")
  add("== CHANGED SINCE LAST EXPORT ==")
  if prev then
    local any = false
    for _, s in ipairs(SLOTS) do
      local label = s[1]
      if prev[label] ~= current[label] then
        add(string.format("%s: %s -> %s", label, prev[label] or "(none)", current[label]))
        any = true
      end
    end
    if not any then add("No gear changes.") end
  else
    add("First export, nothing to compare yet.")
  end
  HunterHelperCharDB.last = current

  return table.concat(lines, "\n")
end

local function buildDebug()
  local names = {
    "UnitDefenseSkill", "UnitDefense", "GetCombatRating", "GetNumSkillLines", "GetSkillLineInfo",
    "GetNumTalentTabs", "GetTalentTabInfo", "GetNumTalents", "GetTalentInfo",
    "GetDodgeChance", "GetParryChance", "GetBlockChance", "GetHitModifier",
    "GetSpellHitModifier", "GetSpellBonusDamage", "GetDetailedItemLevelInfo",
    "GetNumTalentGroups", "GetActiveTalentGroup", "GetSpecialization",
  }
  local out = {}
  for _, n in ipairs(names) do out[#out + 1] = n .. ": " .. type(_G[n]) end
  for _, n in ipairs({"C_Item", "C_Talent", "C_ClassTalents", "C_SpecializationInfo", "C_Traits"}) do
    out[#out + 1] = n .. ": " .. type(_G[n])
  end
  out[#out + 1] = ""
  out[#out + 1] = "C_ClassTalents: " .. keysOf(C_ClassTalents)
  out[#out + 1] = "C_Traits: " .. keysOf(C_Traits)
  out[#out + 1] = "C_SpecializationInfo: " .. keysOf(C_SpecializationInfo)
  out[#out + 1] = ""
  out[#out + 1] = "Combat ratings (nonzero):"
  ratingsReport(function(line) out[#out + 1] = line end)
  out[#out + 1] = ""
  local _, _, _, toc = try(GetBuildInfo)
  out[#out + 1] = "Interface version: " .. tostring(toc)
  local found = {}
  for k, v in pairs(_G) do
    if type(k) == "string" and type(v) == "function" and k:lower():find("talent") then
      found[#found + 1] = k
    end
  end
  table.sort(found)
  out[#out + 1] = ""
  out[#out + 1] = "Global functions containing 'talent':"
  out[#out + 1] = table.concat(found, ", ")
  pcall(GX.talentDump, out)
  return table.concat(out, "\n")
end

----------------------------------------------------------------
-- v2.0: comparison window (equipped vs target) + report/copy pane
----------------------------------------------------------------
local KEYS = {
  Head = "head", Neck = "neck", Shoulder = "shoulder", Back = "back", Chest = "chest",
  Wrist = "wrist", Hands = "hands", Waist = "waist", Legs = "legs", Feet = "feet",
  ["Ring 1"] = "ring1", ["Ring 2"] = "ring2", ["Trinket 1"] = "trinket1",
  ["Trinket 2"] = "trinket2", ["Main Hand"] = "main", ["Off Hand"] = "off",
  ["Ranged"] = "ranged", ["Quiver"] = "quiver",
}

local LISTKEY = { ["Ring 1"] = "ring", ["Ring 2"] = "ring", ["Trinket 1"] = "trinket", ["Trinket 2"] = "trinket" }
local function optionsFor(label)
  local lists = (DATA.lists and DATA.lists[spec]) or {}
  local out = {}
  local rf = DB().raidFilter or "all"
  for _, o in ipairs(lists[LISTKEY[label] or KEYS[label]] or {}) do
    local ok = rf == "all" or (rf == "none" and not o.raid) or (rf == "only" and o.raid)
    if ok and #out < 10 then out[#out + 1] = o end
  end
  return out
end
local function sizeOf(o)
  if o.size then return o.size end
  local rs = DATA.raidSizes
  if rs then return rs[o.boss or ""] or rs[o.raidName or ""] end
end
-- Stratholme has two entrances with different loot: data entries carry side = "Live" or "Undead"
GX.SIDE = { Live = "Main Gate (Live side)", Undead = "Service Entrance (Undead side)" }
function GX.srcText(o)
  local s = o.src or ""
  local i, j = s:find("Stratholme", 1, true)
  if not i then return s end
  local boss = (s:sub(1, i - 1) .. s:sub(j + 1)):gsub("^[%s,]+", ""):gsub("[%s,]+$", "")
  local sd = o.side and GX.SIDE[o.side] or "entrance not confirmed"
  if boss == "bosses" then boss = "" end
  return "Stratholme - " .. sd .. (boss ~= "" and (" - " .. boss) or "")
end
local function optSrc(o)
  if o.raid then
    local sz = sizeOf(o)
    return "RAID" .. (sz and (" " .. sz .. "-man") or "") .. ": " .. (o.boss or "?") .. ", " .. (o.raidName or "?")
  end
  return GX.srcText(o)
end
local ENCH_DATA = HunterHelperEnchants or {}
local ENCH_KEY = { Head = "head", Neck = "neck", Shoulder = "shoulder", Back = "back", Chest = "chest", Wrist = "wrist",
  Hands = "hands", Legs = "legs", Feet = "feet", ["Main Hand"] = "main", ["Off Hand"] = "off" }
local function enchantList(label)
  local t = ENCH_DATA[spec]
  local l = t and ENCH_KEY[label] and t[ENCH_KEY[label]]
  local out = {}
  for i, e in ipairs(l or {}) do if i <= 4 then out[#out + 1] = e end end
  return out
end
local function chosenEnchantName(label)
  local db = DB()
  return db.specEnchants and db.specEnchants[spec] and db.specEnchants[spec][label]
end
local function findEnchant(label, name)
  for _, e in ipairs(enchantList(label)) do if e.name == name then return e end end
end
local enchantStats -- assigned later (needs the tooltip reader)
local PARTNER_OF = { ["Ring 1"] = "Ring 2", ["Ring 2"] = "Ring 1", ["Trinket 1"] = "Trinket 2", ["Trinket 2"] = "Trinket 1" }
-- the second ring/trinket slot ignores a target that is already chosen for the first one
local function effectiveTarget(label, targets)
  local tid = targets[label]
  if tid and (label == "Ring 2" or label == "Trinket 2") and targets[PARTNER_OF[label]] == tid then return nil end
  return tid
end
local function findOpt(label, id)
  local lists = (DATA.lists and DATA.lists[spec]) or {}
  for _, o in ipairs(lists[LISTKEY[label] or KEYS[label]] or {}) do
    if o.id == id then return o end
  end
end
local KEYSTATS = {
  bm = { "Agility", "Attack Power", "Ranged Attack Power", "Crit %", "Hit %", "Haste %", "Ranged Speed %", "Intellect", "Stamina", "Armor" },
  mm = { "Agility", "Attack Power", "Ranged Attack Power", "Crit %", "Hit %", "Haste %", "Ranged Speed %", "Intellect", "Stamina", "Armor" },
  sv = { "Agility", "Attack Power", "Ranged Attack Power", "Crit %", "Hit %", "Haste %", "Ranged Speed %", "Intellect", "Stamina", "Armor" },
}
local function hintFor(label)
  local partner = PARTNER_OF[label]
  local taken = partner and getTargets()[partner]
  -- the second ring/trinket slot must not suggest what the first slot already suggests
  if not taken and partner and (label == "Ring 2" or label == "Trinket 2") then
    local po = optionsFor(partner)
    if po and po[1] then taken = po[1].id end
  end
  for _, o in ipairs(optionsFor(label)) do
    if o.id ~= taken then return o.name end
  end
end
local SLOT_ICON = {
  Head = "Head", Neck = "Neck", Shoulder = "Shoulder", Back = "Chest", Chest = "Chest", Wrist = "Wrists",
  Hands = "Hands", Waist = "Waist", Legs = "Legs", Feet = "Feet", ["Ring 1"] = "Finger", ["Ring 2"] = "Finger",
  ["Trinket 1"] = "Trinket", ["Trinket 2"] = "Trinket", ["Main Hand"] = "MainHand", ["Off Hand"] = "SecondaryHand",
  ["Ranged"] = "Ranged", Quiver = "Ammo",
}
local function slotIcon(label) return "Interface\\PaperDoll\\UI-PaperDoll-Slot-" .. (SLOT_ICON[label] or "Head") end
local QCOL = { [0] = "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee", "ff8000", "e6cc80" }
local function qhex(q) return QCOL[q or 1] or "ffffff" end
local ENCH_SLOTS = { Head = true, Shoulder = true, Back = true, Chest = true, Wrist = true, Hands = true,
  Legs = true, Feet = true, ["Main Hand"] = true }
local KIT_SLOTS = { Chest = true, Legs = true, Feet = true, Hands = true }
-- rough stat weights for the "best next upgrade" ranking
local WEIGHTS = {
  bm = { Agility = 2.2, Strength = 0.5, Stamina = 0.25, Intellect = 0.15, ["Crit %"] = 18, ["Hit %"] = 25, ["Attack Power"] = 1, ["Ranged Attack Power"] = 1, Armor = 0.02, ["Haste %"] = 10, ["Ranged Speed %"] = 10 },
  mm = { Agility = 2.2, Strength = 0.5, Stamina = 0.25, Intellect = 0.15, ["Crit %"] = 18, ["Hit %"] = 25, ["Attack Power"] = 1, ["Ranged Attack Power"] = 1, Armor = 0.02, ["Haste %"] = 10, ["Ranged Speed %"] = 10 },
  sv = { Agility = 2.2, Strength = 0.5, Stamina = 0.25, Intellect = 0.15, ["Crit %"] = 18, ["Hit %"] = 25, ["Attack Power"] = 1, ["Ranged Attack Power"] = 1, Armor = 0.02, ["Haste %"] = 10, ["Ranged Speed %"] = 10 },
}

local SLOT_BY_KEY = {}
for _, sl in ipairs(SLOTS) do SLOT_BY_KEY[KEYS[sl[1]]] = sl end

local ROW_H = 118

local function ensureScanner()
  if scanner then return end
  local ok, tip = pcall(CreateFrame, "GameTooltip", "HunterHelperScanner", nil, "GameTooltipTemplate")
  if ok then scanner = tip end
end

local function scanLines(setter)
  local out = {}
  ensureScanner()
  if not scanner then return out end
  pcall(function()
    scanner:SetOwner(UIParent, "ANCHOR_NONE")
    scanner:ClearLines()
    setter(scanner)
    for i = 2, scanner:NumLines() do
      local fs = _G["HunterHelperScannerTextLeft" .. i]
      local t = fs and fs:GetText()
      if t and (t:find("^%+") or t:find("^Equip:") or t:find("^Use:") or t:find("^Chance")
          or t:find(" Armor$") or t:find(" Block$")) then
        out[#out + 1] = t
      end
    end
  end)
  return out
end

-- Tooltip scans are the slow part of a redraw, so keep each result for a short while.
local lineCache, LINE_TTL = {}, 30
local function now() return (GetTime and GetTime()) or 0 end
local function cachedLines(key, setter)
  local c = lineCache[key]
  if c and now() - c.at < LINE_TTL then return c.lines end
  local lines = scanLines(setter)
  if #lines > 0 then lineCache[key] = { lines = lines, at = now() } end
  return lines
end
local function slotLines(invID)
  local link = GX.invLink("player", invID)
  if not link then return {} end
  return cachedLines("slot" .. invID .. link, function(t) t:SetInventoryItem("player", GX.realInv(invID)) end)
end
local function itemLines(id) return cachedLines("item" .. id, function(t) t:SetHyperlink("item:" .. id) end) end

local function itemInfo(idOrLink)
  local f = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  return try(f, idOrLink)
end

local function instantIcon(id)
  local f = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  local _, _, _, _, icon = try(f, id)
  return icon
end

local function requestLoad(id)
  if C_Item and C_Item.RequestLoadItemDataByID then try(C_Item.RequestLoadItemDataByID, id) end
end

local function scanBags(bags, into)
  local getN = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
  local getID = (C_Container and C_Container.GetContainerItemID) or GetContainerItemID
  if type(getN) ~= "function" or type(getID) ~= "function" then return end
  for _, b in ipairs(bags) do
    local n = try(getN, b) or 0
    for sl = 1, n do
      local id = try(getID, b, sl)
      if id then into[id] = true end
    end
  end
end
local bagCache -- cleared whenever your bags change
local function bagItems()
  if bagCache then return bagCache end
  local found = {}
  scanBags({ 0, 1, 2, 3, 4 }, found)
  if next(found) then bagCache = found end
  return found
end
local function ownedWhere(id)
  if bagItems()[id] then return "in your bags" end
  local bank = DB().bank
  if bank and bank[id] then return "in your bank" end
end
local function saveBank()
  local into = {}
  scanBags({ -1, 5, 6, 7, 8, 9, 10, 11 }, into)
  DB().bank = into
end

local function fmt(n)
  if math.floor(n) == n then return tostring(n) end
  return string.format("%.1f", n)
end

local function addStat(t, name, n)
  n = tonumber(n)
  if not n then return end
  name = name:gsub("%s+$", "")
  if name:find("^Defense") then name = "Defense" end
  t[name] = (t[name] or 0) + n
end

local function parseLine(st, l)
  local n, name = l:match("^%+(%d+) ([%a ]+)$")
  if n then
    if name == "Armor" then name = "Bonus Armor" end
    addStat(st, name, n)
    return
  end
  n = l:match("^(%d+) Armor$")
  if n then addStat(st, "Armor", n) return end
  local nm, v = l:match("Increased (%a+) %+(%d+)")
  if nm then addStat(st, nm, v) return end
  local n2, nm2 = l:match("^Equip: %+(%d+) ([%a ]+)%.?$")
  if n2 then addStat(st, nm2, n2) return end
  local sc = l:match("critical strike with spells by ([%d%.]+)%%")
  if sc then addStat(st, "Spell Crit %", sc) return end
  local sh = l:match("hit with spells by ([%d%.]+)%%")
  if sh then addStat(st, "Spell Hit %", sh) return end
  local blk = l:match("^(%d+) Block$")
  if blk then addStat(st, "Shield Block", blk) return end
  local hp, dp = l:match("healing done by up to (%d+) and damage done by up to (%d+)")
  if hp then
    addStat(st, "Healing Power", hp)
    addStat(st, "Spell Damage", dp)
    return
  end
  v = l:match("ranged attack speed by ([%d%.]+)%%")
  if v then addStat(st, "Ranged Speed %", v) return end
  v = l:match("critical strike by ([%d%.]+)%%")
  if v then addStat(st, "Crit %", v) return end
  local what, pv = l:match("chance to (%a+)[^%d]-by ([%d%.]+)%%")
  if what then
    local w = what:lower()
    if w == "hit" or w == "dodge" or w == "parry" or w == "block" then
      addStat(st, w:sub(1, 1):upper() .. w:sub(2) .. " %", pv)
    end
    return
  end
  v = l:match("block value of your shield by (%d+)")
  if v then addStat(st, "Block Value", v) return end
  v = l:match("Restores (%d+) health per 5 sec")
  if v then addStat(st, "Health per 5s", v) return end
  v = l:match("Restores (%d+) mana per 5 sec")
  if v then addStat(st, "Mana per 5s", v) return end
  v = l:match("by up to (%d+)")
  if v and (l:find("healing") or l:find("spell")) then addStat(st, "Spell Power", v) return end
end

local function statSig(st)
  local n, sum = 0, 0
  for _, v in pairs(st) do n = n + 1; sum = sum + v end
  return n .. ":" .. sum
end

-- Returns numeric stats, plus a list of Equip/Use/Chance effect lines that are not plain stats.
local function parseStats(lines)
  local st, fx = {}, {}
  for _, l in ipairs(lines) do
    local before = statSig(st)
    pcall(parseLine, st, l)
    if statSig(st) == before and (l:find("^Equip:") or l:find("^Use:") or l:find("^Chance")) then
      fx[#fx + 1] = l
    end
  end
  return st, fx
end

local function sortedKeys(t)
  local k = {}
  for name in pairs(t) do k[#k + 1] = name end
  table.sort(k)
  return k
end

local function pctName(k)
  local base = k:match("^(.-) %%$")
  return base
end
local function statText(n, k)
  local base = pctName(k)
  if base then return "+" .. fmt(n) .. "% " .. base end
  return "+" .. fmt(n) .. " " .. k
end

local function statBlock(st, fx)
  local out = {}
  local base, bonus = st["Armor"], st["Bonus Armor"]
  if base then out[#out + 1] = fmt(base) .. " Armor" end
  if bonus then out[#out + 1] = "|cffffd100+" .. fmt(bonus) .. " Armor (kit/enchant)|r" end
  if base and bonus then
    out[#out + 1] = "|cffffffff= " .. fmt(base + bonus) .. " total Armor|r"
  end
  local wts = WEIGHTS[spec] or {}
  for _, k in ipairs(sortedKeys(st)) do
    if k ~= "Armor" and k ~= "Bonus Armor" then
      out[#out + 1] = statText(st[k], k)
    end
  end
  for _, e in ipairs(fx or {}) do out[#out + 1] = "|cff00ff00" .. e .. "|r" end
  return table.concat(out, "\n")
end

local function coloredDelta(d, k)
  local color = d > 0 and "|cff00ff00" or "|cffff4040"
  local base = pctName(k)
  if base then
    return string.format("%s%s%s%% %s %s|r", color, d > 0 and "+" or "", fmt(d), base, d > 0 and "^" or "v")
  end
  return string.format("%s%s%s %s %s|r", color, d > 0 and "+" or "", fmt(d), k, d > 0 and "^" or "v")
end

local function diffLines(cur, tgt, totals)
  local seen, names = {}, {}
  for k in pairs(cur) do if not seen[k] then seen[k] = true; names[#names + 1] = k end end
  for k in pairs(tgt) do if not seen[k] then seen[k] = true; names[#names + 1] = k end end
  table.sort(names)
  local lines = {}
  for _, k in ipairs(names) do
    local d = (tgt[k] or 0) - (cur[k] or 0)
    if d ~= 0 and k ~= "Bonus Armor" then
      lines[#lines + 1] = coloredDelta(d, k)
      totals[k] = (totals[k] or 0) + d
    end
  end
  return lines
end

local function setColor(tex, r, g, b, a)
  if tex.SetColorTexture then tex:SetColorTexture(r, g, b, a) else tex:SetTexture(r, g, b, a) end
end

local function flatButton(parent, w, h, text, small)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w, h)
  -- depth: dark outline, body, light top edge, dark bottom edge, soft sheen on the upper half
  b.edge = b:CreateTexture(nil, "BACKGROUND", nil, -2)
  b.edge:SetAllPoints()
  setColor(b.edge, 0, 0, 0, 0.9)
  b.bg = b:CreateTexture(nil, "BACKGROUND", nil, -1)
  b.bg:SetPoint("TOPLEFT", 1, -1)
  b.bg:SetPoint("BOTTOMRIGHT", -1, 1)
  b.sheen = b:CreateTexture(nil, "BORDER")
  b.sheen:SetPoint("TOPLEFT", 1, -1)
  b.sheen:SetPoint("TOPRIGHT", -1, -1)
  b.sheen:SetHeight(math.max(4, math.floor(h / 2)))
  b.hi = b:CreateTexture(nil, "ARTWORK")
  b.hi:SetPoint("TOPLEFT", 1, -1)
  b.hi:SetPoint("TOPRIGHT", -1, -1)
  b.hi:SetHeight(1)
  b.lo = b:CreateTexture(nil, "ARTWORK")
  b.lo:SetPoint("BOTTOMLEFT", 1, 1)
  b.lo:SetPoint("BOTTOMRIGHT", -1, 1)
  b.lo:SetHeight(2)
  b.fs = b:CreateFontString(nil, "OVERLAY", small and "GameFontHighlightSmall" or "GameFontHighlight")
  b.fs:SetPoint("CENTER", 0, 0)
  b.base = { 0.058, 0.070, 0.102, 1 }
  b.hover = { 0.100, 0.120, 0.170, 1 }
  b.locked = false
  b.pressed = false
  local function paint(over)
    local c = (b.locked and (b.lockc or { 0.20, 0.22, 0.28, 1 })) or (over and b.hover) or b.base
    setColor(b.bg, c[1], c[2], c[3], c[4])
    if b.pressed and not b.locked then
      setColor(b.hi, 0, 0, 0, 0.35); setColor(b.lo, 1, 1, 1, 0.08); setColor(b.sheen, 0, 0, 0, 0.12)
    elseif b.locked then
      setColor(b.hi, 1, 1, 1, 0.10); setColor(b.lo, 0, 0, 0, 0.10); setColor(b.sheen, 1, 1, 1, 0.03)
    else
      setColor(b.hi, 1, 1, 1, over and 0.30 or 0.20); setColor(b.lo, 0, 0, 0, 0.45); setColor(b.sheen, 1, 1, 1, over and 0.11 or 0.08)
    end
  end
  b.paint = paint
  b.SetText = function(self, t) self.fs:SetText(t or "") end
  b.GetText = function(self) return self.fs:GetText() end
  b.LockHighlight = function(self) self.locked = true; paint(false) end
  b.UnlockHighlight = function(self) self.locked = false; paint(false) end
  b:SetScript("OnEnter", function() paint(true) end)
  b:SetScript("OnLeave", function() b.pressed = false; b.fs:SetPoint("CENTER", 0, 0); paint(false) end)
  b:SetScript("OnMouseDown", function() b.pressed = true; b.fs:SetPoint("CENTER", 0, -1); paint(true) end)
  b:SetScript("OnMouseUp", function() b.pressed = false; b.fs:SetPoint("CENTER", 0, 0); paint(true) end)
  paint(false)
  if text then b:SetText(text) end
  return b
end


local frame, content, rows, cmpScroll, repScroll, editBox, summary, copyBtn, summaryCells, upText, warnText, bagText
local showingReport = false
local refresh
local CV = {}  -- changes view (kept in a table: the file is near Lua's 200-local limit)
local ui = { sections = {}, cols = {} } -- extra widgets of the window
GX.ui = ui -- available before the window is first opened (the quest reward warning needs ui.warn)
do
  -- shift-click linking that works whether or not the game exposes ChatEdit_InsertLink
  local function insertLink(link)
    if not link then return false end
    if ChatFrameUtil and ChatFrameUtil.InsertLink then
      local ok, res = pcall(ChatFrameUtil.InsertLink, link)
      if ok and res then return true end
    end
    if ChatEdit_InsertLink then
      local ok, res = pcall(ChatEdit_InsertLink, link)
      if ok and res then return true end
    end
    local eb = (ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow())
      or (ChatFrameUtil and ChatFrameUtil.GetActiveWindow and ChatFrameUtil.GetActiveWindow())
    if not eb then
      if ChatFrame_OpenChat then pcall(ChatFrame_OpenChat, "", DEFAULT_CHAT_FRAME) end
      eb = (ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()) or (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox) or ChatFrame1EditBox
    end
    if eb and eb.Insert then
      pcall(function() if not eb:IsShown() then eb:Show() end eb:SetFocus() end)
      return pcall(eb.Insert, eb, link)
    end
    return false
  end
  GX.insertLink = insertLink
  GX.shiftDown = function() return (IsShiftKeyDown and IsShiftKeyDown()) or (IsModifiedClick and IsModifiedClick("CHATLINK")) or false end
end
-- Gear view order, grouped (numbers are positions in SLOTS)
local GROUPS = {
  { "ARMOR", { 1, 3, 4, 5, 6, 7, 8, 9, 10 } },
  { "JEWELRY AND TRINKETS", { 2, 11, 12, 13, 14 } },
  { "WEAPONS AND LIBRAM", { 15, 16, 17, 18 } },
}
local GOLD, MUTED = "|cffffd100", "|cff8b90a0"

local menu, catcher
local function closeMenu()
  if menu then menu:Hide() end
  if catcher then catcher:Hide() end
end

local function chooseTarget(label, id)
  local partner = PARTNER_OF[label]
  if id and partner and getTargets()[partner] == id then
    print("|cffffa500Fatchy's Gear & Class Helper:|r that item is already your " .. partner .. " target. You can only wear one, so pick a different item.")
    closeMenu()
    return
  end
  getTargets()[label] = id
  if id then requestLoad(id) end
  closeMenu()
  refresh()
end

local function buildMenu()
  catcher = CreateFrame("Button", nil, UIParent)
  catcher:SetAllPoints(UIParent)
  catcher:SetFrameStrata("FULLSCREEN")
  catcher:SetScript("OnClick", closeMenu)
  catcher:Hide()

  menu = CreateFrame("Frame", "HunterHelperMenu", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  menu:SetFrameStrata("FULLSCREEN_DIALOG")
  menu:SetSize(434, 200)
  menu:EnableMouse(true)
  if menu.SetClampedToScreen then menu:SetClampedToScreen(true) end
  if menu.SetBackdrop then
    menu:SetBackdrop({
      bgFile = "Interface\\Buttons\\WHITE8X8",
      edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      tile = true, tileSize = 16, edgeSize = 14,
      insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
  end
  if menu.SetBackdropColor then menu:SetBackdropColor(0.024, 0.027, 0.038, 1) end
  if menu.SetBackdropBorderColor then menu:SetBackdropBorderColor(0.62, 0.52, 0.18, 1) end
  menu:SetScript("OnHide", function() if catcher then catcher:Hide() end end)

  local function text(parent, template, size)
    local fs = parent:CreateFontString(nil, "OVERLAY", template)
    if size then pcall(function() fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", size, "") end) end
    fs:SetJustifyH("LEFT")
    if fs.SetWordWrap then fs:SetWordWrap(false) end
    return fs
  end
  local function rule(r, g, b)
    local line = menu:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    setColor(line, r, g, b, 1)
    return line
  end
  menu.title = text(menu, "GameFontNormal", 13)
  menu.title:SetPoint("TOPLEFT", 14, -11)
  menu.note = text(menu, "GameFontHighlightSmall")
  menu.note:SetPoint("TOPRIGHT", -14, -13)
  menu.topRule = rule(0.62, 0.52, 0.18)
  menu.footRule = rule(0.25, 0.27, 0.34)

  local function button(h)
    local b = CreateFrame("Button", nil, menu)
    b:SetSize(420, h)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    setColor(b.hl, 1, 1, 1, 0.10)
    return b
  end
  menu.items = {}
  for i = 1, 10 do
    local b = button(38)
    b.bar = b:CreateTexture(nil, "ARTWORK")
    b.bar:SetPoint("TOPLEFT", 0, 0)
    b.bar:SetPoint("BOTTOMLEFT", 0, 0)
    b.bar:SetWidth(3)
    setColor(b.bar, 0.2, 0.9, 0.3, 1)
    b.rank = text(b, "GameFontNormalLarge")
    b.rank:SetPoint("LEFT", 10, 0)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(28, 28)
    b.name = text(b, "GameFontHighlight", 12)
    b.sub = text(b, "GameFontHighlightSmall", 10)
    b.tags = text(b, "GameFontHighlightSmall", 10)
    b.tags:SetPoint("TOPRIGHT", -8, -6)
    menu.items[i] = b
  end
  menu.foot = {}
  for i = 1, 2 do
    local b = button(22)
    b.text = text(b, "GameFontHighlightSmall")
    b.text:SetPoint("LEFT", 10, 0)
    menu.foot[i] = b
  end
  menu:Hide()
  tinsert(UISpecialFrames, "HunterHelperMenu")
end

-- Draws both dropdowns. rows: { rank, icon, name, sub, tags, picked, click }; foot: { text, click }
function ui.showMenu(anchor, title, note, rows, foot)
  menu.title:SetText(title)
  menu.note:SetText(MUTED .. note .. "|r")
  local function width(fs)
    local w = fs.GetStringWidth and fs:GetStringWidth()
    return type(w) == "number" and w or 0
  end
  local wide = 420
  for i = 1, 10 do
    local b, d = menu.items[i], rows[i]
    if d then
      local x = d.rank and 44 or 10
      b.rank:SetText(d.rank and ((d.rank == 1 and "|cffffd100" or "|cffc8c8d0") .. "#" .. d.rank .. "|r") or "")
      b.icon:ClearAllPoints(); b.icon:SetPoint("LEFT", x, 0)
      b.icon:SetTexture(d.icon)
      b.name:ClearAllPoints(); b.name:SetPoint("TOPLEFT", x + 36, -5)
      b.name:SetText(d.name)
      b.sub:ClearAllPoints(); b.sub:SetPoint("TOPLEFT", x + 36, -22)
      b.sub:SetText("|cff8b90a0" .. d.sub .. "|r")
      b.tags:SetText(d.tags or "")
      if d.picked then
        setColor(b.bg, 0.10, 0.22, 0.13, 1); b.bar:Show()
      else
        local shade = (i % 2 == 0) and 0.115 or 0.09
        setColor(b.bg, shade, shade + 0.005, shade + 0.035, 1); b.bar:Hide()
      end
      b:SetScript("OnClick", d.click)
      wide = math.max(wide, math.ceil(x + 36 + math.max(width(b.name) + width(b.tags) + 24, width(b.sub) + 12)))
      b:Show()
    else
      b:Hide()
    end
  end
  menu:SetWidth(wide + 14)
  menu.topRule:ClearAllPoints()
  menu.topRule:SetPoint("TOPLEFT", 7, -31); menu.topRule:SetPoint("TOPRIGHT", -7, -31)
  local y = -36
  for i = 1, #rows do
    local b = menu.items[i]
    b:SetWidth(wide); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 7, y)
    y = y - 39
  end
  menu.footRule:ClearAllPoints()
  menu.footRule:SetPoint("TOPLEFT", 7, y - 3); menu.footRule:SetPoint("TOPRIGHT", -7, y - 3)
  y = y - 7
  for i = 1, 2 do
    local b, d = menu.foot[i], foot[i]
    if d then
      b:SetWidth(wide); b:ClearAllPoints(); b:SetPoint("TOPLEFT", 7, y)
      setColor(b.bg, 0.024, 0.027, 0.038, 1)
      b.text:SetText(d.text)
      b:SetScript("OnClick", d.click)
      b:Show()
      y = y - 22
    else
      b:Hide()
    end
  end
  menu:SetHeight(-y + 7)
  menu:ClearAllPoints()
  menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
  catcher:Show()
  menu:Show()
end

-- "Add your own item" popup: shift-click an item or type an item ID.
local customFrame, customEdit
local saveSetNamed
local function submitCustom()
  local label = customFrame and customFrame.label
  if not label then return end
  local txt = customEdit:GetText() or ""
  if customFrame.mode == "setname" then
    local nm = txt:gsub("^%s+", ""):gsub("%s+$", "")
    if nm == "" then customFrame.msg:SetText("|cffff6060Type a name for the set.|r") return end
    customFrame:Hide()
    saveSetNamed(nm, customFrame.kind)
    return
  end
  local id = tonumber(txt:match("item:(%d+)")) or tonumber(txt:match("^%s*(%d+)%s*$"))
  if not id then
    customFrame.msg:SetText("|cffff6060Shift-click an item, or type its item ID.|r")
    return
  end
  customFrame:Hide()
  chooseTarget(label, id)
end

local function buildCustom()
  customFrame = CreateFrame("Frame", "HunterHelperCustom", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  customFrame:SetSize(400, 150)
  customFrame:SetPoint("CENTER")
  customFrame:SetFrameStrata("FULLSCREEN_DIALOG")
  customFrame:EnableMouse(true)
  if customFrame.SetBackdrop then
    customFrame:SetBackdrop({
      bgFile = "Interface\\Buttons\\WHITE8X8",
      edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      tile = true, tileSize = 16, edgeSize = 14,
      insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    if customFrame.SetBackdropColor then customFrame:SetBackdropColor(0.035, 0.035, 0.045, 1) end
    if customFrame.SetBackdropBorderColor then customFrame:SetBackdropBorderColor(0.5, 0.5, 0.55, 1) end
  end
  customFrame.title = customFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  customFrame.title:SetPoint("TOP", 0, -14)
  local help = customFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  help:SetPoint("TOP", 0, -38)
  customFrame.help = help
  customEdit = CreateFrame("EditBox", "HunterHelperCustomEdit", customFrame, "InputBoxTemplate")
  customEdit:SetSize(340, 22)
  customEdit:SetPoint("TOP", 0, -62)
  customEdit:SetAutoFocus(false)
  customEdit:SetScript("OnEnterPressed", submitCustom)
  customEdit:SetScript("OnEscapePressed", function() customFrame:Hide() end)
  customFrame.msg = customFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  customFrame.msg:SetPoint("TOP", 0, -92)
  local ok = CreateFrame("Button", nil, customFrame, "UIPanelButtonTemplate")
  ok:SetSize(90, 22)
  ok:SetPoint("BOTTOMRIGHT", customFrame, "BOTTOM", -6, 12)
  ok:SetText("Set item")
  ok:SetScript("OnClick", submitCustom)
  local cancel = CreateFrame("Button", nil, customFrame, "UIPanelButtonTemplate")
  cancel:SetSize(90, 22)
  cancel:SetPoint("BOTTOMLEFT", customFrame, "BOTTOM", 6, 12)
  cancel:SetText("Cancel")
  cancel:SetScript("OnClick", function() customFrame:Hide() end)
  customFrame:Hide()
  tinsert(UISpecialFrames, "HunterHelperCustom")

  -- let shift-clicked item links land in our box
  local function onInsert(link)
    if customEdit and customEdit:IsVisible() and customEdit:HasFocus() and type(link) == "string" then
      customEdit:SetText(link)
    end
  end
  if hooksecurefunc then
    if ChatFrameUtil and ChatFrameUtil.InsertLink then
      pcall(hooksecurefunc, ChatFrameUtil, "InsertLink", onInsert)
    end
    if ChatEdit_InsertLink then pcall(hooksecurefunc, "ChatEdit_InsertLink", onInsert) end
  end
end

local function openCustom(label)
  closeMenu()
  if not customFrame then buildCustom() end
  customFrame.label = label
  customFrame.mode = "item"
  customFrame.help:SetText("Shift-click an item (with this box selected), or type an item ID, then press Enter.")
  customFrame.title:SetText("Your own item: " .. label)
  customFrame.msg:SetText("")
  customEdit:SetText("")
  customFrame:Show()
  customEdit:SetFocus()
end

local function openSetName(kind)
  closeMenu()
  if not customFrame then buildCustom() end
  customFrame.label = "set"
  customFrame.mode = "setname"
  customFrame.kind = kind
  customFrame.help:SetText("Type a name for this set, then press Enter.")
  customFrame.title:SetText((kind == "equipped" and "Save equipped gear as a set (" or "Save current targets as a set (") .. SPECS[spec] .. ")")
  customFrame.msg:SetText("")
  customEdit:SetText("")
  customFrame:Show()
  customEdit:SetFocus()
end

local ENCH_NAMES = {
  stamina = "Stamina", agility = "Agility", strength = "Strength", intellect = "Intellect", spirit = "Spirit",
  ["spell power"] = "Spell Power", spellpower = "Spell Power", ["healing power"] = "Healing Power",
  ["spell damage"] = "Spell Damage", ["attack power"] = "Attack Power", armor = "Bonus Armor", defense = "Defense", ["defense skill"] = "Defense",
}
local ENCH_PCT = { dodge = "Dodge %", parry = "Parry %", block = "Block %", crit = "Crit %", hit = "Hit %", haste = "Haste %" }
local function descOf(spellID)
  local d
  if C_Spell and C_Spell.GetSpellDescription then d = try(C_Spell.GetSpellDescription, spellID) end
  if (type(d) ~= "string" or d == "") and GetSpellDescription then d = try(GetSpellDescription, spellID) end
  if type(d) ~= "string" or d == "" then return nil end
  return (d:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

local function parseEnchantLines(lines)
  local st = {}
  local allStat
  local function add(k, v) st[k] = (st[k] or 0) + tonumber(v) end
  for _, l in ipairs(lines) do
    local low = l:lower()
    -- triggered effects ("often ... for 15 sec") are not flat stats
    if not (low:find("often") or low:find("chance on") or low:find("for %d+ sec") or low:find("when ")) then
      local allN = low:match("%+(%d+) all stats") or low:match("(%d+) to all stats") or low:match("all stats by (%d+)")
        or low:match("%+(%d+) to each of the %a+ attributes")
      if allN then allStat = math.max(allStat or 0, tonumber(allN)) end
      local spv = low:match("spell power value by (%d+)") or low:match("add (%d+) to spell power")
        or low:match("add (%d+) spell power") or low:match("damage and healing by up to (%d+)")
      if spv then add("Spell Power", spv) end
      local arv = low:match("armor value by (%d+)") or low:match("(%d+) additional armor")
        or low:match("adds (%d+) armor") or low:match("grants (%d+) armor")
      if arv then add("Bonus Armor", arv) end
      local n, nm = low:match("increases? ([%a ]-) by (%d+)")
      if not (n and ENCH_NAMES[n]) then n, nm = low:match("increased ([%a ]-) by (%d+)") end
      if n and ENCH_NAMES[n] and n ~= "defense" then add(ENCH_NAMES[n], nm) end
      local idf = low:match("increased defense %+?(%d+)") or low:match("increased defense by (%d+)") or low:match("defense by (%d+)")
      if idf then add("Defense", idf) end
      local an, aname = low:match("adds (%d+) (%a+)")
      if not an then an, aname = low:match("add (%d+) to (%a+)") end
      if an and aname ~= "armor" and ENCH_NAMES[aname] then add(ENCH_NAMES[aname], an) end
      local hd = low:match("%+(%d+) to your healing and damage")
      if hd then add("Healing Power", hd); add("Spell Damage", hd) end
      local sd = low:match("add up to (%d+) damage to spells")
      if sd then add("Spell Damage", sd) end
      local holy = low:match("holy damage by up to (%d+)")
      if holy then add("Holy Damage", holy) end
      local res = low:match("(%d+) resistance to all")
      if res then add("All Resistances", res) end
      local crit = low:match("critical strike by (%d+)%%")
      if crit then add("Crit %", crit) end
      local fast = low:match("(%d+)%% faster")
      if fast then add("Haste %", fast) end
      for num, rest in low:gmatch("%+(%d+) ([%a ]+)") do
        local best
        for key in pairs(ENCH_NAMES) do
          if rest:sub(1, #key) == key and (not best or #key > #best) then best = key end
        end
        if best then add(ENCH_NAMES[best], num) end
      end
      for num, name in low:gmatch("%+?(%d+%.?%d*)%% (%a+)") do
        local k = ENCH_PCT[name]
        if k then add(k, num) end
      end
      local pct, what = low:match("(%d+)%% chance to (%a+)")
      if pct and ENCH_PCT[what] then add(ENCH_PCT[what], pct) end
    end
  end
  if allStat then for _, k in ipairs({ "Stamina", "Strength", "Agility", "Intellect", "Spirit" }) do st[k] = (st[k] or 0) + allStat end end
  return st
end
-- the spell description is only trusted when the game agrees the spell ID is this enchant
local function enchantSpellLines(e)
  if not e.spell then return {} end
  local name
  if C_Spell and C_Spell.GetSpellName then name = try(C_Spell.GetSpellName, e.spell) end
  if not name and GetSpellInfo then name = try(GetSpellInfo, e.spell) end
  local d = descOf(e.spell)
  if (not name or not d) and C_Spell and C_Spell.RequestLoadSpellData then pcall(C_Spell.RequestLoadSpellData, e.spell) end
  if name ~= (e.spellName or ("Enchant " .. e.name)) or not d then return {} end
  return { d }
end
local function readEnchantGame(e)
  if e.item then
    local st = parseEnchantLines(itemLines(e.item))
    if next(st) then return st end
  end
  return parseEnchantLines(enchantSpellLines(e))
end
-- returns stats, source ("game" or "web"); nil when there are no flat stats to count
enchantStats = function(e)
  if not e or e.proc then return nil end
  local ok, st = pcall(readEnchantGame, e)
  if ok and next(st) then return st, "game" end
  if e.web then return e.web, "web" end
  return nil
end
local function chosenEnchantStats(label)
  local nm = chosenEnchantName(label)
  if not nm then return nil end
  return (enchantStats(findEnchant(label, nm)))
end
local function statList(st)
  local parts = {}
  for _, k in ipairs(sortedKeys(st)) do parts[#parts + 1] = statText(st[k], k) end
  return table.concat(parts, ", ")
end
-- plain-words description of triggered effects (an entry may also carry its own fx = "...")
GX.PROC_FX = {
  ["Weapon - Crusader"] = "often heals you for 75 to 125 and gives +100 Strength for 15 sec",
  ["Weapon - Fiery"] = "often strikes for 40 extra Fire damage (about 6 procs a minute)",
  ["Thorium Shield Spike"] = "deals 20 to 30 damage to the attacker every time you block",
  ["Weapon - Revelation"] = "when a spell fails to crit, your next non-periodic spell gets +100% crit chance",
  ["Enchant Weapon - Revelation"] = "when a spell fails to crit, your next non-periodic spell gets +100% crit chance",
  ["Enchant Weapon - Insight"] = "on casting a spell, sometimes raises your Spirit by 100% for 10 sec",
}
local function enchantNote(e, st, how)
  if st then return statList(st) .. (how == "game" and ", read from game" or ", web value") end
  if e.proc then
    local fx = e.fx or GX.PROC_FX[e.name]
    return fx and ("triggered effect: " .. fx .. " (not counted as stats)") or "triggered effect, not counted as stats"
  end
  return "stats not readable, not counted"
end
-- short plain-words effect of an enchant or kit (stats, or the triggered effect)
function GX.enchFx(e)
  if not e then return nil end
  local st = enchantStats(e)
  if st then return statList(st) end
  if e.proc then return e.fx or GX.PROC_FX[e.name] or "triggered effect" end
  return nil
end
function GX.kitFor(label)
  for _, e in ipairs(enchantList(label)) do if e.name:find("Kit", 1, true) then return e end end
end
local function chooseEnchant(label, name)
  local db = DB()
  db.specEnchants = db.specEnchants or {}
  db.specEnchants[spec] = db.specEnchants[spec] or {}
  db.specEnchants[spec][label] = name
  closeMenu()
  refresh()
end
local function openEnchantMenu(label, anchor)
  if not menu then buildMenu() end
  if menu:IsShown() and menu.label == "ench:" .. label then closeMenu() return end
  menu.label = "ench:" .. label
  local cur = chosenEnchantName(label)
  local rows = {}
  for _, e in ipairs(enchantList(label)) do
    if e.item and #itemLines(e.item) == 0 then requestLoad(e.item) end
    local st, how = enchantStats(e)
    rows[#rows + 1] = {
      icon = (e.item and instantIcon(e.item)) or "Interface\\Icons\\Trade_Engraving",
      name = "|cffffd100" .. e.name .. "|r",
      sub = enchantNote(e, st, how) .. ((e.src and e.src ~= "") and ("  -  " .. e.src) or ""),
      tags = cur == e.name and "|cff33ff55CHOSEN|r" or "",
      picked = cur == e.name,
      click = function() chooseEnchant(label, e.name) end,
    }
  end
  ui.showMenu(anchor, "Enchantments - " .. label, SPECS[spec], rows,
    { { text = "|cffff8080No enchant|r", click = function() chooseEnchant(label, nil) end } })
end

-- Place in the full list (1 = best), the same number the item tooltip shows
function ui.rankOf(label, id)
  local lists = (DATA.lists and DATA.lists[spec]) or {}
  for i, o in ipairs(lists[LISTKEY[label] or KEYS[label]] or {}) do
    if o.id == id then return i end
  end
end

-- Real item quality from the game, so green stays green and blue stays blue
function ui.quality(id)
  local _, _, q = itemInfo(id)
  if not q and C_Item and C_Item.GetItemQualityByID then q = try(C_Item.GetItemQualityByID, id) end
  if not q then requestLoad(id) end
  return q
end

local function openMenu(label, anchor)
  if not menu then buildMenu() end
  if menu:IsShown() and menu.label == label then closeMenu() return end
  menu.label = label
  local opts = optionsFor(label)
  local cur = getTargets()[label]
  local rows, listed = {}, false
  for i, o in ipairs(opts) do
    local nm = itemInfo(o.id)
    local q = ui.quality(o.id)
    local picked = cur == o.id
    if picked then listed = true end
    local tags = {}
    if picked then tags[#tags + 1] = "|cff33ff55TARGET|r" end
    if o.raid then tags[#tags + 1] = "|cffff8000RAID" .. (sizeOf(o) and (" " .. sizeOf(o)) or "") .. "|r" end
    if ui.tradeable and ui.tradeable(o.id) then tags[#tags + 1] = "|cff00ffffAH|r" end
    local sub = o.raid and ((o.boss or "?") .. "  -  " .. (o.raidName or "?")) or GX.srcText(o)
    if o.guess then sub = sub .. "  -  my pick" end
    if o.sim then sub = sub .. "  -  simulator pick" end
    do
      local DR = _G.FatchysDrops
      local dp, dcl
      if DR then local _b, _z; dp, _b, _z, dcl = DR.best2(nm or o.name) end
      if dp then sub = sub .. "  -  " .. DR.col(dcl) .. DR.fmt(dp) .. " drop" .. DR.tag(dcl) .. "|r"
      else
        local kd = (not o.raid) and GX.srcKind(o.src)
        if kd then sub = sub .. "  -  |cff8b93a7" .. kd .. "|r" end
      end
    end
    local partner = PARTNER_OF[label]
    if partner and getTargets()[partner] == o.id then
      sub = sub .. "  |cffffa500(already your " .. partner .. " target)|r"
    end
    rows[i] = {
      rank = ui.rankOf(label, o.id) or i,
      icon = instantIcon(o.id) or slotIcon(label),
      name = "|cff" .. (q and qhex(q) or "c8c8d0") .. (nm or o.name) .. "|r",
      sub = sub,
      tags = table.concat(tags, "   "),
      picked = picked,
      click = function()
        if GX.shiftDown() then
          local _, link = itemInfo(o.id)
          if link then GX.insertLink(link) end
          return
        end
        chooseTarget(label, o.id)
      end,
    }
  end
  local custom = ""
  if cur and not listed then
    custom = "  |cff33ff55(current target: " .. tostring((itemInfo(cur)) or ("item " .. cur)) .. ")|r"
  end
  ui.showMenu(anchor, "Top BiS - " .. label, SPECS[spec] .. "  |  #1 = best", rows, {
    { text = "|cffffd100Add your own item...|r" .. custom, click = function() openCustom(label) end },
    { text = "|cffff8080Clear target|r", click = function() chooseTarget(label, nil) end },
  })
end

----------------------------------------------------------------
-- v2.6: full stat breakdown (current gear vs selected targets)
----------------------------------------------------------------
-- Tunable assumptions (Classic-style formulas; Forever may differ).
local CFG = {
  bossLevel = 63,     -- raid boss level used for crit / miss / armor math
  hitCapMelee = 8,    -- % melee hit cap vs bosses (per guides)
  hitCapSpell = 17,   -- % spell hit cap vs bosses (per guides)
  crushCap = 102.4,   -- % total avoidance to be crush-proof
  defPct = 0.04,      -- % per Defense point: crit taken down, miss/dodge/parry/block up
  hpPerSta = 10, manaPerInt = 15, apPerStr = 2,
  blockPerStr = 1 / 20, dodgePerAgi = 1 / 20, critPerAgi = 1 / 20,
}

local function plain(s)
  return (tostring(s):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

local function num(v) return tonumber(v) or 0 end

local talentCache
local function talentList()
  if talentCache then return talentCache end
  local out = {}
  if not (C_ClassTalents and C_Traits) then return out end
  local configID = try(C_ClassTalents.GetActiveConfigID)
  if not configID then return out end
  local cfg = try(C_Traits.GetConfigInfo, configID)
  if type(cfg) ~= "table" or type(cfg.treeIDs) ~= "table" then return out end
  for _, treeID in ipairs(cfg.treeIDs) do
    for _, nodeID in ipairs(try(C_Traits.GetTreeNodes, treeID) or {}) do
      local node = try(C_Traits.GetNodeInfo, configID, nodeID)
      if type(node) == "table" and (node.currentRank or 0) > 0 then
        local entryID = (node.activeEntry and node.activeEntry.entryID)
          or (node.entryIDs and node.entryIDs[1])
        local nm, sid
        if entryID then
          local ei = try(C_Traits.GetEntryInfo, configID, entryID)
          if type(ei) == "table" and ei.definitionID then
            local di = try(C_Traits.GetDefinitionInfo, ei.definitionID)
            if type(di) == "table" then
              sid = di.spellID
              nm = di.overrideName or spellNameFromID(sid)
            end
          end
        end
        out[#out + 1] = {
          name = nm or ("node " .. tostring(nodeID)),
          rank = node.currentRank, max = node.maxRanks or node.currentRank,
          spellID = sid, desc = sid and descOf(sid) or nil,
        }
      end
    end
  end
  local complete = #out > 0
  for _, t in ipairs(out) do if t.spellID and not t.desc then complete = false end end
  if complete then talentCache = out end
  return out
end

local STAT_NAMES = { "Strength", "Agility", "Stamina", "Intellect", "Spirit" }

-- Best-effort read of Defense and % stat bonuses from the text of your active talents.
local function talentBonuses()
  local res = { defense = 0, mult = {}, notes = {}, count = 0, noText = 0 }
  local ok, list = pcall(talentList)
  if not ok then return res end
  res.count = #list
  for _, t in ipairs(list) do
    local d = t.desc
    if not d then
      res.noText = res.noText + 1
    else
      local low = d:lower()
      if low:find("defense") then
        local n = low:match("defense skill by (%d+)") or low:match("defense by (%d+)")
          or low:match("(%d+) defense") or low:match("defense skill %+?(%d+)")
        n = tonumber(n)
        if n then
          res.defense = res.defense + n
          res.notes[#res.notes + 1] = string.format("%s %d/%d: +%d Defense", t.name, t.rank, t.max, n)
        end
      end
      for _, st in ipairs(STAT_NAMES) do
        local k = st:lower()
        local pct = low:match("increases your total " .. k .. " by (%d+)%%")
          or low:match("increases your " .. k .. " by (%d+)%%")
        pct = tonumber(pct)
        if pct then
          res.mult[st] = (res.mult[st] or 1) + pct / 100
          res.notes[#res.notes + 1] = string.format("%s %d/%d: +%d%% %s", t.name, t.rank, t.max, pct, st)
        end
      end
    end
  end
  return res
end

local function sumStat(map, key)
  local n = 0
  for _, st in pairs(map) do n = n + (st[key] or 0) end
  return n
end

-- Per-slot parsed stats: equipped items, and the items you'd have with your chosen targets.
local function gatherSlots()
  local targets = getTargets()
  local cur, tgt, loading = {}, {}, 0
  for _, s in ipairs(SLOTS) do
    local label, invID = s[1], s[2]
    local link = try(GX.invLink, "player", invID)
    local cs = {}
    if link then cs = (parseStats(slotLines(invID))) end
    cur[label] = cs
    tgt[label] = cs
    local tid = effectiveTarget(label, targets)
    do -- keeping this item: a chosen enchant counts when the worn item has no enchant on it yet
      local curID0 = link and tonumber(link:match("item:(%d+)"))
      local ench0 = link and tonumber(link:match("item:%d+:(%d*)")) or 0
      if link and (not tid or curID0 == tid) and ench0 == 0 then
        local est0 = chosenEnchantStats(label)
        if est0 then
          local copy = {}
          for k, v in pairs(cs) do copy[k] = v end
          for k, v in pairs(est0) do copy[k] = (copy[k] or 0) + v end
          tgt[label] = copy
        end
      end
    end
    if tid then
      local curID = link and tonumber(link:match("item:(%d+)"))
      if curID ~= tid then
        local lines = itemLines(tid)
        if #lines == 0 then
          loading = loading + 1
          requestLoad(tid)
        else
          tgt[label] = (parseStats(lines))
          local est = chosenEnchantStats(label)
          if est then for k, v in pairs(est) do tgt[label][k] = (tgt[label][k] or 0) + v end end
        end
      end
    end
  end
  return cur, tgt, loading
end

local function readDefense()
  if type(UnitDefenseSkill) ~= "function" then return nil end
  local ok, v = pcall(function()
    local b, m = UnitDefenseSkill("player")
    if type(b) ~= "number" then return nil end
    return b + (m or 0)
  end)
  if ok and type(v) == "number" and not isSecret(v) and v > 0 then return v end
  return nil
end

local function defenseBase()
  local level = num(try(UnitLevel, "player"))
  local cur = gatherSlots()
  return level * 5 + sumStat(cur, "Defense") + talentBonuses().defense
end

local function fmtVal(v, o)
  if v == nil then return "n/a" end
  if o and o.pct then return string.format("%.2f%%", v) end
  if o and o.dec then return string.format("%.1f", v) end
  return string.format("%d", math.floor(v + 0.5))
end

local function chgText(c, p, o)
  if c == nil or p == nil then return "" end
  local dlt = p - c
  if math.abs(dlt) < 0.005 then return "|cff777777-|r" end
  local better = (o and o.better) or "up"
  local good = (dlt > 0) == (better == "up")
  local color = good and "|cff00ff00" or "|cffff5050"
  local body
  if o and o.pct then body = string.format("%+.2f%%", dlt)
  elseif o and o.dec then body = string.format("%+.1f", dlt)
  else body = string.format("%+d", math.floor(dlt + 0.5)) end
  return color .. body .. (dlt > 0 and " ^" or " v") .. "|r"
end

local function capNote(c, p, cap, unit, label)
  local function st(v)
    if v >= cap then return string.format("|cff00ff00+%s over|r", fmt(math.floor(v - cap + 0.5))) end
    return string.format("|cffff6060%s short|r", fmt(math.floor(cap - v + 0.5)))
  end
  return string.format("%s %s%s: %s -> %s", label, fmt(cap), unit, st(c), st(p))
end

local function buildEntries()
  local E = {}
  local function header(t) E[#E + 1] = { header = t } end
  local function row(name, c, p, o) E[#E + 1] = { name = name, cur = c, proj = p, o = o or {} } end
  local function text(t)
    local line = ""
    for word in tostring(t):gmatch("%S+") do
      if #line + #word + 1 > 118 then
        E[#E + 1] = { text = line }
        line = word
      else
        line = (line == "") and word or (line .. " " .. word)
      end
    end
    if line ~= "" then E[#E + 1] = { text = line } end
  end

  E[#E + 1] = { cols = true }
  local extraAt = #E + 1

  local level = num(try(UnitLevel, "player"))
  local cur, tgt, loading = gatherSlots()
  local tb = talentBonuses()
  local function d(key) return sumStat(tgt, key) - sumStat(cur, key) end
  local function m(stat) return tb.mult[stat] or 1 end
  local bossL = CFG.bossLevel
  local capDef = bossL * 5 + 125
  local tank = false
  local trow = tank and row or function() end

  ---------------- Defense & avoidance
  header("SURVIVAL")
  local apiDef = readDefense()
  local calibrated = HunterHelperCharDB and HunterHelperCharDB.defExtra
  local defCur = apiDef or (level * 5 + sumStat(cur, "Defense") + tb.defense + (calibrated or 0))
  local defProj = defCur + d("Defense")
  trow((apiDef or calibrated) and "Defense skill" or "Defense skill ~", defCur, defProj,
    { cap = capDef, note = capNote(defCur, defProj, capDef, "", "Crit-immune at") })

  local function critTaken(def) return math.max(0, 5 + (bossL * 5 - def) * CFG.defPct) end
  trow("Crit chance taken (boss)", critTaken(defCur), critTaken(defProj),
    { pct = true, better = "down", note = "0% = crit immune" })

  local armCur = num(select(2, try(UnitArmor, "player")))
  local armDelta = d("Armor") + d("Bonus Armor")
  local armNote
  if d("Bonus Armor") < 0 then
    armNote = string.format("|cffffd100your gear now has %d armor from kits/enchants that your chosen targets lack (pick enchants or kits to see the real change)|r", -d("Bonus Armor"))
  end
  row("Armor", armCur, armCur + armDelta, { note = armNote })

  local K = 400 + 85 * (bossL + 4.5 * math.max(0, bossL - 59))
  local function mitig(a) return math.min(75, a / (a + K) * 100) end
  row("Armor mitigation ~", mitig(armCur), mitig(armCur + armDelta),
    { pct = true, note = "vs level " .. bossL .. " boss, 75% max" })

  local hpCur = num(try(UnitHealthMax, "player"))
  local dSta = d("Stamina") * m("Stamina")
  row("Health ~", hpCur, hpCur + dSta * CFG.hpPerSta, { note = "about " .. CFG.hpPerSta .. " health per Stamina" })

  local dDef = defProj - defCur
  local dodgeC = num(try(GetDodgeChance))
  local parryC = num(try(GetParryChance))
  local blockC = num(try(GetBlockChance))
  local dodgeP = dodgeC + d("Dodge %") + d("Agility") * m("Agility") * CFG.dodgePerAgi + dDef * CFG.defPct
  local parryP = parryC + d("Parry %") + dDef * CFG.defPct
  local blockP = blockC + d("Block %") + dDef * CFG.defPct
  trow("Dodge", dodgeC, dodgeP, { pct = true })
  trow("Parry", parryC, parryP, { pct = true })
  trow("Block chance", blockC, blockP, { pct = true, note = "needs a shield equipped" })

  local sbCur = num(try(GetShieldBlock))
  local gearBlockT = sumStat(tgt, "Shield Block") + sumStat(tgt, "Block Value")
  local gearBlockC = sumStat(cur, "Shield Block") + sumStat(cur, "Block Value")
  local strProj = num(select(2, try(UnitStat, "player", 1))) + d("Strength") * m("Strength")
  local sbProj
  if sbCur > 0 then
    sbProj = sbCur + (gearBlockT - gearBlockC) + d("Strength") * m("Strength") * CFG.blockPerStr
  elseif gearBlockT > 0 then
    sbProj = gearBlockT + strProj * CFG.blockPerStr
  else
    sbProj = 0
  end
  trow("Block value ~", sbCur, sbProj, {
    note = (sbCur == 0 and gearBlockT > 0) and "includes Strength bonus once a shield is equipped" or nil })

  local function missBoss(def) return 5 + (def - bossL * 5) * CFG.defPct end
  local missC, missP = missBoss(defCur), missBoss(defProj)
  trow("Miss chance (boss) ~", missC, missP, { pct = true })
  local totC, totP = missC + dodgeC + parryC + blockC, missP + dodgeP + parryP + blockP
  trow("Total avoidance ~", totC, totP, { pct = true, cap = CFG.crushCap, note = capNote(totC, totP, CFG.crushCap, "%", "Crush-proof at") })

  ---------------- Attributes
  header("ATTRIBUTES")
  local attrs = { { "Strength", 1 }, { "Agility", 2 }, { "Stamina", 3 } }
  for _, a in ipairs(attrs) do
    local c = num(select(2, try(UnitStat, "player", a[2])))
    local note
    if m(a[1]) ~= 1 then note = string.format("x%.2f from talents", m(a[1])) end
    row(a[1], c, c + d(a[1]) * m(a[1]), { note = note })
  end

  ---------------- Offense
  header("OFFENSE AND SPELLS")
  local apBase, apPos, apNeg = try(UnitAttackPower, "player")
  local apC = num(apBase) + num(apPos) + num(apNeg)
  row("Attack power ~", apC, apC + d("Attack Power") + d("Strength") * m("Strength") * CFG.apPerStr, {})
  local ccC = num(try(GetCritChance))
  row("Melee crit ~", ccC, ccC + d("Crit %") + d("Agility") * m("Agility") * CFG.critPerAgi, { pct = true })
  local hC = num(try(GetHitModifier))
  -- gear that gives hit as a rating (like the Horn of Ve'han, +1.3%) is not part of GetHitModifier on this client
  do local rb = num(try(GetCombatRatingBonus, 6)); if rb > 0 then hC = hC + rb end end
  local hP = hC + d("Hit %")
  row("Melee hit", hC, hP, { pct = true, cap = CFG.hitCapMelee, note = capNote(hC, hP, CFG.hitCapMelee, "%", "Cap") })
  local shC = num(try(GetSpellHitModifier))
  do local rb = num(try(GetCombatRatingBonus, 8)); if rb > 0 then shC = shC + rb end end
  local shP = shC + d("Spell Hit %")
  local hsC = num(try(GetHaste))
  if hsC ~= 0 or d("Haste %") ~= 0 then row("Haste", hsC, hsC + d("Haste %"), { pct = true }) end

  ---------------- Resistances
  local schools = { { "Holy", 1 }, { "Fire", 2 }, { "Nature", 3 }, { "Frost", 4 }, { "Shadow", 5 }, { "Arcane", 6 } }
  local anyRes = false
  for _, sc in ipairs(schools) do
    local rc = num(select(2, try(UnitResistance, "player", sc[2])))
    local rp = rc + d(sc[1] .. " Resistance") + d("All Resistances")
    if rc ~= 0 or rp ~= 0 then
      if not anyRes then header("RESISTANCES"); anyRes = true end
      row(sc[1] .. " resistance", rc, rp, {})
    end
  end

  ---------------- Talent plan
  header("TALENT PLAN: " .. string.upper(SPECS[spec]))
  local plan = DATA.talentPlan and DATA.talentPlan[spec]
  if plan then text(plan) end
  local okT, tl = pcall(talentList)
  local pts = 0
  if okT and type(tl) == "table" then for _, t in ipairs(tl) do pts = pts + (t.rank or 0) end end
  local possible = math.max(0, level - 9)
  if okT and type(tl) == "table" and #tl > 0 then
    text(string.format("Talent points spent now: %d of %d available at level %d.", pts, possible, level)
      .. (pts < possible and " You have unspent points." or ""))
  end

  ---------------- Notes
  header("NOTES")
  if tb.count == 0 then
    text("Talents could not be read, so Defense and stat bonuses from talents are not counted.")
  elseif #tb.notes > 0 then
    text("Talent bonuses counted: " .. table.concat(tb.notes, "; "))
  else
    text("No Defense or % stat talents detected in " .. tb.count .. " active talents. Stats read from the game already include your talents' effects.")
  end
  if tb.noText > 0 then text(tb.noText .. " talents had no readable text yet; reopen the window to retry.") end
  if loading > 0 then text(loading .. " selected items are still loading, so they are not counted yet.") end
  if apiDef then
    text("Defense is read directly from the game (it already includes talents and buffs). Section 2 adds the Defense on your chosen target items and selected enchants.")
  elseif not calibrated then
    text("Defense could not be read right now (the game can hide it in some situations), so it is estimated as level x5 + gear + talents. Type /hunterdef followed by the Defense number on your character sheet to calibrate it.")
  end
  text("~ marks estimates from Classic formulas against a level " .. bossL .. " boss. Section 2 keeps your current talents, swaps in each chosen target item and adds your selected enchants (an enchant already on a worn item is not counted twice); slots with no target stay as they are.")

  ---------------- Raid readiness + still-needed list (inserted at the top)
  local X = {}
  local function xh(t) X[#X + 1] = { header = t } end
  local function xt(t) X[#X + 1] = { text = t } end
  local function chk(ok) return ok and "|cff00ff00[PASS]|r " or "|cffff6060[NOT YET]|r " end
  xh(tank and "CAN YOU TANK RAIDS WITH THIS GEAR? (counting your chosen targets)" or "RAID READINESS (counting your chosen targets)")
  if tank then
    X[#X + 1] = { cards = {
      { status = defProj >= capDef and "PASS - MOST IMPORTANT" or "NOT YET - MOST IMPORTANT", col = defProj >= capDef and { 0.37, 0.82, 0.41 } or { 1, 0.6, 0.24 },
        big = "Defense " .. defProj .. " / " .. capDef, frac = defProj / capDef,
        sub = "At " .. capDef .. " bosses cannot critically hit you. You have " .. defCur .. " now. Get this one first." },
      { status = "SKIP - CANNOT BE REACHED", col = { 0.55, 0.57, 0.63 },
        big = string.format("Avoidance %.1f%%", totP), frac = math.min(1, totP / CFG.crushCap),
        sub = string.format("You would need %.1f%% (you have %.1f%% now). Nobody gets this, so do not chase it.", CFG.crushCap, totC) },
      { status = hP >= CFG.hitCapMelee and "PASS - BONUS" or "BONUS", col = hP >= CFG.hitCapMelee and { 0.37, 0.82, 0.41 } or { 0.94, 0.75, 0.25 },
        big = string.format("Hit %.1f%% / %d%%", hP, CFG.hitCapMelee), frac = math.min(1, hP / CFG.hitCapMelee),
        sub = string.format("Only worth taking if it costs no Defense. You have %.1f%% now.", hC) },
    } }
  else
    xt(chk(hP >= CFG.hitCapMelee) .. string.format("Melee hit: %.1f%% (now %.1f%%), cap %d%%", hP, hC, CFG.hitCapMelee))
  end
  xh("STILL NEEDED FOR " .. string.upper(SPECS[spec]))
  local targetsNow = getTargets()
  local needed = 0
  for _, sl in ipairs(SLOTS) do
    local label, invID = sl[1], sl[2]
    local tid = effectiveTarget(label, targetsNow)
    local link = try(GX.invLink, "player", invID)
    local curID = link and tonumber(link:match("item:(%d+)"))
    if tid and curID ~= tid then
      needed = needed + 1
      local nm, _, qual = itemInfo(tid)
      local ro = findOpt(label, tid)
      local where = ownedWhere(tid)
      local src = ro and optSrc(ro) or nil
      X[#X + 1] = { item = tid, text = "|cffbbbbbb" .. label .. ":|r |cff" .. qhex(qual or 1) .. tostring(nm or ("item " .. tid)) .. "|r"
        .. (ro and ro.raid and ("|cffff8000 - " .. src .. "|r") or ("|cff999999" .. (src and src ~= "" and (" - " .. src) or "") .. "|r"))
        .. "|cff999999" .. (where and (" (" .. where .. ")") or "") .. "|r"
        .. (function()
          if not ENCH_KEY[label] then return "   |cff777777- piece cannot be fit with a kit or enchant|r" end
          local en = chosenEnchantName(label)
          if en and en ~= "" then return "   |cff66ccff- Enchant: " .. en .. "|r" end
          if #enchantList(label) == 0 then return "   |cff777777- no kit or enchant available for this piece|r" end
          return "   |cffffaa33- enchantment not chosen|r"
        end)() }
    end
  end
  if needed == 0 then xt("Every targeted item is already equipped.") end
  -- Split the stat table into two clear sections: what you wear now, and what your targets plus chosen enchants give.
  local head, stat, tail = {}, {}, {}
  do
    local group = "stat"
    for i2 = 2, #E do
      local e = E[i2]
      if e.header then
        group = (e.header:find("^TALENT PLAN") or e.header == "NOTES") and "tail" or "stat"
      end
      if group == "tail" then tail[#tail + 1] = e else stat[#stat + 1] = e end
    end
  end
  local function nowNote(n)
    if not n then return n end
    local pre, c = n:match("^(.-: )(.-) %-> .*$")
    if pre then return pre .. c end
    return n
  end
  local E2 = {}
  for _, e in ipairs(X) do E2[#E2 + 1] = e end
  E2[#E2 + 1] = { header = "CURRENT GEAR AND ENCHANTS (what you wear now)", banner = 1 }
  E2[#E2 + 1] = { cols = "now" }
  for _, e in ipairs(stat) do
    if e.header then
      E2[#E2 + 1] = { header = "NOW: " .. e.header }
    elseif e.name then
      local o2 = {}
      for k, v in pairs(e.o or {}) do o2[k] = v end
      o2.note = nowNote(o2.note)
      E2[#E2 + 1] = { name = e.name, cur = e.cur, only = true, o = o2 }
    else
      E2[#E2 + 1] = e
    end
  end
  E2[#E2 + 1] = { header = "TARGET GEAR AND ENCHANTS (your chosen targets)", banner = 2 }
  E2[#E2 + 1] = { cols = "tgt" }
  for _, e in ipairs(stat) do
    if e.header then
      E2[#E2 + 1] = { header = "TARGETS: " .. e.header }
    else
      E2[#E2 + 1] = e
    end
  end
  for _, e in ipairs(tail) do E2[#E2 + 1] = e end
  return E2
end

local panel, pool
local COLX = { name = 8, cur = 150, proj = 256, chg = 374, note = 442 }
local COLW = { name = 140, cur = 100, proj = 112, chg = 62, note = 284 }

local collapsed = {}
for k, nm in pairs(SPECS) do collapsed[k .. "STILL NEEDED FOR " .. string.upper(nm)] = true end
function GX.srcKind(s)
  if type(s) ~= "string" or s == "" then return nil end
  local function has(...) for _, w in ipairs({ ... }) do if s:find(w, 1, true) then return true end end return false end
  if has("Leatherworking", "Blacksmithing", "Tailoring", "Engineering", "Alchemy", "Enchanting", "rafted") then return "Crafted" end
  if has("uest") then return "Quest" end
  if has("PvP", "Honor", "honor", "Rank") then return "PvP" end
  if has("xalted", "Revered", "Honored", "Friendly", "eputation", "uartermaster", "Frostwolf Clan", "The Defilers") then return "Reputation" end
  if has("ribute") then return "Tribute chest" end
  if has("Darkmoon") then return "Darkmoon Faire" end
  if has("endor", "Undermine Real") then return "Vendor" end
  if has("oken") then return "Tier token" end
  if s:find("^World") or s:find("^BoE world") or s:find("^Auction") then return "World drop" end
  return nil
end
function GX.kindByID(id)
  local m = GX.kindMap
  if not m then
    m = {}
    for _, per in pairs(DATA.lists or {}) do
      for _, items in pairs(per) do
        for _, o in ipairs(items) do
          if o.id and not o.raid and not m[o.id] then
            local k = GX.srcKind(o.src)
            if k then m[o.id] = k end
          end
        end
      end
    end
    GX.kindMap = m
  end
  return m[id]
end
function GX.dropLine(id)
  local DR = _G.FatchysDrops
  if not (DR and id) then return nil end
  local nm = itemInfo(id)
  local p, boss, _, cl = DR.best2(nm)
  if not p then
    local kd = GX.kindByID(id)
    if kd then return "|cff8b93a7" .. kd .. "|r" end
    return nil
  end
  return DR.col(cl) .. DR.fmt(p) .. " drop" .. DR.tag(cl) .. "|r |cff8b93a7" .. tostring(boss) .. "|r"
end
function GX.isCol(key)
  local v = collapsed[key]
  if v ~= nil then return v and true or false end
  if (key:find("NOW: ", 1, true) or key:find("TARGETS: ", 1, true)) and (key:find("ATTRIBUTES", 1, true) or key:find("RESISTANCES", 1, true)) then return true end
  return false
end
local function getLine(i)
  local L = pool[i]
  if L then return L end
  L = {}
  L.btn = CreateFrame("Button", nil, panel)
  L.btn:Hide()
  L.bg = panel:CreateTexture(nil, "BACKGROUND")
  local function fs(just, big)
    local f = panel:CreateFontString(nil, "OVERLAY", big and "GameFontHighlight" or "GameFontHighlightSmall")
    f:SetJustifyH(just or "LEFT")
    if f.SetWordWrap then f:SetWordWrap(false) end
    return f
  end
  L.name = fs("LEFT")
  L.cur = fs("RIGHT", true)
  L.proj = fs("RIGHT", true)
  L.chg = fs("RIGHT", true)
  L.edge = panel:CreateTexture(nil, "ARTWORK")
  L.chip = panel:CreateTexture(nil, "ARTWORK")
  L.chipT = fs("CENTER")
  L.note = fs("LEFT")
  L.barBg = panel:CreateTexture(nil, "ARTWORK")
  L.barFill = panel:CreateTexture(nil, "OVERLAY")
  L.barMark = panel:CreateTexture(nil, "OVERLAY")
  pool[i] = L
  return L
end

local function renderPanel(y0)
  if not panel then
    panel = CreateFrame("Frame", nil, content)
    panel:SetWidth(730)
    pool = {}
  end
  local extra = math.max(0, (tonumber(content and content:GetWidth()) or 730) - 730)
  COLW.note = 284 + extra
  panel:SetWidth(730 + extra)
  panel:Show()
  panel:ClearAllPoints()
  panel:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -(y0 + 8))
  local E = buildEntries()
  local LH, y, used = 23, 0, 0
  local skipping = false
  for _, e in ipairs(E) do
   if e.header then skipping = GX.isCol(spec .. e.header) end
   if e.header or e.cols or not skipping then
    used = used + 1
    local L = getLine(used)
    L.bg:ClearAllPoints()
    L.bg:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
    L.bg:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, -y)
    local h = e.cards and 84 or (e.cols and 34 or (e.header and 28) or ((e.o and e.o.cap) and 32 or LH))
    L.bg:SetHeight(e.cards and h or h - 2)
    L.bg:Show()
    L.edge:Hide(); L.chip:Hide(); L.chipT:Hide()
    for key, f in pairs({ name = L.name, cur = L.cur, proj = L.proj, chg = L.chg, note = L.note }) do
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", panel, "TOPLEFT", COLX[key] + ((key == "name" and e.header) and 10 or 0), -y - (e.header and 8 or (e.cols and 4 or 5)))
      f:SetWidth(COLW[key])
      f:Show()
    end
    L.btn:SetScript("OnEnter", nil)
    L.btn:SetScript("OnLeave", nil)
    if e.item then
      local id = e.item
      L.btn:ClearAllPoints()
      L.btn:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
      L.btn:SetSize(730 + extra, h)
      L.btn:SetScript("OnClick", function()
        if GX.shiftDown() then
          local _, link = itemInfo(id)
          if link then GX.insertLink(link) end
        end
      end)
      L.btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
        GameTooltip:SetHyperlink("item:" .. id)
        GameTooltip:AddLine("wowhead.com/classic/item=" .. id, 0.5, 0.5, 0.5)
        GameTooltip:Show()
      end)
      L.btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
      L.btn:Show()
    elseif e.header then
      L.btn:ClearAllPoints()
      L.btn:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y)
      L.btn:SetSize(730 + extra, h)
      local hk = spec .. e.header
      L.btn:SetScript("OnClick", function() collapsed[hk] = not GX.isCol(hk); refresh() end)
      L.btn:Show()
    else
      L.btn:Hide()
    end
    if L.cx and not e.cards then
      for _, c in ipairs(L.cx) do c.bg:Hide(); c.top:Hide(); c.t:Hide(); c.big:Hide(); c.sub:Hide(); c.barbg:Hide(); c.bar:Hide() end
    end
    if e.cards then
      setColor(L.bg, 0.022, 0.026, 0.038, 1)
      L.name:SetText(""); L.cur:SetText(""); L.proj:SetText(""); L.chg:SetText(""); L.note:SetText("")
      L.cx = L.cx or {}
      local cw = math.floor((730 + extra - 16) / 3)
      for ci, cd in ipairs(e.cards) do
        local c = L.cx[ci]
        if not c then
          c = {}
          c.bg = panel:CreateTexture(nil, "ARTWORK")
          c.top = panel:CreateTexture(nil, "OVERLAY")
          c.barbg = panel:CreateTexture(nil, "OVERLAY")
          c.bar = panel:CreateTexture(nil, "OVERLAY")
          c.t = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
          c.big = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
          c.sub = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
          for _, fsx in ipairs({ c.t, c.big, c.sub }) do fsx:SetJustifyH("LEFT"); fsx:SetJustifyV("TOP") end
          L.cx[ci] = c
        end
        local x = 4 + (ci - 1) * (cw + 4)
        c.bg:ClearAllPoints(); c.bg:SetPoint("TOPLEFT", panel, "TOPLEFT", x, -y - 3); c.bg:SetSize(cw, 78); setColor(c.bg, 0.064, 0.076, 0.110, 1); c.bg:Show()
        c.top:ClearAllPoints(); c.top:SetPoint("TOPLEFT", panel, "TOPLEFT", x, -y - 3); c.top:SetSize(cw, 3); setColor(c.top, cd.col[1], cd.col[2], cd.col[3], 1); c.top:Show()
        c.t:ClearAllPoints(); c.t:SetPoint("TOPLEFT", panel, "TOPLEFT", x + 8, -y - 10); c.t:SetWidth(cw - 16)
        c.t:SetText(string.format("|cff%02x%02x%02x%s|r", math.floor(cd.col[1] * 255), math.floor(cd.col[2] * 255), math.floor(cd.col[3] * 255), cd.status)); c.t:Show()
        c.big:ClearAllPoints(); c.big:SetPoint("TOPLEFT", panel, "TOPLEFT", x + 8, -y - 24); c.big:SetWidth(cw - 16)
        c.big:SetText("|cffffffff" .. cd.big .. "|r"); c.big:Show()
        c.barbg:ClearAllPoints(); c.barbg:SetPoint("TOPLEFT", panel, "TOPLEFT", x + 8, -y - 46); c.barbg:SetSize(cw - 16, 4); setColor(c.barbg, 0.03, 0.03, 0.04, 1); c.barbg:Show()
        c.bar:ClearAllPoints(); c.bar:SetPoint("TOPLEFT", panel, "TOPLEFT", x + 8, -y - 46); c.bar:SetSize(math.max(1, (cw - 16) * math.max(0, math.min(1, cd.frac or 0))), 4)
        setColor(c.bar, cd.col[1], cd.col[2], cd.col[3], 1); c.bar:Show()
        c.sub:ClearAllPoints(); c.sub:SetPoint("TOPLEFT", panel, "TOPLEFT", x + 8, -y - 54); c.sub:SetWidth(cw - 16)
        if c.sub.SetWordWrap then c.sub:SetWordWrap(true) end
        c.sub:SetText("|cffb8bccc" .. cd.sub .. "|r"); c.sub:Show()
      end
    end
    if e.header or e.text or e.cols then
      L.name:SetWidth(720 + extra)
      L.cur:SetText(""); L.proj:SetText(""); L.chg:SetText(""); L.note:SetText("")
    end
    if L.cur.SetWordWrap then L.cur:SetWordWrap(false); L.proj:SetWordWrap(false) end
    if e.header then
      local mark = GX.isCol(spec .. e.header) and "+  " or "-  "
      L.edge:ClearAllPoints(); L.edge:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y); L.edge:SetSize(5, h - 2)
      if e.banner == 1 then
        setColor(L.bg, 0.07, 0.22, 0.44, 1); setColor(L.edge, 0.42, 0.72, 1, 1)
        L.name:SetText("|cffffffff" .. mark .. e.header .. "|r")
      elseif e.banner == 2 then
        setColor(L.bg, 0.07, 0.34, 0.16, 1); setColor(L.edge, 0.4, 1, 0.55, 1)
        L.name:SetText("|cffffffff" .. mark .. e.header .. "|r")
      else
        if e.header:find("^NOW: ") then setColor(L.bg, 0.08, 0.15, 0.27, 1); setColor(L.edge, 0.42, 0.72, 1, 1)
        elseif e.header:find("^TARGETS: ") then setColor(L.bg, 0.08, 0.20, 0.12, 1); setColor(L.edge, 0.4, 1, 0.55, 1)
        else setColor(L.bg, 0.058, 0.070, 0.102, 1); setColor(L.edge, 1, 0.82, 0, 1) end
        L.name:SetText("|cffffd100" .. mark .. e.header .. "|r")
      end
      L.edge:Show()
    elseif e.cols then
      setColor(L.bg, 0.066, 0.080, 0.114, 1)
      L.name:SetWidth(COLW.name)
      if L.cur.SetWordWrap then L.cur:SetWordWrap(true); L.proj:SetWordWrap(true) end
      if e.cols == "now" then
        L.name:SetText("|cffffd100STAT|r")
        L.cur:SetText("|cffffd100Total now\n(gear + enchants)|r")
        L.proj:SetText(""); L.chg:SetText("")
        L.note:SetText("|cffffd100Caps|r")
      else
        L.name:SetText("|cffffd100STAT|r")
        L.cur:SetText("|cffffd100Total now|r")
        L.proj:SetText("|cffffd100With targets\n+ enchants|r")
        L.chg:SetText("|cffffd100Change|r")
        L.note:SetText("|cffffd100Notes and caps|r")
      end
    elseif e.cards then
      L.btn:Hide()
    elseif e.text then
      setColor(L.bg, 0.035, 0.035, 0.045, 1)
      L.name:SetText(e.item and e.text or ("|cffbbbbbb" .. e.text .. "|r"))
    else
      if used % 2 == 0 then setColor(L.bg, 0.040, 0.048, 0.072, 1) else setColor(L.bg, 0.032, 0.038, 0.056, 1) end
      L.name:SetText(e.name)
      L.cur:SetText(fmtVal(e.cur, e.o))
      L.proj:SetText(e.only and "" or fmtVal(e.proj, e.o))
      L.chg:SetText(e.only and "" or chgText(e.cur, e.proj, e.o))
      L.note:SetText(e.o.note or "")
    end
    local o = e.o
    if L.note.SetWordWrap then L.note:SetWordWrap(false) end
    L.note:SetHeight(0)
    if o and o.cap and o.cap > 0 and e.cur and (e.proj or e.only) then
      local W = COLX.note - 16
      local function clamp(v) return math.max(0, math.min(1, v / o.cap)) end
      L.barBg:ClearAllPoints(); L.barBg:SetPoint("TOPLEFT", panel, "TOPLEFT", COLX.name, -y - 24)
      L.barBg:SetSize(W, 4); setColor(L.barBg, 0.03, 0.03, 0.04, 1); L.barBg:Show()
      L.barFill:ClearAllPoints(); L.barFill:SetPoint("TOPLEFT", panel, "TOPLEFT", COLX.name, -y - 24)
      -- section 1 (only) shows what you wear now; section 2 shows what the targets and enchants would give
      local bv = e.only and e.cur or e.proj
      L.barFill:SetSize(math.max(1, clamp(bv) * W), 4)
      local met = bv >= o.cap
      if met then setColor(L.barFill, 0.1, 0.85, 0.2, 1) else setColor(L.barFill, 1, 0.6, 0.1, 1) end
      L.barFill:Show()
      L.barMark:Hide()
      L.edge:ClearAllPoints(); L.edge:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y); L.edge:SetSize(4, h - 2)
      if met then setColor(L.edge, 0.1, 0.85, 0.2, 1); setColor(L.chip, 0.06, 0.30, 0.12, 1); L.chipT:SetText("|cff7dffa0MET|r")
      else setColor(L.edge, 1, 0.6, 0.1, 1); setColor(L.chip, 0.42, 0.20, 0.04, 1); L.chipT:SetText("|cffffb060SHORT|r") end
      L.edge:Show()
      L.chip:ClearAllPoints(); L.chip:SetPoint("TOPLEFT", panel, "TOPLEFT", COLX.note, -y - 5); L.chip:SetSize(52, 17); L.chip:Show()
      L.chipT:ClearAllPoints(); L.chipT:SetPoint("TOPLEFT", panel, "TOPLEFT", COLX.note, -y - 7); L.chipT:SetWidth(52); L.chipT:Show()
      L.note:ClearAllPoints(); L.note:SetPoint("TOPLEFT", panel, "TOPLEFT", COLX.note + 58, -y - 4)
      L.note:SetWidth(COLW.note - 58); L.note:SetHeight(26)
      if L.note.SetWordWrap then L.note:SetWordWrap(true) end
    else
      L.barBg:Hide(); L.barFill:Hide(); L.barMark:Hide()
      if e.o and not (e.header or e.cols or e.text or e.cards) then
        L.edge:ClearAllPoints(); L.edge:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, -y); L.edge:SetSize(4, h - 2)
        setColor(L.edge, 0.25, 0.32, 0.45, 1); L.edge:Show()
      end
    end
    y = y + h
   end
  end
  for i = used + 1, #pool do
    local L = pool[i]
    L.btn:Hide()
    L.bg:Hide(); L.name:Hide(); L.cur:Hide(); L.proj:Hide(); L.chg:Hide(); L.note:Hide()
    L.barBg:Hide(); L.barFill:Hide(); L.barMark:Hide()
    L.edge:Hide(); L.chip:Hide(); L.chipT:Hide()
    if L.cx then for _, c in ipairs(L.cx) do c.bg:Hide(); c.top:Hide(); c.t:Hide(); c.big:Hide(); c.sub:Hide(); c.barbg:Hide(); c.bar:Hide() end end
  end
  panel:SetHeight(y)
  return y + 8
end

GX.projectionLines = function()
  local out = {}
  for _, e in ipairs(buildEntries()) do
    if e.header then
      out[#out + 1] = "-- " .. e.header
    elseif e.cards then
      for _, cd in ipairs(e.cards) do out[#out + 1] = cd.status .. ": " .. cd.big .. ". " .. cd.sub end
    elseif e.cols then
      out[#out + 1] = (e.cols == "now") and "Stat | Total now (gear + enchants) | Caps"
        or "Stat | Total now | With targets + selected enchants | Change | Notes"
    elseif e.text then
      out[#out + 1] = plain(e.text)
    elseif e.only then
      out[#out + 1] = string.format("%s | %s | %s", e.name, fmtVal(e.cur, e.o), plain(e.o.note or ""))
    else
      out[#out + 1] = string.format("%s | %s | %s | %s | %s", e.name, fmtVal(e.cur, e.o),
        fmtVal(e.proj, e.o), plain(chgText(e.cur, e.proj, e.o)), plain(e.o.note or ""))
    end
  end
  return out
end

GX.talentDump = function(out)
  out[#out + 1] = ""
  out[#out + 1] = "Active talent text:"
  for _, t in ipairs(talentList()) do
    out[#out + 1] = string.format("%s %d/%d: %s", t.name, t.rank, t.max, (t.desc or "(no text)"):sub(1, 200))
  end
end

GX.defenseBase = defenseBase
HunterHelperGX = GX

local function createRow(idx, s)
  local label, invID = s[1], s[2]
  local row = CreateFrame("Frame", nil, content)
  row:SetSize(730, ROW_H)
  row:SetPoint("TOPLEFT", 0, -(idx - 1) * ROW_H)
  row.bg = row:CreateTexture(nil, "BACKGROUND")
  row.bg:SetPoint("TOPLEFT", 0, -3)
  row.bg:SetPoint("BOTTOMRIGHT", 0, 3)
  if idx % 2 == 0 then
    setColor(row.bg, 0.040, 0.048, 0.072, 1)
  else
    setColor(row.bg, 0.032, 0.038, 0.056, 1)
  end
  row.stripe = row:CreateTexture(nil, "ARTWORK")
  row.stripe:SetPoint("TOPLEFT", 0, -3)
  row.stripe:SetPoint("BOTTOMLEFT", 0, 3)
  row.stripe:SetWidth(5)
  row.chip = row:CreateTexture(nil, "ARTWORK")
  row.chip:SetPoint("TOPLEFT", 580, -8); row.chip:SetSize(130, 18)
  row.chipT = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  row.chipT:SetPoint("TOPLEFT", 580, -11); row.chipT:SetWidth(130); row.chipT:SetJustifyH("CENTER")
  row.chip:Hide(); row.chipT:Hide()
  row.line = row:CreateTexture(nil, "BORDER")
  row.line:SetPoint("BOTTOMLEFT", 0, 0)
  row.line:SetPoint("BOTTOMRIGHT", 0, 0)
  row.line:SetHeight(1)
  setColor(row.line, 0.15, 0.18, 0.25, 1)

  local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  lbl:SetPoint("TOPLEFT", 6, -10)
  lbl:SetWidth(76)
  lbl:SetJustifyH("LEFT")
  lbl:SetText(label)
  row.lbl, row.labelBase = lbl, label

  local pick = flatButton(row, 80, 20, "Top BiS", true)
  pick:SetPoint("TOPLEFT", 4, -30)
  pick:SetScript("OnClick", function(self) openMenu(label, self) end)
  row.enchBtn = flatButton(row, 80, 20, "Enchantments", true)
  row.enchBtn:SetPoint("TOPLEFT", 4, -78)
  row.enchBtn:SetScript("OnClick", function(self) openEnchantMenu(label, self) end)
  row.enchBtn:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("Enchantments - " .. label)
    local cn = chosenEnchantName(label)
    local ce = cn and findEnchant(label, cn)
    if ce then
      GameTooltip:AddLine(cn, 0.4, 0.8, 1)
      GameTooltip:AddLine(GX.enchFx(ce) or "stats not readable", 1, 1, 1, true)
    else
      GameTooltip:AddLine("None selected. Click to pick one.", 0.6, 0.6, 0.6)
    end
    local ke = GX.kitFor(label)
    if ke and ke.name ~= cn then
      GameTooltip:AddLine(" ")
      GameTooltip:AddLine("Kit: " .. ke.name .. " - " .. (GX.enchFx(ke) or "stats not readable"), 0.7, 0.75, 0.85, true)
    end
    GameTooltip:Show()
  end)
  row.enchBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
  row.enchBtn:Hide()
  row.cmpBtn = flatButton(row, 80, 20, "Compare", true)
  row.cmpBtn:SetPoint("TOPLEFT", 4, -54)
  row.cmpBtn:SetScript("OnClick", function()
    local o = DB().gearOpen or {}
    DB().gearOpen = o
    o[label] = (not o[label]) or nil
    if GX.refresh then GX.refresh() end
  end)
  row.cmpBtn:Hide()

  -- warning dot (hover for details)
  local warn = CreateFrame("Button", nil, row)
  warn:SetSize(12, 12)
  warn:SetPoint("TOPLEFT", 86 + 30, -2)
  warn.tex = warn:CreateTexture(nil, "OVERLAY")
  warn.tex:SetAllPoints()
  setColor(warn.tex, 1, 0.65, 0.1, 1)
  warn:Hide()
  warn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("Needs attention")
    for _, t in ipairs(row.warnings or {}) do GameTooltip:AddLine(t, 1, 0.65, 0.1) end
    GameTooltip:Show()
  end)
  warn:SetScript("OnLeave", function() GameTooltip:Hide() end)
  row.warnDot = warn

  local function makeIcon(x)
    local b = CreateFrame("Button", nil, row)
    b:SetSize(36, 36)
    b:SetPoint("TOPLEFT", x, -8)
    b.edge = b:CreateTexture(nil, "BACKGROUND")
    b.edge:SetPoint("TOPLEFT", -2, 2)
    b.edge:SetPoint("BOTTOMRIGHT", 2, -2)
    setColor(b.edge, 0.3, 0.3, 0.35, 1)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints()
    b.tex:SetTexture(slotIcon(label))
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
  end
  local function makeText(x, w)
    local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pcall(function() fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 11, "") end)
    fs:SetPoint("TOPLEFT", x, -8)
    fs:SetWidth(w)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    return fs
  end

  row.curIcon = makeIcon(86)
  row.curText = makeText(128, 190)
  local arrow = row:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  arrow:SetPoint("TOPLEFT", 322, -16)
  arrow:SetText(">")
  row.tgtIcon = makeIcon(342)
  row.tgtText = makeText(384, 190)
  row.diffText = makeText(580, 146)
  row.diffText:ClearAllPoints(); row.diffText:SetPoint("TOPLEFT", 580, -32)
  -- click the slot name or the change column to open or close the full stat list
  local function toggleRow()
    local o = DB().gearOpen or {}
    DB().gearOpen = o
    o[label] = (not o[label]) or nil
    if GX.refresh then GX.refresh() end
  end
  row.expBtn = CreateFrame("Button", nil, row)
  row.expBtn:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
  row.expBtn:SetSize(84, 24)
  row.expBtn:SetScript("OnClick", toggleRow)
  row.expBtn2 = CreateFrame("Button", nil, row)
  row.expBtn2:SetPoint("TOPLEFT", row.diffText, "TOPLEFT", -4, 4)
  row.expBtn2:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
  row.expBtn2:SetScript("OnClick", toggleRow)

  row.layout = function(w)
    local x = math.max(0, (tonumber(w) or 730) - 730)
    local e1 = x * 0.3
    row:SetWidth(730 + x)
    row.curText:SetWidth(190 + e1)
    arrow:ClearAllPoints(); arrow:SetPoint("TOPLEFT", 322 + e1, -16)
    row.tgtIcon:ClearAllPoints(); row.tgtIcon:SetPoint("TOPLEFT", 342 + e1, -8)
    row.tgtText:ClearAllPoints(); row.tgtText:SetPoint("TOPLEFT", 384 + e1, -8); row.tgtText:SetWidth(190 + e1)
    row.diffText:ClearAllPoints(); row.diffText:SetPoint("TOPLEFT", 580 + x * 0.6, -32); row.diffText:SetWidth(146 + x * 0.4)
    row.chip:ClearAllPoints(); row.chip:SetPoint("TOPLEFT", 580 + x * 0.6, -8)
    row.chipT:ClearAllPoints(); row.chipT:SetPoint("TOPLEFT", 580 + x * 0.6, -11)
  end

  row.curIcon:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if try(GX.invLink, "player", invID) then
      GameTooltip:SetInventoryItem("player", GX.realInv(invID))
    else
      GameTooltip:SetText(label)
    end
    GameTooltip:Show()
  end)
  row.tgtIcon:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if row.targetID then
      GameTooltip:SetHyperlink("item:" .. row.targetID)
      GameTooltip:AddLine("wowhead.com/classic/item=" .. row.targetID, 0.5, 0.5, 0.5)
    else
      GameTooltip:SetText(label .. ": no target set")
    end
    GameTooltip:Show()
  end)
  -- shift-click an icon or the item name to link it in chat
  local function linkOf(which)
    if which == "cur" then return try(GX.invLink, "player", invID) end
    if row.targetID then local _, l = itemInfo(row.targetID); return l end
  end
  local function shiftLink(which)
    if not GX.shiftDown() then return end
    local link = linkOf(which)
    if link then GX.insertLink(link) end
  end
  row.curIcon:SetScript("OnClick", function() shiftLink("cur") end)
  row.tgtIcon:SetScript("OnClick", function() shiftLink("tgt") end)
  local function nameBtn(fs, which, icon)
    local nb = CreateFrame("Button", nil, row)
    nb:SetPoint("TOPLEFT", fs, "TOPLEFT", 0, 0)
    nb:SetPoint("TOPRIGHT", fs, "TOPRIGHT", 0, 0)
    nb:SetHeight(13)
    nb:SetScript("OnClick", function() shiftLink(which) end)
    nb:SetScript("OnEnter", function(self)
      local o = icon:GetScript("OnEnter")
      if o then o(icon) end
    end)
    nb:SetScript("OnLeave", function() GameTooltip:Hide() end)
  end
  nameBtn(row.curText, "cur", row.curIcon)
  nameBtn(row.tgtText, "tgt", row.tgtIcon)
  return row
end

-- Gear view shows the summary card and column titles; the other views use that space.
local function applyLayout()
  if not frame then return end
  local gear = viewMode == "gear" and not showingReport
  local top = gear and -246 or -100
  for _, w in ipairs({ ui.card, ui.cardEdge, ui.cardHi, ui.cardLo, ui.colbar, summary, upText, bagText, warnText, ui.swapLbl }) do
    if gear then w:Show() else w:Hide() end
  end
  if not gear then for _, c in ipairs(summaryCells) do c:Hide() end for _, t in ipairs(ui.tiles or {}) do t:Hide() end end
  for _, sc in ipairs({ cmpScroll, repScroll, CV.scroll }) do
    sc:ClearAllPoints()
    sc:SetPoint("TOPLEFT", 14, top)
    sc:SetPoint("BOTTOMRIGHT", -32, 40)
  end
  if ui.inset then
    ui.inset:ClearAllPoints()
    ui.inset:SetPoint("TOPLEFT", 11, top + 3)
    ui.inset:SetPoint("BOTTOMRIGHT", -11, 37)
  end
end

local function setMode(report)
  showingReport = report
  if CV.scroll then CV.scroll:Hide() end
  if report then
    cmpScroll:Hide()
    repScroll:Show()
    copyBtn:SetText("Back")
  else
    repScroll:Hide()
    cmpScroll:Show()
    copyBtn:SetText("Copy report")
  end
  applyLayout()
end

local function showReportText(text)
  editBox:SetText(text)
  setMode(true)
  editBox:SetFocus()
  editBox:HighlightText()
end

-- ===== readable "List changes" view with hoverable items =====
CV.C = { text = "e8eaf0", date = "ffd100", add = "4ade80", rem = "ff7b7b", bm = "ffb454", mm = "6cb8ff", sv = "7ee08a", unk = "9bd1ff", dim = "8b90a0" }
function CV.itemNameMap()
  local map, names = {}, {}
  for _, perSpec in pairs(DATA.lists or {}) do
    for _, list in pairs(perSpec) do
      for _, o in ipairs(list) do
        if o.name and o.id and not map[o.name] then map[o.name] = o.id; names[#names + 1] = o.name end
      end
    end
  end
  table.sort(names, function(a, b) return #a > #b end)
  return map, names
end
-- split a change line into word tokens and item tokens
function CV.tokens(body)
  local map, names = CV.itemNameMap()
  local out = {}
  local function words(txt)
    for w in txt:gmatch("%S+") do
      local col = CV.C.text
      local shown = w
      if w:find("^added") then col = CV.C.add
      elseif w:find("^removed") then col = CV.C.rem
      elseif w == "BM" then col = CV.C.bm
      elseif w == "MM" then col = CV.C.mm
      elseif w == "Surv" then col = CV.C.sv end
      out[#out + 1] = { text = shown, color = col }
    end
  end
  while #body > 0 do
    local bestA, bestB, bestName
    for _, nm in ipairs(names) do
      local x, y = body:find(nm, 1, true)
      if x and (not bestA or x < bestA or (x == bestA and #nm > #bestName)) then bestA, bestB, bestName = x, y, nm end
    end
    if not bestA then words(body); break end
    words(body:sub(1, bestA - 1))
    out[#out + 1] = { item = map[bestName], text = bestName }
    body = body:sub(bestB + 1)
  end
  return out
end
function CV.getFs()
  CV.fsUsed = CV.fsUsed + 1
  local f = CV.fsPool[CV.fsUsed]
  if not f then f = CV.child:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); CV.fsPool[CV.fsUsed] = f end
  f:Show()
  return f
end
function CV.getBtn()
  CV.btnUsed = CV.btnUsed + 1
  local b = CV.btnPool[CV.btnUsed]
  if not b then
    b = CreateFrame("Button", nil, CV.child)
    b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    b.fs:SetPoint("LEFT", 0, 0)
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(1, 1, 1, 0.12)
    b:SetScript("OnEnter", function(self)
      if not self.itemID then return end
      GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
      GameTooltip:SetHyperlink("item:" .. self.itemID)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnClick", function(self)
      if not self.itemID then return end
      local _, link = itemInfo(self.itemID)
      if GX.shiftDown() and link then GX.insertLink(link) end
    end)
    CV.btnPool[CV.btnUsed] = b
  end
  b:Show()
  return b
end
function CV.layout()
  CV.fsUsed, CV.btnUsed = 0, 0
  for _, f in ipairs(CV.fsPool) do f:Hide() end
  for _, b in ipairs(CV.btnPool) do b:Hide() end
  local W = tonumber(CV.scroll:GetWidth()) or 0
  if W < 200 then W = (tonumber(frame:GetWidth()) or 900) - 50 end
  CV.child:SetWidth(W)
  local LH, SP, INDENT = 17, 5, 16
  local y, x = 6, 0
  local function plain(txt, col, indent)
    local f = CV.getFs()
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", CV.child, "TOPLEFT", indent or 6, -y)
    f:SetText("|cff" .. col .. txt .. "|r")
    y = y + LH
  end
  plain("Latest changes to the gear lists  (lists updated " .. tostring(DATA.updated or "?") .. ")", CV.C.date)
  -- a check with nothing new shows as ONE line that just moves to the newest check date; it never pushes older updates off
  do
    local newest = ""
    for _, c in ipairs(DATA.changes or {}) do
      local d = tostring(c):match("^(%d%d%d%d%-%d%d%-%d%d):")
      if d and d > newest then newest = d end
    end
    local chk = tostring(DATA.updated or "")
    if chk:match("^%d%d%d%d%-%d%d%-%d%d$") and chk > newest then
      plain(chk .. ": checked, no new changes to the gear lists.", CV.C.dim)
    end
  end
  plain("Hover an item name to see its stats. Shift-click an item to link it in chat.", CV.C.dim)
  y = y + 8
  local function renderList(list, heading)
  plain(heading, CV.C.date)
  y = y + 2
  local lastDate
  -- group by date, newest date first, keeping the written order inside each date
  local ordered = {}
  for i, c in ipairs(list) do
    local d, body = tostring(c):match("^(%d%d%d%d%-%d%d%-%d%d):%s*(.*)$")
    local bd = body or tostring(c)
    -- inside a day: general notes first, then Protection, then Retribution
    local r = bd:find("^BM") and 2 or (bd:find("^MM") and 3 or (bd:find("^Surv") and 4 or 1))
    ordered[#ordered + 1] = { d = d or "0000-00-00", body = bd, i = i, r = r }
  end
  table.sort(ordered, function(a, b)
    if a.d ~= b.d then return a.d > b.d end
    if a.r ~= b.r then return a.r < b.r end
    return a.i < b.i
  end)
  -- keep only the 5 newest update days; older ones drop off
  do
    local keep, nDays, lastD = {}, 0, nil
    for _, o in ipairs(ordered) do
      if o.d ~= lastD then nDays = nDays + 1; lastD = o.d end
      if nDays <= 5 then keep[#keep + 1] = o end
    end
    ordered = keep
  end
  for _, o in ipairs(ordered) do
    local d, body = o.d, o.body
    if d ~= lastDate then
      if lastDate then y = y + 8 end
      plain("== " .. (d == "0000-00-00" and "Undated" or d) .. " ==", CV.C.date)
      lastDate = d
    end
    -- bullet then flowing words
    local bullet = CV.getFs()
    bullet:ClearAllPoints(); bullet:SetPoint("TOPLEFT", CV.child, "TOPLEFT", 6, -y)
    bullet:SetText("|cff" .. CV.C.dim .. "-|r")
    x = INDENT
    for _, t in ipairs(CV.tokens(body)) do
      if t.item then
        local b = CV.getBtn()
        b.itemID = t.item
        local name, _, q = itemInfo(t.item)
        if not name then requestLoad(t.item) end
        b.fs:SetText("|cff" .. (name and qhex(q) or CV.C.unk) .. "[" .. t.text .. "]|r")
        local w = (tonumber(b.fs:GetStringWidth()) or 80) + 2
        if x + w > W - 8 and x > INDENT then x = INDENT; y = y + LH end
        b:SetSize(w, LH - 2)
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", CV.child, "TOPLEFT", x, -y)
        x = x + w + 5
      else
        local f = CV.getFs()
        f:SetText("|cff" .. t.color .. t.text .. "|r")
        local w = (tonumber(f:GetStringWidth()) or 40)
        if x + w > W - 8 and x > INDENT then x = INDENT; y = y + LH end
        f:ClearAllPoints(); f:SetPoint("TOPLEFT", CV.child, "TOPLEFT", x, -y)
        x = x + w + 5
      end
    end
    y = y + LH + SP
  end
  if #list == 0 then plain("No changes recorded yet.", CV.C.text) end
  end
  local app = (FatchysClassHelper and FatchysClassHelper.appChanges) or {}
  if #app > 0 then
    renderList(app, "APP CHANGES  (all classes: looks, stability, features)")
    y = y + 14
  end
  renderList(DATA.changes or {}, "HUNTER LIST CHANGES  (gear lists for this class only)")
  CV.child:SetHeight(y + 10)
end
function CV.show()
  if not CV.scroll then
    CV.fsPool, CV.btnPool, CV.fsUsed, CV.btnUsed = {}, {}, 0, 0
    CV.scroll = CreateFrame("ScrollFrame", "HunterHelperChangesScroll", frame, "UIPanelScrollFrameTemplate")
    CV.scroll:SetPoint("TOPLEFT", 14, -100)
    CV.scroll:SetPoint("BOTTOMRIGHT", -32, 40)
    CV.scroll.bg = CV.scroll:CreateTexture(nil, "BACKGROUND")
    CV.scroll.bg:SetAllPoints()
    setColor(CV.scroll.bg, 0.022, 0.027, 0.040, 0.9)
    CV.child = CreateFrame("Frame", nil, CV.scroll)
    CV.child:SetSize(800, 100)
    CV.scroll:SetScrollChild(CV.child)
    CV.scroll:Hide()
  end
  setMode(true)
  repScroll:Hide()
  CV.scroll:Show()
  if GX.markChangesSeen then pcall(GX.markChangesSeen) end
  CV.layout()
  CV.scroll:SetVerticalScroll(0)
  if C_Timer and C_Timer.After then C_Timer.After(0.05, function() if CV.scroll:IsShown() then CV.layout() end end) end
end

-- ===== saved gear sets =====
local MAX_SETS = 6
local function setStore()
  local db = DB()
  db.sets = db.sets or {}
  db.sets[spec] = db.sets[spec] or {}
  return db.sets[spec]
end

saveSetNamed = function(nm, kind)
  local store = setStore()
  local n = 0
  for _ in pairs(store) do n = n + 1 end
  if not store[nm] and n >= MAX_SETS then
    print("|cffff4040Fatchy's Gear & Class Helper:|r you already have " .. MAX_SETS .. " " .. SPECS[spec] .. " sets. Delete one first.")
    return
  end
  local set = {}
  if kind == "equipped" then
    for _, sl in ipairs(SLOTS) do
      local link = try(GX.invLink, "player", sl[2])
      local id = link and tonumber(link:match("item:(%d+)"))
      if id then set[sl[1]] = id end
    end
  else
    for k, v in pairs(getTargets()) do set[k] = v end
  end
  store[nm] = set
  print("|cff00ff00Fatchy's Gear & Class Helper:|r saved " .. SPECS[spec] .. " set '" .. nm .. "'.")
end

local setsMenu, setsCatcher
local function closeSets()
  if setsMenu then setsMenu:Hide() end
  if setsCatcher then setsCatcher:Hide() end
end

local function loadSet(nm)
  local set = setStore()[nm]
  if not set then return end
  local t = {}
  for k, v in pairs(set) do
    t[k] = v
    requestLoad(v)
  end
  local db = DB()
  db.specTargets = db.specTargets or {}
  db.specTargets[spec] = t
  closeSets()
  refresh()
end

local function openSets(anchor)
  if not setsMenu then
    setsCatcher = CreateFrame("Button", nil, UIParent)
    setsCatcher:SetAllPoints(UIParent)
    setsCatcher:SetFrameStrata("FULLSCREEN")
    setsCatcher:SetScript("OnClick", closeSets)
    setsCatcher:Hide()
    setsMenu = CreateFrame("Frame", "HunterHelperSetsMenu", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    setsMenu:SetFrameStrata("FULLSCREEN_DIALOG")
    setsMenu:SetWidth(300)
    setsMenu:EnableMouse(true)
    if setsMenu.SetBackdrop then
      setsMenu:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 14,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
      })
      if setsMenu.SetBackdropColor then setsMenu:SetBackdropColor(0.035, 0.035, 0.045, 1) end
      if setsMenu.SetBackdropBorderColor then setsMenu:SetBackdropBorderColor(0.5, 0.5, 0.55, 1) end
    end
    setsMenu:SetScript("OnHide", function() if setsCatcher then setsCatcher:Hide() end end)
    setsMenu.items = {}
    for i = 1, 2 + MAX_SETS * 2 do
      local b = CreateFrame("Button", nil, setsMenu)
      b:SetSize(286, 22)
      b:SetPoint("TOPLEFT", 7, -7 - (i - 1) * 22)
      b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      b.text:SetPoint("LEFT", 4, 0)
      b.hl = b:CreateTexture(nil, "HIGHLIGHT")
      b.hl:SetAllPoints()
      setColor(b.hl, 1, 1, 1, 0.18)
      setsMenu.items[i] = b
    end
    setsMenu:Hide()
    tinsert(UISpecialFrames, "HunterHelperSetsMenu")
  end
  if setsMenu:IsShown() then closeSets() return end
  local entries = {
    { "|cffffd100Save current targets as a set...|r", function() closeSets(); openSetName("targets") end },
    { "|cffffd100Save equipped gear as a set...|r", function() closeSets(); openSetName("equipped") end },
  }
  local names = {}
  for nm in pairs(setStore()) do names[#names + 1] = nm end
  table.sort(names)
  for _, nm in ipairs(names) do
    entries[#entries + 1] = { "Load: " .. nm, function() loadSet(nm) end }
  end
  for _, nm in ipairs(names) do
    entries[#entries + 1] = { "|cffff8080Delete: " .. nm .. "|r", function()
      setStore()[nm] = nil
      closeSets()
    end }
  end
  for i, b in ipairs(setsMenu.items) do
    local e = entries[i]
    if e then
      b.text:SetText(e[1])
      b:SetScript("OnClick", e[2])
      b:Show()
    else
      b:Hide()
    end
  end
  setsMenu:SetHeight(#entries * 22 + 14)
  setsMenu:ClearAllPoints()
  setsMenu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
  setsCatcher:Show()
  setsMenu:Show()
end

-- ===== main window =====
local specBtns, viewBtns, updatedText
local function updateTabs()
  if ui.updateToggles then ui.updateToggles() end
  if not specBtns then return end
  for k, b in pairs(specBtns) do
    b:SetText((k == spec and "|cff1a1405" or "|cff8b93a7") .. SPECS[k] .. "|r")
    -- dark text on the gold tab blurs with the default black shadow, so drop the shadow on the active tab
    if b.fs and b.fs.SetShadowOffset then if k == spec then b.fs:SetShadowOffset(0, 0) else b.fs:SetShadowOffset(1, -1) end end
    if k == spec then b:LockHighlight() else b:UnlockHighlight() end
  end
  local names = { gear = "Gear", stats = "Stats", quests = "Quests", talents = "Talents", runs = "Dungeons", raids = "Raids", smith = "Blacksmith", mine = "Mining", leather = "Leather", skin = "Skinning", ench = "Enchanting", alch = "Alchemy", tail = "Tailoring", eng = "Engineering", cook = "Cooking", faid = "First Aid", herb = "Herbalism", fish = "Fishing" }
  for k, b in pairs(viewBtns) do
    if k == "smith" then
      local okS, hasS = pcall(function() return FatchysSmith and FatchysSmith.has() end)
      if okS and hasS then b:Show() else b:Hide() end
    end
    if k == "mine" or k == "leather" or k == "skin" or k == "ench" or k == "alch" or k == "tail" or k == "eng" or k == "cook" or k == "faid" or k == "herb" or k == "fish" then
      local order = { "smith", "mine", "leather", "skin", "ench", "alch", "tail", "eng", "cook", "faid", "herb", "fish" }
      local mods = { smith = FatchysSmith, mine = FatchysMine, leather = FatchysLeather, skin = FatchysSkin, ench = FatchysEnchant, alch = FatchysAlch, tail = FatchysTailor, eng = FatchysEngineer, cook = FatchysCook, faid = FatchysFirstAid, herb = FatchysHerb, fish = FatchysFish }
      local off, shown = 150, false
      for _, key in ipairs(order) do
        local m = mods[key]
        local okH, has = pcall(function() return m and m.has() end)
        if key == k then shown = (okH and has) and true or false; break end
        if okH and has then off = off + 34 end
      end
      if shown then b:ClearAllPoints(); b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -off); b:Show() else b:Hide() end
    end
    b:SetText((k == viewMode and "|cffffffff" or "|cff8b93a7") .. names[k] .. "|r")
    if k == viewMode then b:LockHighlight(); b.mark:Show() else b:UnlockHighlight(); b.mark:Hide() end
  end
end

local function savePosition()
  if not frame then return end
  local db = DB()
  local point, _, relPoint, x, y = frame:GetPoint()
  db.pos = { point = point, relPoint = relPoint, x = x, y = y }
  db.size = { w = frame:GetWidth(), h = frame:GetHeight() }
end

local resizePending = false
local function delayedRefresh(sec, fn)
  if C_Timer and C_Timer.After then C_Timer.After(sec, fn) else fn() end
end
local function applyWidth(w)
  w = math.max(730, tonumber(w) or 730)
  if content then content:SetWidth(w) end
  if rows then for _, r in ipairs(rows) do r.layout(w) end end
  for _, h in ipairs(ui.sections) do h:SetWidth(w) end
  if ui.colbar then
    local x = w - 730
    local pos = { 8, 86, 342 + x * 0.3, 580 + x * 0.6 }
    for i, fs in ipairs(ui.cols) do
      fs:ClearAllPoints()
      fs:SetPoint("LEFT", ui.colbar, "LEFT", pos[i], 0)
    end
  end
end

local function createFrame()
  frame = CreateFrame("Frame", "HunterHelperFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  local db = DB()
  local sz = db.size
  frame:SetSize(math.max(820, sz and sz.w or 860), math.max(520, sz and sz.h or 700))
  if db.pos and db.pos.point then
    frame:SetPoint(db.pos.point, UIParent, db.pos.relPoint or db.pos.point, db.pos.x or 0, db.pos.y or 0)
  else
    frame:SetPoint("CENTER")
  end
  frame:SetFrameStrata("DIALOG")
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:SetClampedToScreen(true)
  pcall(frame.SetResizable, frame, true)
  if frame.SetResizeBounds then pcall(frame.SetResizeBounds, frame, 820, 520, 1200, 1100)
  elseif frame.SetMinResize then pcall(frame.SetMinResize, frame, 820, 520) end
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); savePosition() end)
  if frame.SetBackdrop then
    frame:SetBackdrop({
      bgFile = "Interface\\Buttons\\WHITE8X8",
      edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      tile = true, tileSize = 16, edgeSize = 14,
      insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    if frame.SetBackdropColor then frame:SetBackdropColor(0.022, 0.027, 0.040, 1) end
    if frame.SetBackdropBorderColor then frame:SetBackdropBorderColor(0.15, 0.18, 0.25, 1) end
  end

  local function strip(layer, x1, y1, x2, h, r, g, b, a)
    local t = frame:CreateTexture(nil, layer)
    t:SetPoint("TOPLEFT", x1, y1)
    t:SetPoint("TOPRIGHT", x2, y1)
    t:SetHeight(h)
    setColor(t, r, g, b, a)
    return t
  end
  local function text(parent, font, point, x, y, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint(point, x, y)
    fs:SetJustifyH(justify or "LEFT")
    return fs
  end

  -- header: logo, name, spec switch
  strip("BACKGROUND", 4, -4, -4, 56, 0.040, 0.048, 0.072, 1)
  strip("ARTWORK", 4, -60, -4, 1, 0.15, 0.18, 0.25, 1)
  -- depth: light edge on top of the header, shadow under it, a soft drop shadow around the whole window
  strip("ARTWORK", 4, -5, -4, 1, 1, 1, 1, 0.08)
  strip("ARTWORK", 4, -61, -4, 3, 0, 0, 0, 0.35)
  do
    local sh = CreateFrame("Frame", nil, frame)
    sh:SetAllPoints(frame)
    sh:SetFrameLevel(math.max(0, (tonumber(frame:GetFrameLevel()) or 1) - 1))
    for i, o in ipairs({ 3, 6, 9, 12 }) do
      local t = sh:CreateTexture(nil, "BACKGROUND")
      t:SetPoint("TOPLEFT", frame, "TOPLEFT", -o, o - 4)
      t:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", o, -o - 4)
      setColor(t, 0, 0, 0, 0.13)
    end
  end
  local logoEdge = frame:CreateTexture(nil, "ARTWORK")
  logoEdge:SetSize(48, 48)
  logoEdge:SetPoint("TOPLEFT", 12, -8)
  setColor(logoEdge, 1, 0.82, 0, 1)
  local logo = frame:CreateTexture(nil, "OVERLAY")
  logo:SetSize(44, 44)
  logo:SetPoint("TOPLEFT", 14, -10)
  logo:SetTexture("Interface\\Icons\\Ability_Marksmanship")
  local title = text(frame, "GameFontNormalLarge", "TOPLEFT", 70, -15)
  title:SetText("Fatchy's Gear & Class Helper  |cff8b90a0v" .. GX.VERSION .. "|r")
  updatedText = text(frame, "GameFontHighlightSmall", "TOPLEFT", 70, -37)

  local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -4, -4)
  -- hide the window directly (same as Esc), so the X also works in combat
  close:SetScript("OnClick", function() frame:Hide() end)

  specBtns, viewBtns = {}, {}
  local function tab(point, x, y, w, key, tbl, onclick)
    local b = flatButton(frame, w, 26, nil)
    b:SetPoint(point, x, y)
    b:SetScript("OnClick", function() onclick(key) end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    if tbl == viewBtns then
      -- real tabs: the open one is taller, lit, and joins the panel below; the others sit lower and darker
      b.mark:SetPoint("TOPLEFT", 1, -1)
      b.mark:SetPoint("TOPRIGHT", -1, -1)
      b.mark:SetHeight(3)
      b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
      local function place(active)
        b:ClearAllPoints()
        if active then b:SetPoint(point, x, y + 4); b:SetHeight(31) else b:SetPoint(point, x, y); b:SetHeight(27) end
      end
      local lock, unlock = b.LockHighlight, b.UnlockHighlight
      b.LockHighlight = function(self) place(true); lock(self) end
      b.UnlockHighlight = function(self) place(false); unlock(self) end
      place(false)
    else
      b.mark:SetPoint("BOTTOMLEFT", 6, 2)
      b.mark:SetPoint("BOTTOMRIGHT", -6, 2)
      b.mark:SetHeight(3)
      b.base = { 0.058, 0.070, 0.102, 1 }; b.hover = { 0.100, 0.120, 0.170, 1 }; b.lockc = { 0.90, 0.72, 0.25, 1 }
      b.mark:Hide()
    end
    b.paint(false)
    tbl[key] = b
  end
    local function setSpec(k)
    if spec == k then return end
    spec = k
    DB().spec = k
    closeMenu(); closeSets()
    if showingReport then setMode(false) end
    updateTabs()
    refresh()
  end
  local function setView(k)
    viewMode = k
    DB().view = k
    closeMenu(); closeSets()
    if showingReport then setMode(false) end
    updateTabs()
    applyLayout()
    refresh()
    if cmpScroll and cmpScroll.SetVerticalScroll then cmpScroll:SetVerticalScroll(0) end
  end
  tab("TOPRIGHT", -276, -18, 112, "bm", specBtns, setSpec)
  tab("TOPRIGHT", -160, -18, 112, "mm", specBtns, setSpec)
  tab("TOPRIGHT", -44, -18, 112, "sv", specBtns, setSpec)

  -- navigation row: views on the left, gear options on the right
  tab("TOPLEFT", 14, -68, 82, "gear", viewBtns, setView)
  tab("TOPLEFT", 100, -68, 82, "stats", viewBtns, setView)
  tab("TOPLEFT", 186, -68, 82, "quests", viewBtns, setView)
  tab("TOPLEFT", 272, -68, 82, "talents", viewBtns, setView)
  tab("TOPLEFT", 358, -68, 82, "runs", viewBtns, setView)
  tab("TOPLEFT", 444, -68, 82, "raids", viewBtns, setView)
  -- the Blacksmith tab hangs off the outside right edge of the window, like a folder tab
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -150)
    b:SetScript("OnClick", function() setView("smith") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.smith = b
  end
  -- the Mining tab hangs under the Blacksmith tab (or takes its place when there is no Blacksmithing)
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("mine") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.mine = b
  end
  -- the Leather tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("leather") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.leather = b
  end
  -- the Skin tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("skin") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.skin = b
  end
  -- the Enchanting tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("ench") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.ench = b
  end
  -- the Alchemy tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("alch") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.alch = b
  end
  -- the Tailoring tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("tail") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.tail = b
  end
  -- the Engineering tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("eng") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.eng = b
  end
  -- the Cooking tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("cook") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.cook = b
  end
  -- the First Aid tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("faid") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.faid = b
  end
  -- the Herbalism tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("herb") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.herb = b
  end
  -- the Fishing tab hangs under the other profession tabs
  do
    local b = flatButton(frame, 94, 30, nil, true)
    b:SetPoint("TOPLEFT", frame, "TOPRIGHT", -1, -184)
    b:SetScript("OnClick", function() setView("fish") end)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetPoint("TOPRIGHT", -1, -1)
    b.mark:SetPoint("BOTTOMRIGHT", -1, 1)
    b.mark:SetWidth(3)
    setColor(b.mark, 0.90, 0.72, 0.25, 1)
    b.base = { 0.018, 0.022, 0.034, 1 }; b.hover = { 0.050, 0.060, 0.088, 1 }; b.lockc = { 0.058, 0.070, 0.102, 1 }
    local lock, unlock = b.LockHighlight, b.UnlockHighlight
    b.LockHighlight = function(self) self:SetWidth(102); lock(self) end
    b.UnlockHighlight = function(self) self:SetWidth(94); unlock(self) end
    b.paint(false)
    viewBtns.fish = b
  end

  local setsBtn = flatButton(frame, 76, 26, "Sets v")
  setsBtn:SetPoint("TOPRIGHT", -14, -68)
  setsBtn:SetScript("OnClick", function(self) openSets(self) end)
  local function rfText()
    local rf = DB().raidFilter or "all"
    return "Raid gear: " .. (rf == "all" and "Shown" or rf == "none" and "Hidden" or "Only")
  end
  local raidBtn = flatButton(frame, 130, 26, rfText())
  raidBtn:SetPoint("RIGHT", setsBtn, "LEFT", -4, 0)
  raidBtn:SetScript("OnClick", function(self)
    local rf = DB().raidFilter or "all"
    DB().raidFilter = (rf == "all" and "none") or (rf == "none" and "only") or "all"
    self:SetText(rfText())
    closeMenu()
    refresh()
  end)
  -- footer: tools
  local function foot(w, label, point, to, toPoint, x, y, onclick)
    local b = flatButton(frame, w, 22, label, true)
    b:SetPoint(point, to, toPoint, x, y)
    b:SetScript("OnClick", onclick)
    return b
  end
  local refreshBtn = foot(70, "Refresh", "BOTTOMLEFT", frame, "BOTTOMLEFT", 14, 10, function()
    if not showingReport then lineCache, bagCache, talentCache = {}, nil, nil; refresh() end
  end)
  local chgBtn = foot(110, "List changes", "LEFT", refreshBtn, "RIGHT", 4, 0, function()
    CV.show()
  end)
  copyBtn = foot(96, "Copy report", "LEFT", chgBtn, "RIGHT", 4, 0, function()
    if showingReport then
      setMode(false)
      refresh()
    else
      local ok, result = pcall(buildReport)
      showReportText(ok and result or ("Fatchy's Gear & Class Helper error:\n" .. tostring(result)))
    end
  end)
  foot(60, "Debug", "LEFT", copyBtn, "RIGHT", 4, 0, function()
    local out = { "Fatchy's Gear & Class Helper debug report (copy this with Ctrl+C and send it to Claude)", "Spec: " .. spec .. "  View: " .. viewMode,
      "Level: " .. tostring(num(try(UnitLevel, "player"))), "Raid filter: " .. tostring(DB().raidFilter or "all"), "", "-- stats panel --" }
    local okP, lines = pcall(GX.projectionLines)
    if okP then for _, l in ipairs(lines) do out[#out + 1] = l end else out[#out + 1] = "stat panel error: " .. tostring(lines) end
    out[#out + 1] = ""
    local okD, dtxt = pcall(buildDebug)
    out[#out + 1] = okD and dtxt or ("debug error: " .. tostring(dtxt))
    showReportText(table.concat(out, "\n"))
  end)
  local resetBtn = foot(100, "Reset window", "BOTTOMRIGHT", frame, "BOTTOMRIGHT", -32, 10, function()
    frame:ClearAllPoints()
    frame:SetPoint("CENTER")
    frame:SetSize(860, 700)
    savePosition()
    applyWidth(tonumber(cmpScroll:GetWidth()) or 814)
    refresh()
  end)
  ui.miniBtn = foot(76, "Mini bar", "RIGHT", resetBtn, "LEFT", -4, 0, function()
    local m = GX.createMini()
    if m:IsShown() then m:Hide(); DB().miniShown = false else m:Show(); DB().miniShown = true end
    refresh()
  end)

  -- on/off switches; they run the same commands as typing /hunteralert and /huntertip
  local function switch(cmd, key, to, tipTitle, tipText)
    local b = foot(96, "", "RIGHT", to, "LEFT", -4, 0, function() SlashCmdList[cmd](DB()[key] and "on" or "off") end)
    b:SetScript("OnEnter", function(self)
      self.paint(true)
      GameTooltip:SetOwner(self, "ANCHOR_TOP")
      GameTooltip:SetText(tipTitle)
      GameTooltip:AddLine(tipText, 1, 1, 1, true)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function(self) self.paint(false); GameTooltip:Hide() end)
    return b
  end
  local miniBtn = ui.miniBtn
  local alertBtn = switch("HUNTERALERT", "alertOff", miniBtn, "BiS alerts", "Banner and sound when you pick up a BiS item, or one comes up for a loot roll.")
  local tipBtn = switch("HUNTERTIP", "tipOff", alertBtn, "BiS tooltip line", "Shows where an item ranks on your lists when you hover it.")
  -- the whole button turns green when on, red when off
  local function paintSwitch(btn, name, off)
    btn.base = { 0.058, 0.070, 0.102, 1 }
    btn.hover = { 0.100, 0.120, 0.170, 1 }
    btn:SetText("|cffe8eaf0" .. name .. "|r  " .. (off and "|cff6b7080Off|r" or "|cff7fe08aOn|r"))
    btn.paint(false)
  end
  ui.updateToggles = function()
    paintSwitch(alertBtn, "Alerts", DB().alertOff)
    paintSwitch(tipBtn, "Tooltip", DB().tipOff)
  end
  ui.updateToggles()

  -- summary card (Gear view)
  -- a texture (not a child frame) so the text on top of it stays visible
  ui.card = frame:CreateTexture(nil, "BORDER")
  ui.card:SetPoint("TOPLEFT", 14, -98)
  ui.card:SetPoint("TOPRIGHT", -14, -98)
  ui.card:SetHeight(126)
  setColor(ui.card, 0.040, 0.048, 0.072, 1)
  ui.cardEdge = frame:CreateTexture(nil, "BACKGROUND")
  ui.cardEdge:SetPoint("TOPLEFT", ui.card, "TOPLEFT", -1, 1)
  ui.cardEdge:SetPoint("BOTTOMRIGHT", ui.card, "BOTTOMRIGHT", 1, -2)
  setColor(ui.cardEdge, 0, 0, 0, 0.85)
  ui.cardHi = frame:CreateTexture(nil, "ARTWORK")
  ui.cardHi:SetPoint("TOPLEFT", ui.card, "TOPLEFT", 0, 0)
  ui.cardHi:SetPoint("TOPRIGHT", ui.card, "TOPRIGHT", 0, 0)
  ui.cardHi:SetHeight(1)
  setColor(ui.cardHi, 1, 1, 1, 0.10)
  ui.cardLo = frame:CreateTexture(nil, "ARTWORK")
  ui.cardLo:SetPoint("BOTTOMLEFT", ui.card, "BOTTOMLEFT", 0, 0)
  ui.cardLo:SetPoint("BOTTOMRIGHT", ui.card, "BOTTOMRIGHT", 0, 0)
  ui.cardLo:SetHeight(2)
  setColor(ui.cardLo, 0, 0, 0, 0.4)

  summary = text(frame, "GameFontHighlightSmall", "TOPLEFT", 22, -104)
  summary:SetWidth(660); summary:SetWordWrap(false) -- one line: wide enough for all five counts
  warnText = text(frame, "GameFontHighlightSmall", "TOPRIGHT", -22, -104, "RIGHT")
  warnText:SetWidth(260)
  summaryCells = {}
  for i = 1, 8 do
    local c = CreateFrame("Frame", nil, frame)
    c:SetSize(88, 34)
    c:SetPoint("TOPLEFT", 22 + (i - 1) * 92, -160)
    c.bg = c:CreateTexture(nil, "BACKGROUND")
    c.bg:SetAllPoints()
    setColor(c.bg, 0.058, 0.070, 0.102, 1)
    c.label = c:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    c.label:SetPoint("TOP", 0, -4)
    c.label:SetWidth(84)
    c.value = c:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    c.value:SetPoint("TOP", 0, -17)
    c.value:SetWidth(84)
    c:Hide()
    summaryCells[i] = c
  end
  ui.tiles = {}
  for i = 1, 4 do
    local t = CreateFrame("Frame", nil, frame)
    t:SetSize(228, 32)
    t:SetPoint("TOPLEFT", 22 + (i - 1) * 234, -102)
    t.bg = t:CreateTexture(nil, "BACKGROUND")
    t.bg:SetAllPoints()
    setColor(t.bg, 0.064, 0.076, 0.110, 1)
    t.edge = t:CreateTexture(nil, "ARTWORK")
    t.edge:SetPoint("TOPLEFT"); t.edge:SetPoint("BOTTOMLEFT"); t.edge:SetWidth(3)
    t.val = t:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    t.val:SetPoint("LEFT", 12, 0)
    t.cap = t:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    t.cap:SetPoint("LEFT", t.val, "RIGHT", 8, 0)
    t.cap:SetWidth(150)
    t.cap:SetJustifyH("LEFT")
    t:Hide()
    ui.tiles[i] = t
  end
  local function oneLine(y)
    local fs = text(frame, "GameFontHighlightSmall", "TOPLEFT", 22, y)
    fs:SetPoint("TOPRIGHT", -22, y)
    if fs.SetWordWrap then fs:SetWordWrap(false) end
    return fs
  end
  ui.swapLbl = text(frame, "GameFontNormalSmall", "TOPLEFT", 22, -146)
  ui.swapLbl:SetTextColor(0.55, 0.58, 0.66)
  upText = oneLine(-198)
  bagText = oneLine(-212)

  -- column titles (Gear view)
  ui.colbar = CreateFrame("Frame", nil, frame)
  ui.colbar:SetPoint("TOPLEFT", 14, -226)
  ui.colbar:SetPoint("TOPRIGHT", -32, -226)
  ui.colbar:SetHeight(18)
  local colBg = ui.colbar:CreateTexture(nil, "BACKGROUND")
  colBg:SetAllPoints()
  setColor(colBg, 0.058, 0.070, 0.102, 1)
  for i, name in ipairs({ "SLOT", "WHAT YOU WEAR", "YOUR TARGET", "WHAT CHANGES" }) do
    ui.cols[i] = ui.colbar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    ui.cols[i]:SetText(name)
    if ui.cols[i].SetTextColor then ui.cols[i]:SetTextColor(0.55, 0.58, 0.66) end
  end

  do
    local eb = flatButton(ui.colbar, 84, 16, "Compare all", true)
    eb:SetPoint("RIGHT", ui.colbar, "RIGHT", -2, 0)
    eb:SetScript("OnClick", function()
      local o = DB().gearOpen or {}
      local any = false
      for _, sl in ipairs(SLOTS) do if o[sl[1]] then any = true break end end
      local n = {}
      if not any then for _, sl in ipairs(SLOTS) do n[sl[1]] = true end end
      DB().gearOpen = n
      if GX.refresh then GX.refresh() end
    end)
    ui.expandBtn = eb
  end

  -- live count of Undermine Real (currency tab or bag item), shown above the CHANGE column
  ui.realText = ui.colbar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  ui.realText:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -22, -106)
  ui.realText:SetJustifyH("RIGHT")
  ui.realCount = function()
    local n
    pcall(function()
      if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyListSize then
        for i = 1, C_CurrencyInfo.GetCurrencyListSize() do
          local inf = C_CurrencyInfo.GetCurrencyListInfo(i)
          if inf and inf.name and not inf.isHeader and inf.name:find("Undermine Real") then n = (n or 0) + (inf.quantity or 0) end
        end
      elseif GetCurrencyListSize then
        for i = 1, GetCurrencyListSize() do
          local nm, hdr, _, _, _, cnt = GetCurrencyListInfo(i)
          if nm and not hdr and nm:find("Undermine Real") then n = (n or 0) + (cnt or 0) end
        end
      end
    end)
    if not n then
      local gic = (C_Item and C_Item.GetItemCount) or GetItemCount
      if gic then
        for _, nm in ipairs({ "Tarnished Undermine Real", "Undermine Real" }) do
          local ok, c = pcall(gic, nm, true)
          if ok and c and c > 0 then n = c break end
        end
      end
    end
    return n or 0
  end
  ui.lfNames = { "Beaststalker's Cap", "Beaststalker's Mantle", "Beaststalker's Tunic", "Beaststalker's Bindings", "Beaststalker's Gloves", "Beaststalker's Belt", "Beaststalker's Pants", "Beaststalker's Boots" }
  ui.hasLF = function(piece)
    local gic = (C_Item and C_Item.GetItemCount) or GetItemCount
    if not gic then return false end
    local ok, c = pcall(gic, piece, true)
    if ok and c and c > 0 then return true end
    -- fall back to what the addon saved the last time the bank was open
    local names = ui.bankNames
    if not names then
      names = {}
      for id in pairs(DB().bank or {}) do
        local nm = itemInfo(id)
        if nm then names[nm] = true end
      end
      ui.bankNames = names
    end
    return names[piece] == true
  end
  ui.updateReals = function()
    local sig = ""
    -- the bank-name fallback is rebuilt at most every 15 s (it walks the whole saved bank list)
    local nowT = GetTime and GetTime() or 0
    if nowT - (ui.bnT or -100) > 15 then ui.bankNames = nil; ui.bnT = nowT end
    for _, pc in ipairs(ui.lfNames) do sig = sig .. (ui.hasLF(pc) and "1" or "0") end
    if ui.lastLF ~= sig then
      local first = ui.lastLF == nil
      ui.lastLF = sig
      if not first and refresh then pcall(refresh) end
    end
    local n = ui.realCount()
    if ui.lastReals ~= n then
      local first = ui.lastReals == nil
      ui.lastReals = n
      if not first and refresh then pcall(refresh) end
    end
    ui.realText:SetText("|cffffd100Undermine Real:|r |cffffffff" .. n .. "|r")
  end
  ui.updateReals()
  do
    local tick = 0
    ui.colbar:SetScript("OnUpdate", function(self, el)
      tick = tick + el
      if tick >= 1 then tick = 0; ui.updateReals() end
    end)
    for _, ev in ipairs({ "BAG_UPDATE_DELAYED", "CURRENCY_DISPLAY_UPDATE", "PLAYER_MONEY" }) do pcall(ui.colbar.RegisterEvent, ui.colbar, ev) end
    -- events only mark it; the next frame does one update however many events arrived (OnUpdate runs only while shown)
    ui.colbar:SetScript("OnEvent", function() tick = 1 end)
  end

  -- the list area is a sunken panel: dark well, dark lip on top and left, light lip on the bottom and right
  ui.inset = CreateFrame("Frame", nil, frame)
  do
    local p = ui.inset
    local function tx(layer, r, g, b, a) local t = p:CreateTexture(nil, layer); setColor(t, r, g, b, a); return t end
    local well = tx("BACKGROUND", 0.030, 0.037, 0.055, 1); well:SetAllPoints()
    local top = tx("BORDER", 0, 0, 0, 0.8); top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetHeight(2)
    local left = tx("BORDER", 0, 0, 0, 0.6); left:SetPoint("TOPLEFT"); left:SetPoint("BOTTOMLEFT"); left:SetWidth(2)
    local bot = tx("BORDER", 1, 1, 1, 0.09); bot:SetPoint("BOTTOMLEFT"); bot:SetPoint("BOTTOMRIGHT"); bot:SetHeight(1)
    local right = tx("BORDER", 1, 1, 1, 0.07); right:SetPoint("TOPRIGHT"); right:SetPoint("BOTTOMRIGHT"); right:SetWidth(1)
  end
  ui.inset:SetPoint("TOPLEFT", 11, -243)
  ui.inset:SetPoint("BOTTOMRIGHT", -11, 37)
  cmpScroll = CreateFrame("ScrollFrame", "HunterHelperCompareScroll", frame, "UIPanelScrollFrameTemplate")
  cmpScroll:SetPoint("TOPLEFT", 14, -246)
  cmpScroll:SetPoint("BOTTOMRIGHT", -32, 40)
  content = CreateFrame("Frame", nil, cmpScroll)
  content:SetSize(730, ROW_H * #SLOTS)
  cmpScroll:SetScrollChild(content)

  rows = {}
  for idx, sl in ipairs(SLOTS) do rows[idx] = createRow(idx, sl) end
  for i, g in ipairs(GROUPS) do
    local h = CreateFrame("Frame", nil, content)
    h:SetSize(730, 22)
    local fs = h:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetPoint("LEFT", 8, -1)
    fs:SetText(tostring(g[1]):upper())
    if fs.SetTextColor then fs:SetTextColor(0.55, 0.58, 0.66) end
    local line = h:CreateTexture(nil, "ARTWORK")
    line:SetPoint("BOTTOMLEFT", 0, 1)
    line:SetPoint("BOTTOMRIGHT", 0, 1)
    line:SetHeight(1)
    setColor(line, 0.15, 0.18, 0.25, 1)
    ui.sections[i] = h
  end
  applyWidth(tonumber(cmpScroll:GetWidth()) or 742)
  cmpScroll:SetScript("OnSizeChanged", function(self)
    applyWidth(tonumber(self:GetWidth()) or 742)
    if not resizePending then
      resizePending = true
      delayedRefresh(0.15, function() resizePending = false; if frame and frame:IsShown() then refresh() end end)
    end
  end)

  repScroll = CreateFrame("ScrollFrame", "HunterHelperReportScroll", frame, "UIPanelScrollFrameTemplate")
  repScroll:SetPoint("TOPLEFT", 14, -246)
  repScroll:SetPoint("BOTTOMRIGHT", -32, 40)
  editBox = CreateFrame("EditBox", nil, repScroll)
  editBox:SetMultiLine(true)
  editBox:SetFontObject(ChatFontNormal)
  editBox:SetWidth(700)
  editBox:SetAutoFocus(false)
  editBox:SetScript("OnEscapePressed", function() frame:Hide() end)
  repScroll:SetScrollChild(editBox)
  repScroll:Hide()

  -- resize grip
  local grip = CreateFrame("Button", nil, frame)
  grip:SetSize(16, 16)
  grip:SetPoint("BOTTOMRIGHT", -4, 4)
  grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
  grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  grip:SetScript("OnMouseDown", function() frame:StartSizing("BOTTOMRIGHT") end)
  grip:SetScript("OnMouseUp", function() frame:StopMovingOrSizing(); savePosition() end)

  frame:SetScript("OnHide", function() closeMenu(); closeSets() end)
  tinsert(UISpecialFrames, "HunterHelperFrame")
  ui.resetBtn, ui.alertBtn, ui.tipBtn, ui.chgBtn = resetBtn, alertBtn, tipBtn, chgBtn
  GX.frame, GX.ui = frame, ui
  for _, fn in ipairs(GX.onFrame or {}) do pcall(fn, frame) end
  updateTabs()
  applyLayout()
  frame:Hide() -- stays closed until you open it
end

local function ownedLine(id)
  local w = ownedWhere(id)
  return w and ("  |cff66ddff(" .. w .. ")|r") or ""
end

-- ===== bag/bank upgrade finder =====
local EQUIP_LOC = {
  INVTYPE_HEAD = { "Head" }, INVTYPE_NECK = { "Neck" }, INVTYPE_SHOULDER = { "Shoulder" }, INVTYPE_CLOAK = { "Back" },
  INVTYPE_CHEST = { "Chest" }, INVTYPE_ROBE = { "Chest" }, INVTYPE_WRIST = { "Wrist" }, INVTYPE_HAND = { "Hands" },
  INVTYPE_WAIST = { "Waist" }, INVTYPE_LEGS = { "Legs" }, INVTYPE_FEET = { "Feet" },
  INVTYPE_FINGER = { "Ring 1", "Ring 2" }, INVTYPE_TRINKET = { "Trinket 1", "Trinket 2" },
  INVTYPE_WEAPON = { "Main Hand" }, INVTYPE_2HWEAPON = { "Main Hand" }, INVTYPE_WEAPONMAINHAND = { "Main Hand" },
  INVTYPE_SHIELD = { "Off Hand" }, INVTYPE_HOLDABLE = { "Off Hand" }, INVTYPE_WEAPONOFFHAND = { "Off Hand" },
  INVTYPE_RANGED = { "Ranged" }, INVTYPE_RANGEDRIGHT = { "Ranged" }, INVTYPE_RELIC = { "Ranged" },
}
local ARMOR_SLOTS = { INVTYPE_HEAD = true, INVTYPE_SHOULDER = true, INVTYPE_CHEST = true, INVTYPE_ROBE = true,
  INVTYPE_WRIST = true, INVTYPE_HAND = true, INVTYPE_WAIST = true, INVTYPE_LEGS = true, INVTYPE_FEET = true }
-- item subclasses: 0/1 axes, 4/5 maces, 6 polearms, 7/8 swords
-- item subclasses a hunter can use: axes, bows, guns, polearms, swords, staves, fist weapons, daggers, thrown, crossbows
local CLASS_WEAPONS = { [0] = true, [1] = true, [2] = true, [3] = true, [6] = true, [7] = true, [8] = true, [10] = true, [13] = true, [15] = true, [16] = true, [18] = true }
local function instantInfo(id)
  local f = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  if type(f) ~= "function" then return nil end
  return f(id)
end
local function scoreOfStats(st)
  local sc = 0
  for k, w in pairs(WEIGHTS[spec] or {}) do sc = sc + w * (st[k] or 0) end
  return sc
end
local function bagUpgrades()
  local found = {}
  scanBags({ 0, 1, 2, 3, 4 }, found)
  local bank = DB().bank
  if bank then for id in pairs(bank) do found[id] = found[id] or "bank" end end
  local level = num(try(UnitLevel, "player"))
  local equippedScore, equippedId, equippedStats = {}, {}, {}
  for _, sl in ipairs(SLOTS) do
    local link = try(GX.invLink, "player", sl[2])
    equippedId[sl[1]] = link and tonumber(link:match("item:(%d+)")) or nil
    equippedStats[sl[1]] = link and (parseStats(slotLines(sl[2]))) or {}
    equippedScore[sl[1]] = scoreOfStats(equippedStats[sl[1]])
  end
  local best = {}
  for id, where in pairs(found) do
    local _, _, _, loc, _, classID, subID = instantInfo(id)
    local slots = type(loc) == "string" and EQUIP_LOC[loc]
    local okType = slots ~= nil and slots ~= false
    if okType and classID == 4 and ARMOR_SLOTS[loc] and subID ~= 3 then okType = false end
    if okType and loc == "INVTYPE_WEAPONOFFHAND" then okType = false end
    if okType and classID == 2 and not CLASS_WEAPONS[subID] then okType = false end
    if okType and classID == 4 and (subID == 8 or subID == 9) then okType = false end
    if okType then
      local already = false
      for _, sl in ipairs(slots) do if equippedId[sl] == id then already = true end end
      local lines = itemLines(id)
      local minLvl = select(5, itemInfo(id))
      if not already and #lines > 0 and (not minLvl or minLvl <= level) then
        local st = parseStats(lines)
        local sc = scoreOfStats(st)
        local target, tgtScore = slots[1], equippedScore[slots[1]]
        for _, sl in ipairs(slots) do
          if equippedScore[sl] < tgtScore then target, tgtScore = sl, equippedScore[sl] end
        end
        if sc - tgtScore > 0.5 then
          local gains = {}
          for _, k in ipairs(KEYSTATS[spec] or {}) do
            local dv = (st[k] or 0) - (equippedStats[target][k] or 0)
            if dv > 0 and #gains < 2 then gains[#gains + 1] = statText(dv, k) end
          end
          if not best[target] or best[target].gain < sc - tgtScore then
            best[target] = { id = id, label = target, gain = sc - tgtScore, gains = gains, where = where }
          end
        end
      end
    end
  end
  local list = {}
  for _, b in pairs(best) do list[#list + 1] = b end
  table.sort(list, function(a, b) return a.gain > b.gain end)
  return list
end

-- ===== always-on mini panel =====
local mini
local function createMini()
  if mini then return mini end
  mini = CreateFrame("Frame", "HunterHelperMini", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  mini:SetSize(8 * 62 + 10, 40)
  local mp = DB().miniPos
  if mp and mp.point then mini:SetPoint(mp.point, UIParent, mp.relPoint or mp.point, mp.x or 0, mp.y or 0)
  else mini:SetPoint("TOP", UIParent, "TOP", 0, -120) end
  mini:SetFrameStrata("MEDIUM")
  mini:SetMovable(true)
  mini:EnableMouse(true)
  mini:SetClampedToScreen(true)
  mini:RegisterForDrag("LeftButton")
  mini:SetScript("OnDragStart", mini.StartMoving)
  mini:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    DB().miniPos = { point = point, relPoint = relPoint, x = x, y = y }
  end)
  mini.bg = mini:CreateTexture(nil, "BACKGROUND")
  mini.bg:SetAllPoints()
  setColor(mini.bg, 0.022, 0.027, 0.040, 0.85)
  mini.cells = {}
  for i = 1, 8 do
    local c = {}
    c.label = mini:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    c.label:SetPoint("TOPLEFT", 6 + (i - 1) * 62, -5)
    c.label:SetWidth(60)
    if c.label.SetWordWrap then c.label:SetWordWrap(false) end
    c.value = mini:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    c.value:SetPoint("TOPLEFT", 6 + (i - 1) * 62, -20)
    c.value:SetWidth(60)
    mini.cells[i] = c
  end
  mini:Hide()
  return mini
end
local function updateMini(tiles)
  if not mini or not mini:IsShown() then return end
  for i, c in ipairs(mini.cells) do
    local t = tiles[i]
    local lb = t and t.label or ""
    lb = lb:gsub("Shield Block", "Block"):gsub("Attack Power", "Atk Power"):gsub("Spell Power", "Sp. Power")
    c.label:SetText(lb)
    c.value:SetText(t and t.value or "")
  end
end
local function miniActive() return mini and mini:IsShown() end
GX.createMini = createMini
GX.DB, GX.itemInfo, GX.qhex, GX.flatButton, GX.setColor, GX.SPECS = DB, itemInfo, qhex, flatButton, setColor, SPECS
GX.getSpec = function() return spec end
GX.getDefense = getDefense
GX.refresh = function() if refresh then refresh() end end

refresh = function()
  if not frame or showingReport then return end
  local targets = getTargets()
  local totals, anyTarget = {}, false
  local weights = WEIGHTS[spec] or {}
  local level = num(try(UnitLevel, "player"))
  local upgrades = {}
  local needEnch, needKit = 0, 0
  if updatedText then updatedText:SetText(MUTED .. "lists updated " .. tostring(DATA.updated or "unknown") .. "|r") end

  -- the per-slot work only matters for the Gear tab and the mini window; other tabs skip it (it all reruns when you return to Gear)
  local needGear = viewMode == "gear" or miniActive()
  for idx, s in ipairs(needGear and SLOTS or {}) do
    local label, invID = s[1], s[2]
    local row = rows[idx]
    local link = try(GX.invLink, "player", invID)
    if #enchantList(label) > 0 then row.enchBtn:Show() else row.enchBtn:Hide() end
    local curStats, curFx = {}, {}
    row.warnings = {}
    row.curItemID = link and tonumber(link:match("item:(%d+)")) or nil
    row.curIcon.tex:SetTexture(try(GX.invTex, "player", invID) or slotIcon(label))
    if link then
      local ilvl = itemLevel(link)
      -- colour from the item's real quality (the link text does not always carry a colour code on this client)
      local qh = link:match("|cff(%x%x%x%x%x%x)")
      do
        local cq = row.curItemID and ui.quality(row.curItemID)
        if cq then qh = qhex(cq) end
      end
      qh = qh or "ffffff"
      local r, g, b = tonumber(qh:sub(1, 2), 16) / 255, tonumber(qh:sub(3, 4), 16) / 255, tonumber(qh:sub(5, 6), 16) / 255
      setColor(row.curIcon.edge, r, g, b, 1)
      curStats, curFx = parseStats(slotLines(invID))
      local ench = link:match("item:%d+:(%-?%d*)")
      if ENCH_SLOTS[label] and (ench == "" or ench == "0") then
        row.warnings[#row.warnings + 1] = "No enchant"
        needEnch = needEnch + 1
      end
      if false and KIT_SLOTS[label] and not curStats["Bonus Armor"] then
        row.warnings[#row.warnings + 1] = "No armor kit"
        needKit = needKit + 1
      end
      row.curText:SetText("|cff" .. qh .. itemName(link) .. "|r"
        .. (ilvl and (" (" .. ilvl .. ")") or "") .. "\n" .. statBlock(curStats, curFx))
    else
      setColor(row.curIcon.edge, 0.3, 0.3, 0.35, 1)
      row.curText:SetText("|cff999999(empty)|r")
    end

    local rawTid = targets[label]
    local tid = effectiveTarget(label, targets)
    row.targetID = tid or rawTid
    row.equippedTarget = tid ~= nil and link ~= nil and tonumber(link:match("item:(%d+)")) == tid
    if tid then
      anyTarget = true
      local curID = link and tonumber(link:match("item:(%d+)"))
      local tname, _, tq, tilvl, _, _, _, _, _, _, _, _, _, _, _, _, _ = itemInfo(tid)
      local tmin = select(5, itemInfo(tid))
      local qh = qhex(tq)
      do
        local r, g, b = tonumber(qh:sub(1, 2), 16) / 255, tonumber(qh:sub(3, 4), 16) / 255, tonumber(qh:sub(5, 6), 16) / 255
        setColor(row.tgtIcon.edge, r, g, b, 1)
      end
      row.tgtIcon.tex:SetTexture(instantIcon(tid) or slotIcon(label))
      local ahTag = (ui.tradeable and ui.tradeable(tid)) and "  |cff00ffffAH|r" or ""
      do
        local bo = findOpt(label, tid)
        if bo and not bo.raid and bo.src and bo.src:find("Blacksmith") then ahTag = ahTag .. "  |cffffa040BS|r" end
      end
      local ro0 = findOpt(label, tid)
      local lvlNote = (tmin and tmin > level) and ("\n|cffff6060Needs level " .. tmin .. "|r") or ""
      local ro = findOpt(label, tid)
      do
        local fac = UnitFactionGroup and UnitFactionGroup("player")
        local names, seen = {}, {}
        for _, ch in ipairs(HunterHelperQuests or {}) do
          if not ch.faction or ch.faction == fac then
            for si, st in ipairs(ch.steps or {}) do
              for _, gid in ipairs(st.gives or {}) do
                if gid == tid and st.n and not seen[st.n] and #names < 2 then
                  seen[st.n] = true; names[#names + 1] = st.n .. " (step " .. si .. " of " .. #ch.steps .. ")"
                end
              end
            end
          end
        end
        if #names == 0 and ro0 and ro0.src and ro0.src:match("^Quest:%s*(.+)") then
          names[1] = ro0.src:match("^Quest:%s*(.+)")
        end
        if #names > 0 then lvlNote = "\n|cffffd100Quest: " .. table.concat(names, " / ") .. "|r" .. lvlNote end
      end
      do
        local src = ro0 and not ro0.raid and ro0.src
        if src and not src:find("^Quest") and not src:find("quest") then
          local dungeons = { { "Scholomance", "Scholomance" }, { "Stratholme", "Stratholme" },
            { "UBRS", "Upper Blackrock Spire" }, { "LBRS", "Lower Blackrock Spire" },
            { "BRD", "Blackrock Depths" }, { "Dire Maul", "Dire Maul" }, { "Maraudon", "Maraudon" } }
          for _, d in ipairs(dungeons) do
            local i, j = src:find(d[1], 1, true)
            if i then
              local boss = src:sub(1, i - 1) .. src:sub(j + 1)
              boss = boss:gsub("^[%s,]+", ""):gsub("[%s,]+$", "")
              if boss == "bosses" then boss = "" end
              local shown = d[2] .. (boss ~= "" and (" - " .. boss) or "")
              if d[1] == "Stratholme" then shown = GX.srcText(ro0) end
              lvlNote = "\n|cff60c0ffDungeon: " .. shown .. "|r" .. lvlNote
              break
            end
          end
        end
      end
      if ro and ro.raid then lvlNote = lvlNote .. "\n|cffff8000" .. optSrc(ro) .. "|r" end
      if ro and not ro.raid and ro.src and ro.src ~= "" then
        local cost = tonumber(ro.src:match("(%d+)%s*Undermine Real"))
        local col = (cost and ui.realCount and ui.realCount() >= cost) and "|cffff2020" or "|cff999999"
        local extra = ""
        if ro.src:find("Tier 0.5") then
          local lf = { Head = "Beaststalker's Cap: Scholomance - Darkmaster Gandling",
            Shoulder = "Beaststalker's Mantle: Lower Blackrock Spire - Overlord Wyrmthalak",
            Chest = "Beaststalker's Tunic: Upper Blackrock Spire - General Drakkisath",
            Wrist = "Beaststalker's Bindings: BoE (world / dungeon drop)",
            Hands = "Beaststalker's Gloves: Lower Blackrock Spire - War Master Voone (BoE)",
            Waist = "Beaststalker's Belt: BoE (world / dungeon drop)",
            Legs = "Beaststalker's Pants: Stratholme - Service Entrance (Undead side) - Baron Rivendare",
            Feet = "Beaststalker's Boots: Stratholme - Service Entrance (Undead side) - Nerub'enkan" }
          if lf[label] then
            local pc = lf[label]:match("^(.-):")
            local have = ui.hasLF and pc and ui.hasLF(pc)
            extra = "  |cff" .. (have and "ff2020" or "60c0ff") .. "Turn in " .. lf[label] .. "|r"
          end
        end
        lvlNote = lvlNote .. "\n" .. col .. "From: " .. GX.srcText(ro) .. "|r" .. extra
      end
      if curID == tid then
        row.tgtText:SetText("|cff00ff00Already equipped|r\n|cff" .. qh .. tostring(tname or ("item " .. tid)) .. "|r" .. ahTag)
        row.diffText:SetText("")
      else
        local lines = itemLines(tid)
        local loaded = #lines == 0 and itemInfo(tid) ~= nil -- game knows the item but it has no stat lines (e.g. a plain libram)
        if #lines == 0 and not loaded then
          requestLoad(tid)
          local nm = tname or (ro0 and ro0.name) or (ro and ro.name)
          row.tgtText:SetText((nm and ("|cff" .. qh .. tostring(nm) .. "|r\n") or "") .. "|cffffff00Loading item data...|r")
          row.diffText:SetText("")
        else
          local tstats, tfx = parseStats(lines)
          local eName = chosenEnchantName(label)
          local eEntry = eName and findEnchant(label, eName)
          local est, ehow
          if eEntry then est, ehow = enchantStats(eEntry) end
          if est then for k, v in pairs(est) do tstats[k] = (tstats[k] or 0) + v end end
          local enchLine = ""
          if eEntry then
            enchLine = "\n|cffffd100Enchant: " .. eEntry.name
              .. " (" .. enchantNote(eEntry, est, ehow) .. ")|r"
          elseif #enchantList(label) > 0 then
            enchLine = "\n|cff999999No enchant chosen (see Enchantments)|r"
          end
          local fullTgt = "|cff" .. qh .. tostring(tname or ("item " .. tid)) .. "|r"
            .. (tilvl and (" (" .. tilvl .. ")") or "") .. ahTag .. ownedLine(tid) .. lvlNote
            .. "\n" .. statBlock(tstats, tfx) .. enchLine
          row.tgtText:SetText(fullTgt)
          -- short view (row closed): name on top, where-to-get-it on the last line so a long
          -- name line can never push the source off the row
          do
            local srcL, midL = {}, {}
            local ow = ownedWhere(tid)
            if ow then midL[#midL + 1] = "|cff66ddff" .. ow .. "|r" end
            for ln in lvlNote:gmatch("[^\n]+") do
              if ln:find("Needs level", 1, true) then midL[#midL + 1] = ln else srcL[#srcL + 1] = ln end
            end
            local short = "|cff" .. qh .. tostring(tname or ("item " .. tid)) .. "|r"
              .. (tilvl and (" (" .. tilvl .. ")") or "") .. ahTag
            if #midL > 0 then short = short .. "\n" .. table.concat(midL, "  ") end
            if #srcL > 0 then short = short .. "\n" .. table.concat(srcL, "  ") end
            row.tgtShort, row.tgtShortFor = short, fullTgt
          end
          local d = diffLines(curStats, tstats, totals)
          local curSet, tgtSet = {}, {}
          for _, e in ipairs(curFx) do curSet[e] = true end
          for _, e in ipairs(tfx) do tgtSet[e] = true end
          for _, e in ipairs(curFx) do
            if not tgtSet[e] then d[#d + 1] = "|cffff4040Loses: " .. e .. "|r" end
          end
          for _, e in ipairs(tfx) do
            if not curSet[e] then d[#d + 1] = "|cff00ff00Gains: " .. e .. "|r" end
          end
          if #d == 0 then d[1] = "|cff999999No stat change|r" end
          if curStats["Bonus Armor"] then
            d[#d + 1] = "|cff999999(your +" .. fmt(curStats["Bonus Armor"])
              .. " bonus Armor is not counted)|r"
          end
          row.diffText:SetText(table.concat(d, "\n"))
          -- upgrade score
          local score, seen = 0, {}
          for k, w in pairs(weights) do
            score = score + w * ((tstats[k] or 0) - (curStats[k] or 0))
            seen[k] = true
          end
          local gains = {}
          for _, k in ipairs(KEYSTATS[spec] or {}) do
            local dv = (tstats[k] or 0) - (curStats[k] or 0)
            if dv > 0 and #gains < 2 then
              if k:find("%%") then gains[#gains + 1] = string.format("+%.1f%% %s", dv, (k:gsub(" %%", "")))
              else gains[#gains + 1] = "+" .. fmt(dv) .. " " .. k end
            end
          end
          upgrades[#upgrades + 1] = { label = label, score = score, gains = gains }
        end
      end
    else
      setColor(row.tgtIcon.edge, 0.3, 0.3, 0.35, 1)
      row.tgtIcon.tex:SetTexture(slotIcon(label))
      local txt = "|cff777777No target set|r"
      if rawTid and not tid then
        txt = "|cffffa500Same item as your " .. PARTNER_OF[label] .. " target.|r\n|cff999999You can only wear one, so this slot is not counted. Pick a different item.|r"
      else
        local h = hintFor(label)
        if h then txt = txt .. "  |cff777777suggested:|r |cffffd100" .. h .. "|r" end
      end
      row.tgtText:SetText(txt)
      row.diffText:SetText("")
    end
  end

  local y = 0
  local nBis, nUp, nSet, nList = 0, 0, 0, 0
  for gi, group in ipairs(GROUPS) do
    local head = ui.sections[gi]
    if viewMode == "gear" then
      head:ClearAllPoints()
      head:SetPoint("TOPLEFT", 0, -y)
      head:Show()
      y = y + 24
    else
      head:Hide()
    end
    for _, i2 in ipairs(group[2]) do
      local r = rows[i2]
      local warned = #(r.warnings or {}) > 0
      r.warnDot:Hide() -- the status tag in the change column says what is missing
      -- left edge: green = wearing your target, orange = needs enchant/kit, gold = target waiting
      -- specific status tag, shown as the first line of the change column
      local needs = {}
      for _, wtxt in ipairs(r.warnings or {}) do
        if wtxt == "No enchant" then needs[#needs + 1] = "enchant" elseif wtxt == "No armor kit" then needs[#needs + 1] = "kit" end
      end
      local needTxt = ""
      do
        local nl = {}
        local needEnch, needKit = false, false
        for _, w2 in ipairs(needs) do if w2 == "enchant" then needEnch = true elseif w2 == "kit" then needKit = true end end
        local en = chosenEnchantName(r.labelBase)
        local enIsKit = en and en ~= "" and en:find("Kit", 1, true) and true or false
        if needEnch and not enIsKit then
          if en and en ~= "" then
            local fx = GX.enchFx(findEnchant(r.labelBase, en))
            nl[#nl + 1] = "|cffff9a3cNeeds your target enchant:|r |cffff4040" .. en .. "|r" .. (fx and ("  |cffb8c0d8(" .. fx .. ")|r") or "")
          else nl[#nl + 1] = "|cffff9a3cNeeds your target enchant:|r |cff9a9a9anone selected|r" end
        end
        if needKit or (needEnch and enIsKit) then
          local ke = enIsKit and findEnchant(r.labelBase, en) or GX.kitFor(r.labelBase)
          local kfx = ke and GX.enchFx(ke)
          nl[#nl + 1] = "|cffff9a3cNeeds your target armor kit|r" .. (ke and (":  |cffff4040" .. ke.name .. "|r" .. (kfx and ("  |cffb8c0d8(" .. kfx .. ")|r") or "")) or "")
        end
        if #nl == 0 and r.curItemID and en and en ~= "" then
          -- nothing missing: say which enchant or kit is on this slot, with what it does
          local ce = findEnchant(r.labelBase, en)
          local cfx = ce and GX.enchFx(ce)
          nl[#nl + 1] = "|cff7fe08a" .. (enIsKit and "Target armor kit on item:" or "Target enchant on item:") .. "|r  |cff40ff60" .. en .. "|r" .. (cfx and ("  |cffb8c0d8(" .. cfx .. ")|r") or "")
        end
        if #nl == 0 and (r.targetID or r.curItemID) and (not ENCH_KEY[r.labelBase] or #enchantList(r.labelBase) == 0) then
          nl[#nl + 1] = "|cff8b93a7No kit or enchant available for item|r"
        end
        needTxt = table.concat(nl, "\n")
      end
      -- on the BiS list for this slot (same rank the character window shows), even when it is not the target you picked
      local listRank = r.curItemID and ui.rankOf(r.labelBase, r.curItemID) or nil
      local tagTxt = ""
      if r.equippedTarget then tagTxt = "|cff7fe08aBiS (your target)|r"
      elseif listRank then tagTxt = "|cffa335eeBiS #" .. listRank .. "|r" .. (r.targetID and "  |cff9a9a9atarget not equipped yet|r" or "")
      elseif r.targetID then tagTxt = "|cff9a9a9aNot equipped yet|r" end
      do
        local cr, cg, cb, ct
        if r.equippedTarget then cr, cg, cb, ct = 0.2, 0.85, 0.3, "Wearing your target"
        elseif r.targetID then cr, cg, cb, ct = 0.9, 0.72, 0.25, "TARGET NOT WORN" end
        if ct and viewMode == "gear" then
          setColor(r.chip, cr * 0.28, cg * 0.28, cb * 0.28, 1); r.chip:Show()
          r.chipT:SetText(string.format("|cff%02x%02x%02x%s|r", math.floor(math.min(1, cr + 0.25) * 255), math.floor(math.min(1, cg + 0.25) * 255), math.floor(math.min(1, cb + 0.25) * 255), ct))
          r.chipT:Show()
        else r.chip:Hide(); r.chipT:Hide() end
        tagTxt = needTxt
      end
      if r.targetID or listRank then nSet = nSet + 1 end
      if r.equippedTarget then nBis = nBis + 1; nList = nList + 1
      elseif listRank then nList = nList + 1; if r.targetID then nUp = nUp + 1 end
      elseif r.targetID then nUp = nUp + 1 end
      local open = (DB().gearOpen or {})[r.labelBase] and true or false
      if viewMode == "gear" then
        local function first(txt, n)
          local out, c = {}, 0
          for ln in tostring(txt or ""):gmatch("[^\n]+") do c = c + 1; out[c] = ln; if c >= n then break end end
          return table.concat(out, "\n")
        end
        local cur, tgt, dif = r.curText:GetText() or "", r.tgtText:GetText() or "", r.diffText:GetText() or ""
        if open then
          r.diffText:SetText(tagTxt .. (tagTxt ~= "" and dif ~= "" and "\n" or "") .. dif)
        else
          r.curText:SetText(first(cur, 2))
          if r.tgtShort and r.tgtShortFor == tgt then r.tgtText:SetText(r.tgtShort)
          else r.tgtText:SetText(first(tgt, 2)) end
          local chips, n = {}, 0
          for ln in dif:gmatch("[^\n]+") do
            if not ln:find("Gains:", 1, true) and not ln:find("Loses:", 1, true) and not ln:find("|cff999999", 1, true) then
              n = n + 1
              if n <= 4 then chips[#chips + 1] = ln end
            end
          end
          local lines = {}
          for i = 1, #chips, 2 do lines[#lines + 1] = chips[i] .. (chips[i + 1] and ("  " .. chips[i + 1]) or "") end
          if n > 4 then lines[#lines + 1] = "|cff8b93a7+" .. (n - 4) .. " more|r" end
          r.diffText:SetText(tagTxt)
        end
        if r.targetID and GX.dropLine then
          local dl = GX.dropLine(r.targetID)
          if dl then r.tgtText:SetText((r.tgtText:GetText() or "") .. "\n" .. dl) end
        end
        for _, fsx in ipairs({ r.curText, r.tgtText, r.diffText }) do
          if fsx.SetWordWrap then pcall(fsx.SetWordWrap, fsx, open or fsx == r.diffText) end
        end
        if r.lbl then r.lbl:SetText("|cff6b7080" .. (open and "-" or "+") .. "|r " .. r.labelBase) end
        if open and #enchantList(r.labelBase) > 0 then r.enchBtn:Show() else r.enchBtn:Hide() end
        if r.cmpBtn then
          if r.targetID and not r.equippedTarget then
            r.cmpBtn:Show()
            r.cmpBtn:SetText(open and "Hide compare" or "Compare")
          else
            r.cmpBtn:Hide()
          end
        end
      end
      if r.equippedTarget then setColor(r.stripe, 0.2, 0.85, 0.3, 1)
      elseif listRank then setColor(r.stripe, 0.64, 0.21, 0.93, 1)
      elseif r.targetID then setColor(r.stripe, 0.90, 0.72, 0.25, 1)
      elseif warned then setColor(r.stripe, 1, 0.6, 0.1, 1)
      else setColor(r.stripe, 0.25, 0.27, 0.34, 1) end
      if viewMode == "gear" then
        local h = math.max(r.curText:GetStringHeight() or 0, r.tgtText:GetStringHeight() or 0,
          (r.diffText:GetStringHeight() or 0) + 24)
        local minH = open and 62 or 54
        if r.cmpBtn and r.cmpBtn:IsShown() then minH = math.max(minH, 78) end
        if open and #enchantList(r.labelBase) > 0 then minH = math.max(minH, 100) end
        h = math.max(minH, h + 16)
        r:SetHeight(h)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", 0, -y)
        r:Show()
        y = y + h
      else
        r:Hide()
      end
    end
  end
  if viewMode ~= "quests" and HunterHelperQuestUI then HunterHelperQuestUI.hide() end
  if viewMode ~= "smith" and FatchysSmith then pcall(FatchysSmith.hide) end
  if viewMode ~= "mine" and FatchysMine then pcall(FatchysMine.hide) end
  if viewMode ~= "leather" and FatchysLeather then pcall(FatchysLeather.hide) end
  if viewMode ~= "skin" and FatchysSkin then pcall(FatchysSkin.hide) end
  if viewMode ~= "ench" and FatchysEnchant then pcall(FatchysEnchant.hide) end
  if viewMode ~= "alch" and FatchysAlch then pcall(FatchysAlch.hide) end
  if viewMode ~= "tail" and FatchysTailor then pcall(FatchysTailor.hide) end
  if viewMode ~= "eng" and FatchysEngineer then pcall(FatchysEngineer.hide) end
  if viewMode ~= "cook" and FatchysCook then pcall(FatchysCook.hide) end
  if viewMode ~= "faid" and FatchysFirstAid then pcall(FatchysFirstAid.hide) end
  if viewMode ~= "herb" and FatchysHerb then pcall(FatchysHerb.hide) end
  if viewMode ~= "fish" and FatchysFish then pcall(FatchysFish.hide) end
  if viewMode ~= "talents" and viewMode ~= "runs" and viewMode ~= "raids" and GX.hideExtra then pcall(GX.hideExtra) end
  if viewMode == "gear" then
    content:SetHeight(y)
    if panel then panel:Hide() end
  elseif viewMode == "talents" or viewMode == "runs" or viewMode == "raids" then
    if panel then panel:Hide() end
    if GX.renderExtra then
      local okE, extraH = pcall(GX.renderExtra, viewMode, content, content:GetWidth())
      if okE and tonumber(extraH) then content:SetHeight(extraH) else print("|cffff4040Fatchy's Gear & Class Helper " .. viewMode .. " tab error:|r " .. tostring(extraH)) end
    end
  elseif viewMode == "smith" then
    if panel then panel:Hide() end
    if FatchysSmith then
      local okB, smithH = pcall(FatchysSmith.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if okB and tonumber(smithH) then content:SetHeight(smithH) else print("|cffff4040Fatchy's Gear & Class Helper blacksmith tab error:|r " .. tostring(smithH)) end
    end
  elseif viewMode == "mine" then
    if panel then panel:Hide() end
    if FatchysMine then
      local okM, mineH = pcall(FatchysMine.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if okM and tonumber(mineH) then content:SetHeight(mineH) else print("|cffff4040Fatchy's Gear & Class Helper mining tab error:|r " .. tostring(mineH)) end
    end
  elseif viewMode == "leather" then
    if panel then panel:Hide() end
    if FatchysLeather then
      local ok_leather, h_leather = pcall(FatchysLeather.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_leather and tonumber(h_leather) then content:SetHeight(h_leather) else print("|cffff4040Fatchy's Gear & Class Helper leatherworking tab error:|r " .. tostring(h_leather)) end
    end
  elseif viewMode == "skin" then
    if panel then panel:Hide() end
    if FatchysSkin then
      local ok_skin, h_skin = pcall(FatchysSkin.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_skin and tonumber(h_skin) then content:SetHeight(h_skin) else print("|cffff4040Fatchy's Gear & Class Helper skinning tab error:|r " .. tostring(h_skin)) end
    end
  elseif viewMode == "ench" then
    if panel then panel:Hide() end
    if FatchysEnchant then
      local ok_ench, h_ench = pcall(FatchysEnchant.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_ench and tonumber(h_ench) then content:SetHeight(h_ench) else print("|cffff4040Fatchy's Gear & Class Helper enchanting tab error:|r " .. tostring(h_ench)) end
    end
  elseif viewMode == "alch" then
    if panel then panel:Hide() end
    if FatchysAlch then
      local ok_alch, h_alch = pcall(FatchysAlch.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_alch and tonumber(h_alch) then content:SetHeight(h_alch) else print("|cffff4040Fatchy's Gear & Class Helper alchemy tab error:|r " .. tostring(h_alch)) end
    end
  elseif viewMode == "tail" then
    if panel then panel:Hide() end
    if FatchysTailor then
      local ok_tail, h_tail = pcall(FatchysTailor.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_tail and tonumber(h_tail) then content:SetHeight(h_tail) else print("|cffff4040Fatchy's Gear & Class Helper tailoring tab error:|r " .. tostring(h_tail)) end
    end
  elseif viewMode == "eng" then
    if panel then panel:Hide() end
    if FatchysEngineer then
      local ok_eng, h_eng = pcall(FatchysEngineer.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_eng and tonumber(h_eng) then content:SetHeight(h_eng) else print("|cffff4040Fatchy's Gear & Class Helper engineering tab error:|r " .. tostring(h_eng)) end
    end
  elseif viewMode == "cook" then
    if panel then panel:Hide() end
    if FatchysCook then
      local ok_cook, h_cook = pcall(FatchysCook.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_cook and tonumber(h_cook) then content:SetHeight(h_cook) else print("|cffff4040Fatchy's Gear & Class Helper cooking tab error:|r " .. tostring(h_cook)) end
    end
  elseif viewMode == "faid" then
    if panel then panel:Hide() end
    if FatchysFirstAid then
      local ok_faid, h_faid = pcall(FatchysFirstAid.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_faid and tonumber(h_faid) then content:SetHeight(h_faid) else print("|cffff4040Fatchy's Gear & Class Helper first aid tab error:|r " .. tostring(h_faid)) end
    end
  elseif viewMode == "herb" then
    if panel then panel:Hide() end
    if FatchysHerb then
      local ok_herb, h_herb = pcall(FatchysHerb.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_herb and tonumber(h_herb) then content:SetHeight(h_herb) else print("|cffff4040Fatchy's Gear & Class Helper herbalism tab error:|r " .. tostring(h_herb)) end
    end
  elseif viewMode == "fish" then
    if panel then panel:Hide() end
    if FatchysFish then
      local ok_fish, h_fish = pcall(FatchysFish.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if ok_fish and tonumber(h_fish) then content:SetHeight(h_fish) else print("|cffff4040Fatchy's Gear & Class Helper fishing tab error:|r " .. tostring(h_fish)) end
    end
  elseif viewMode == "quests" then
    if panel then panel:Hide() end
    if HunterHelperQuestUI then
      local okQ, questH = pcall(HunterHelperQuestUI.render, content, content:GetWidth(), function(h) content:SetHeight(h) end)
      if okQ then
        content:SetHeight(questH)
      else
        print("|cffff4040Fatchy's Gear & Class Helper quest tab error:|r " .. tostring(questH))
      end
    end
  else
    local okPanel, panelH = pcall(renderPanel, 0)
    if okPanel then
      content:SetHeight(panelH + 12)
    else
      print("|cffff4040Fatchy's Gear & Class Helper stat panel error:|r " .. tostring(panelH))
    end
  end

  -- summary header, stat tiles, upgrades line
  local shown, usedKeys, more = 0, {}, 0
  local tileData = {}
  for _, c in ipairs(summaryCells) do c:Hide() end
  if anyTarget then
    for _, k in ipairs(KEYSTATS[spec] or {}) do
      local v = totals[k]
      if v and v ~= 0 and shown < 8 then
        shown = shown + 1
        usedKeys[k] = true
        local c = summaryCells[shown]
        local good = v > 0
        local isPct = k:find("%%") ~= nil
        local body = isPct and string.format("%+.1f%%", v) or string.format("%+d", math.floor(v + 0.5))
        c.label:SetText((k:gsub(" %%", "")))
        c.value:SetText((good and "|cff00ff00" or "|cffff4040") .. body .. (good and " ^" or " v") .. "|r")
        c:Show()
        tileData[#tileData + 1] = { label = (k:gsub(" %%", "")), value = c.value:GetText() }
      end
    end
    for k, v in pairs(totals) do
      if v ~= 0 and not usedKeys[k] then more = more + 1 end
    end
    ui.swapLbl:SetText("STAT CHANGES IF YOU WEAR ALL YOUR TARGETS" .. (shown == 0 and "   no key stat changes" or "")
      .. (more > 0 and ("   (" .. more .. " more stats on the Stats tab)") or ""))
    ui.swapLbl:Show()
  else
    ui.swapLbl:SetText("")
    summary:SetText("No " .. SPECS[spec] .. " targets set yet. Click Top BiS on any slot to pick from the top 10, or use /hunterset <slot> with a shift-clicked item.")
  end
  table.sort(upgrades, function(a, b) return a.score > b.score end)
  local ups = {}
  for i, u in ipairs(upgrades) do
    if i > 3 or u.score <= 0 then break end
    ups[#ups + 1] = "|cffffd100" .. u.label .. "|r " .. (#u.gains > 0 and table.concat(u.gains, " ") or "")
  end
  upText:SetText(#ups > 0 and ("|cffffd100Biggest stat changes:|r  " .. table.concat(ups, "   |cff555555|||r   ")) or "")
  local parts = {}
  if needEnch > 0 then parts[#parts + 1] = needEnch .. (needEnch == 1 and " slot needs an enchant" or " slots need enchants") end
  if needKit > 0 then parts[#parts + 1] = needKit .. " need armor kits" end
  updateMini(tileData)
  for _, fn in ipairs(GX.afterRefresh or {}) do pcall(fn) end
  if bagText and frame:IsShown() and viewMode == "gear" then
    local okB, bl = pcall(bagUpgrades)
    local bparts = {}
    if okB then
      for i, b in ipairs(bl) do
        if i > 3 then break end
        bparts[#bparts + 1] = "|cffffd100" .. b.label .. "|r " .. tostring((itemInfo(b.id)) or ("item " .. b.id))
          .. " (" .. (b.where == "bank" and "bank" or "bags") .. (#b.gains > 0 and (", " .. table.concat(b.gains, " ")) or "") .. ")"
      end
    end
    bagText:SetText(#bparts > 0 and ("|cff66ddffAlready in your bags or bank:|r  " .. table.concat(bparts, "   |cff555555|||r   ")) or "")
  end
  warnText:SetText("")
  if ui.expandBtn and viewMode == "gear" then
    local anyOpen = false
    for _ in pairs(DB().gearOpen or {}) do anyOpen = true break end
    ui.expandBtn:SetText(anyOpen and "Hide compare" or "Compare all")
  end
  if anyTarget and viewMode == "gear" then
    local function cnt(n, word) return "|cffe6b840" .. n .. "|r |cff8b93a7" .. word .. "|r" end
    local bits = { "|cffe6b840" .. nList .. " of " .. nSet .. "|r |cff8b93a7slots are on your BiS list|r",
      cnt(nBis, "match your target"), cnt(nUp, "targets still to get") }
    if needEnch > 0 then bits[#bits + 1] = "|cffff9a3c" .. needEnch .. "|r |cff8b93a7need enchants|r" end
    if needKit > 0 then bits[#bits + 1] = "|cffff9a3c" .. needKit .. "|r |cff8b93a7need armor kits|r" end
    summary:SetText("")
    local function tile(i, n, cap, r, g, b)
      local t = ui.tiles[i]
      t.val:SetText(string.format("|cff%02x%02x%02x%s|r", math.floor(r * 255), math.floor(g * 255), math.floor(b * 255), tostring(n)))
      t.cap:SetText("|cffb8bccc" .. cap .. "|r")
      setColor(t.edge, r, g, b, 1)
      t:Show()
    end
    tile(1, nBis, "of " .. nSet .. " slots match your target", 0.37, 0.82, 0.41)
    tile(2, nUp, "targets still to get", 0.75, 0.77, 0.85)
    tile(3, needEnch, "worn pieces need an enchant", needEnch > 0 and 1 or 0.37, needEnch > 0 and 0.6 or 0.82, needEnch > 0 and 0.24 or 0.41)
    tile(4, needKit, "worn pieces need an armor kit", needKit > 0 and 1 or 0.37, needKit > 0 and 0.6 or 0.82, needKit > 0 and 0.24 or 0.41)
  else
    for _, t in ipairs(ui.tiles or {}) do t:Hide() end
  end
  if viewMode ~= "gear" then
    for _, c in ipairs(summaryCells) do c:Hide() end
  end
end

local function openCompare()
  if not frame then createFrame() end
  if frame:IsShown() and showingReport then setMode(false) refresh() return end
  if frame:IsShown() and not showingReport then frame:Hide() return end
  setMode(false)
  frame:Show()
  refresh()
end

local function guarded(fn)
  local ok, err = pcall(fn)
  if not ok then print("|cffff4040Fatchy's Gear & Class Helper error:|r " .. tostring(err)) end
end

SLASH_HUNTERHELPER1 = "/hunter"
SlashCmdList["HUNTERHELPER"] = function() guarded(openCompare) end

SLASH_HUNTERMINI1 = "/huntermini"

SlashCmdList["HUNTERMINI"] = function()
  guarded(function()
    if not frame then createFrame() end
    local m = createMini()
    if m:IsShown() then m:Hide(); DB().miniShown = false else m:Show(); DB().miniShown = true end
    refresh()
  end)
end

SLASH_HUNTERDEBUG1 = "/hunterdebug"

SlashCmdList["HUNTERDEBUG"] = function()
  guarded(function()
    if not frame then createFrame() end
    local ok, result = pcall(buildDebug)
    frame:Show()
    showReportText(ok and result or ("Fatchy's Gear & Class Helper error:\n" .. tostring(result)))
  end)
end

SLASH_HUNTERSET1 = "/hunterset"

SlashCmdList["HUNTERSET"] = function(msg)
  guarded(function()
    msg = msg or ""
    local a, rest = msg:match("^(%S+)%s*(.-)%s*$")
    if not a then
      print("|cff00ff00Fatchy's Gear & Class Helper:|r /hunterset <slot> [shift-click item or item ID]   |   /hunterset clear <slot>   |   /hunterset clearall")
      return
    end
    a = a:lower()
    if a == "clearall" then
      DB().specTargets = DB().specTargets or {}
      DB().specTargets[spec] = {}
      print("|cff00ff00Fatchy's Gear & Class Helper:|r all " .. SPECS[spec] .. " targets cleared.")
    elseif a == "clear" then
      local k = (rest or ""):lower():match("^(%S+)")
      local slot = k and SLOT_BY_KEY[k]
      if not slot then print("|cffff4040Fatchy's Gear & Class Helper:|r unknown slot.") return end
      getTargets()[slot[1]] = nil
      print("|cff00ff00Fatchy's Gear & Class Helper:|r cleared " .. slot[1] .. ".")
    else
      local slot = SLOT_BY_KEY[a]
      if not slot then
        print("|cffff4040Fatchy's Gear & Class Helper:|r unknown slot '" .. a .. "'. Slots: head neck shoulder back chest wrist hands waist legs feet ring1 ring2 trinket1 trinket2 main off ranged quiver")
        return
      end
      local id = (rest or ""):match("item:(%d+)") or (rest or ""):match("^(%d+)$")
      if not id then
        print("|cffff4040Fatchy's Gear & Class Helper:|r shift-click an item after the slot name, or give an item ID.")
        return
      end
      id = tonumber(id)
      getTargets()[slot[1]] = id
      requestLoad(id)
      print("|cff00ff00Fatchy's Gear & Class Helper:|r target for " .. slot[1] .. " set to item " .. id .. ".")
    end
    if frame and frame:IsShown() then refresh() end
  end)
end

SLASH_HUNTERDEF1 = "/hunterdef"

SlashCmdList["HUNTERDEF"] = function(msg)
  guarded(function()
    HunterHelperCharDB = HunterHelperCharDB or {}
    msg = msg or ""
    if msg:lower():find("clear") then
      HunterHelperCharDB.defExtra = nil
      print("|cff00ff00Fatchy's Gear & Class Helper:|r Defense calibration cleared.")
    else
      local n = tonumber(msg:match("(%d+)"))
      if not n then
        print("|cff00ff00Fatchy's Gear & Class Helper:|r /hunterdef <Defense number from your character sheet>   or   /hunterdef clear")
        return
      end
      HunterHelperCharDB.defExtra = n - defenseBase()
      print("|cff00ff00Fatchy's Gear & Class Helper:|r Defense calibrated to " .. n .. ".")
    end
    if frame and frame:IsShown() then refresh() end
  end)
end

-- Auto-tracking: save a gear snapshot on login/reload and whenever gear changes.
local function snapshotGear(announce)
  HunterHelperCharDB = HunterHelperCharDB or {}
  local db = HunterHelperCharDB
  db.log = db.log or {}
  local now = {}
  for _, sl in ipairs(SLOTS) do
    local link = try(GX.invLink, "player", sl[2])
    now[sl[1]] = link and itemName(link) or "(empty)"
  end
  local changes = {}
  if db.gear then
    for _, sl in ipairs(SLOTS) do
      local label = sl[1]
      if db.gear[label] ~= now[label] then
        local line = string.format("%s: %s -> %s", label, db.gear[label] or "(none)", now[label])
        changes[#changes + 1] = line
        db.log[#db.log + 1] = (date and date("%Y-%m-%d %H:%M") or "?") .. "  " .. line
      end
    end
    while #db.log > 40 do table.remove(db.log, 1) end
  end
  local first = (db.gear == nil)
  db.gear = now
  -- no chat spam at login: the changes are kept in the log, and the Gear tab shows what you wear now
  return changes
end

-- Talent tracking: same idea as gear, using the active talent list.
local function snapshotTalents(announce)
  HunterHelperCharDB = HunterHelperCharDB or {}
  local db = HunterHelperCharDB
  db.log = db.log or {}
  local ok, list = pcall(talentList)
  if not ok or type(list) ~= "table" or #list == 0 then
    return {}
  end
  local now, total = {}, 0
  for _, t in ipairs(list) do
    now[t.name] = t.rank .. "/" .. t.max
    total = total + t.rank
  end
  local changes = {}
  if db.talents then
    local seen = {}
    for name, r in pairs(now) do
      seen[name] = true
      if db.talents[name] ~= r then
        changes[#changes + 1] = string.format("Talent %s: %s -> %s", name, db.talents[name] or "none", r)
      end
    end
    for name, r in pairs(db.talents) do
      if not seen[name] then
        changes[#changes + 1] = string.format("Talent %s: %s -> none", name, r)
      end
    end
    table.sort(changes)
    for _, c in ipairs(changes) do
      db.log[#db.log + 1] = (date and date("%Y-%m-%d %H:%M") or "?") .. "  " .. c
    end
    while #db.log > 60 do table.remove(db.log, 1) end
  end
  local first = (db.talents == nil)
  db.talents = now
  -- no chat spam at login: changes are kept in the log (see the report)
  return changes
end
GX.snapshotTalents = snapshotTalents

-- ===== minimap button =====
local mmButton
local function placeMinimap()
  if not mmButton then return end
  local ang = math.rad(DB().minimapAngle or 200)
  local r = ((Minimap and Minimap:GetWidth() or 140) / 2) + 5
  mmButton:ClearAllPoints()
  mmButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(ang) * r, math.sin(ang) * r)
end

local function createMinimapButton()
  if mmButton or not Minimap then return end
  mmButton = CreateFrame("Button", "HunterHelperMinimapButton", Minimap)
  mmButton:SetSize(31, 31)
  mmButton:SetFrameStrata("MEDIUM")
  mmButton:SetFrameLevel(8)
  local icon = mmButton:CreateTexture(nil, "BACKGROUND")
  icon:SetSize(24, 24)
  icon:SetPoint("CENTER")
  icon:SetTexture("Interface\\Icons\\Ability_Marksmanship")
  -- round the picture so it fits the minimap ring
  pcall(function() icon:SetMask("Interface\\CharacterFrame\\TempPortraitAlphaMask") end)
  local border = mmButton:CreateTexture(nil, "OVERLAY")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  mmButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  mmButton:RegisterForDrag("LeftButton")
  mmButton:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", function()
      local mx, my = Minimap:GetCenter()
      local px, py = GetCursorPosition()
      local scale = Minimap:GetEffectiveScale()
      px, py = px / scale, py / scale
      DB().minimapAngle = math.deg(math.atan2(py - my, px - mx))
      placeMinimap()
    end)
  end)
  mmButton:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  mmButton:SetScript("OnClick", function() guarded(openCompare) end)
  mmButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("Fatchy's Gear & Class Helper")
    GameTooltip:AddLine("Click: open / close. Drag: move this button.", 1, 1, 1)
    GameTooltip:Show()
  end)
  mmButton:SetScript("OnLeave", function() GameTooltip:Hide() end)
  placeMinimap()
end

-- per-character saved data: migrate old account-wide data once
local function migrateDB()
  local db = DB()
  if not db.migrated then
    if type(HunterHelperDB) == "table" then
      for k, v in pairs(HunterHelperDB) do
        if db[k] == nil then db[k] = v end
      end
    end
    db.migrated = true
  end
  db.specTargets = db.specTargets or {}
  if db.targets then
    if not db.specTargets.bm then db.specTargets.bm = db.targets end
    db.targets = nil
  end
  if db.spec and SPECS[db.spec] then spec = db.spec end
  if db.view == "gear" or db.view == "stats" or db.view == "quests" or db.view == "talents" or db.view == "runs" or db.view == "raids" then viewMode = db.view end
  if db.view == "smith" and FatchysSmith and FatchysSmith.has and FatchysSmith.has() then viewMode = "smith" end
  if db.view == "mine" and FatchysMine and FatchysMine.has and FatchysMine.has() then viewMode = "mine" end
  if db.view == "leather" and FatchysLeather and FatchysLeather.has and FatchysLeather.has() then viewMode = "leather" end
  if db.view == "skin" and FatchysSkin and FatchysSkin.has and FatchysSkin.has() then viewMode = "skin" end
  if db.view == "ench" and FatchysEnchant and FatchysEnchant.has and FatchysEnchant.has() then viewMode = "ench" end
  if db.view == "alch" and FatchysAlch and FatchysAlch.has and FatchysAlch.has() then viewMode = "alch" end
  if db.view == "tail" and FatchysTailor and FatchysTailor.has and FatchysTailor.has() then viewMode = "tail" end
  if db.view == "eng" and FatchysEngineer and FatchysEngineer.has and FatchysEngineer.has() then viewMode = "eng" end
  if db.view == "cook" and FatchysCook and FatchysCook.has and FatchysCook.has() then viewMode = "cook" end
  if db.view == "faid" and FatchysFirstAid and FatchysFirstAid.has and FatchysFirstAid.has() then viewMode = "faid" end
  if db.view == "herb" and FatchysHerb and FatchysHerb.has and FatchysHerb.has() then viewMode = "herb" end
  if db.view == "fish" and FatchysFish and FatchysFish.has and FatchysFish.has() then viewMode = "fish" end
end

local bankOpen = false
local function delayed(sec, fn)
  if C_Timer and C_Timer.After then C_Timer.After(sec, fn) else fn() end
end

-- ===== BiS pickup alert =====
local seenBag, everEquipped = nil, {}
local alertQueue, alertShowing, alertFrame = {}, false, nil
local function noteEquipped()
  for slot = 1, 19 do
    local link = try(GX.invLink, "player", slot)
    local id = link and tonumber(link:match("item:(%d+)"))
    if id then everEquipped[id] = true end
  end
end
local function bisMatchesFor(id)
  local hits = {}
  local db = DB()
  for sk, sname in pairs(SPECS) do
    for _, sl in ipairs(SLOTS) do
      local label = sl[1]
      local t = db.specTargets and db.specTargets[sk] and db.specTargets[sk][label]
      if t == id then
        hits[#hits + 1] = { label = label, spec = sname, why = "your chosen target" }
      else
        local list = DATA.lists and DATA.lists[sk] and DATA.lists[sk][LISTKEY[label] or KEYS[label]]
        for i, o in ipairs(list or {}) do
          if o.id == id then
            hits[#hits + 1] = { label = label, spec = sname, why = "on your BiS list" }
            break
          end
        end
      end
    end
  end
  -- Tier 0 pieces are handed in for the Tier 0.5 quests, so they count like BiS drops
  do
    local nm = itemInfo(id)
    local piece = type(nm) == "string" and nm or nil
    local lfSlot = { ["Beaststalker's Cap"] = "Head", ["Beaststalker's Mantle"] = "Shoulder", ["Beaststalker's Tunic"] = "Chest", ["Beaststalker's Bindings"] = "Wrist", ["Beaststalker's Gloves"] = "Hands", ["Beaststalker's Belt"] = "Waist", ["Beaststalker's Pants"] = "Legs", ["Beaststalker's Boots"] = "Feet" }
    if piece and lfSlot[piece] then
      hits[#hits + 1] = { label = lfSlot[piece], spec = "Tier 0.5 quest", why = "hand it in for the Beastmaster upgrade",
        title = "|cff60ff60Tier 0.5 quest piece found!|r" }
    end
  end
  return hits
end
local function showNextAlert()
  if alertShowing then return end
  local a = table.remove(alertQueue, 1)
  if not a then return end
  alertShowing = true
  if not alertFrame then
    alertFrame = CreateFrame("Frame", "HunterHelperAlert", UIParent)
    alertFrame:SetSize(640, 100)
    local ap = DB().alertPos
    if ap and ap.point then alertFrame:SetPoint(ap.point, UIParent, ap.relPoint or ap.point, ap.x or 0, ap.y or 0)
    else alertFrame:SetPoint("TOP", UIParent, "TOP", 0, -170) end
    alertFrame:SetFrameStrata("FULLSCREEN_DIALOG")
    alertFrame:SetMovable(true)
    alertFrame:SetClampedToScreen(true)
    alertFrame:EnableMouse(true)
    alertFrame:RegisterForDrag("LeftButton")
    alertFrame:SetScript("OnDragStart", alertFrame.StartMoving)
    alertFrame:SetScript("OnDragStop", function(self)
      self:StopMovingOrSizing()
      local point, _, relPoint, x, y = self:GetPoint()
      DB().alertPos = { point = point, relPoint = relPoint, x = x, y = y }
      if self.isMove and self.finish then self.finish() end -- the "drag me" banner goes away once you drop it
    end)
    alertFrame.bg = alertFrame:CreateTexture(nil, "BACKGROUND")
    alertFrame.bg:SetAllPoints()
    setColor(alertFrame.bg, 0.04, 0.05, 0.08, 0.92)
    alertFrame.edge = alertFrame:CreateTexture(nil, "BORDER")
    alertFrame.edge:SetPoint("BOTTOMLEFT"); alertFrame.edge:SetPoint("BOTTOMRIGHT"); alertFrame.edge:SetHeight(3)
    setColor(alertFrame.edge, 1, 0.82, 0, 1)
    alertFrame.icon = alertFrame:CreateTexture(nil, "ARTWORK")
    alertFrame.icon:SetSize(64, 64)
    alertFrame.icon:SetPoint("TOPLEFT", 14, -14)
    local function big(fs, size)
      pcall(function() fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", size, "OUTLINE") end)
    end
    alertFrame.big = big
    alertFrame.title = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    big(alertFrame.title, 21)
    alertFrame.line = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    big(alertFrame.line, 18)
    alertFrame.line:SetWidth(540)
    alertFrame.line:SetJustifyH("LEFT")
    alertFrame.line2 = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    big(alertFrame.line2, 15)
    alertFrame.line2:SetWidth(540)
    alertFrame.line2:SetJustifyH("LEFT")
    alertFrame.rowFs = {}
    alertFrame.rowBtn = {}
  end
  -- layout: title, then either a ranked list (a.rows, best first) or one name line, then a detail line
  alertFrame.title:ClearAllPoints(); alertFrame.title:SetPoint("TOPLEFT", 90, -12)
  local y = 44
  alertFrame.line:ClearAllPoints()
  for _, fs in ipairs(alertFrame.rowFs) do fs:Hide() end
  for _, bt in ipairs(alertFrame.rowBtn) do bt:Hide() end
  if a.rows and #a.rows > 0 then
    alertFrame.line:SetText("")
    for i, txt in ipairs(a.rows) do
      local fs = alertFrame.rowFs[i]
      if not fs then
        fs = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        alertFrame.big(fs, 18)
        fs:SetWidth(540)
        fs:SetJustifyH("LEFT")
        alertFrame.rowFs[i] = fs
      end
      fs:ClearAllPoints(); fs:SetPoint("TOPLEFT", 90, -y)
      fs:SetText(txt)
      fs:Show()
      local lk = a.links and a.links[i]
      if lk then
        local bt = alertFrame.rowBtn[i]
        if not bt then
          bt = CreateFrame("Button", nil, alertFrame)
          bt:SetSize(540, 24)
          bt:SetScript("OnEnter", function(self)
            if GameTooltip and self.link then
              GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
              pcall(GameTooltip.SetHyperlink, GameTooltip, self.link:match("(item:[%-%d:]+)") or self.link)
              GameTooltip:Show()
            end
          end)
          bt:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
          bt:SetScript("OnClick", function(self)
            if GX.shiftDown and GX.shiftDown() and GX.insertLink then GX.insertLink(self.link) end
          end)
          alertFrame.rowBtn[i] = bt
        end
        bt.link = lk
        bt:ClearAllPoints(); bt:SetPoint("TOPLEFT", 90, -y + 2)
        bt:Show()
      end
      y = y + 25
    end
  else
    alertFrame.line:SetPoint("TOPLEFT", 90, -y)
    alertFrame.line:SetText(a.name)
    local lh = tonumber(alertFrame.line:GetStringHeight()) or 22
    y = y + math.max(lh, 22) + 6
  end
  alertFrame.line2:ClearAllPoints(); alertFrame.line2:SetPoint("TOPLEFT", 90, -y)
  alertFrame.line2:SetText(a.detail)
  local dh = (a.detail and a.detail ~= "") and ((tonumber(alertFrame.line2:GetStringHeight()) or 18) + 6) or 0
  y = y + dh
  alertFrame:SetHeight(math.max(96, y + 14))
  alertFrame.title:SetText(a.title or "|cffa335eeBiS item found!|r")
  if a.edge then setColor(alertFrame.edge, a.edge[1], a.edge[2], a.edge[3], 1) else setColor(alertFrame.edge, 1, 0.82, 0, 1) end
  if a.icon then alertFrame.icon:SetTexture(a.icon) end
  alertFrame:SetAlpha(1)
  if DB().alertNoBanner and not a.hold then alertFrame:Hide() else alertFrame:Show() end
  if not (FatchysClassHelper and FatchysClassHelper.playAlertSound and FatchysClassHelper.playAlertSound(a, DB().alertNoSound)) then
    local played = (DB().alertNoSound or a.silent) and true or false
    if PlaySoundFile and not played then
      local ok, will = pcall(PlaySoundFile, "Interface\\AddOns\\FatchysClassHelper\\fatch_upgrade.mp3", "Master")
      if ok and will ~= false then
        played = true
        -- stack two more copies so it plays about three times as loud
        pcall(PlaySoundFile, "Interface\\AddOns\\FatchysClassHelper\\fatch_upgrade.mp3", "Master")
        pcall(PlaySoundFile, "Interface\\AddOns\\FatchysClassHelper\\fatch_upgrade.mp3", "Dialog")
        pcall(PlaySoundFile, "Interface\\AddOns\\FatchysClassHelper\\fatch_upgrade.mp3", "SFX")
        pcall(PlaySoundFile, "Interface\\AddOns\\FatchysClassHelper\\fatch_upgrade.mp3", "Ambience")
        pcall(PlaySoundFile, "Interface\\AddOns\\FatchysClassHelper\\fatch_upgrade.mp3", "Music")
      end
    end
    if a.sound and PlaySoundFile and not DB().alertNoSound then
      for _, ch in ipairs({ "Master", "Dialog" }) do
        local ok, will = pcall(PlaySoundFile, a.sound, ch)
        if (not ok or will == false) and not ui.soundWarned then
          ui.soundWarned = true
          print("|cffff4040Fatchy's Gear & Class Helper:|r the game would not play " .. tostring(a.sound) .. " - restart the game fully so it finds the new sound files")
        end
      end
    end
    if not played then
      local tries = {}
      if SOUNDKIT then
        tries[#tries + 1] = SOUNDKIT.UI_EPICLOOT_TOAST
        tries[#tries + 1] = SOUNDKIT.RAID_WARNING
      end
      tries[#tries + 1] = 8959
      tries[#tries + 1] = 888
      for _, k in ipairs(tries) do
        if not played then
          local ok, will = pcall(PlaySound, k, "Master")
          if ok and will ~= false then played = true end
        end
      end
    end
  end
  alertFrame.gen = (alertFrame.gen or 0) + 1
  local myGen = alertFrame.gen
  alertFrame.isMove = a.move and true or false
  local function finish()
    if alertFrame.gen ~= myGen then return end
    alertFrame.gen = myGen + 1
    alertFrame.isMove = false
    alertFrame:Hide()
    alertShowing = false
    showNextAlert()
  end
  alertFrame.finish = finish
  delayed(a.hold or 6, finish)
end
GX.pushAlert = function(a) alertQueue[#alertQueue + 1] = a; showNextAlert() end
local function queueAlert(id, hits)
  local name, link, quality = itemInfo(id)
  local parts, seen = {}, {}
  for _, h in ipairs(hits) do
    local k = h.label .. h.spec
    if not seen[k] then
      seen[k] = true
      parts[#parts + 1] = h.label .. " (" .. h.spec .. ", " .. h.why .. ")"
    end
  end
  local nm = "|cff" .. qhex(quality or 1) .. tostring(name or ("item " .. id)) .. "|r"
  local detail = "|cffbbbbbbFits:|r " .. table.concat(parts, "; ")
  alertQueue[#alertQueue + 1] = { title = hits[#hits].title, name = nm, detail = detail, icon = instantIcon(id) }
  print("|cffffd100Fatchy's Gear & Class Helper:|r " .. (hits[#hits].title and "Tier 0.5 quest piece picked up: " or "BiS item picked up: ") .. (link or nm) .. " - " .. table.concat(parts, "; "))
  showNextAlert()
end
local function checkBisPickups()
  if DB().alertOff then return end
  local cur = {}
  scanBags({ 0, 1, 2, 3, 4 }, cur)
  noteEquipped()
  if seenBag then
    local bank = DB().bank or {}
    for id in pairs(cur) do
      if not seenBag[id] and not everEquipped[id] and not bankOpen and not bank[id] then
        local hits = bisMatchesFor(id)
        if #hits > 0 then queueAlert(id, hits) end
      end
    end
  end
  seenBag = cur
end
SLASH_HUNTERALERT1 = "/hunteralert"
SlashCmdList["HUNTERALERT"] = function(msg)
  msg = (msg or ""):lower():match("^%s*(%S*)")
  if msg == "off" then DB().alertOff = true; print("Fatchy's Gear & Class Helper: BiS pickup alerts OFF")
  elseif msg == "on" then DB().alertOff = false; seenBag = nil; checkBisPickups(); print("Fatchy's Gear & Class Helper: BiS pickup alerts ON")
  elseif msg == "move" then
    alertQueue[#alertQueue + 1] = { title = "|cffffd100Drag me where you want alerts to appear|r", name = "|cffffffffThis banner stays for 30 seconds|r",
      detail = "|cffbbbbbbHold the left mouse button on it and move it. It closes when you let go.|r", hold = 30, move = true }
    showNextAlert()
  elseif msg == "test" then
    local id
    for sk in pairs(SPECS) do
      for _, sl in ipairs(SLOTS) do
        local t = DB().specTargets and DB().specTargets[sk] and DB().specTargets[sk][sl[1]]
        if t and not id then id = t end
      end
    end
    id = id or 12640
    queueAlert(id, { { label = "Test slot", spec = "Test", why = "this is only a test" } })
  else
    print("Fatchy's Gear & Class Helper: /hunteralert on | off | test   (pickup and loot roll alerts are " .. (DB().alertOff and "OFF" or "ON") .. ")")
  end
  if ui.updateToggles then ui.updateToggles() end
end

-- ===== BiS line on item tooltips, and loot roll warning =====
-- (kept inside its own function: Lua 5.1 allows only 200 locals at the top level of a file)
;(function()
  local SLOT_ORDER = { { "head", "Head" }, { "neck", "Neck" }, { "shoulder", "Shoulder" }, { "back", "Back" }, { "chest", "Chest" },
    { "wrist", "Wrist" }, { "hands", "Hands" }, { "waist", "Waist" }, { "legs", "Legs" }, { "feet", "Feet" }, { "ring", "Ring" },
    { "trinket", "Trinket" }, { "main", "Main Hand" }, { "off", "Off Hand" }, { "ranged", "Ranged" }, { "quiver", "Quiver" } }
  local SPEC_ORDER = { { "bm", "BM" }, { "mm", "MM" }, { "sv", "Surv" } }

  -- "Prot Head #2" for every dropdown list holding the item, plus any slot where you picked it as a target
  local function ranksFor(id)
    local out, listed = {}, {}
    for _, sp in ipairs(SPEC_ORDER) do
      local lists = DATA.lists and DATA.lists[sp[1]]
      for _, sl in ipairs(SLOT_ORDER) do
        for i, o in ipairs((lists and lists[sl[1]]) or {}) do
          if o.id == id and i <= 10 then
            out[#out + 1] = sp[2] .. " " .. sl[2] .. " #" .. i
            listed[sp[1] .. sl[1]] = #out
            break
          end
        end
      end
      local targets = DB().specTargets and DB().specTargets[sp[1]]
      for _, sl in ipairs(SLOTS) do
        local label = sl[1]
        if targets and targets[label] == id then
          local at = listed[sp[1] .. (LISTKEY[label] or KEYS[label])]
          if not at then out[#out + 1] = sp[2] .. " " .. label .. " (your target)"
          elseif not out[at]:find("your target") then out[at] = out[at] .. " (your target)" end
        end
      end
    end
    return out
  end

  local function addLine(tip, data)
    if not tip or not tip.AddLine or DB().tipOff then return end
    if tip.GetName and tip:GetName() == "HunterHelperScanner" then return end
    local id = data and data.id
    if not id and tip.GetItem then
      local _, link = tip:GetItem()
      id = link and tonumber(link:match("item:(%d+)"))
    end
    if not id then return end
    local ranks = ranksFor(id)
    if #ranks == 0 then return end
    for i = 1, #ranks, 3 do
      local part = {}
      for n = i, math.min(i + 2, #ranks) do part[#part + 1] = ranks[n] end
      tip:AddLine((i == 1 and "|cffa335eeBiS:|r " or "        ") .. table.concat(part, "  |cff888888/|r  "), 0.4, 0.85, 1)
    end
    tip:Show()
  end

  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Item, function(tip, data) pcall(addLine, tip, data) end)
  else
    for _, tip in ipairs({ GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2 }) do
      if tip and tip.HookScript then
        pcall(tip.HookScript, tip, "OnTooltipSetItem", function(self) pcall(addLine, self) end)
      end
    end
  end

  -- is this item handed in or collected in a quest chain you have not finished? (Lightforge hand-in pieces, items named in a step's instructions)
  local function questNeeds(id, lname)
    if not lname or #lname < 5 then return nil end
    local Q = HunterHelperQuestUI
    if not (Q and Q.build) then return nil end
    local faction = try(UnitFactionGroup, "player") or "Alliance"
    local ok, cards = pcall(Q.build, faction)
    if not ok or type(cards) ~= "table" then return nil end
    local ln = lname:lower()
    for _, c in ipairs(cards) do
      if not c.finished and c.chain then
        local ch = c.chain
        for _, tn in pairs(ch.turnin or {}) do
          local nm = tostring(tn):match("^(.-)::") or tostring(tn)
          if nm:lower() == ln then return tostring(ch.title) .. ": hand-in piece" end
        end
        for i, st in ipairs(ch.steps or {}) do
          if not (c.done and c.done[i]) then
            local td = st.todo
            if type(td) == "table" then td = td[faction] or td.Alliance end
            if type(td) == "string" and td:lower():find(ln, 1, true) then
              return tostring(ch.title) .. ": step " .. i .. " (" .. tostring(st.n) .. ")"
            end
          end
        end
      end
    end
  end

  -- where you already have the item: worn, bags, bank, or worn before
  local function ownedWhere(id)
    local mine = {}
    scanBags({ 0, 1, 2, 3, 4 }, mine)
    if mine[id] then return "in your bags" end
    for slot = 1, 19 do
      if try(GX.invID, "player", slot) == id then return "you are wearing it" end
    end
    if DB().bank and DB().bank[id] then return "in your bank" end
    noteEquipped()
    if everEquipped[id] then return "you have worn it before" end
  end

  local function warn(id, link, title, why)
    local hits = bisMatchesFor(id)
    local lname = link and tostring(link):match("%[(.-)%]") or (itemInfo(id))
    local qn = questNeeds(id, lname)
    if #hits == 0 and not qn then return end
    local own = ownedWhere(id)
    local name, _, quality = itemInfo(link or id)
    local ranks = ranksFor(id)
    local nm = "|cff" .. qhex(quality or ui.quality(id) or 1) .. tostring(name or lname or ("item " .. id)) .. "|r"
    local lines = {}
    if #ranks > 0 then lines[#lines + 1] = table.concat(ranks, "; ")
    elseif #hits > 0 then lines[#lines + 1] = hits[#hits].spec .. ": " .. hits[#hits].why end
    if qn then lines[#lines + 1] = "|cff66ccffNeeded for your quest chain:|r " .. qn end
    lines[#lines + 1] = own and ("|cff7fe08aYou already have it (" .. own .. ")|r") or "|cffff9a3cYou do not have it yet|r"
    local detail = table.concat(lines, "\n")
    local ttl = title
    if not ttl then
      if own then ttl = #hits > 0 and "|cffa335eeBiS item dropped|r" or "|cff66ccffQuest chain item dropped|r"
      elseif #hits > 0 then ttl = hits[#hits].title or "|cffff4040Don't pass! BiS item up for a roll|r"
      else ttl = "|cff66ccffNeeded for your quest chain|r" end
    end
    table.insert(alertQueue, 1, { title = ttl, name = nm, detail = detail, icon = instantIcon(id), silent = own and true or nil })
    print("|cffffd100Fatchy's Gear & Class Helper:|r |cffff4040" .. (why or "Item up for a roll") .. ":|r " .. (link or nm) .. " - " .. table.concat(lines, "; "))
    showNextAlert()
  end

  -- loot window: the same check for each item you can take (a repeat of the same item within 30 seconds is skipped)
  local seenLoot = {}
  local function lootOnce(id)
    local now = GetTime and GetTime() or 0
    if seenLoot[id] and now - seenLoot[id] < 30 then return false end
    seenLoot[id] = now
    return true
  end
  ui.onLootOpened = function()
    if DB().alertOff or DB().alertNoRoll then return end
    local n = GetNumLootItems and tonumber(try(GetNumLootItems)) or 0
    for i = 1, n do
      local link = GetLootSlotLink and try(GetLootSlotLink, i)
      local id = link and tonumber(tostring(link):match("item:(%d+)"))
      if id and lootOnce(id) then pcall(warn, id, link, nil, "Item in the loot window") end
    end
  end

  local function onLootRoll(rollID, retried)
    if DB().alertOff or DB().alertNoRoll then return end
    local link = GetLootRollItemLink and try(GetLootRollItemLink, rollID)
    local id = link and tonumber(link:match("item:(%d+)"))
    if id then if lootOnce(id) then warn(id, link) end
    elseif not retried then delayed(0.5, function() onLootRoll(rollID, true) end) end
  end

  ui.onLootRoll = onLootRoll
  ui.warn = warn

  -- true when the game says the item can be traded (not bound on pickup, not a quest item); nil while it is loading
  local function tradeable(id)
    local fn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not fn then return nil end
    local ok, name, _, _, _, _, _, _, _, _, _, _, _, _, bind = pcall(fn, id)
    if not ok or not name or not bind then
      requestLoad(id)
      return nil
    end
    return bind == 0 or bind == 2 or bind == 3
  end
  ui.tradeable = tradeable

  -- ask the game for every list item early, so the AH label is ready the first time a dropdown opens
  ui.preload = function()
    for _, lists in pairs(DATA.lists or {}) do
      for _, opts in pairs(lists) do
        for _, o in ipairs(opts) do tradeable(o.id) end
      end
    end
  end

  SLASH_HUNTERTIP1 = "/huntertip"

  SlashCmdList["HUNTERTIP"] = function(msg)
    msg = (msg or ""):lower():match("^%s*(%S*)")
    if msg == "off" then DB().tipOff = true elseif msg == "on" then DB().tipOff = false end
    print("Fatchy's Gear & Class Helper: BiS line on tooltips is " .. (DB().tipOff and "OFF" or "ON") .. " (/huntertip on | off)")
    if ui.updateToggles then ui.updateToggles() end
  end
end)()

-- ===== Boss pop-up: when you target or pull a boss that drops something you still need =====
;(function()
  local DUNGEONS = { "Scholomance", "Stratholme", "UBRS", "LBRS", "BRD", "Dire Maul", "Maraudon" }
  local LF_BOSS = { ["darkmaster gandling"] = "Beaststalker's Cap", ["overlord wyrmthalak"] = "Beaststalker's Mantle", ["general drakkisath"] = "Beaststalker's Tunic", ["war master voone"] = "Beaststalker's Gloves", ["baron rivendare"] = "Beaststalker's Pants", ["nerub'enkan"] = "Beaststalker's Boots" }
  local index
  local KNOWN_BOSSES = { ["aku'mai"]=true,["alzzin the wildshaper"]=true,["ambassador flamelash"]=true,["amethrax"]=true,["amnennar the coldbringer"]=true,["anara chillwind"]=true,["ancient stone keeper"]=true,["ancient of decay"]=true,["antu'sul"]=true,["arcane anomaly"]=true,["arcanist doan"]=true,["archaedas"]=true,["atal'alarion"]=true,["avatar of hakkar"]=true,["azshir the sleepless"]=true,["bael'gar"]=true,["baelog"]=true,["balnazzar"]=true,["bandalar"]=true,["baron aquanis"]=true,["baron rivendare"]=true,["baroness anastari"]=true,["bazil thredd"]=true,["black guard swordsmith"]=true,["blazeroar"]=true,["bloodlord mandokir"]=true,["bloodmage thalnos"]=true,["bruegal ironknuckle"]=true,["cannon master willey"]=true,["captain greenskin"]=true,["captain kromcrush"]=true,["celebras the cursed"]=true,["charlga razorflank"]=true,["chief ukorz sandscalp"]=true,["chillhowl"]=true,["cho'rush the observer"]=true,["cinder"]=true,["cookie"]=true,["council of thorns"]=true,["crowd pummeler 9-60"]=true,["dark iron ambassador"]=true,["darkmaster gandling"]=true,["darlissa"]=true,["death knight darkreaver"]=true,["del'lynar songwood"]=true,["dextren ward"]=true,["doctor theolen krastinov"]=true,["doomrigger"]=true,["durgen dirgehammer"]=true,["edwin vancleef"]=true,["elder minderel"]=true,["elder tangleclaw"]=true,["electrocutioner 6000"]=true,["emperor dagran thaurissan"]=true,["emperor thaurissan"]=true,["eric 'the swift'"]=true,["faldrim anvilmar"]=true,["fallen champion"]=true,["fel steed"]=true,["fineous darkvire"]=true,["fras siabi"]=true,["gahz'ranka"]=true,["gahz'rilla"]=true,["galgann firehammer"]=true,["gelihast"]=true,["general angerforge"]=true,["general drakkisath"]=true,["gharalis the abyssal"]=true,["gilnid"]=true,["gizrul the slavener"]=true,["glutton"]=true,["golem lord argelmach"]=true,["goraluk anvilcrack"]=true,["gri'lek"]=true,["grimlok"]=true,["grubbis"]=true,["guard fengus"]=true,["guard mol'dar"]=true,["guard slip'kik"]=true,["gyth"]=true,["hakkar"]=true,["halycon"]=true,["hamhock"]=true,["hazza'rah"]=true,["hazzas"]=true,["headless horseman"]=true,["hearthsinger forresten"]=true,["herod"]=true,["high inquisitor fairbanks"]=true,["high inquisitor whitemane"]=true,["high interrogator gerstahn"]=true,["high priest thekal"]=true,["high priest venoxis"]=true,["high priestess arlokk"]=true,["high priestess jeklik"]=true,["high priestess mar'li"]=true,["highlord omokk"]=true,["houndmaster grebmar"]=true,["houndmaster loksey"]=true,["hurley blackbreath"]=true,["hydromancer velratha"]=true,["hydrospawn"]=true,["illyanna ravenoak"]=true,["immol'thar"]=true,["instructor galford"]=true,["instructor malicia"]=true,["interrogator vishas"]=true,["ironaya"]=true,["ironspine"]=true,["jade"]=true,["jammal'an the prophet"]=true,["jandice barov"]=true,["jed runewatcher"]=true,["jeklik"]=true,["jin'do the hexxer"]=true,["kam deepfury"]=true,["kathris the haunted"]=true,["kazon"]=true,["khalith the dreadspinner"]=true,["king gordok"]=true,["kirtonos the herald"]=true,["kormok"]=true,["kresh"]=true,["lady anacondra"]=true,["lady illucia barov"]=true,["lady sarevess"]=true,["landslide"]=true,["lethtendris"]=true,["lord alexei barov"]=true,["lord blackwood"]=true,["lord cobrahn"]=true,["lord incendius"]=true,["lord pythas"]=true,["lord roccor"]=true,["lord serpentis"]=true,["lord valthalak"]=true,["lord vyletongue"]=true,["lorekeeper polkelt"]=true,["magister kalendris"]=true,["magistrate barthilas"]=true,["magmus"]=true,["maleki the pallid"]=true,["marduk blackpool"]=true,["mekgineer thermaplugg"]=true,["mennu the betrayer"]=true,["min'loth the serpent"]=true,["mizzle the crafty"]=true,["mordresh fire eye"]=true,["morphaz"]=true,["mother smolderweb"]=true,["mr. smite"]=true,["murta grimgut"]=true,["mutanus the devourer"]=true,["nanaya"]=true,["naturalist orlan"]=true,["nerub'enkan"]=true,["noxxion"]=true,["nythus the dreambound"]=true,["obsidian sentinel"]=true,["ogom the wretched"]=true,["olaf"]=true,["old gloomlurker"]=true,["old serra'kis"]=true,["onyxia"]=true,["overlord wyrmthalak"]=true,["overseer mugg"]=true,["overseer wrex"]=true,["phalanx"]=true,["plugger spazzring"]=true,["postmaster malown"]=true,["prince tortheldrin"]=true,["princess moira bronzebeard"]=true,["princess theradras"]=true,["pyroguard emberseer"]=true,["pyromancer loregrain"]=true,["quartermaster zigris"]=true,["ragglesnout"]=true,["ramstein the gorger"]=true,["ras frostwhisper"]=true,["rath'mael"]=true,["rattlegore"]=true,["ravus"]=true,["razorfen kraul"]=true,["razorlash"]=true,["relic guardian"]=true,["renataki"]=true,["rethilgore"]=true,["revelosh"]=true,["rhahk'zor"]=true,["ribbly screwspigot"]=true,["ring of law"]=true,["rotgrath"]=true,["rotgrip"]=true,["ruuzlu"]=true,["saltspine"]=true,["scarlet commander mograine"]=true,["sergeant bly"]=true,["shade of eranikus"]=true,["shade of the archmage"]=true,["shadow hunter vosh'gajin"]=true,["skul"]=true,["skum"]=true,["slavecrusher grox"]=true,["sneed"]=true,["solakar flamewreath"]=true,["sonya darkhallow"]=true,["stomper kreeg"]=true,["stonespine"]=true,["stratholme courier"]=true,["sylvestris dusksong"]=true,["targorr the dread"]=true,["tendris warpwood"]=true,["the beast"]=true,["the ravenian"]=true,["the unforgiven"]=true,["the wild king"]=true,["theka the martyr"]=true,["time-lost battalion"]=true,["timmy the cruel"]=true,["tinkerer gizlock"]=true,["titanosaur"]=true,["tracker stillwind"]=true,["tuten'kash"]=true,["twilight lord kelris"]=true,["unbound spirit"]=true,["urok doomhowl"]=true,["vectus"]=true,["verdan the everliving"]=true,["verek"]=true,["viscous fallout"]=true,["vitrix"]=true,["war master voone"]=true,["warchief rend blackhand"]=true,["warder stilgiss"]=true,["well of sorrow"]=true,["willey hopebreaker"]=true,["witch doctor zum'rah"]=true,["witherfang"]=true,["withermaw"]=true,["wushoolay"]=true,["wyrmthalak"]=true,["zevrim thornhoof"]=true,["zul'alai"]=true }
  local function bossOf(o)
    if o.raid then
      if o.boss and o.boss ~= "" and o.boss:lower() ~= "trash" then return o.boss end
      return nil
    end
    local src = o.src
    if not src or src:find("^Quest") or src:find("quest") then return nil end
    for _, d in ipairs(DUNGEONS) do
      local i, j = src:find(d, 1, true)
      if i then
        local b = (src:sub(1, i - 1) .. src:sub(j + 1)):gsub("^[%s,]+", ""):gsub("[%s,]+$", "")
        if b == "" or b == "bosses" or b == "trash" then return nil end
        return b
      end
    end
  end
  local function build()
    index = {}
    for sk, sname in pairs(SPECS) do
      for key, opts in pairs((DATA.lists and DATA.lists[sk]) or {}) do
        for ri, o in ipairs(opts) do
          local b = bossOf(o)
          if b then
            local k = b:lower()
            index[k] = index[k] or { name = b, items = {} }
            local seen = false
            for _, it in ipairs(index[k].items) do
              if it.id == o.id then seen = true; it.specs = it.specs .. "/" .. sname; it.rank = math.min(it.rank or 99, ri) break end
            end
            if not seen then table.insert(index[k].items, { id = o.id, name = o.name, specs = sname, rank = ri }) end
          end
        end
      end
    end
  end
  local last = {}
  local function check(bossName, isBoss)
    if DB().bossOff or DB().alertOff or not bossName then return end
    if not index then build() end
    local k = bossName:lower():gsub("%.%.%.$", ""):gsub("…$", "")
    -- a cut-off name still counts: match a known boss whose name starts with it
    if #k >= 7 and not (index[k] or LF_BOSS[k] or KNOWN_BOSSES[k]) then
      local found
      for _, tbl in ipairs({ index, LF_BOSS, KNOWN_BOSSES }) do
        for name in pairs(tbl) do
          if name:sub(1, #k) == k then found = name break end
        end
        if found then break end
      end
      if found then k = found end
    end
    local e = index[k]
    local lf = LF_BOSS[k]
    if KNOWN_BOSSES[k] then isBoss = true end
    if not e and not lf then
      -- a boss we know nothing about on your lists: nothing here for you
      if not isBoss then return end
    end
    if last[k] and GetTime and GetTime() - last[k] < 120 then return end
    noteEquipped()
    local mine = {}
    scanBags({ 0, 1, 2, 3, 4 }, mine)
    local bank = DB().bank or {}
    local need, have = {}, {}
    for _, it in ipairs(e and e.items or {}) do
      if mine[it.id] or everEquipped[it.id] or bank[it.id] then
        have[#have + 1] = { id = it.id, rank = it.rank or 99, text = "|cffffffff" .. it.name .. "|r |cff00ff00(you have it)|r" }
      else
        need[#need + 1] = { id = it.id, rank = it.rank or 99, text = "|cffffffff" .. it.name .. "|r |cffbbbbbb(" .. it.specs .. ", |cffa335eeBiS #" .. (it.rank or "?") .. "|r|cffbbbbbb)|r" }
      end
    end
    if lf then
      local gic = (C_Item and C_Item.GetItemCount) or GetItemCount
      local ok, c = pcall(gic, lf, true)
      local got = ok and c and c > 0
      if not got then
        for id in pairs(bank) do if itemInfo(id) == lf then got = true break end end
      end
      if got then have[#have + 1] = { rank = 50, text = "|cff60c0ff" .. lf .. "|r |cff00ff00(you have it)|r" }
      else need[#need + 1] = { rank = 0, text = "|cff60c0ff" .. lf .. "|r |cffbbbbbb(Tier 0.5 quest)|r" } end
    end
    -- most important first: lower BiS rank number = more important; pieces you still need come before ones you own
    local byRank = function(a, b)
      if (a.rank or 99) ~= (b.rank or 99) then return (a.rank or 99) < (b.rank or 99) end
      return tostring(a.text) < tostring(b.text)
    end
    table.sort(need, byRank)
    table.sort(have, byRank)
    local all = {}
    for _, n in ipairs(need) do all[#all + 1] = n end
    for _, n in ipairs(have) do all[#all + 1] = n end
    if #all == 0 then
      last[k] = GetTime and GetTime() or 0
      table.insert(alertQueue, 1, { title = "|cffff2020X  Nothing you need from " .. (e and e.name or bossName) .. "|r",
        name = "|cffbbbbbbNo gear on your lists drops here.|r", detail = "",
        icon = "Interface\\RaidFrame\\ReadyCheck-NotReady", hold = 4, silent = true,
        sound = "Interface\\AddOns\\FatchysClassHelper\\boo.mp3" })
      showNextAlert()
      return
    end
    last[k] = GetTime and GetTime() or 0
    local names, rows = {}, {}
    for i, n in ipairs(all) do
      if i <= 6 then names[#names + 1] = n.text; rows[#rows + 1] = "|cffffd100" .. i .. ".|r " .. n.text end
    end
    local more = #all > 6 and ("  +" .. (#all - 6) .. " more") or ""
    local title = #need > 0 and (" drops gear you need!") or (" drops gear from your lists")
    table.insert(alertQueue, 1, { title = "|cffff8000" .. (e and e.name or bossName) .. title .. "|r",
      name = table.concat(names, ", "), rows = rows,
      detail = "|cffbbbbbb" .. (#need > 0 and "Check the loot - these are on your BiS lists." or "You already have these.") .. more .. "|r",
      icon = (all[1].id and instantIcon(all[1].id)) or nil, silent = true,
      sound = "Interface\\AddOns\\FatchysClassHelper\\yay.mp3" })
    print("|cffffd100Fatchy's Gear & Class Helper:|r " .. (e and e.name or bossName) .. " can drop: " .. table.concat(names, ", ") .. more)
    showNextAlert()
  end
  local dbg = false
  local function look(unit)
    if not (UnitExists and UnitExists(unit)) then return end
    if UnitIsPlayer(unit) or UnitIsDead(unit) then return end
    if UnitIsFriend and UnitIsFriend("player", unit) then return end
    local nm = UnitName(unit)
    if not nm then return end
    if issecretvalue and issecretvalue(nm) then
      if dbg then print("|cffff4040gxboss:|r the game hides this unit's name right now (secret value)") end
      return
    end
    local cls = UnitClassification and UnitClassification(unit)
    local lvl = UnitLevel and UnitLevel(unit)
    if dbg then print("|cffffd100gxboss:|r " .. unit .. " = " .. nm .. " class=" .. tostring(cls) .. " level=" .. tostring(lvl)
      .. " known=" .. tostring(KNOWN_BOSSES[nm:lower()] or (index and index[nm:lower()]) and true or false)) end
    local ok, err = pcall(check, nm, cls == "worldboss" or lvl == -1)
    if not ok and (dbg or not ui.bossErrShown) then
      ui.bossErrShown = true
      print("|cffff4040Fatchy's Gear & Class Helper boss pop-up error:|r " .. tostring(err) .. "  (tell Claude this text)")
    end
  end
  local f = CreateFrame("Frame")
  for _, ev in ipairs({ "PLAYER_TARGET_CHANGED", "ENCOUNTER_START", "PLAYER_LOGIN", "UPDATE_MOUSEOVER_UNIT",
      "NAME_PLATE_UNIT_ADDED", "INSTANCE_ENCOUNTER_ENGAGE_UNIT", "PLAYER_FOCUS_CHANGED" }) do
    pcall(f.RegisterEvent, f, ev)
  end
  f:SetScript("OnEvent", function(_, event, a1, a2)
    if event == "PLAYER_LOGIN" then index = nil
    elseif event == "ENCOUNTER_START" then
      local ok, err = pcall(check, a2, true)
      if not ok and dbg then print("|cffff4040gxboss error:|r " .. tostring(err)) end
    elseif event == "UPDATE_MOUSEOVER_UNIT" then look("mouseover")
    elseif event == "NAME_PLATE_UNIT_ADDED" then if a1 then look(a1) end
    elseif event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then for i = 1, 5 do look("boss" .. i) end
    elseif event == "PLAYER_FOCUS_CHANGED" then look("focus")
    else look("target") end
  end)
  -- once a second: whoever you are targeting or close to may be a boss you walked up to
  do
    local acc = 0
    f:SetScript("OnUpdate", function(_, el)
      acc = acc + el
      if acc < 1 then return end
      acc = 0
      local g = UnitGUID and UnitGUID("target")
      if g and _G.issecretvalue and _G.issecretvalue(g) then g = nil end -- in combat the target id can be hidden
      if g ~= ui.bossGuid then ui.bossGuid = g; if g then look("target") end end
    end)
  end
  SLASH_HUNTERBOSS1 = "/hunterboss"
  SlashCmdList["HUNTERBOSS"] = function(msg)
    msg = (msg or ""):lower():match("^%s*(%S*)")
    if msg == "off" then DB().bossOff = true elseif msg == "on" then DB().bossOff = false
    elseif msg == "test" then last = {}; check("Darkmaster Gandling")
    elseif msg == "debug" then dbg = not dbg; last = {}; print("Fatchy's Gear & Class Helper: boss debug " .. (dbg and "ON" or "OFF") .. " - target a mob to see what the addon sees")
    elseif msg == "reset" then last = {}; print("Fatchy's Gear & Class Helper: boss cooldowns cleared") end
    print("Fatchy's Gear & Class Helper: boss gear pop-up is " .. (DB().bossOff and "OFF" or "ON") .. " (/hunterboss on | off | test)")
  end
end)()

local loader = CreateFrame("Frame")
pcall(loader.RegisterEvent, loader, "START_LOOT_ROLL")
pcall(loader.RegisterEvent, loader, "LOOT_OPENED")
pcall(loader.RegisterEvent, loader, "PLAYER_LOGIN")
pcall(loader.RegisterEvent, loader, "PLAYER_ENTERING_WORLD")
pcall(loader.RegisterEvent, loader, "GET_ITEM_INFO_RECEIVED")
pcall(loader.RegisterEvent, loader, "PLAYER_EQUIPMENT_CHANGED")
pcall(loader.RegisterEvent, loader, "BANKFRAME_OPENED")
pcall(loader.RegisterEvent, loader, "BANKFRAME_CLOSED")
pcall(loader.RegisterEvent, loader, "BAG_UPDATE_DELAYED")
local QUEST_EVENTS = { QUEST_ACCEPTED = true, QUEST_TURNED_IN = true, QUEST_REMOVED = true }
for ev in pairs(QUEST_EVENTS) do pcall(loader.RegisterEvent, loader, ev) end
pcall(loader.RegisterEvent, loader, "PLAYERBANKSLOTS_CHANGED")
for _, ev in ipairs({ "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED",
    "ACTIVE_PLAYER_SPECIALIZATION_CHANGED", "PLAYER_LEVEL_UP" }) do
  pcall(loader.RegisterEvent, loader, ev)
end
local TALENT_EVENTS = {
  TRAIT_CONFIG_UPDATED = true, PLAYER_TALENT_UPDATE = true, CHARACTER_POINTS_CHANGED = true,
  ACTIVE_PLAYER_SPECIALIZATION_CHANGED = true, PLAYER_LEVEL_UP = true,
}
local pending, ready, tpending = false, false, false
loader:SetScript("OnEvent", function(_, event, arg1, arg2)
  -- throw away anything cached that this event made stale
  if event == "BAG_UPDATE_DELAYED" or event == "PLAYER_ENTERING_WORLD" then bagCache = nil end
  if event == "GET_ITEM_INFO_RECEIVED" and arg1 then lineCache["item" .. arg1] = nil end
  if TALENT_EVENTS[event] then talentCache = nil end
  if event == "PLAYERBANKSLOTS_CHANGED" and bankOpen then pcall(saveBank) end
  if event == "START_LOOT_ROLL" then pcall(ui.onLootRoll, arg1) end
  if event == "LOOT_OPENED" and ui.onLootOpened then pcall(ui.onLootOpened) end
  if event == "PLAYER_LOGIN" then
    pcall(migrateDB)
    pcall(createMinimapButton)
    if ui.preload then pcall(ui.preload) end
    if DB().miniShown then
      pcall(function()
        if not frame then createFrame() end
        createMini():Show()
        refresh()
      end)
    end
    -- (no welcome line in chat at login)
  elseif QUEST_EVENTS[event] then
    -- give the game a moment to flag the quest before redrawing the Quests tab
    delayed(1, function() if viewMode == "quests" and frame and frame:IsShown() then pcall(refresh) end end)
  elseif event == "BANKFRAME_OPENED" then
    bankOpen = true
    delayed(1, function() if bankOpen then pcall(saveBank) end end)
  elseif event == "BANKFRAME_CLOSED" then
    bankOpen = false
  elseif event == "BAG_UPDATE_DELAYED" then
    if bankOpen then pcall(saveBank) end
    if ready then pcall(checkBisPickups) end
  elseif event == "PLAYER_ENTERING_WORLD" then
    if arg1 or arg2 then -- initial login or /reload
      delayed(2, function()
        pcall(snapshotGear, true)
        pcall(snapshotTalents, true)
        pcall(noteEquipped)
        pcall(function() seenBag = nil; checkBisPickups() end)
        ready = true
      end)
    end
  elseif event == "PLAYER_EQUIPMENT_CHANGED" and ready then
    pcall(noteEquipped)
    pcall(snapshotGear, false)
  elseif TALENT_EVENTS[event] and ready and not tpending then
    tpending = true
    delayed(0.5, function()
      tpending = false
      pcall(snapshotTalents, false)
      if frame and frame:IsShown() and not showingReport then pcall(refresh) end
    end)
  end
  -- on the Dungeons and Raids tabs only redraw for an item that tab is waiting for (no redraw storm while loot loads)
  local skipInfo = false
  if event == "GET_ITEM_INFO_RECEIVED" and (viewMode == "runs" or viewMode == "raids") and not miniActive() then
    skipInfo = not (GX.lootPending and arg1 and GX.lootPending[arg1])
  end
  if (event == "GET_ITEM_INFO_RECEIVED" or event == "PLAYER_EQUIPMENT_CHANGED" or event == "BAG_UPDATE_DELAYED")
      and frame and (frame:IsShown() or miniActive()) and not showingReport and not pending and not skipInfo then
    pending = true
    delayed(0.3, function() pending = false; pcall(refresh) end)
  end
end)
