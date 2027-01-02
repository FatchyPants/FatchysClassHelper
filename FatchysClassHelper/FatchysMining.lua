-- FatchysMining.lua : the Mining tab, shared by every class.
-- It shows only for a character that has Mining: where the trainers are, the Mining quests a Horde can do,
-- every smelting recipe and camp item (you know it / you do not), and which ore veins your skill can mine.
-- Sources: Method.gg, Icy Veins, RankedBoost, Warcraft Wiki and Warcraft Tavern (all Forever pages), wow-professions.com.

local S = {}
FatchysMine = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

-- ===== does this character have Mining, and how far along =====
local TIER_SPELLS = { 2575, 2576, 3564, 10248 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if not id then return false end
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Mining
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Mining" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
  end
  if tier == 0 and rank then
    tier = 1
    for i = #TIER_CAP, 1, -1 do if maxRank and maxRank >= TIER_CAP[i] then tier = i; break end end
  end
  return tier, rank, maxRank
end

function S.has()
  local tier = S.info()
  return tier > 0
end

-- ===== trainers =====
-- need = { skill, level } to train that tier (Forever has no level needed for Mining)
-- a trainer with no coordinates shows "(coordinates not confirmed)" and has no waypoint
local JUNIOR = {
  { "Norzsh", "Durotar", "The Den, Valley of Trials", 40.6, 68.0 },
  { "Vartha Rockmane", "Mulgore", "Camp Narache, Red Cloud Mesa", 44.3, 78.4 },
  { "Walter Mason", "Tirisfal Glades", "Deathknell, upstairs", 32.2, 65.8 },
}
local FULL = {
  { "Makaru", "Orgrimmar", "Valley of Honor, Red Canyon Mining and Jewelcrafting", 73.1, 26.5 },
  { "Brek Stonehoof", "Thunder Bluff", "Lower Rise, Stonehoof Geology", 34.5, 57.8 },
  { "Brom Killian", "Undercity", "War Quarter", 55.9, 36.9 },
  { "Krunn", "Durotar", "Razor Hill, near the forge", 51.9, 40.9 },
  { "Johan Focht", "Silverpine Forest", "The Sepulcher, inside the crypt", 43.3, 40.5 },
  { "Grungle", "Riverglades", "Powderfuse Port (both factions)", 77.6, 51.8 },
  { "Pikkle", "Tanaris", "Gadgetzan (both factions)", 51.1, 28.1 },
  { "Halavuul Cragwind", "Zephras Isle", "Valanaar (both factions)", 65.4, 80.5 },
  { "Messana Crestwind", "Zephras Isle", "Shen'dar Village (both factions)", 44.8, 44.6 },
}
local function join(a, b)
  local t = {}
  for _, v in ipairs(a) do t[#t + 1] = v end
  for _, v in ipairs(b) do t[#t + 1] = v end
  return t
end
local TIERS = {
  { key = "app", title = "Apprentice  (skill 1 to 75)", need = { 0, 0 }, info = "Costs about 10 copper. No level needed in Forever. The three Junior trainers only teach this tier and no smelting.",
    list = join(JUNIOR, FULL) },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 0 }, info = "Needs Mining 50. About 5 silver. Only the full trainers teach it.", list = FULL },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 125, 0 }, info = "Needs Mining 125. About 50 silver. Only the full trainers teach it.", list = FULL },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 200, 0 }, info = "Needs Mining 200. About 5 gold. Only the full trainers teach it.", list = FULL },
}

-- ===== quests (Horde can do these) =====
-- ids = quest ids that count as the same quest; a quest with no ids is noted by name the moment you hand it in
local QUESTS = {
  { title = "Starting-zone Mining quests  (Forever)", note = "An early quest in each starting zone can reward Mining for Dummies, a manual that teaches Mining on its own (it adds 2 skill and stops at 15). Method.gg lists these as the Horde ones; which reward each one offers is not confirmed.",
    list = {
    { ids = { 4402 }, n = "Galgar's Cactus Apple Surprise", lvl = 3, who = "Galgar", zone = "Durotar, Valley of Trials",
      todo = "Bring Galgar 10 Cactus Apples from the cacti in the valley." },
    { ids = { 752 }, n = "A Humble Task", lvl = 2, who = "Chief Hawkwind", zone = "Mulgore, Camp Narache",
      todo = "The start of the Rites of the Earthmother chain." },
    { ids = { 6395 }, n = "Marla's Last Wish", lvl = 5, who = "Novice Elreth", zone = "Tirisfal Glades, Deathknell", x = 30.9, y = 66.1,
      todo = "Kill Samuel Fipps, then bury Samuel's Remains at Marla's Grave. Needs The Damned first." },
    { ids = { 93552 }, n = "Harvesting Windstones", lvl = 4, who = "Dalia the Collector", zone = "Zephras Isle, Thendal Village", x = 43.4, y = 24.0,
      todo = "Collect 15 Windstone Clusters in Thendal Grove. Both factions can do it." },
  } },
  { title = "Smelt Dark Iron  (Blackrock Depths)", note = "You need Mining 230. Dark Iron can only be smelted at the Black Forge deep inside the dungeon.",
    list = {
    { ids = { 4083 }, recipes = { "Dark Iron Bar" }, n = "The Spectral Chalice", lvltext = "needs Mining 230", who = "Gloom'rel", zone = "Blackrock Depths, Summoners' Tomb", noway = true,
      todo = "Talk to Gloom'rel (the second dwarf on the right), then drop 2 Star Rubies, 20 Gold Bars and 10 Truesilver Bars into the chalice and talk to him again.", reward = "You learn Smelt Dark Iron" },
  } },
}

-- ===== smelting recipes and camp items =====
-- n = name, bar = what the Mining window calls it, skill = orange, col = orange / yellow / green / grey, spell = spell id when known
local SMELT = {
  { n = "Smelt Copper", bar = "Copper Bar", skill = 1, col = "1 / 25 / 47 / 70", spell = 2657, src = "You get it with Apprentice Mining", mats = "1 Copper Ore", always = true },
  { n = "Smelt Tin", bar = "Tin Bar", skill = 65, col = "65 / 65 / 65 / 75", spell = 3304, src = "Mining trainer (full trainers only)", mats = "1 Tin Ore" },
  { n = "Smelt Bronze", bar = "Bronze Bar", skill = 65, col = "65 / 65 / 90 / 115", spell = 2659, src = "Mining trainer (full trainers only)", mats = "1 Copper Bar and 1 Tin Bar (makes 2)" },
  { n = "Smelt Silver", bar = "Silver Bar", skill = 75, col = "75 / 100 / 112 / 125", spell = 2658, src = "Mining trainer (full trainers only)", mats = "1 Silver Ore" },
  { n = "Smelt Iron", bar = "Iron Bar", skill = 125, col = "125 / 130 / 135 / 140", spell = 3307, src = "Mining trainer (full trainers only)", mats = "1 Iron Ore" },
  { n = "Smelt Gold", bar = "Gold Bar", skill = 155, col = "155 / 170 / 177 / 185", spell = 3308, src = "Mining trainer (full trainers only)", mats = "1 Gold Ore" },
  { n = "Smelt Steel", bar = "Steel Bar", skill = 165, col = "165", spell = 3569, src = "Mining trainer (full trainers only)", mats = "1 Iron Bar and 1 Coal" },
  { n = "Smelt Mithril", bar = "Mithril Bar", skill = 175, col = "175", spell = 10097, src = "Mining trainer (full trainers only)", mats = "1 Mithril Ore" },
  { n = "Smelt Truesilver", bar = "Truesilver Bar", skill = 230, col = "230", spell = 10098, src = "Mining trainer (Artisan)", mats = "1 Truesilver Ore" },
  { n = "Smelt Dark Iron", bar = "Dark Iron Bar", skill = 230, col = "230", spell = 14891, src = "Quest: The Spectral Chalice (Gloom'rel, Blackrock Depths)", mats = "8 Dark Iron Ore. Needs the Black Forge in Blackrock Depths" },
  { n = "Smelt Thorium", bar = "Thorium Bar", skill = 250, col = "250", spell = 16153, src = "Mining trainer (Artisan)", mats = "1 Thorium Ore" },
  { n = "Smelt Azerothium", bar = "Azerothium Bar", skill = 275, col = "275", src = "Mining trainer (Artisan). New in Forever", mats = "2 Pitchblende and 1 Coal" },
  { n = "Smelt Heavy Thorium", bar = "Heavy Thorium Bar", skill = 300, col = "300 / 300 / 307 / 315", src = "Mining trainer (Artisan, per RankedBoost). New in Forever", mats = "Heavy Thorium Ore. Needs a Molten Foundry" },
  { n = "Smelt Elementium", bar = "Elementium Bar", skill = 300, col = "300", src = "Taught in Blackwing Lair: a Priest Mind Controls Master Elemental Shaper Krixix (Classic guides; the Forever page lists no source)", mats = "Elementium Ore, 10 Arcanite Bars, Fiery Core and 3 Elemental Flux" },
}
local CAMP = {
  { n = "Lodestone", bar = "Lodestone", skill = 20, src = "Mining trainer or the Camping 101 quest (Forever)", mats = "1 Rough Stone and 1 Copper Bar. Gives attack power like Blessing of Might and does not stack with it" },
  { n = "Rock Garden", bar = "Rock Garden", skill = 140, src = "Blueprint from Relic Guardian, Excavation Site in the Wetlands (Forever)", mats = "Camp item that grows a common mining node" },
  { n = "Molten Foundry", bar = "Molten Foundry", skill = 300, src = "Blueprint from Ambassador Flamelash, Blackrock Depths (Forever)", mats = "Camp item. Needed to smelt Heavy Thorium" },
}

-- ===== ore veins =====
-- min = skill you need to mine it, col = orange / yellow / green / grey
local VEINS = {
  { n = "Poor Copper Vein", min = 1, col = "1", gives = "Copper Ore, Rough Stone", where = "Every starting zone (new in Forever)" },
  { n = "Copper Vein", min = 1, col = "1 / 25 / 50 / 100", gives = "Copper Ore, Rough Stone. Gems: Malachite, Tigerseye, Shadowgem", where = "Levels 1 to 40. Durotar and The Barrens are good for Horde" },
  { n = "Tin Vein", min = 65, col = "65 / 90 / 115 / 165", gives = "Tin Ore, Coarse Stone, Pyrite", where = "Levels 1 to 40. Hillsbrad Foothills near Tarren Mill and the Wetlands" },
  { n = "Silver Vein", min = 75, col = "75 / 100 / 125 / 175", gives = "Silver Ore, Pyrite. A rare spawn of Tin", where = "Levels 20 to 50" },
  { n = "Iron Deposit", min = 125, col = "125 / 150 / 175 / 225", gives = "Iron Ore, Bauxite", where = "Levels 20 to 50" },
  { n = "Gold Vein", min = 155, col = "155 / 180 / 205 / 255", gives = "Gold Ore. A rare spawn of Iron", where = "Arathi Highlands, Desolace and Thousand Needles" },
  { n = "Mithril Deposit", min = 175, col = "175 / 200 / 225 / 275", gives = "Mithril Ore, Solid Stone, Bauxite", where = "Levels 30 to 60" },
  { n = "Truesilver Deposit", min = 230, col = "230 / 255 / 280 / 330", gives = "Truesilver Ore. A rare spawn of Mithril", where = "Levels 30 to 60" },
  { n = "Dark Iron Deposit", min = 230, col = "230 / 255 / 280 / 330", gives = "Dark Iron Ore", where = "Burning Steppes and Searing Gorge" },
  { n = "Small Thorium Vein", min = 245, col = "245 / 270 / 295 / 345", gives = "Thorium Ore, Dense Stone", where = "Levels 40 to 60. Un'Goro, Blasted Lands, Felwood" },
  { n = "Rich Thorium Vein", min = 275, col = "275 / 300 / 325 / 375", gives = "Thorium Ore, Dense Stone", where = "Levels 40 to 60" },
  { n = "Heavy Thorium Vein", min = 300, col = "300", gives = "Heavy Thorium Ore, Dense Stone", where = "Mount Hyjal (new in Forever)" },
}

-- ===== gear and perks =====
local GEAR = {
  { n = "Mining Pick", v = "Carry one to mine. Sold by the trainers and trade vendors near them." },
  { n = "Find Minerals", v = "Shows veins on your minimap. Turn it on yourself. You can track more than one thing at once in Forever." },
  { n = "Miner's Cape  (+2 Mining)", v = "Rare drop from Miner Johnson in The Deadmines." },
  { n = "Goblin Mining Helmet  (+5 Mining)", v = "Engineering, skill 205 to make. Needs 205 to wear." },
  { n = "Enchant Gloves - Mining  (+2)", v = "Enchanting recipe (skill 145). Drops from elite Dark Iron Dwarves and the Excavation Site in the Wetlands." },
  { n = "Enchant Gloves - Advanced Mining  (+5)", v = "Enchanting recipe (skill 215). Drops from Venture Co. Strip Miners in Stranglethorn Vale." },
  { n = "Smelting Pants", v = "Smelts copper, tin, bronze and silver 25% faster. Drops from Gilnid in The Deadmines." },
  { n = "Rockslicer", v = "Drops from Rhahk'Zor in The Deadmines. 30 uses, mines Copper, Tin, Silver and Iron veins even without Mining." },
  { n = "Apprentice's Mining Pack", v = "A 4-slot mining bag sold by the Junior trainers and some vendors (new in Forever)." },
  { n = "Legacy talents", v = "Working Overtime, Dedicated Study and Bountiful Harvest (20 to 100% more scarce materials from ore)." },
}

-- ===== game state =====
local function completed(id)
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then return try(C_QuestLog.IsQuestFlaggedCompleted, id) and true or false end
  return try(IsQuestFlaggedCompleted, id) and true or false
end
local function inLog(id)
  if C_QuestLog and C_QuestLog.IsOnQuest then return try(C_QuestLog.IsOnQuest, id) and true or false end
  local i = try(GetQuestLogIndexByID, id)
  return (i and i > 0) and true or false
end
local function anyOf(ids, fn)
  for _, id in ipairs(ids) do if fn(id) then return true end end
  return false
end

local function charKey() return tostring(try(UnitName, "player")) .. "-" .. tostring(try(GetRealmName)) end
local function sub(name)
  if type(FatchysClassHelperDB) ~= "table" then return {} end
  FatchysClassHelperDB[name] = FatchysClassHelperDB[name] or {}
  local k = charKey()
  FatchysClassHelperDB[name][k] = FatchysClassHelperDB[name][k] or {}
  return FatchysClassHelperDB[name][k]
end

-- recipes you know: read from the open Mining window and remembered for next time
local seen = {}
local function scan()
  local line = try(GetTradeSkillLine)
  if line and line ~= "Mining" and line ~= "Smelting" then return end
  local names = {}
  local n = tonumber(try(GetNumTradeSkills)) or 0
  for i = 1, n do
    local ok, name, kind = pcall(GetTradeSkillInfo, i)
    if ok and name and kind ~= "header" then names[name] = true end
  end
  if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeInfo then
    local ids = try(C_TradeSkillUI.GetAllRecipeIDs)
    if type(ids) == "table" then
      for _, id in ipairs(ids) do
        local info = try(C_TradeSkillUI.GetRecipeInfo, id)
        if type(info) == "table" and info.learned and info.name then names[info.name] = true end
      end
    end
  end
  local st = sub("mineKnown")
  for name in pairs(names) do seen[name] = true; st[name] = true end
end

-- quests with no id: remember them by name the moment you hand them in
local function noteTurnIn(questId)
  local title
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = try(C_QuestLog.GetTitleForQuestID, questId) end
  if type(title) ~= "string" then return end
  for _, g in ipairs(QUESTS) do
    for _, q in ipairs(g.list) do
      if q.n == title then sub("mineQuests")[title] = true end
    end
  end
end
do
  local ef = CreateFrame("Frame")
  for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "QUEST_TURNED_IN" }) do pcall(ef.RegisterEvent, ef, ev) end
  ef:SetScript("OnEvent", function(_, ev, a) if ev == "QUEST_TURNED_IN" then pcall(noteTurnIn, a) else pcall(scan) end end)
end

function S.recipeKnown(r)
  if r.always and S.has() then return true end
  if seen[r.bar] or seen[r.n] or sub("mineKnown")[r.bar] or sub("mineKnown")[r.n] then return true end
  if spellKnown(r.spell) then return true end
  return false
end

-- true, false, or nil when the addon cannot tell
local function questDone(q)
  if #q.ids > 0 and anyOf(q.ids, completed) then return true end
  if q.recipes then for _, rn in ipairs(q.recipes) do if S.recipeKnown({ n = rn, bar = rn }) then return true end end end
  if sub("mineQuests")[q.n] then return true end
  if #q.ids > 0 then return false end
  return nil
end

-- ===== drawing =====
local root, rows, nRows = nil, {}, 0
local lastParent
local GOLD, MUTED, GREEN, RED, BLUE = "|cffffd100", "|cff8b93a7", "|cff7fe08a", "|cffe05050", "|cff66ccff"

local function insertLink(l)
  if not l then return end
  if ChatFrameUtil and ChatFrameUtil.InsertLink and pcall(ChatFrameUtil.InsertLink, l) then return end
  if ChatEdit_InsertLink then pcall(ChatEdit_InsertLink, l) end
end

local function waypoint(zone, x, y, who)
  local text = string.format("%s %.1f %.1f %s", zone, x, y, who or "")
  local tomtom = SlashCmdList and (SlashCmdList["TOMTOM_WAY"] or SlashCmdList["WAY"])
  if tomtom and pcall(tomtom, text) then
    print("|cff00ff00Fatchy's Gear & Class Helper:|r waypoint set: " .. text)
  else
    print("|cff00ff00Fatchy's Gear & Class Helper:|r go to " .. (who or "") .. " in " .. zone .. " at " .. x .. ", " .. y .. " (install TomTom to get an arrow).")
  end
end

local function row()
  nRows = nRows + 1
  local b = rows[nRows]
  if not b then
    b = CreateFrame("Button", nil, root)
    b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    b.fs:SetJustifyH("LEFT")
    b.fs:SetJustifyV("TOP")
    b.fs:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    b.hl = b:CreateTexture(nil, "BACKGROUND")
    b.hl:SetAllPoints()
    if b.hl.SetColorTexture then b.hl:SetColorTexture(1, 1, 1, 0.07) else b.hl:SetTexture(1, 1, 1, 0.07) end
    b.hl:Hide()
    local function tex(layer, r, g, bl, a)
      local t = b:CreateTexture(nil, layer)
      if t.SetColorTexture then t:SetColorTexture(r, g, bl, a) else t:SetTexture(r, g, bl, a) end
      t:Hide()
      return t
    end
    b.csh = tex("BACKGROUND", 0, 0, 0, 0.45)
    b.cedge = tex("BACKGROUND", 0, 0, 0, 0.92)
    b.cbg = tex("BACKGROUND", 0.058, 0.070, 0.102, 1)
    b.csheen = tex("BACKGROUND", 1, 1, 1, 0.08)
    b.chi = tex("BORDER", 1, 1, 1, 0.22)
    b.clo = tex("BORDER", 0, 0, 0, 0.45)
    b.cacc = tex("BORDER", 0.90, 0.72, 0.25, 1)
    b.cstripe = tex("ARTWORK", 0.90, 0.72, 0.25, 1)
    b.fs2 = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.fs2:SetJustifyH("RIGHT")
    b.fs2:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, -1)
    b:SetScript("OnEnter", function(self)
      if self.act or self.tipfn then self.hl:Show() end
      if self.tipfn then pcall(self.tipfn, self) end
    end)
    b:SetScript("OnLeave", function(self) self.hl:Hide(); if self.tipfn and GameTooltip then pcall(GameTooltip.Hide, GameTooltip) end end)
    b:SetScript("OnClick", function(self)
      if self.act then self.act() end
    end)
    rows[nRows] = b
  end
  b.act = nil
  b.tipfn = nil
  if b.fs2 then b.fs2:SetText("") end
  b.hl:Hide()
  for _, k in ipairs({ "csh", "cedge", "cbg", "csheen", "chi", "clo", "cacc", "cstripe" }) do if b[k] then b[k]:Hide() end end
  return b
end

-- one text line, wrapped to the width; returns the new y
local function put(y, width, text, opts)
  opts = opts or {}
  local indent = opts.indent or 0
  local b = row()
  local w = math.max(60, width - indent - 12)
  b:ClearAllPoints()
  b:SetPoint("TOPLEFT", root, "TOPLEFT", 10 + indent, -y)
  b.fs:SetWidth(opts.right and math.floor(w * 0.56) or w)
  if b.fs.SetWordWrap then b.fs:SetWordWrap(not opts.right) end
  if opts.right then
    b.fs2:SetWidth(math.floor(w * 0.43))
    if b.fs2.SetWordWrap then b.fs2:SetWordWrap(false) end
    b.fs2:SetText(opts.right)
  end
  if opts.small and _G.GameFontHighlightSmall then b.fs:SetFontObject(_G.GameFontHighlightSmall)
  elseif opts.big and _G.GameFontNormalLarge then b.fs:SetFontObject(_G.GameFontNormalLarge)
  elseif _G.GameFontHighlight then b.fs:SetFontObject(_G.GameFontHighlight) end
  b.fs:SetText(text)
  local h = tonumber(try(function() return b.fs:GetStringHeight() end)) or 16
  if h < 14 then h = 14 end
  if opts.right then h = 16 end
  b.fs:ClearAllPoints()
  b.fs:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
  if opts.card and b.cbg then
    h = h + 8
    b.fs:SetPoint("TOPLEFT", b, "TOPLEFT", 6, -4)
    b.fs:SetWidth(w - 12)
    local ac = opts.accent or { 0.90, 0.72, 0.25 }
    local function box(t, l, tp, r, bt)
      t:ClearAllPoints(); t:SetPoint("TOPLEFT", b, "TOPLEFT", l, tp); t:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", r, bt); t:Show()
    end
    box(b.csh, -5, -3, 7, -5)
    box(b.cedge, -6, 2, 6, -2)
    box(b.cbg, -5, 1, 5, -1)
    if b.cbg.SetColorTexture then
      if opts.isOpen then b.cbg:SetColorTexture(0.058, 0.070, 0.102, 1) else b.cbg:SetColorTexture(0.030, 0.036, 0.054, 1) end
    end
    box(b.csheen, -5, 1, 5, -math.floor(h / 2))
    b.chi:ClearAllPoints(); b.chi:SetPoint("TOPLEFT", b, "TOPLEFT", -5, 1); b.chi:SetPoint("TOPRIGHT", b, "TOPRIGHT", 5, 1); b.chi:SetHeight(1); b.chi:Show()
    b.clo:ClearAllPoints(); b.clo:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", -5, -1); b.clo:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 5, -1); b.clo:SetHeight(2); b.clo:Show()
    b.cacc:ClearAllPoints(); b.cacc:SetPoint("TOPLEFT", b, "TOPLEFT", -5, 1); b.cacc:SetPoint("TOPRIGHT", b, "TOPRIGHT", 5, 1); b.cacc:SetHeight(3)
    if b.cacc.SetColorTexture then b.cacc:SetColorTexture(0.90, 0.72, 0.25, 1) end
    if opts.isOpen then b.cacc:Show() else b.cacc:Hide() end
    b.cstripe:ClearAllPoints(); b.cstripe:SetPoint("TOPLEFT", b, "TOPLEFT", -5, 0); b.cstripe:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", -5, 0); b.cstripe:SetWidth(3)
    if b.cstripe.SetColorTexture then b.cstripe:SetColorTexture(ac[1], ac[2], ac[3], 1) end
    b.cstripe:Show()
  end
  b:SetSize(w, h)
  if opts.act then b.act = opts.act end
  if opts.tip then b.tipfn = opts.tip end
  b:Show()
  return y + h + (opts.gap or 2)
end

function S.hide()
  if root then root:Hide() end
end

local function coordText(x, y) return string.format("%.1f, %.1f", x, y) end

local function trainerRows(y, width, list, mark)
  for _, t in ipairs(list) do
    local name, zone, subz, x, yy = t[1], t[2], t[3], t[4], t[5]
    local where = x and ("  (" .. coordText(x, yy) .. ")") or "  (coordinates not confirmed)"
    local line = (mark and (GREEN .. "> |r") or "") .. "|cffffffff" .. name .. "|r  " .. MUTED .. zone .. ", " .. subz .. where .. "|r"
    y = put(y, width, line, { indent = 14, act = x and function() waypoint(zone, x, yy, name) end or nil })
  end
  return y
end

-- the next tier this character can go to, as a line of text
local function nextLine(tier, rank)
  if tier >= 4 then return GREEN .. "You have Artisan Mining, the top tier.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill = nt.need[1]
  local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
  if rank and rank < needSkill then
    return "|cffe6b840Next tier (" .. NAMES[nt.key] .. ") needs Mining " .. needSkill .. " (you have " .. rank .. ").|r", nt.key
  end
  return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(key)
  if openSess[key] ~= nil then return openSess[key] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.mineOpen
  return (type(db) == "table" and db[key]) and true or false
end
local function setTierOpen(key, v)
  openSess[key] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.mineOpen = FatchysClassHelperDB.mineOpen or {}
    FatchysClassHelperDB.mineOpen[key] = v
  end
end

-- a clickable [+]/[-] header; returns the new y and whether it is open
local function fold(y, width, key, label, note, opts)
  local isOpen = tierOpen(key)
  opts = opts or {}
  opts.card = true
  opts.isOpen = isOpen
  opts.act = function() setTierOpen(key, not tierOpen(key)); if lastArgs then S.render(lastArgs[1], lastArgs[2], lastArgs[3]) end end
  y = put(y, width, (isOpen and "|cffffffff[-]|r " or "|cffffffff[+]|r ") .. label .. (note and ("  " .. MUTED .. note .. "|r") or ""), opts)
  return y, isOpen
end

local function smeltTip(self, r, have)
  if not GameTooltip then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(r.n, 1, 0.83, 0.37)
  if have then GameTooltip:AddLine("You know this", 0.5, 0.88, 0.54) else GameTooltip:AddLine("You do not know this yet", 0.88, 0.31, 0.31) end
  if r.skill then GameTooltip:AddLine("Needs Mining skill " .. r.skill, 0.6, 0.65, 0.7) end
  if r.col then GameTooltip:AddLine("Skill-up colors (orange / yellow / green / grey): " .. r.col, 0.6, 0.65, 0.7, true) end
  if r.mats then GameTooltip:AddLine("Uses: " .. r.mats, 0.85, 0.85, 0.9, true) end
  GameTooltip:AddLine("Where: " .. r.src, 0.6, 0.65, 0.7, true)
  GameTooltip:Show()
end

local function veinTip(self, v, canMine)
  if not GameTooltip then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(v.n, 1, 0.83, 0.37)
  if canMine == true then GameTooltip:AddLine("Your skill can mine this", 0.5, 0.88, 0.54) elseif canMine == false then GameTooltip:AddLine("Your skill is too low to mine this yet", 0.88, 0.31, 0.31) end
  GameTooltip:AddLine("Needs Mining skill " .. v.min, 0.6, 0.65, 0.7)
  GameTooltip:AddLine("Skill-up colors (orange / yellow / green / grey): " .. v.col, 0.6, 0.65, 0.7, true)
  GameTooltip:AddLine("Gives: " .. v.gives, 0.85, 0.85, 0.9, true)
  GameTooltip:AddLine("Where: " .. v.where, 0.6, 0.65, 0.7, true)
  GameTooltip:Show()
end

function S.render(parent, width, setHeight)
  width = tonumber(width) or 800
  lastArgs = { parent, width, setHeight }
  if not root or lastParent ~= parent then
    if root then root:Hide() end
    root = CreateFrame("Frame", nil, parent)
    root:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    root:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    rows, nRows = {}, 0
    lastParent = parent
  end
  root:SetHeight(10)
  root:Show()
  for _, r in ipairs(rows) do r:Hide() end
  nRows = 0

  local tier, rank, maxRank = S.info()
  local y = 8
  y = put(y, width, GOLD .. "MINING|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Mining on this character.|r")
  else
    local tname = ({ "Apprentice", "Journeyman", "Expert", "Artisan" })[tier]
    local sk = rank and (rank .. " / " .. (maxRank or TIER_CAP[tier])) or ("up to " .. TIER_CAP[tier])
    y = put(y, width, "Your skill: |cffffffff" .. sk .. "|r   " .. MUTED .. "(" .. tname .. ")|r", { gap = 2 })
    local txt, nextKey = nextLine(tier, rank)
    y = put(y, width, txt, { gap = 6 })
    y = put(y, width, MUTED .. "Click any line with a place on it to set a waypoint (needs the TomTom addon, otherwise it prints where to go).|r", { small = true, gap = 8 })

    local open1
    y, open1 = fold(y + 4, width, "sec:trainers", GOLD .. "TRAINERS|r", nil, { big = true, gap = 8 })
    if open1 then
      y = put(y, width, MUTED .. "Learn each tier in turn. The green > marks where your next tier is taught. Mining needs no level in Forever.|r", { small = true, gap = 6 })
      for _, t in ipairs(TIERS) do
        local isNext = (t.key == nextKey)
        local o
        y, o = fold(y + 2, width, "tr:" .. t.title, (isNext and (GREEN .. "> ") or "|cffe6b840") .. t.title .. "|r", nil, { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
        if o then
          y = put(y, width, MUTED .. t.info .. "|r", { indent = 14, small = true, gap = 2 })
          y = trainerRows(y, width, t.list, isNext)
        end
      end
    end

    local open2
    y, open2 = fold(y + 12, width, "sec:quests", GOLD .. "QUESTS|r", nil, { big = true, gap = 8 })
    if open2 then
      y = put(y, width, MUTED .. "Quests a Horde can do. |r" .. GREEN .. "Green|r" .. MUTED .. " is done, |r" .. RED .. "red|r" .. MUTED .. " is not done. Grey means the addon cannot tell if you did it before; it notes it the moment you hand it in from now on.|r", { small = true, gap = 6 })
      for _, g in ipairs(QUESTS) do
        local gDone, gKnown = 0, 0
        for _, q in ipairs(g.list) do
          local d = questDone(q)
          if d ~= nil then gKnown = gKnown + 1 end
          if d then gDone = gDone + 1 end
        end
        local o
        y, o = fold(y + 4, width, "qg:" .. g.title, "|cffe6b840" .. g.title .. "|r", gDone .. " of " .. #g.list .. " done", { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
        if o and g.note then y = put(y, width, MUTED .. g.note .. "|r", { indent = 14, small = true, gap = 4 }) end
        for _, q in ipairs(o and g.list or {}) do
          local done = questDone(q)
          local tag = ""
          if not done and #q.ids > 0 and anyOf(q.ids, inLog) then tag = BLUE .. "[in log]  |r" end
          local col = (done == true and GREEN) or (done == false and RED) or "|cff9aa1b3"
          local when = q.lvltext or ("level " .. q.lvl)
          local where = "Start: " .. q.who .. ", " .. q.zone .. (q.x and (" (" .. coordText(q.x, q.y) .. ")") or "")
          local head = tag .. col .. q.n .. "|r  " .. MUTED .. when .. "|r"
          local act = (q.x and not q.noway) and function() waypoint(q.zone, q.x, q.y, q.who) end or nil
          y = put(y, width, head, { indent = 14, act = act, gap = 0 })
          y = put(y, width, MUTED .. where .. "|r", { indent = 28, small = true, act = act, gap = 0 })
          y = put(y, width, MUTED .. q.todo .. (q.reward and ("  Reward: " .. q.reward .. ".") or "") .. "|r", { indent = 28, small = true, gap = 4 })
        end
      end
    end

    local open3
    y, open3 = fold(y + 12, width, "sec:smelt", GOLD .. "SMELTING AND CAMP RECIPES|r", nil, { big = true, gap = 8 })
    if open3 then
      local anyScan = next(seen) ~= nil or next(sub("mineKnown")) ~= nil
      local OK_ICON, NO_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t", "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"
      y = put(y, width, OK_ICON .. MUTED .. " you know it   |r" .. NO_ICON .. MUTED .. " you do not.  The number is the Mining skill it needs and the right side says where you get it. Hover one for what it uses." .. (anyScan and "" or "  Open your Mining window once so the addon can read which ones you know.") .. "|r", { small = true, gap = 6 })
      for gi, grp in ipairs({ { "Smelting bars", SMELT }, { "Camp items (new in Forever)", CAMP } }) do
        local known = 0
        for _, r in ipairs(grp[2]) do if S.recipeKnown(r) then known = known + 1 end end
        local o
        y, o = fold(y + 6, width, "sm:" .. grp[1], "|cffe6b840" .. grp[1] .. "|r", known .. " of " .. #grp[2] .. " known", { indent = 4, gap = 5 })
        for _, r in ipairs(o and grp[2] or {}) do
          local have = S.recipeKnown(r)
          local srcCol = r.src:find("^Source not") and "|cff6b7080" or MUTED
          y = put(y, width, (have and OK_ICON or NO_ICON) .. " |cffffd45e" .. r.n .. "|r  " .. MUTED .. r.skill .. "|r", {
            indent = 14, gap = 0, right = srcCol .. r.src .. "|r",
            tip = function(self) smeltTip(self, r, have) end })
        end
      end
    end

    local open4
    y, open4 = fold(y + 12, width, "sec:veins", GOLD .. "ORE VEINS|r", nil, { big = true, gap = 8 })
    if open4 then
      y = put(y, width, GREEN .. "Green|r" .. MUTED .. " is a vein your skill can mine now, |r" .. RED .. "red|r" .. MUTED .. " needs more skill. The number is the Mining skill needed. Hover a vein for its skill-up colors and what it gives. The sources disagree a little on the higher skill-up colors, but agree on the skill needed to mine.|r", { small = true, gap = 6 })
      for _, v in ipairs(VEINS) do
        local can = rank and (rank >= v.min) or nil
        local col = (can == true and GREEN) or (can == false and RED) or "|cffffd45e"
        y = put(y, width, col .. v.n .. "|r  " .. MUTED .. v.min .. "|r", {
          indent = 14, gap = 0, right = MUTED .. v.where .. "|r",
          tip = function(self) veinTip(self, v, can) end })
      end
    end

    local open5
    y, open5 = fold(y + 12, width, "sec:gear", GOLD .. "MINING GEAR AND PERKS|r", nil, { big = true, gap = 8 })
    if open5 then
      for _, g in ipairs(GEAR) do
        y = put(y, width, "|cffffd45e" .. g.n .. "|r  " .. MUTED .. g.v .. "|r", { indent = 14, small = true, gap = 3 })
      end
    end
    y = put(y + 6, width, MUTED .. "Sources: Method.gg, Icy Veins, RankedBoost, Warcraft Wiki and Warcraft Tavern (Forever pages) and wow-professions.com. Some smelting sources and coordinates are not confirmed yet and are marked that way.|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
