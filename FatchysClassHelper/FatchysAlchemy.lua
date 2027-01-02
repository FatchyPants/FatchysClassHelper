-- FatchysAlchemy.lua : the Alchemy tab, shared by every class.
-- It shows only for a character that has Alchemy. Sources: Warcraft Wiki (Forever alchemy recipes) and Wowhead Forever.
-- Anything a source did not say is marked "not confirmed".

local S = {}
FatchysAlch = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

local TIER_SPELLS = { 2259, 3101, 3464, 11611 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if not id then return false end
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Alchemy
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Alchemy" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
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

local function join(a, b)
  local t = {}
  for _, v in ipairs(a) do t[#t + 1] = v end
  for _, v in ipairs(b) do t[#t + 1] = v end
  return t
end

-- ===== trainers =====
-- need = { skill, level } to train that tier; a trainer with no coordinates shows "(coordinates not confirmed)"
local TIERS = {
  { key = "app", title = "Apprentice  (skill 1 to 75)", need = { 0, 0 }, info = "No skill needed.",
    list = {
      { "Carolai Anise", "Tirisfal Glades", "Brill", 59.4, 52.2 },
      { "Miao'zan", "Durotar", "Sen'jin Village", 55.4, 74.0 },
      { "Kray", "Thunder Bluff", "Thunder Bluff", 47.0, 34.6 },
      { "Whuut", "Orgrimmar", "The Drag", 56.0, 33.8 },
      { "Doctor Martin Felben", "Undercity", "The Apothecarium", 46.6, 74.6 },
      { "Nyassa Swiftdraught", "Zephras Isle", "Shen'dar Village (both factions)", 43.6, 43.6 },
      { "Valiena Swiftgale", "Zephras Isle", "Valanaar (both factions)", 59.2, 76.2 },
    } },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 10 }, info = "Needs Alchemy 50 and level 10 (Wowhead's leveling guide).",
    list = {
      { "Bena Winterhoof", "Thunder Bluff", "Thunder Bluff", 47.0, 33.0 },
      { "Yelmak", "Orgrimmar", "The Drag", 56.6, 33.2 },
      { "Doctor Marsh", "Undercity", "The Apothecarium", 51.6, 75.6 },
      { "Serge Hinott", "Hillsbrad Foothills", "Tarren Mill", 61.6, 19.2 },
      { "Jaxin Chong", "Stranglethorn Vale", "Booty Bay (both factions)", 28.0, 78.0 },
    } },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 125, 20 }, info = "Needs Alchemy 125 and level 20. Confirmed by Wowhead's rank table and its Alchemy leveling guide. Only Doctor Herbert Halsey is listed for Horde.",
    list = {
      { "Doctor Herbert Halsey", "Undercity", "The Apothecarium", 48.2, 72.2 },
    } },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 200, 35 }, info = "Needs Alchemy 200 and level 35 (Wowhead rank table).",
    list = {
      { "Rogvar", "Swamp of Sorrows", "Stonard", 48.4, 55.6 },
      { "Master Mycologist Shurome", "Emerald Sanctuary", "Both factions", 51.4, 82.0 },
    } },
}
local SPECS = {
  { title = "Recipe vendors", info = "Recipes sold for Merchant's Favor. Each one shows its price under All Alchemy Recipes.",
    list = {
      { "Nina Surefire", "Redridge Mountains", "Azeroth Commerce Authority. Zone and coordinates taken from the wiki; coordinates not confirmed." },
      { "Apothecary Durelle", "Durotar", "Durotar Supply and Logistics. Coordinates not confirmed." },
      { "Dala Fairmaw", "Mount Hyjal", "Sells Recipe: Alchemist's Stone (Alchemy 275).", 21.0, 78.6 },
    } },
}

-- ===== quests (Horde can do these) =====
-- ids = quest ids that count as the same quest; a quest with no ids is noted by name the moment you hand it in
local QUESTS = {
  { title = "Alchemy recipe quests  (Forever)", note = "Quest names and givers are only known for the first one. The rest are listed in the recipe list as Quest (name not confirmed).", list = {
    { ids = {  }, recipes = { "Greater Spellblasting Potion" }, n = "A New Need for Shadow Protection", lvl = 35, who = "Giver not confirmed", zone = "Desolace", noway = true, todo = "Wowhead's wiki says the recipe comes from this quest (or can be bought).", reward = "Recipe: Greater Spellblasting Potion" },
  } },
}

-- ===== every Alchemy recipes (skill 1 to 300) =====
-- one per line: name (what the crafting window calls it) | skill | where you get it
local RECIPE_DATA = [==[
Minor Arcane Elixir|1|You learn it automatically
Elixir of Minor Force|1|You learn it automatically
Elixir of Minor Defense|1|You learn it automatically
Elixir of Minor Spirit|15|Drop (world or dungeon)
Elixir of Minor Strength|15|Trainer
Minor Troll's Blood Elixir|15|Trainer
Mana Well|20|Trainer
Minor Mageblood Elixir|25|Drop (world or dungeon)
Minor Mana Potion|25|Trainer
Minor Mender's Potion|30|Drop (world or dungeon)
Minor Spellblasting Potion|35|Drop (world or dungeon)
Minor Frenzy Potion|40|Drop (world or dungeon)
Cerulean Dye|40|Trainer
Sulfuric Acid|40|Trainer
Minor Rejuvenation Potion|40|Trainer
Minor Cleric's Elixir|45|Drop (world or dungeon)
Minor Discolored Healing Potion|50|Quest reward (Wowhead lists quests; My First Real Potion in Westfall is an Alliance one)
Elixir of Minor Fortitude|50|Trainer
Elixir of Minor Agility|50|Drop (world or dungeon)
Swiftness Potion|60|Drop (world or dungeon)
Rage Potion|60|Vendor
Elixir of Lesser Spirit|65|Vendor: Nina Surefire or Apothecary Durelle, 45 Merchant's Favor
Lesser Mageblood Elixir|75|Vendor: Nina Surefire or Apothecary Durelle, 45 Merchant's Favor
Blackmouth Oil|80|Trainer
Lesser Mender's Potion|80|Drop (world or dungeon)
Lesser Discolored Healing Potion|85|Special trainer (which one is not confirmed)
Lesser Spellblasting Potion|85|Drop (world or dungeon)
Elixir of Coalesced Regret|90|Vendor
Lesser Frenzy Potion|90|Drop (world or dungeon)
Elixir of Wisdom|90|Trainer
Elixir of Giant Growth|90|Drop (world or dungeon)
Draught of Water Breathing|90|Trainer
Lesser Cleric's Elixir|95|Vendor: Nina Surefire or Apothecary Durelle, 45 Merchant's Favor
Elixir of Lesser Intellect|95|Vendor: Nina Surefire or Apothecary Durelle, 45 Merchant's Favor
Swim Speed Potion|100|Trainer
Holy Protection Potion|100|Vendor
Minor Magic Resistance Potion|110|Drop (world or dungeon)
Elixir of Spirit|115|Drop (world or dungeon)
Lesser Arcane Elixir (Forever)|120|Vendor: Nina Surefire or Apothecary Durelle, 45 Merchant's Favor
Magenta Dye|120|Trainer
Lesser Mana Potion|120|Trainer
Potion of Poison Cleansing|120|Drop (world or dungeon)
Lesser Troll's Blood Elixir|125|Trainer
Mender's Potion|130|Vendor: Nina Surefire or Apothecary Durelle, 45 Merchant's Favor
Fire Oil|130|Trainer
Elixir of Lesser Defense|130|Trainer
Discolored Healing Potion|135|Special trainer (which one is not confirmed)
Spellblasting Potion|135|Vendor: Nina Surefire or Apothecary Durelle, 45 Merchant's Favor
Elixir of Intellect|135|Drop (world or dungeon)
Shadow Protection Potion|135|Vendor
Fermenter|140|Drop: Rath'mael, Ruins of Lordaeron
Frenzy Potion|140|Vendor: Nina Surefire or Apothecary Durelle, 45 Merchant's Favor
Elixir of Fire Power|140|Trainer
Elixir of Lesser Agility|140|Drop (world or dungeon)
Cleric's Elixir|145|Drop (world or dungeon)
Elixir of Strength|150|Drop (world or dungeon)
Elixir of Fortitude (Forever)|150|Drop (world or dungeon)
Free Action Potion|150|Vendor
Elixir of Ogre's Strength|150|Drop (world or dungeon)
Mana Potion|160|Trainer
Elixir of Greater Spirit|165|Vendor (Friendly): Nina Surefire or Apothecary Durelle, 120 Merchant's Favor
Lesser Invisibility Potion|165|Trainer
Shadow Oil|165|Vendor
Fire Protection Potion|165|Vendor
Elixir of Lesser Fortitude|165|Trainer
Greater Discolored Healing Potion|175|Special trainer (which one is not confirmed)
Greater Mageblood Elixir|175|Vendor (Friendly): Nina Surefire or Apothecary Durelle, 120 Merchant's Favor
Great Rage Potion|175|Vendor
Greater Mender's Potion|180|Trainer
Troll's Blood Elixir|180|Drop (world or dungeon)
Greater Spellblasting Potion|185|Quest: A New Need for Shadow Protection (Desolace), or vendor (Honored Magram or Exalted Gelkis)
Elixir of Agility|185|Trainer
Greater Frenzy Potion|190|Quest or vendor in Desolace (Honored Magram or Exalted Gelkis)
Frost Protection Potion|190|Vendor
Lesser Arcane Elixir|190|Vendor
Nature Protection Potion|190|Vendor
Elixir of Frost Power|190|Drop (world or dungeon)
Potion of Predatory Senses|195|Drop: Nether Sorceress (1.09%)
Greater Cleric's Elixir|195|Vendor (Friendly): Nina Surefire or Apothecary Durelle, 120 Merchant's Favor
Elixir of Defense|195|Trainer
Draught of Detect Lesser Invisibility|195|Drop (world or dungeon)
Insulating Gniodine|200|Vendor
Elixir of Greater Fortitude|200|Vendor (Friendly): Nina Surefire or Apothecary Durelle, 120 Merchant's Favor
Frost Oil|200|Vendor
Catseye Draught|200|Trainer
Revealing Draught|205|Source not confirmed
Oil of Immolation|205|Trainer
Greater Mana Potion|205|Trainer
Goblin Rocket Fuel|210|Made from another item (not confirmed)
Magic Resistance Potion|210|Drop (world or dungeon)
Viridian Dye|215|Trainer
Draught of Greater Water Breathing|215|Trainer
Lesser Stoneshield Potion|215|Quest reward: Liquid Stone (the chain starts with Coolant Heads Prevail)
Restorative Potion|225|Source not listed on Wowhead (potion is crafted, dropped or a quest reward)
Mildly Irradiated Rejuvenation Potion|225|Vendor
Wildvine Potion|225|Drop (world or dungeon)
Philosopher's Stone|225|Vendor
Transmute: Iron to Gold|225|Vendor
Transmute: Mithril to Truesilver|225|Vendor
Superior Discolored Healing Potion|230|Special trainer (which one is not confirmed)
Superior Mender's Potion|230|Drop: Vilebranch Witch Doctor (0.91%)
Draught of Detect Undead|230|Trainer
Dreamless Sleep Potion|230|Trainer
Superior Spellblasting Potion|235|Drop: Spitelash Screamer, Azshara (0.95%)
Arcane Elixir|235|Trainer
Invisibility Potion|235|Drop (world or dungeon)
Elixir of Greater Intellect|235|Trainer
Superior Frenzy Potion|240|Drop: Northspring Roguefeather (1.15%)
Gift of Arthas|240|Drop (world or dungeon)
Draught of Dream Vision|240|Drop (world or dungeon)
Elixir of Greater Agility|240|Trainer
Dragonfire Potion|245|Vendor (Friendly): Nina Surefire or Apothecary Durelle, 120 Merchant's Favor
Ghost Dye|245|Vendor
Elixir of Greater Strength|245|Drop (world or dungeon)
Jar of Nightmarish Mojo|250|Source not confirmed
Flask of Restless Dreams|250|Source not listed on Wowhead (Season of Discovery flask)
Flask of Everlasting Nightmares|250|Source not listed on Wowhead (Season of Discovery flask)
Stonescale Oil|250|Trainer
Elixir of the Phalanx|250|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Distilled Firewater|250|Quest: Running Firewater (Azshara), or vendor in Felwood
Elixir of Shadow Power|250|Vendor
Elixir of Holy Power|250|Drop (world or dungeon)
Elixir of Demonslaying|250|Vendor
Draught of Detect Demon|250|Trainer
Limited Invulnerability Potion|250|Drop (world or dungeon)
Major Discolored Healing Potion|250|Special trainer (which one is not confirmed)
Mighty Rage Potion|255|Drop (world or dungeon)
Superior Mana Potion|260|Vendor
Caustic Smog Potion|265|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Elixir of Greater Defense|265|Vendor
Elixir of the Sages|270|Vendor
Transmute: Legionite|275|Drop: Mazzogore or Felguard Sentinel (Mount Hyjal)
Transmute: Arcanite|275|Vendor
Transmute: Undeath to Water|275|Drop (world or dungeon)
Transmute: Earth to Water|275|Vendor
Transmute: Air to Fire|275|Vendor
Transmute: Water to Undeath|275|Drop (world or dungeon)
Transmute: Earth to Life|275|Drop (world or dungeon)
Transmute: Water to Air|275|Vendor
Transmute: Fire to Earth|275|Vendor
Transmute: Life to Earth|275|Drop (world or dungeon)
Potion of Venomous Blood|275|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Elixir of the Whale|275|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Elixir of Sages|275|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Elixir of Ferocity|275|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Elixir of Cunning|275|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Mageblood Elixir|275|Vendor
Greater Dreamless Sleep Potion|275|Vendor
Elixir of Brute Force|275|Drop (world or dungeon)
Elixir of the Owl|280|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Potion of Elemental Purging|280|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Potion of Beast Slaying|280|Vendor: Undercity and Stormwind City
Major Mender's Potion|280|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Elixir of the Mongoose|280|Drop (world or dungeon)
Greater Stoneshield Potion|280|Drop (world or dungeon)
Major Spellblasting Potion|285|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Elixir of Wicked Regeneration|285|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Elixir of Nature Power|285|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Greater Arcane Elixir|285|Drop (world or dungeon)
Living Action Potion|285|Vendor
Purification Potion|285|Drop (world or dungeon)
Major Frenzy Potion|290|Vendor (Honored): Nina Surefire or Apothecary Durelle, 180 Merchant's Favor
Greater Fire Protection Potion|290|Drop (world or dungeon)
Major Troll's Blood Elixir|290|Vendor
Greater Shadow Protection Potion|290|Drop (world or dungeon)
Greater Frost Protection Potion|290|Drop (world or dungeon)
Greater Nature Protection Potion|290|Drop (world or dungeon)
Greater Arcane Protection Potion|290|Drop (world or dungeon)
Major Mana Potion|295|Drop (world or dungeon)
Alchemy Laboratory|300|Blueprint drop (mob not confirmed)
Transmute: Elemental Fire|300|Vendor
Elixir of the Grizzly|300|Vendor (Honored): Nina Surefire or Apothecary Durelle, 240 Merchant's Favor
Major Rejuvenation Potion|300|Drop (world or dungeon)
Alchemist's Stone|300|Vendor: Dala Fairmaw, Mount Hyjal (21.0, 78.6)
]==]

local RECIPE_TIERS = {
  { title = "Apprentice recipes (skill 1 to 75)" }, { title = "Journeyman recipes (skill 76 to 150)" },
  { title = "Expert recipes (skill 151 to 225)" }, { title = "Artisan recipes (skill 226 to 300)" },
}
local RECIPES = { {}, {}, {}, {} }
do
  for line in RECIPE_DATA:gmatch("[^\n]+") do
    local name, skill, src = line:match("^(.-)|(%d+)|(.-)$")
    if name then
      skill = tonumber(skill)
      local t = (skill <= 75 and 1) or (skill <= 150 and 2) or (skill <= 225 and 3) or 4
      local list = RECIPES[t]
      list[#list + 1] = { name = name, skill = skill, src = src }
    end
  end
  for _, list in ipairs(RECIPES) do
    table.sort(list, function(a, b) if a.skill ~= b.skill then return a.skill < b.skill end return a.name < b.name end)
  end
end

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

-- recipes you know: read from the open Alchemy window and remembered for next time
local seen = {}
local function scan()
  local line = try(GetTradeSkillLine)
  if line and line ~= "Alchemy" then return end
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
  local st = sub("alchKnown")
  for name in pairs(names) do seen[name] = true; st[name] = true end
end

local function noteTurnIn(questId)
  local title
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = try(C_QuestLog.GetTitleForQuestID, questId) end
  if type(title) ~= "string" then return end
  for _, g in ipairs(QUESTS) do
    for _, q in ipairs(g.list) do
      if q.n == title then sub("alchQuests")[title] = true end
    end
  end
end
do
  local ef = CreateFrame("Frame")
  for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "QUEST_TURNED_IN" }) do pcall(ef.RegisterEvent, ef, ev) end
  ef:SetScript("OnEvent", function(_, ev, a) if ev == "QUEST_TURNED_IN" then pcall(noteTurnIn, a) else pcall(scan) end end)
end

function S.recipeKnown(r)
  if seen[r.name] or sub("alchKnown")[r.name] then return true end
  return false
end

-- true, false, or nil when the addon cannot tell
local function questDone(q)
  if #q.ids > 0 and anyOf(q.ids, completed) then return true end
  if q.recipes then for _, rn in ipairs(q.recipes) do if S.recipeKnown({ name = rn }) then return true end end end
  if sub("alchQuests")[q.n] then return true end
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
  if tier >= 4 then return GREEN .. "You have Artisan Alchemy, the top tier.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill = nt.need[1]
  local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
  if rank and rank < needSkill then
    return "|cffe6b840Next tier (" .. NAMES[nt.key] .. ") needs Alchemy " .. needSkill .. " (you have " .. rank .. ").|r", nt.key
  end
  return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(key)
  if openSess[key] ~= nil then return openSess[key] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.alchOpen
  return (type(db) == "table" and db[key]) and true or false
end
local function setTierOpen(key, v)
  openSess[key] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.alchOpen = FatchysClassHelperDB.alchOpen or {}
    FatchysClassHelperDB.alchOpen[key] = v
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


local function recipeTip(self, r, have)
  if not GameTooltip then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(r.name, 1, 0.83, 0.37)
  if have then GameTooltip:AddLine("You know this recipe", 0.5, 0.88, 0.54) else GameTooltip:AddLine("You do not know this recipe yet", 0.88, 0.31, 0.31) end
  GameTooltip:AddLine("Alchemy skill " .. r.skill, 0.6, 0.65, 0.7)
  GameTooltip:AddLine("Where: " .. r.src, 0.6, 0.65, 0.7, true)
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
  local level = tonumber(try(UnitLevel, "player")) or 0
  local y = 8
  y = put(y, width, GOLD .. "ALCHEMY|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Alchemy on this character.|r")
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
      y = put(y, width, MUTED .. "Learn each tier in turn. The green > marks where your next tier is taught. Level needs are in each tier.|r", { small = true, gap = 6 })
      for _, t in ipairs(TIERS) do
        local isNext = (t.key == nextKey)
        local o
        y, o = fold(y + 2, width, "tr:" .. t.title, (isNext and (GREEN .. "> ") or "|cffe6b840") .. t.title .. "|r", nil, { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
        if o then
          local why = ""
          if isNext and level > 0 and t.need[2] > level then why = " " .. RED .. "(you are level " .. level .. ")|r" end
          y = put(y, width, MUTED .. t.info .. "|r" .. why, { indent = 14, small = true, gap = 2 })
          y = trainerRows(y, width, t.list, isNext)
        end
      end
      for _, t in ipairs(SPECS) do
        local o
        y, o = fold(y + 4, width, "tr:" .. t.title, "|cffe6b840" .. t.title .. "|r", nil, { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
        if o then
          y = put(y, width, MUTED .. t.info .. "|r", { indent = 14, small = true, gap = 2 })
          y = trainerRows(y, width, t.list, false)
        end
      end
    end

    local open2
    y, open2 = fold(y + 12, width, "sec:quests", GOLD .. "QUESTS|r", nil, { big = true, gap = 8 })
    if open2 then
      y = put(y, width, MUTED .. "Quests a Horde can do. |r" .. GREEN .. "Green|r" .. MUTED .. " is done, |r" .. RED .. "red|r" .. MUTED .. " is not done. Grey means the addon cannot tell if you did it before; it notes it the moment you hand it in from now on.|r", { small = true, gap = 6 })
      for _, g in ipairs(QUESTS) do
        local gDone = 0
        for _, q in ipairs(g.list) do if questDone(q) then gDone = gDone + 1 end end
        local o
        y, o = fold(y + 4, width, "qg:" .. g.title, "|cffe6b840" .. g.title .. "|r", gDone .. " of " .. #g.list .. " done", { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
        if o and g.note then y = put(y, width, MUTED .. g.note .. "|r", { indent = 14, small = true, gap = 4 }) end
        for _, q in ipairs(o and g.list or {}) do
          local done = questDone(q)
          local tag = ""
          if not done and #q.ids > 0 and anyOf(q.ids, inLog) then tag = BLUE .. "[in log]  |r" end
          local col = (done == true and GREEN) or (done == false and RED) or "|cff9aa1b3"
          local extra = ""
          if done ~= true and q.lvl and level > 0 and level < q.lvl then extra = "  " .. RED .. "(you are level " .. level .. ")|r" end
          local when = q.lvltext or ("level " .. q.lvl)
          local where = "Start: " .. q.who .. ", " .. q.zone .. (q.x and (" (" .. coordText(q.x, q.y) .. ")") or "")
          local head = tag .. col .. q.n .. "|r  " .. MUTED .. when .. "|r" .. extra
          local act = (q.x and not q.noway) and function() waypoint(q.zone, q.x, q.y, q.who) end or nil
          y = put(y, width, head, { indent = 14, act = act, gap = 0 })
          y = put(y, width, MUTED .. where .. "|r", { indent = 28, small = true, act = act, gap = 0 })
          y = put(y, width, MUTED .. q.todo .. (q.reward and ("  Reward: " .. q.reward .. ".") or "") .. "|r", { indent = 28, small = true, gap = 4 })
        end
      end
    end

    local open3
    y, open3 = fold(y + 12, width, "sec:recipes", GOLD .. "ALL ALCHEMY RECIPES|r", nil, { big = true, gap = 8 })
    if open3 then
      local anyScan = next(seen) ~= nil or next(sub("alchKnown")) ~= nil
      local OK_ICON, NO_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t", "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"
      y = put(y, width, OK_ICON .. MUTED .. " you know it   |r" .. NO_ICON .. MUTED .. " you do not.  The number is the skill the lists give (older recipes: where skill-ups start; new Forever recipes: the skill they need). The right side says where you get it. Click a skill group to open or close it. Hover a recipe for more." .. (anyScan and "" or "  Open your Alchemy window once so the addon can read which ones you know.") .. "|r", { small = true, gap = 6 })
      for ti, list in ipairs(RECIPES) do
        local known = 0
        for _, r in ipairs(list) do if S.recipeKnown(r) then known = known + 1 end end
        local isOpen = tierOpen("rt" .. ti)
        y = put(y + 6, width, (isOpen and "|cffffffff[-]|r " or "|cffffffff[+]|r ") .. "|cffe6b840" .. RECIPE_TIERS[ti].title .. "|r  " .. MUTED .. known .. " of " .. #list .. " known|r", {
          indent = 4, gap = 5, card = true, isOpen = isOpen,
          act = function() setTierOpen("rt" .. ti, not tierOpen("rt" .. ti)); if lastArgs then S.render(lastArgs[1], lastArgs[2], lastArgs[3]) end end })
        for _, r in ipairs(isOpen and list or {}) do
          local have = S.recipeKnown(r)
          local srcCol = r.src:find("^Source not") and "|cff6b7080" or (r.src:find("^Quest") and "|cffe6b840") or MUTED
          y = put(y, width, (have and OK_ICON or NO_ICON) .. " |cffffd45e" .. r.name .. "|r  " .. MUTED .. r.skill .. "|r", {
            indent = 14, gap = 0, right = srcCol .. r.src .. "|r",
            tip = function(self) recipeTip(self, r, have) end })
        end
      end
    end
    y = put(y + 6, width, MUTED .. "Sources: Warcraft Wiki (Forever alchemy recipes) for the list and Wowhead Forever (alchemy overview and item pages) for trainers and vendors. Many drop sources do not name the mob; those say Drop (world or dungeon).|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
