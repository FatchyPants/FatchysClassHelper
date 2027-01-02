-- FatchysEnchanting.lua : the Enchanting tab, shared by every class.
-- It shows only for a character that has Enchanting. Sources: Warcraft Wiki (Forever enchanting formulas) and Wowhead Forever.
-- Anything a source did not say is marked "not confirmed".

local S = {}
FatchysEnchant = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

local TIER_SPELLS = { 7411, 7412, 7413, 13920 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if not id then return false end
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Enchanting
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Enchanting" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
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
local CITY = {
  { "Mot Dawnstrider", "Thunder Bluff", "Central bluff, Dawnstrider Enchanters hut", 45.0, 38.0 },
  { "Teg Dawnstrider", "Thunder Bluff", "Central bluff, Dawnstrider Enchanters hut", 45.0, 38.4 },
  { "Vance Undergloom", "Tirisfal Glades", "Brill, Gallows' End Tavern", 61.6, 51.6 },
  { "Jhag", "Orgrimmar", "The Drag, Godan's Runeworks near the Valley of Wisdom", 53.6, 38.2 },
  { "Godan", "Orgrimmar", "The Drag, Godan's Runeworks", 53.8, 38.4 },
  { "Malcomb Wynn", "Undercity", "Apothecarium, inner cloister", 62.8, 60.2 },
  { "Lavinia Crowe", "Undercity", "Apothecarium, inner cloister", 62.6, 61.4 },
}
local TIERS = {
  { key = "app", title = "Apprentice  (skill 1 to 75)", need = { 0, 0 }, info = "No level needed.", list = CITY },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 10 }, info = "Needs Enchanting 50 and level 10.", list = CITY },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 125, 20 }, info = "Needs Enchanting 125 and level 20. Wowhead says Expert trainers are outside the big cities. Hgarth is the only Horde one it lists.",
    list = { { "Hgarth", "Stonetalon Mountains", "Sun Rock Retreat, northeast side by a hidden path", 49.2, 57.2 } } },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 200, 35 }, info = "Needs Enchanting 200 and level 35.",
    list = {
      { "Hgarth", "Stonetalon Mountains", "Sun Rock Retreat, northeast side by a hidden path", 49.2, 57.2 },
      { "Annora", "Uldaman", "Inside the dungeon between the Map Chamber and the Temple Hall. She appears after you clear the scorpions around her. Teaches both factions." },
    } },
}
local SPECS = {
  { title = "Formula vendors", info = "Formulas that are sold rather than taught. Each one is listed with its price under All Enchanting Recipes.",
    list = {
      { "Alynsia", "Zone not confirmed", "Azeroth Commerce Authority. Sells formulas for Merchant's Favor." },
      { "Molkar", "Desolace", "Gelkis camp, southwest. Gelkis quartermaster: Lesser Agility and Lesser Healing Power for 15 Carved Centaur Totems at Honored.", 35.6, 92.0 },
    } },
}

-- ===== quests (Horde can do these) =====
-- ids = quest ids that count as the same quest; a quest with no ids is noted by name the moment you hand it in
local QUESTS = {
  { title = "Formula quests  (Forever)", list = {
    { ids = { 96422 }, recipes = { "Enchant Shield - Critical Strike", "Enchant Shield - Excellent Stamina", "Enchant Off-Hand - Excellent Spirit", "Enchant Off-Hand - Superior Intellect" }, n = "Dust to Dust", lvl = 60, who = "Guardians of Hyjal (giver not confirmed)", zone = "Mount Hyjal", noway = true,
      todo = "You pick one of four formulas. It is part of a series (Dust to Dust 2 follows).", reward = "Formula: Enchant Shield - Critical Strike, Enchant Shield - Excellent Stamina, Enchant Off Hand - Excellent Spirit or Enchant Off Hand - Superior Intellect" },
    { ids = {}, recipes = { "Enchant Bracer - Lesser Agility", "Enchant Bracer - Lesser Healing Power" }, n = "Gelkis enchanting recipe quest", lvl = 35, who = "Gelkis Clan Centaur (quest name and giver not confirmed)", zone = "Desolace", noway = true,
      todo = "Needs Friendly with the Gelkis. Wowhead says one recipe per profession comes from a Gelkis-only quest. Molkar also sells both formulas at Honored.", reward = "Formula: Enchant Bracer - Lesser Agility (or Lesser Healing Power)" },
  } },
}

-- ===== every Enchanting recipe (skill 1 to 300) =====
-- one per line: name (what the crafting window calls it) | skill | where you get it
-- Source: Warcraft Wiki "Forever enchanting formulas" for the list, Wowhead Forever (guide, item and quest pages) for sources. A "?" there is shown as "Source not confirmed".
-- The skill number is the one the lists give; for older recipes it is where skill-ups start, for new Forever recipes it is the skill they need.
local RECIPE_DATA = [==[
Runed Copper Rod|1|Trainer
Dust to Motes|1|You learn it automatically
Novice's Practice Wand|1|You learn it automatically
Lesser Magic Wand|10|Trainer
Enchant Chest - Inferior Stamina|15|Trainer
Enchant Bracer - Inferior Stamina|20|Trainer
Enchanted Lute|20|Trainer
Enchant Chest - Minor Intellect|20|Drop (world or dungeon)
Enchant Chest - Minor Absorption|40|Trainer
Minor Wizard Oil|45|Vendor
Enchant Cloak - Minor Resistance|45|Trainer
Enchant Bracer - Minor Stamina|50|Trainer
Enchant Bracer - Minor Spirit|60|Drop (world or dungeon)
Enchant Chest - Lesser Stamina|60|Trainer
Enchant Bracer - Minor Intellect|70|Drop (world or dungeon)
Enchant Cloak - Minor Protection|70|Trainer
Greater Magic Wand|70|Trainer
Enchant Bracer - Minor Deflect|80|Trainer
Enchant Bracer - Minor Agility|80|Trainer
Enchant Bracer - Minor Strength|80|Drop (world or dungeon)
Enchant Chest - Lesser Intellect|80|Drop (world or dungeon)
Enchant Bracer - Minor Healing Power|90|Drop (world or dungeon)
Enchant Weapon - Minor Beastslayer|90|Drop (world or dungeon)
Enchant Weapon - Minor Striking|90|Trainer
Blackfathom Mana Oil|100|Source not confirmed
Enchant 2H Weapon - Lesser Intellect|100|Vendor
Enchant 2H Weapon - Minor Impact|100|Trainer
Runed Silver Rod|100|Trainer
Enchant Shield - Minor Stamina|105|Trainer
Enchant 2H Weapon - Lesser Spirit|110|Drop (world or dungeon)
Enchant Cloak - Minor Agility|110|Drop (world or dungeon)
Enchant Cloak - Lesser Protection|115|Trainer
Enchant Shield - Lesser Protection|115|Drop (world or dungeon)
Scroll of Spatial Mending|120|Drop (world or dungeon)
Enchant Bracer - Lesser Spirit|120|Drop (world or dungeon)
Enchant Chest - Stamina|120|Trainer
Enchant Boots - Minor Agility|125|Vendor
Enchant Boots - Minor Stamina|125|Trainer
Enchant Cloak - Lesser Fire Resistance|125|Trainer
Mystic Mushroom|130|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Polished Driftwood Icon|130|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Tenets of the Silver Hand|130|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Enchant Bracer - Lesser Stamina|130|Trainer
Enchant Shield - Lesser Spirit|130|Trainer
Enchant Cloak - Lesser Shadow Resistance|135|Drop (world or dungeon)
Arcane Salvager|140|Drop (world or dungeon)
Enchant Weapon - Insight|140|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Enchant Weapon - Recovery|140|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Enchant Weapon - Revelation|140|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Glimmering Staff|140|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Orb of Mystic Insight|140|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Orb of Souls|140|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Soulstaff|140|Vendor: Alynsia, Azeroth Commerce Authority (45 Merchant's Favor)
Enchant Bracer - Lesser Agility|140|Quest (Gelkis, Friendly), or vendor Molkar in Desolace (Honored Gelkis, 15 Carved Centaur Totems)
Enchant Bracer - Lesser Strength|140|Vendor
Enchant Chest - Lesser Absorption|140|Trainer
Enchant Weapon - Lesser Striking|140|Trainer
Enchant 2H Weapon - Lesser Impact|145|Trainer
Enchant Chest - Intellect|145|Trainer
Enchant Gloves - Fishing|145|Drop (world or dungeon)
Enchant Gloves - Herbalism|145|Drop (world or dungeon)
Enchant Gloves - Mining|145|Drop (world or dungeon)
Minor Mana Oil|150|Vendor
Enchant Bracer - Lesser Intellect|150|Trainer
Enchant Chest - Minor Stats|150|Trainer
Runed Golden Rod|150|Trainer
Enchant Cloak - Defense|155|Trainer
Enchant Shield - Lesser Stamina|155|Trainer
Lesser Mystic Wand|155|Trainer
Enchant Boots - Lesser Agility|160|Trainer
Enchant Chest - Greater Stamina|160|Trainer
Enchant Bracer - Spirit|165|Trainer
Enchant Boots - Lesser Stamina|170|Trainer
Enchant Bracer - Lesser Deflection|170|Vendor
Enchant Bracer - Stamina|170|Trainer
Enchant Cloak - Fire Resistance|175|Trainer
Enchant Weapon - Lesser Beastslayer|175|Drop (world or dungeon)
Enchant Weapon - Lesser Elemental Slayer|175|Drop (world or dungeon)
Greater Mystic Wand|175|Trainer
Enchant Bracer - Strength|180|Trainer
Enchant Shield - Spirit|180|Trainer
Enchant Chest - Greater Intellect|185|Trainer
Twisted Nether Wand|185|Drop: Boulderfist Magus
Enchant Boots - Lesser Spirit|190|Drop (world or dungeon)
Enchant Weapon - Winter's Might|190|Drop (world or dungeon)
Enchant Bracer - Agility|190|Drop: Mage Hunter (Desolace)
Enchant Shield - Lesser Block|195|Drop (world or dungeon)
Enchant Weapon - Striking|195|Trainer
Lesser Wizard Oil|200|Vendor
Enchant 2H Weapon - Impact|200|Trainer
Enchant Chest - Lesser Stats|200|Trainer
Enchant Gloves - Skinning|200|Drop (world or dungeon)
Runed Truesilver Rod|200|Trainer
Enchant Bracer - Lesser Healing Power|205|Quest (Gelkis, Friendly), or vendor Molkar in Desolace (Honored Gelkis, 15 Carved Centaur Totems)
Enchant Cloak - Greater Defense|205|Trainer
Enchant Cloak - Resistance|205|Trainer
Enchant Necklace - Agility|210|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Enchant Necklace - Deflection|210|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Enchant Necklace - Healing Power|210|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Enchant Necklace - Spell Power|210|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Enchant Necklace - Strength|210|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Talons of Wrath|210|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Totem of Ancestral Protection|210|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Libram of Invocation|210|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Enchant 2H Weapon - Lesser Agility|210|Drop: Firemane Scout (Dustwallow Marsh)
Enchant Bracer - Intellect|210|Trainer
Enchant Gloves - Agility|210|Trainer
Enchant Shield - Stamina|210|Drop (world or dungeon)
Dreambough Wand|215|Drop: Dustbelcher Ogre Mage (Badlands)
Enchant Boots - Stamina|215|Trainer
Enchant Gloves - Advanced Mining|215|Drop (world or dungeon)
Dreamstaff|220|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Enchant Chest - Absorption|220|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Radiant Staff|220|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Truesilver Conduit|220|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Twisting Essence Jar|220|Vendor: Alynsia, Azeroth Commerce Authority (120 Merchant's Favor)
Enchant 2H Weapon - Lesser Strength|220|Drop: Hatecrest Sorceress (Feralas)
Enchant Bracer - Greater Spirit|220|Drop (world or dungeon)
Enchant Chest - Superior Stamina|220|Trainer
Enchant Weapon - Dismantle|225|Vendor
Enchant Chest - Retricutioner|225|Vendor
Sigil of Innovation|225|Vendor
Enchant Boots - Minor Speed|225|Trainer
Enchant Gloves - Advanced Herbalism|225|Drop (world or dungeon)
Enchant Gloves - Strength|225|Trainer
Enchant Chest - Superior Intellect|230|Trainer
Enchant Shield - Greater Spirit|230|Trainer
Enchant Weapon - Demonslaying|230|Drop (world or dungeon)
Enchant Boots - Agility|235|Trainer
Enchant Bracer - Deflection|235|Vendor
Enchant Shield - Frost Resistance|235|Drop (world or dungeon)
Enchant 2H Weapon - Greater Impact|240|Trainer
Enchant Bracer - Greater Agility|240|Drop: Deadwood Gardener (Felwood)
Enchant Bracer - Greater Strength|240|Trainer
Enchant Bracer - Greater Stamina|245|Drop (world or dungeon)
Enchant Chest - Stats|245|Trainer
Enchant Weapon - Greater Striking|245|Trainer
Lesser Eternal Wand|245|Drop: Muculent Ooze
Sigil of Living Dreams|250|Source not confirmed
Enchanted Leather|250|Trainer
Enchanted Thorium|250|Trainer
Lesser Mana Oil|250|Vendor
Enchant Gloves - Advanced Skinning|250|Drop: Spitelash Myrmidon (Azshara)
Enchant Gloves - Minor Haste|250|Trainer
Enchant Gloves - Riding Skill|250|Drop (world or dungeon)
Enchant Bracer - Greater Intellect|255|Drop (world or dungeon)
Enchant Boots - Greater Stamina|260|Drop (world or dungeon)
Enchant Cloak - Greater Resistance|265|Drop (world or dungeon)
Enchant Shield - Greater Stamina|265|Vendor
Enchant Weapon - Fiery Weapon|265|Drop: Pyromancer Loregrain (Blackrock Depths)
Smoking Heart of the Mountain|265|Drop (world or dungeon)
Enchant Bracer - Superior Spirit|270|Drop (world or dungeon)
Enchant Gloves - Greater Agility|270|Drop (world or dungeon)
Conductive Shield Coating|275|Vendor
Greater Eternal Wand|275|Drop: Flamekin Torcher
Wizard Oil|275|Vendor
Enchant Boots - Spirit|275|Drop (world or dungeon)
Enchant Chest - Major Stamina|275|Vendor
Brilliant Wand|275|Vendor: Alynsia, Azeroth Commerce Authority (180 Merchant's Favor)
Enchant Shield - Superior Spirit|280|Drop (world or dungeon)
Enchant Boots - Speed|280|Vendor
Enchant 2H Weapon - Grand Arcanist|280|Wowhead says this formula is not available to players
Enchant 2H Weapon - Grand Inquisitor|280|No source on Wowhead (a Season of Discovery formula)
Enchant 2H Weapon - Grand Crusader|280|No source on Wowhead (a Season of Discovery formula)
Enchant 2H Weapon - Grand Sorcerer|280|No source on Wowhead (a Season of Discovery formula)
Dormant Heart of the Mountain|285|Drop: Mother Smolderweb (Blackrock Spire)
Frozen Heart of the Mountain|285|Drop: Mor Grayhoof (Blackrock Spire)
Molten Heart of the Mountain|285|Drop: Pyroguard Emberseer (Blackrock Spire)
Enchant Cloak - Superior Defense|285|Vendor
Enchant Weapon - Icy Chill|285|Drop (world or dungeon)
Enchant 2H Weapon - Strength|290|Drop: Spectral Tutor
Sigil of Flowing Waters|290|Vendor
Enchant 2H Weapon - Agility|290|Vendor: Meilosh (Felwood)
Enchant Bracer - Mana Regeneration|290|Vendor
Enchant Chest - Major Intellect|290|Drop (world or dungeon)
Enchant Weapon - Agility|290|Vendor
Enchant Weapon - Strength|290|Vendor
Runed Arcanite Rod|290|Vendor: Lorelae Wintersong (Moonglade)
Enchant Gloves - Lotus Claw|290|Vendor: Dala Fairmaw (Mount Hyjal)
Enchant 2H Weapon - Superior Impact|295|Drop (world or dungeon)
Enchant Boots - Greater Agility|295|Drop (world or dungeon)
Enchant Bracer - Superior Agility|295|Drop: Thuzadin Acolyte (Stratholme)
Enchant Bracer - Superior Strength|295|Drop: Deadwind Warlock (Deadwind Pass)
Enchant Gloves - Greater Strength|295|Drop (world or dungeon)
Enchant Weapon - Unholy Weapon|295|Drop (world or dungeon)
Arcane Forge|300|Source not confirmed
Idol of Swiftness|300|Drop (world or dungeon)
Idol of the Ursine Twins|300|Drop: Steelbark Ancient
Libram of Infusion|300|Drop: Druid of the Claw
Steadfast Libram|300|Drop: Druid of the Talon
Torch of Light|300|Drop (world or dungeon)
Totem of Urgency|300|Drop (world or dungeon)
Brilliant Mana Oil|300|Vendor
Brilliant Wizard Oil|300|Vendor
Magnificant Trollshine|300|Vendor
Enchant 2H Weapon - Major Intellect|300|Drop (world or dungeon)
Enchant 2H Weapon - Major Spirit|300|Drop (world or dungeon)
Enchant 2H Weapon - Mighty Healing Power|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant 2H Weapon - Mighty Spell Power|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant 2H Weapon - Spellblasting|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Bracer - Greater Spellpower|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Bracer - Healing Power|300|Vendor
Enchant Bracer - Superior Deflection|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Bracer - Superior Intellect|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Bracer - Superior Stamina|300|Drop (world or dungeon)
Enchant Chest - Greater Stats|300|Drop (world or dungeon)
Enchant Cloak - Agility|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Cloak - Dodge|300|Drop (world or dungeon)
Enchant Cloak - Greater Fire Resistance|300|Vendor
Enchant Cloak - Greater Nature Resistance|300|Vendor
Enchant Cloak - Stealth|300|Source not confirmed
Enchant Cloak - Subtlety|300|Drop (world or dungeon)
Enchant Gloves - Arcane Power|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Gloves - Fire Power|300|Drop (world or dungeon)
Enchant Gloves - Frost Power|300|Drop (world or dungeon)
Enchant Gloves - Healing Power|300|Drop (world or dungeon)
Enchant Gloves - Holy Power|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Gloves - Natural Power|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Gloves - Shadow Power|300|Drop (world or dungeon)
Enchant Gloves - Superior Agility|300|Drop (world or dungeon)
Enchant Gloves - Superior Strength|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Gloves - Threat|300|Drop (world or dungeon)
Enchant Off-Hand - Excellent Spirit|300|Quest reward: Dust to Dust (Mount Hyjal), pick one of four
Enchant Off-Hand - Superior Intellect|300|Quest reward: Dust to Dust (Mount Hyjal), pick one of four
Enchant Off-Hand - Wisdom|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Enchant Shield - Critical Strike|300|Quest reward: Dust to Dust (Mount Hyjal), pick one of four
Enchant Shield - Excellent Stamina|300|Quest reward: Dust to Dust (Mount Hyjal), pick one of four
Enchant Shield - Law of Nature|300|Vendor
Enchant Weapon - Crusader|300|Drop: Scarlet Spellbinder (Western Plaguelands)
Enchant Weapon - Healing Power|300|Drop (world or dungeon)
Enchant Weapon - Lifestealing|300|Drop (world or dungeon)
Enchant Weapon - Mighty Intellect|300|Vendor
Enchant Weapon - Mighty Spirit|300|Vendor: Lokhtos Darkbargainer, Blackrock Depths (Honored with the Thorium Brotherhood)
Enchant Weapon - Spell Power|300|Drop (world or dungeon)
Enchant Weapon - Superior Striking|300|Drop (world or dungeon)
Enchanted Repellent|300|Vendor
Idol of the Dream|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Libram of Holy Alacrity|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
Scroll: Wrath of the Swarm|300|Drop (world or dungeon)
Totem of Thunder|300|Vendor: Alynsia, Azeroth Commerce Authority (240 Merchant's Favor)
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

-- recipes you know: read from the open Enchanting window and remembered for next time
local seen = {}
local function scan()
  local line = try(GetTradeSkillLine)
  if line and line ~= "Enchanting" then return end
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
  local st = sub("enchKnown")
  for name in pairs(names) do seen[name] = true; st[name] = true end
end

local function noteTurnIn(questId)
  local title
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = try(C_QuestLog.GetTitleForQuestID, questId) end
  if type(title) ~= "string" then return end
  for _, g in ipairs(QUESTS) do
    for _, q in ipairs(g.list) do
      if q.n == title then sub("enchQuests")[title] = true end
    end
  end
end
do
  local ef = CreateFrame("Frame")
  for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "QUEST_TURNED_IN" }) do pcall(ef.RegisterEvent, ef, ev) end
  ef:SetScript("OnEvent", function(_, ev, a) if ev == "QUEST_TURNED_IN" then pcall(noteTurnIn, a) else pcall(scan) end end)
end

function S.recipeKnown(r)
  if seen[r.name] or sub("enchKnown")[r.name] then return true end
  return false
end

-- true, false, or nil when the addon cannot tell
local function questDone(q)
  if #q.ids > 0 and anyOf(q.ids, completed) then return true end
  if q.recipes then for _, rn in ipairs(q.recipes) do if S.recipeKnown({ name = rn }) then return true end end end
  if sub("enchQuests")[q.n] then return true end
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
  if tier >= 4 then return GREEN .. "You have Artisan Enchanting, the top tier.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill = nt.need[1]
  local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
  if rank and rank < needSkill then
    return "|cffe6b840Next tier (" .. NAMES[nt.key] .. ") needs Enchanting " .. needSkill .. " (you have " .. rank .. ").|r", nt.key
  end
  return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(key)
  if openSess[key] ~= nil then return openSess[key] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.enchOpen
  return (type(db) == "table" and db[key]) and true or false
end
local function setTierOpen(key, v)
  openSess[key] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.enchOpen = FatchysClassHelperDB.enchOpen or {}
    FatchysClassHelperDB.enchOpen[key] = v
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
  if have then GameTooltip:AddLine("You know this formula", 0.5, 0.88, 0.54) else GameTooltip:AddLine("You do not know this formula yet", 0.88, 0.31, 0.31) end
  GameTooltip:AddLine("Enchanting skill " .. r.skill, 0.6, 0.65, 0.7)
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
  y = put(y, width, GOLD .. "ENCHANTING|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Enchanting on this character.|r")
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
    y, open3 = fold(y + 12, width, "sec:recipes", GOLD .. "ALL ENCHANTING RECIPES|r", nil, { big = true, gap = 8 })
    if open3 then
      local anyScan = next(seen) ~= nil or next(sub("enchKnown")) ~= nil
      local OK_ICON, NO_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t", "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"
      y = put(y, width, OK_ICON .. MUTED .. " you know it   |r" .. NO_ICON .. MUTED .. " you do not.  The number is the skill the lists give (older recipes: where skill-ups start; new Forever recipes: the skill they need). The right side says where you get it. Click a skill group to open or close it. Hover a recipe for more." .. (anyScan and "" or "  Open your Enchanting window once so the addon can read which ones you know.") .. "|r", { small = true, gap = 6 })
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
    y = put(y + 6, width, MUTED .. "Sources: Warcraft Wiki (Forever enchanting formulas) for the list and Wowhead Forever (guide, item and quest pages) for where each one comes from. Recipes marked Source not confirmed had no source on those pages. Trainers without coordinates are marked too.|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
