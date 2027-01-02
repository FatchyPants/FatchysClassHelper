-- FatchysEngineering.lua : the Engineering tab, shared by every class.
-- It shows only for a character that has Engineering. Sources: Warcraft Wiki (Forever engineering schematics) and Wowhead Forever.
-- Anything a source did not say is marked "not confirmed".

local S = {}
FatchysEngineer = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

local TIER_SPELLS = { 4036, 4037, 4038, 12656 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if not id then return false end
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Engineering
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Engineering" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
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
      { "Graham Van Talen", "Undercity", "Undercity", 75.6, 73.2 },
      { "Mukdrak", "Durotar", "Durotar", 52.2, 40.8 },
      { "Twizwick Sprocketgrind", "Mulgore", "Mulgore", 61.8, 31.6 },
      { "Thund", "Orgrimmar", "Orgrimmar", 76.0, 23.2 },
      { "Tinkerwiz", "The Barrens", "Ratchet", 62.6, 36.2 },
      { "Strange Hermit", "Zephras Isle", "Shadowgale Forest (both factions)", 54.0, 39.0 },
    } },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 10 }, info = "Needs Engineering 50 and level 10. Wowhead lists only Nogg in Orgrimmar as a Journeyman trainer; the Expert trainers probably teach it too (not confirmed).",
    list = {
      { "Nogg", "Orgrimmar", "Orgrimmar", 75.8, 25.2 },
    } },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 125, 20 }, info = "Needs Engineering 125 and level 20.",
    list = {
      { "Franklin Lloyd", "Undercity", "Undercity", 76.6, 75.0 },
      { "Roxxik", "Orgrimmar", "Orgrimmar", 76.0, 25.0 },
    } },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 200, 35 }, info = "Needs Engineering 200 and level 35.",
    list = {
      { "Buzzek Bracketswing", "Tanaris", "Gadgetzan (both factions)", 52.2, 27.6 },
      { "Kaylaena Springwhisper", "Mount Hyjal", "Coordinates not confirmed" },
    } },
}
local SPECS = {
  { title = "Specializations", info = "Goblin or Gnomish. Both quests start at level 30 with Engineering 200 and end with a membership card after three steps.",
    list = {
      { "Tinkerwiz", "The Barrens", "Ratchet. Starts the Goblin Engineer quests (ends with the Goblin Engineer Membership Card).", 62.6, 36.2 },
      { "Nixx Sprocketspring", "Tanaris", "Gadgetzan. Goblin Engineering trainer.", 52.4, 27.2 },
      { "Melbin Powderfuse", "Riverglades", "Powderfuse Port. Goblin recipes.", 77.6, 50.8 },
      { "Oglethorpe Obnoticus", "Stranglethorn Vale", "Booty Bay. Horde are sent here for the Gnomish Engineer quests. Coordinates not confirmed." },
    } },
  { title = "Schematic vendors", info = "Sold for Merchant's Favor.",
    list = {
      { "Fizzlefuse", "Durotar", "Durotar Supply and Logistics. Sells Bent Goggles, Clanking Cord, Dented Goggles (180 each, Friendly), Compact Critter Carrier and Emergency Field Cloak (270 each, Honored). Coordinates not confirmed." },
    } },
}

-- ===== quests (Horde can do these) =====
-- ids = quest ids that count as the same quest; a quest with no ids is noted by name the moment you hand it in
local QUESTS = {
  { title = "Engineering schematic quests  (Forever)", note = "Quests that give a schematic. Green once you know it or have handed the quest in.", list = {
    { ids = { 1371 }, recipes = { "Hoof-Shaped Foot Pedal", "Centaur Banner Deployment Device" }, n = "Gizmo for Warug", lvl = 35, who = "Warug", zone = "Desolace, Magram Village", noway = true, todo = "Bring Warug an Advanced Target Dummy (Engineering 185). Keeps your Magram reputation. You pick one of the two schematics.", reward = "Schematic: Hoof-Shaped Foot Pedal or Centaur Banner Deployment Device" },
    { ids = { 9249 }, recipes = { "Steam Tonk Controller" }, n = "40 Tickets - Schematic: Steam Tonk Controller", lvl = 60, who = "Darkmoon Faire", zone = "Darkmoon Faire (when it is up)", noway = true, todo = "Hand in 40 Darkmoon Faire tickets. Needs level 45.", reward = "Schematic: Steam Tonk Controller" },
    { ids = {  }, recipes = { "Firework Launcher" }, n = "Firework Launcher", lvl = 60, who = "Lunar Festival", zone = "Lunar Festival (time limited)", noway = true, todo = "Needs level 45. Lunar Festival quest.", reward = "Schematic: Firework Launcher" },
    { ids = {  }, recipes = { "Firework Cluster Launcher" }, n = "Cluster Launcher", lvl = 60, who = "Lunar Festival", zone = "Lunar Festival (time limited)", noway = true, todo = "Needs level 55. Lunar Festival quest.", reward = "Schematic: Firework Cluster Launcher" },
  } },
}

-- ===== every Engineering schematics (skill 1 to 300) =====
-- one per line: name (what the crafting window calls it) | skill | where you get it
local RECIPE_DATA = [==[
Rough Blasting Powder|1|Source not confirmed
Reagent Bot|20|Trainer
SAF-T Tabs|25|Vendor
SAF-T Dynamite|25|Vendor
Crafted Light Shot|30|Source not confirmed
Rough Dynamite|30|Source not confirmed
Handful of Copper Bolts|30|Trainer
Rough Copper Bomb|30|Trainer
Arclight Spanner|50|Trainer
Copper Tube|50|Trainer
Rough Boomstick|50|Trainer
SAF-T Copper Bomb|55|Vendor
Crude Scope|60|Trainer
Harvester Override Signalcaster|65|Drop (world or dungeon)
Copper Modulator|65|Trainer
Coarse Blasting Powder|75|Trainer
Crafted Heavy Shot|75|Trainer
Coarse Dynamite|75|Trainer
Mechanical Squirrel|75|Drop (world or dungeon)
Satchel of Copper Bombs|85|Vendor
Target Dummy|85|Trainer
Silver Contact|90|Trainer
EZ-Thro Wrap|100|Vendor
EZ-Thro Dynamite|100|Drop (world or dungeon)
Practice Lock|100|Trainer
Flying Tiger Goggles|100|Trainer
Small Seaforium Charge|100|Drop (world or dungeon)
Bronze Tube|105|Trainer
Large Copper Bomb|105|Trainer
Deadly Blunderbuss|105|Trainer
Standard Scope|110|Trainer
Small Bronze Bomb|120|Trainer
Sandpaper|120|Trainer
Lovingly Crafted Boomstick|120|Vendor
Shadow Goggles|120|Drop (world or dungeon)
9-60 Battery Pack|125|Drop (world or dungeon)
Crafted Solid Shot|125|Trainer
Heavy Blasting Powder|125|Trainer
Heavy Dynamite|125|Trainer
Small Blue Rocket|125|Lunar Festival (rocket schematic; exact seller not confirmed)
Small Green Rocket|125|Lunar Festival (rocket schematic; exact seller not confirmed)
Small Purple Rocket|125|Lunar Festival (rocket schematic; exact seller not confirmed)
Small Red Rocket|125|Lunar Festival (rocket schematic; exact seller not confirmed)
Small White Rocket|125|Lunar Festival (rocket schematic; exact seller not confirmed)
Small Yellow Rocket|125|Lunar Festival (rocket schematic; exact seller not confirmed)
Flame Deflector|125|Drop (world or dungeon)
Whirring Bronze Gizmo|125|Trainer
Gnomish Universal Remote|125|Drop (world or dungeon)
EZ-Thro Copper Bomb XL|130|Vendor
Silver-Plated Shotgun|130|Trainer
Shredder Autosalvage Unit|135|Drop (world or dungeon)
Ornate Spyglass|135|Trainer
Repair Bot (Camping)|140|Drop (world or dungeon)
Big Bronze Bomb|140|Trainer
Hoof-Shaped Foot Pedal|140|Quest reward: Gizmo for Warug (Desolace), pick one of two. Also sold (Honored Magram or Exalted Gelkis)
Minor Recombobulator|140|Drop (world or dungeon)
No Slip SAF-T Padding|145|Vendor
Bronze Framework|145|Trainer
SAF-T Bronze Bomb|145|Drop (world or dungeon)
Moonsight Rifle|145|Drop (world or dungeon)
Aquadynamic Fish Attractor|150|Trainer
SAF-T Jumbo Dynamite|150|Drop: Dark Iron Demolitionist
Blue Firework|150|Vendor
Green Firework|150|Vendor
Red Firework|150|Vendor
Gold Power Core|150|Trainer
Explosive Sheep|150|Trainer
Green Tinted Goggles|150|Trainer
Ice Deflector|155|Vendor
Iron Strut|160|Trainer
Discombobulator Ray|160|Drop (world or dungeon)
Goblin Jumper Cables|165|Drop (world or dungeon)
Satchel of Bronze Bombs|165|Vendor
Portable Bronze Mortar|165|Drop (world or dungeon)
Gyrochronatom|170|Trainer
SAF-T Bell|175|Vendor
Solid Blasting Powder|175|Trainer
Solid Dynamite|175|Trainer
Large Blue Rocket|175|Lunar Festival (rocket schematic; exact seller not confirmed)
Large Green Rocket|175|Lunar Festival (rocket schematic; exact seller not confirmed)
Large Purple Rocket|175|Lunar Festival (rocket schematic; exact seller not confirmed)
Large Red Rocket|175|Lunar Festival (rocket schematic; exact seller not confirmed)
Large White Rocket|175|Lunar Festival (rocket schematic; exact seller not confirmed)
Large Yellow Rocket|175|Lunar Festival (rocket schematic; exact seller not confirmed)
Compact Harvest Reaper Kit|175|Trainer
Gyromatic Micro-Adjustor|175|Trainer
Iron Grenade|175|Trainer
Clanking Cord|175|Vendor: Fizzlefuse, Durotar Supply and Logistics (180 Merchant's Favor, Friendly)
Gizmo Girdle|175|Vendor
Serrated Strap|175|Source not confirmed
Whimsical Waistwrap|175|Vendor
Bright-Eye Goggles|175|Drop (world or dungeon)
Shafety Sheep|175|Source not confirmed
Accurate Scope|180|Vendor
Advanced Target Dummy|185|Trainer
Flash Bomb|185|Drop (world or dungeon)
Craftsman's Monocle|185|Drop (world or dungeon)
EZ-Thro Fireproof Fuse|190|Vendor
Centaur Banner Deployment Device|190|Quest reward: Gizmo for Warug (Desolace), pick one of two
Big Iron Bomb|190|Trainer
Snowmaster 9000|190|Drop (world or dungeon)
EZ-Thro Bronze Mortar|190|Source not confirmed
Mithril Tube|195|Trainer
Goblin Land Mine|195|Drop (world or dungeon)
EZ-Thro Dynamite II|200|Vendor
Polished Truesilver Gears|200|Vendor
EZ-Thro Grenade|200|Source not confirmed
Large Seaforium Charge|200|Drop (world or dungeon)
Mechanical Repair Kit|200|Trainer
Unstable Trigger|200|Trainer
Bent Goggles|200|Vendor: Fizzlefuse, Durotar Supply and Logistics (180 Merchant's Favor, Friendly)
Dented Goggles|200|Vendor: Fizzlefuse, Durotar Supply and Logistics (180 Merchant's Favor, Friendly)
Floppy Goggles|200|Vendor
Stuckbutton Goggles|200|Vendor
Gnomish Cloaking Device|200|Drop (world or dungeon)
Mechanical Dragonling|200|Vendor
Goblin Rocket Fuel Recipe|205|Trainer
Inlaid Mithril Cylinder Plans|205|Trainer
Lil' Smoky|205|Drop: Gnomeregan (mob not named)
Pet Bombling|205|Drop: Mekgineer Thermaplugg, Gnomeregan
Soul Vessel|205|Vendor
Goblin Sapper Charge|205|Trainer
Fire Goggles|205|Trainer
Gnomish Shrink Ray|205|Trainer
Goblin Construction Helmet|205|Trainer
Goblin Mining Helmet|205|Vendor
Mithril Blunderbuss|205|Trainer
The Mortar: Reloaded|205|Source not confirmed
Hi-Impact Mithril Slugs|210|Trainer
Deadly Scope|210|Vendor
Gnomish Goggles|210|Trainer
Gnomish Net-o-Matic Projector|210|Trainer
SAF-T Casing|215|Source not confirmed
SAF-T Bomb|215|Drop: Wastewander Thief (1.1%)
Mithril Casing|215|Trainer
Mithril Frag Bomb|215|Trainer
Gnomish Harm Prevention Belt|215|Trainer
Catseye Ultra Goggles|220|Drop (world or dungeon)
Mithril Heavy-bore Rifle|220|Drop (world or dungeon)
Goblin Mortar|225|Source not confirmed
Ez-Thro Radiation Bomb|225|Vendor
High-Yield Radiation Bomb|225|Vendor
Hyperconductive Goldwap|225|Vendor
Whirling Truesilver Gearwall|225|Vendor
Blue Rocket Cluster|225|Source not confirmed
Green Rocket Cluster|225|Source not confirmed
Purple Rocket Cluster|225|Source not confirmed
Red Rocket Cluster|225|Source not confirmed
White Rocket Cluster|225|Source not confirmed
Yellow Rocket Cluster|225|Source not confirmed
Compact Critter Carrier|225|Vendor: Fizzlefuse, Durotar Supply and Logistics (270 Merchant's Favor, Honored)
Emergency Field Cloak|225|Vendor: Fizzlefuse, Durotar Supply and Logistics (270 Merchant's Favor, Honored)
Firework Launcher|225|Quest reward: Firework Launcher (Lunar Festival, level 45)
Gnomish Rocket Boots|225|Trainer
Goblin Rocket Boots|225|Drop (world or dungeon)
Parachute Cloak|225|Drop (world or dungeon)
Spellpower Goggles Xtreme|225|Drop (world or dungeon)
Goblin Bomb Dispenser|230|Trainer
Satchel of Iron Bombs|230|Vendor
Deepdive Helmet|230|Vendor
Gnomish Battle Chicken|230|Trainer
Rose Colored Goggles|230|Trainer
Hi-Explosive Bomb|235|Trainer
The Big One|235|Trainer
Gnomish Mind Control Cap|235|Trainer
EZ-Thro Tru-Trigger|240|Source not confirmed
Tru-Trigger Frag Bomb|240|Drop: Dunemaul Brute (1.1%)
Gnomish Death Ray|240|Trainer
Goblin Dragon Gun|240|Trainer
Sniper Scope|240|Drop (world or dungeon)
Mithril Gyro-Shot|245|Trainer
Goblin Rocket Helmet|245|Trainer
Green Lens|245|Trainer
Void-Powered Invoker's Vambraces|250|Source not confirmed
Void-Powered Protector's Vambraces|250|Source not confirmed
Void-Powered Slayer's Vambraces|250|Source not confirmed
Gnomish Army Knife|250|Vendor
Dense Blasting Powder|250|Trainer
Dense Dynamite|250|Trainer
Snake Burst Firework|250|Vendor
Pop-Up Shrub|250|Unconfirmed in Forever (Season of Discovery schematic)
Tinkerbox|250|Unconfirmed in Forever (Season of Discovery quest reward)
Mithril Mechanical Dragonling|250|Vendor
SAF-T Disposable Parachute|250|Vendor
Salt Shaker|250|Trainer
Creepy Censor Sensors|250|Not available to players (Wowhead)
World Enlarger|260|Drop (world or dungeon)
Truesilver Transformer|260|Vendor
Tinkerbox: Magnetic Displacement|260|Unconfirmed in Forever (Season of Discovery)
Tinkerbox: Nitro Boosts|260|Unconfirmed in Forever (Season of Discovery quest reward)
Tinkerbox: Teleport|260|Unconfirmed in Forever (Season of Discovery quest reward)
Gyrofreeze Ice Reflector|260|Vendor
Thorium Grenade|260|Vendor
Thorium Rifle|260|Drop (world or dungeon)
Thorium Widget|260|Vendor
Alarm-O-Bot|265|Drop (world or dungeon)
Goblin Jumper Cables XL|265|Drop (world or dungeon)
Lifelike Mechanical Toad|265|Drop (world or dungeon)
Spellpower Goggles Xtreme Plus|270|Drop (world or dungeon)
Loot-A-Rang|275|Vendor
SAF-T Tube|275|Drop: Thaurissan Firewalker, Burning Steppes
Large Blue Rocket Cluster|275|Source not confirmed
Large Green Rocket Cluster|275|Source not confirmed
Large Purple Rocket Cluster|275|Source not confirmed
Large Red Rocket Cluster|275|Source not confirmed
Large White Rocket Cluster|275|Source not confirmed
Large Yellow Rocket Cluster|275|Source not confirmed
Powerful Seaforium Charge|275|Vendor
SAF-T Clever Dynamite|275|Drop: Firegut Ogre, Burning Steppes (1.3%)
Major Recombobulator|275|Drop (world or dungeon)
Dark Iron Rifle|275|Drop (world or dungeon)
Firework Cluster Launcher|275|Quest reward: Cluster Launcher (Lunar Festival, level 55)
Masterwork Target Dummy|275|Vendor
Steam Tonk Controller|275|Quest reward: 40 Tickets (Darkmoon Faire)
Thorium Tube|275|Vendor
Tinker: Magnetic Displacement|280|Source not listed on Wowhead
Tinker: Nitro Boosts|280|Source not listed on Wowhead
Tinker: Teleport|280|Source not listed on Wowhead
Dimensional Ripper - Everlook|285|Source not confirmed
Ultrasafe Transporter - Gadgetzan|285|Source not confirmed
EZ-Thro Shell|285|Source not confirmed
EZ-Thro Thorium Grenade|285|Source not confirmed
Satchel of Dark Iron Bombs|285|Vendor
Dark Iron Bomb|285|Drop (world or dungeon)
Delicate Arcanite Converter|285|Vendor
Thorium Shells|285|Drop (world or dungeon)
Hyper-Radiant Flame Reflector|290|Drop (world or dungeon)
Master Engineer's Goggles|290|Drop (world or dungeon)
Voice Amplification Modulator|290|Drop (world or dungeon)
Anarchist's Workbench|300|Drop: Ezra Grimm, Stratholme
Semisafe Transporter: New Avalon|300|Unconfirmed in Forever (Season of Discovery schematic)
Swiftfeather Arrow|300|Source not confirmed
Swiftstrike Shot|300|Drop: Choice Ammunition, Mount Hyjal
Hyper Deluxe Sniper Rifle Mk XVII|300|Drop (mob not named on Wowhead)
SAF-T Ultra Precision Scope|300|Drop: Druid of the Claw (Wowhead also lists The Barrow Deeps)
Arcane Bomb|300|Drop (world or dungeon)
Arcanite Dragonling|300|Drop (world or dungeon)
Biznicks 247x128 Accurascope|300|Drop (world or dungeon)
Bloodvine Goggles|300|Vendor
Bloodvine Lens|300|Vendor
Core Marksman Rifle|300|Drop (world or dungeon)
Dimensional Transporter - Mt. Hyjal|300|Vendor
EZ and SAF Field Transporter: Mt. Hyjal|300|Drop: Blackmaw Headhunter
EZ-Thro Dark Bomb|300|Source not confirmed
EZ-Thro Field Transporter: Gadgetzan|300|Drop: Spectral Tutor, Scholomance
EZ-Thro Magnetic Displacer|300|Source not confirmed
EZ-Thro Mana Bomb|300|Source not confirmed
Field Repair Bot 74A|300|Source not confirmed
Flawless Arcanite Rifle|300|Drop (world or dungeon)
Force Reactive Disk|300|Drop (world or dungeon)
Gnomish Poultryizer|300|Vendor
Gnomish Weather Machine|300|Source not confirmed
SAF-T Emergency Ripper: Everlook|300|Drop: Crimson Inquisitor, Stratholme
SAF-T Nitro Boosts|300|Source not confirmed
SAF-T Teleport|300|Source not confirmed
Stealthman 52|300|Vendor
Ultra-Flash Shadow Reflector|300|Drop (world or dungeon)
Ultralight Goblin Glider|300|Vendor
Ultrasafe Rechargeable Battery|300|Vendor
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

-- recipes you know: read from the open Engineering window and remembered for next time
local seen = {}
local function scan()
  local line = try(GetTradeSkillLine)
  if line and line ~= "Engineering" then return end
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
  local st = sub("engineerKnown")
  for name in pairs(names) do seen[name] = true; st[name] = true end
end

local function noteTurnIn(questId)
  local title
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = try(C_QuestLog.GetTitleForQuestID, questId) end
  if type(title) ~= "string" then return end
  for _, g in ipairs(QUESTS) do
    for _, q in ipairs(g.list) do
      if q.n == title then sub("engineerQuests")[title] = true end
    end
  end
end
do
  local ef = CreateFrame("Frame")
  for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "QUEST_TURNED_IN" }) do pcall(ef.RegisterEvent, ef, ev) end
  ef:SetScript("OnEvent", function(_, ev, a) if ev == "QUEST_TURNED_IN" then pcall(noteTurnIn, a) else pcall(scan) end end)
end

function S.recipeKnown(r)
  if seen[r.name] or sub("engineerKnown")[r.name] then return true end
  return false
end

-- true, false, or nil when the addon cannot tell
local function questDone(q)
  if #q.ids > 0 and anyOf(q.ids, completed) then return true end
  if q.recipes then for _, rn in ipairs(q.recipes) do if S.recipeKnown({ name = rn }) then return true end end end
  if sub("engineerQuests")[q.n] then return true end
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
  if tier >= 4 then return GREEN .. "You have Artisan Engineering, the top tier.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill = nt.need[1]
  local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
  if rank and rank < needSkill then
    return "|cffe6b840Next tier (" .. NAMES[nt.key] .. ") needs Engineering " .. needSkill .. " (you have " .. rank .. ").|r", nt.key
  end
  return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(key)
  if openSess[key] ~= nil then return openSess[key] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.engineerOpen
  return (type(db) == "table" and db[key]) and true or false
end
local function setTierOpen(key, v)
  openSess[key] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.engineerOpen = FatchysClassHelperDB.engineerOpen or {}
    FatchysClassHelperDB.engineerOpen[key] = v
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
  if have then GameTooltip:AddLine("You know this schematic", 0.5, 0.88, 0.54) else GameTooltip:AddLine("You do not know this schematic yet", 0.88, 0.31, 0.31) end
  GameTooltip:AddLine("Engineering skill " .. r.skill, 0.6, 0.65, 0.7)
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
  y = put(y, width, GOLD .. "ENGINEERING|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Engineering on this character.|r")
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
    y, open3 = fold(y + 12, width, "sec:recipes", GOLD .. "ALL ENGINEERING SCHEMATICS|r", nil, { big = true, gap = 8 })
    if open3 then
      local anyScan = next(seen) ~= nil or next(sub("engineerKnown")) ~= nil
      local OK_ICON, NO_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t", "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"
      y = put(y, width, OK_ICON .. MUTED .. " you know it   |r" .. NO_ICON .. MUTED .. " you do not.  The number is the skill the lists give (older recipes: where skill-ups start; new Forever recipes: the skill they need). The right side says where you get it. Click a skill group to open or close it. Hover a schematic for more." .. (anyScan and "" or "  Open your Engineering window once so the addon can read which ones you know.") .. "|r", { small = true, gap = 6 })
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
    y = put(y + 6, width, MUTED .. "Sources: Warcraft Wiki (Forever engineering schematics) for the list and Wowhead Forever (engineering overview, item and quest pages) for trainers and quests. Reagent Bot is listed as a quest on the wiki but as a trainer recipe on Wowhead; the tab follows Wowhead. Many drop and vendor sources do not name the mob or NPC.|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
