-- FatchysCooking.lua : the Cooking tab, shared by every class.
-- It shows only for a character that has Cooking. Sources: Warcraft Wiki (Forever cooking recipes) and Wowhead Forever.
-- Anything a source did not say is marked "not confirmed".

local S = {}
FatchysCook = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

local TIER_SPELLS = { 2550, 3102, 3413, 18260 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if not id then return false end
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Cooking
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Cooking" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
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
  { key = "app", title = "Apprentice  (skill 1 to 75)", need = { 0, 0 }, info = "All the trainers teach Apprentice and Journeyman (1 to 150). Cooking is a secondary profession, so it does not use a profession slot.",
    list = {
      { "Aska Mistrunner", "Thunder Bluff", "Center of Thunder Bluff", 51.0, 52.8 },
      { "Eunice Burch", "Undercity", "Center of the Undercity", 62.6, 44.6 },
      { "William Pickman", "Tirisfal Glades", "Brill", 61.8, 51.6 },
      { "Mudduk", "Stranglethorn Vale", "Grom'gol Base Camp", 31.4, 28.0 },
      { "Pyall Silentstride", "Mulgore", "Bloodhoof Village", 45.0, 61.6 },
      { "Slagg", "Arathi Highlands", "Hammerfall", 74.0, 33.8 },
      { "Zamja", "Orgrimmar", "The Drag", 57.6, 53.6 },
      { "Gorg", "Riverglades", "Rog'mar", 58.6, 44.6 },
      { "Ortak Lomgok", "Mount Hyjal", "Elderwild", 13.0, 52.8 },
      { "Zerril Softbreeze", "Zephras Isle", "Shen'dar Village (both factions)", 43.8, 43.8 },
      { "Nyalah Brightfire", "Zephras Isle", "Valanaar (both factions)", 60.6, 72.6 },
    } },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 0 }, info = "Taught by the same trainers. Needs skill 50 and level 10 (Wowhead's profession rank table).",
    list = {
      { "Aska Mistrunner", "Thunder Bluff", "Center of Thunder Bluff", 51.0, 52.8 },
      { "Eunice Burch", "Undercity", "Center of the Undercity", 62.6, 44.6 },
      { "William Pickman", "Tirisfal Glades", "Brill", 61.8, 51.6 },
      { "Mudduk", "Stranglethorn Vale", "Grom'gol Base Camp", 31.4, 28.0 },
      { "Pyall Silentstride", "Mulgore", "Bloodhoof Village", 45.0, 61.6 },
      { "Slagg", "Arathi Highlands", "Hammerfall", 74.0, 33.8 },
      { "Zamja", "Orgrimmar", "The Drag", 57.6, 53.6 },
      { "Gorg", "Riverglades", "Rog'mar", 58.6, 44.6 },
      { "Ortak Lomgok", "Mount Hyjal", "Elderwild", 13.0, 52.8 },
      { "Zerril Softbreeze", "Zephras Isle", "Shen'dar Village (both factions)", 43.8, 43.8 },
      { "Nyalah Brightfire", "Zephras Isle", "Valanaar (both factions)", 60.6, 72.6 },
    } },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 150, 0 }, info = "Learned from the book Expert Cookbook (item 16072). The skill needed to read it is not confirmed; the wiki says it is needed at skill 150.",
    list = {
      { "Wulan", "Desolace", "Shadowprey Village. Sells the Expert Cookbook (tradable, may be on the Auction House)", 26.2, 69.8 },
    } },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 225, 35 }, info = "Needs Cooking 225 and level 35. Hand in 12 Giant Egg, 10 Zesty Clam Meat and 20 Alterac Swiss for Clamlette Surprise.",
    list = {
      { "Dirge Quikcleave", "Tanaris", "Gadgetzan (both factions). Gives the quest Clamlette Surprise", 52.6, 28.0 },
    } },
}
local SPECS = {
}

-- ===== quests (Horde can do these) =====
-- ids = quest ids that count as the same quest; a quest with no ids is noted by name the moment you hand it in
local QUESTS = {
  { title = "Cooking quests  (Forever)", note = "Green once you know the recipe (or have handed the quest in). Bring the stated items; the reward is the recipe.", list = {
    { ids = {  }, n = "Clamlette Surprise", lvltext = "level 35, needs Cooking 225", who = "Dirge Quikcleave", zone = "Tanaris, Gadgetzan", x = 52.6, y = 28.0, todo = "The Artisan Cooking quest. Hand in 12 Giant Egg, 10 Zesty Clam Meat and 20 Alterac Swiss.", reward = "Artisan Cooking (225 to 300)" },
    { ids = { 92553 }, recipes = { "Skywall Souffle" }, n = "Restocking the Larders", lvl = 6, who = "Giver not named on Wowhead", zone = "Zephras Isle", noway = true, todo = "Teaches Skywall Souffle (skill 25).", reward = "Skywall Souffle" },
    { ids = { 93317 }, recipes = { "Pincer Bites" }, n = "Crab Season", lvl = 9, who = "Nyalah Brightfire", zone = "Zephras Isle, Valanaar", x = 60.6, y = 72.6, todo = "Teaches Pincer Bites (skill 35).", reward = "Pincer Bites" },
    { ids = {  }, recipes = { "Twice-Spiced Raptor Slice" }, n = "Changing Tastes", lvl = 24, who = "Borstan, the Cooking trainer", zone = "Orgrimmar", noway = true, todo = "Teaches Twice-Spiced Raptor Slice (skill 75).", reward = "Twice-Spiced Raptor Slice" },
    { ids = { 95121 }, recipes = { "Briny Seafood Stew" }, n = "A Taste of the Sea", lvl = 40, who = "Fimbo Greasemitz", zone = "Riverglades", noway = true, todo = "Teaches Briny Seafood Stew (skill 200).", reward = "Briny Seafood Stew" },
    { ids = { 97119 }, recipes = { "Steaming Stag Steak" }, n = "Now We're Cooking", lvl = 57, who = "Ortak Lomgok", zone = "Mount Hyjal, Elderwild", x = 13.0, y = 52.8, todo = "Teaches Steaming Stag Steak (skill 275).", reward = "Steaming Stag Steak" },
  } },
}

-- ===== every Cooking recipes (skill 1 to 300) =====
-- one per line: name (what the crafting window calls it) | skill | where you get it
local RECIPE_DATA = [==[
Basic Campfire Kit|1|You learn it automatically
Charred Wolf Meat|1|You learn it automatically
Roasted Boar Meat|1|You learn it automatically
Herb Baked Egg|1|You learn it automatically
Brilliant Smallfish|1|Vendor
Slitherskin Mackerel|1|Vendor
Crispy Bat Wing|1|Vendor
Gingerbread Cookie|1|Vendor
Spiced Wolf Meat|10|Trainer
Kaldorei Spider Kabob|10|Quest (name not confirmed)
Scorpid Surprise|20|Vendor
Cooking Fire|25|Trainer
Venomous Smoothie|25|Vendor: Kalsey Sanden or Aza'bek (30 Merchant's Favor)
Skywall Souffle|25|Quest reward: Restocking the Larders (Zephras Isle)
Peace Tea|25|Drop: Frostmane Seer (Dun Morogh)
Tasty Raptor Bites|25|Drop: Sunscale Screecher (The Barrens) or Mottled Raptor (Wetlands)
Beer Basted Boar Ribs|25|Quest (name not confirmed)
Roasted Kodo Meat|25|Vendor
Pincer Bites|35|Quest reward: Crab Season (Zephras Isle, Nyalah Brightfire)
Winter Veil Egg Nog|35|Vendor
Smoked Bear Meat|40|Vendor
Longjaw Mud Snapper|50|Vendor
Rainbow Fin Albacore|50|Vendor
Boiled Clams|50|Trainer
Strider Stew|50|Quest (name not confirmed)
Coyote Steak|50|Trainer
Fillet of Frenzy|50|Vendor
Loch Frenzy Delight|50|Vendor
Goretusk Liver Pie|50|Quest (name not confirmed)
Thistle Tea|60|Quest (name not confirmed)
Blood Sausage|60|Quest (name not confirmed)
Breakfast Omelette|75|Drop: Dire Condor (Redridge Mountains)
Twice-Spiced Raptor Slice|75|Quest reward: Changing Tastes (Borstan, Orgrimmar), or drop: Young Stranglethorn Raptor
Crab Cake|75|Trainer
Westfall Stew|75|Quest (name not confirmed)
Critter Cookie|80|Source not confirmed
Smoked Sagefish|80|Vendor
Dry Pork Ribs|80|Trainer
Crocolisk Steak|80|Quest (name not confirmed)
Savory Whimsyfin Delight|85|Drop (world or dungeon)
Savory Deviate Delight|85|Drop (world or dungeon)
Cooked Crab Claw|85|Vendor
Journeyman Campfire Kit|90|Drop (world or dungeon)
Clam Chowder|90|Vendor
Murloc Fin Soup|90|Quest (name not confirmed)
Dig Rat Stew|90|Quest (name not confirmed)
Slimy Smoothie|100|Vendor: the Azeroth Commerce Authority or Durotar Supply and Logistics vendor, 30 Merchant's Favor
Royal Tea (Forever)|100|Drop (world or dungeon)
Redridge Goulash|100|Quest (name not confirmed)
Bristle Whisker Catfish|100|Vendor
Seasoned Wolf Kabob|100|Quest (name not confirmed)
Crispy Lizard Tail|100|Vendor
Succulent Pork Ribs|110|Drop (world or dungeon)
Gooey Spider Cake|110|Quest (name not confirmed)
Lean Venison|110|Vendor
Big Bear Steak|110|Quest (name not confirmed)
Crocolisk Gumbo|120|Quest (name not confirmed)
Lean Wolf Steak|125|Vendor
Hot Lion Chops|125|Quest (name not confirmed)
Mrrggl Smrrthle|125|Vendor: the Azeroth Commerce Authority or Durotar Supply and Logistics vendor, 30 Merchant's Favor
Root Tea|125|Drop (world or dungeon)
Curiously Tasty Omelet|130|Quest (name not confirmed)
Cookie's Feast|140|Drop: Cookie, The Deadmines
Heavy Crocolisk Stew|150|Vendor
Tasty Lion Steak|150|Quest (name not confirmed)
Goblin Deviled Clams|150|Trainer
Rockscale Cod|175|Vendor
Giant Scrambled Eggs|175|Drop: Lost One Cook (92%)
Bear Brisket|175|Drop (world or dungeon)
Mithril Headed Trout|175|Vendor
Jungle Stew|175|Vendor
Sagefish Delight|175|Vendor
Hot Wolf Ribs|175|Vendor
Carrion Surprise|175|Vendor
Barbecued Buzzard Wing|175|Quest (name not confirmed)
Roast Raptor|175|Vendor
Soothing Turtle Bisque|175|Quest (name not confirmed)
Giant Clam Scorcho|175|Vendor
Mystery Stew|175|Vendor
Calcified Smoothie|180|Vendor: the Azeroth Commerce Authority or Durotar Supply and Logistics vendor, 60 Merchant's Favor
Triage Tea|180|Drop: Woodpaw Mystic (5.3%)
Raging Raptor Ribs|180|Drop: Venomhide Ravasaur (6.1%)
Plain Ol' Paletusk|185|Vendor
Expert Campfire Kit|200|Drop: Blueprint from Slavecrusher Grox, Krol'dok Stronghold
Spicy Smoothie|200|Vendor: the Azeroth Commerce Authority or Durotar Supply and Logistics vendor, 60 Merchant's Favor
Briny Seafood Stew|200|Quest reward: A Taste of the Sea (Fimbo Greasemitz, Riverglades)
Sunny Tea|200|Drop: Marsh Oracle, Swamp of Sorrows (4.7%)
Dragonbreath Chili|200|Vendor
Spider Sausage|200|Trainer
Heavy Kodo Stew|200|Vendor
Spinefin Halibut|210|Source not confirmed
Goldthorn Tea|215|Source not confirmed
Savory Stag Sliders|225|Vendor: Qia, Winterspring (1g 80s)
Raptor Rouladen|225|Drop: Bloodfen Lashtail (5.9%)
Plated Armorfish|225|Drop: Recipe: Raw Plated Armorfish, Deadwind Pass
Spotted Yellowtail|225|Vendor
Filet of Redgill|225|Vendor
Cooked Glossy Mightfish|225|Vendor
Spiced Chili Crab|225|Vendor
Tender Wolf Steak|225|Vendor
Undermine Clam Chowder|225|Vendor
Monster Omelet|225|Vendor
Grilled Squid|240|Vendor
Hot Smoked Bass|240|Vendor
Wicked Smoothie|250|Vendor: the Azeroth Commerce Authority or Durotar Supply and Logistics vendor, 90 Merchant's Favor
Filet o' Flank|250|Unconfirmed on Wowhead (Forever lists it with no source)
Prowler Steak|250|Source not confirmed
Sunrise Omelette|250|Source not confirmed
Sage's Tea|250|Drop: Deadwind Ogre Mage, Deadwind Pass
Poached Sunscale Salmon|250|Vendor
Nightfin Soup|250|Vendor
Sweetpaw Jam|275|Vendor
Steaming Stag Steak|275|Quest reward: Now We're Cooking (Ortak Lomgok, Elderwild)
Bear Bruscitti|275|Drop: Rabid Shardtooth, Winterspring (6.0%)
Bat Hachee|275|Drop: Monstrous Plaguebat, Eastern Plaguelands
Prehistoric Pulled Raptor|275|Drop: Ravasaur Hunter
Savory Turtle Stew|275|Drop: Recipe from Children of Tortolla, Mount Hyjal
Swiftstrike Steak|275|Drop: Frostsaber Pride Watcher, Winterspring
Soaring Pamplona|275|Source not listed on Wowhead
Clam Linguine|275|Drop: Spitelash Enchantress, Azshara (5.6%)
Flank au Poivre|275|Drop: Ghostfang Alpha, Mount Hyjal
Baked Salmon|275|Vendor
Mightfish Steak|275|Vendor
Lobster Stew|275|Vendor
Runn Tum Tuber Surprise|275|Drop (world or dungeon)
Grand Lobster Banquet|280|Unconfirmed in Forever (Season of Discovery recipe, no source)
Specklefin Feast|280|Unconfirmed in Forever (Season of Discovery recipe, no source)
Iron Oven|300|Drop: Quartermaster Zigris, Lower Blackrock Spire
Dirge's Kickin' Chimaerok Chops|300|Quest (name not confirmed)
Darkclaw Bisque|300|Vendor
Smoked Redgill|300|Vendor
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

-- recipes you know: read from the open Cooking window and remembered for next time
local seen = {}
local function scan()
  local line = try(GetTradeSkillLine)
  if line and line ~= "Cooking" then return end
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
  local st = sub("cookKnown")
  for name in pairs(names) do seen[name] = true; st[name] = true end
end

local function noteTurnIn(questId)
  local title
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = try(C_QuestLog.GetTitleForQuestID, questId) end
  if type(title) ~= "string" then return end
  for _, g in ipairs(QUESTS) do
    for _, q in ipairs(g.list) do
      if q.n == title then sub("cookQuests")[title] = true end
    end
  end
end
do
  local ef = CreateFrame("Frame")
  for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "QUEST_TURNED_IN" }) do pcall(ef.RegisterEvent, ef, ev) end
  ef:SetScript("OnEvent", function(_, ev, a) if ev == "QUEST_TURNED_IN" then pcall(noteTurnIn, a) else pcall(scan) end end)
end

function S.recipeKnown(r)
  if seen[r.name] or sub("cookKnown")[r.name] then return true end
  return false
end

-- true, false, or nil when the addon cannot tell
local function questDone(q)
  if #q.ids > 0 and anyOf(q.ids, completed) then return true end
  if q.recipes then for _, rn in ipairs(q.recipes) do if S.recipeKnown({ name = rn }) then return true end end end
  if sub("cookQuests")[q.n] then return true end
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
  if tier >= 4 then return GREEN .. "You have Artisan Cooking, the top tier.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill = nt.need[1]
  local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
  if rank and rank < needSkill then
    return "|cffe6b840Next tier (" .. NAMES[nt.key] .. ") needs Cooking " .. needSkill .. " (you have " .. rank .. ").|r", nt.key
  end
  return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(key)
  if openSess[key] ~= nil then return openSess[key] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.cookOpen
  return (type(db) == "table" and db[key]) and true or false
end
local function setTierOpen(key, v)
  openSess[key] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.cookOpen = FatchysClassHelperDB.cookOpen or {}
    FatchysClassHelperDB.cookOpen[key] = v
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
  GameTooltip:AddLine("Cooking skill " .. r.skill, 0.6, 0.65, 0.7)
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
  y = put(y, width, GOLD .. "COOKING|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Cooking on this character.|r")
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
      y = put(y, width, MUTED .. "Learn each tier in turn. Cooking is a secondary profession. The green > marks where your next tier is taught. Level needs are in each tier.|r", { small = true, gap = 6 })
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
    y, open3 = fold(y + 12, width, "sec:recipes", GOLD .. "ALL COOKING RECIPES|r", nil, { big = true, gap = 8 })
    if open3 then
      local anyScan = next(seen) ~= nil or next(sub("cookKnown")) ~= nil
      local OK_ICON, NO_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t", "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"
      y = put(y, width, OK_ICON .. MUTED .. " you know it   |r" .. NO_ICON .. MUTED .. " you do not.  The number is the skill the lists give (older recipes: where skill-ups start; new Forever recipes: the skill they need). The right side says where you get it. Click a skill group to open or close it. Hover a recipe for more." .. (anyScan and "" or "  Open your Cooking window once so the addon can read which ones you know.") .. "|r", { small = true, gap = 6 })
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
    y = put(y + 6, width, MUTED .. "Sources: Warcraft Wiki (Forever cooking recipes) for the list and Wowhead Forever (cooking overview) for trainers and quests. Restocking the Larders has no named giver on Wowhead.|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
