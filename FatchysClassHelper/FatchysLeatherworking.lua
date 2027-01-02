-- FatchysLeatherworking.lua : the Leatherworking tab, shared by every class.
-- It shows only for a character that has Leatherworking. Sources: Warcraft Wiki (Forever pages), Warcraft Tavern, RankedBoost,
-- wow-professions.com, Icy Veins, MetaBot and Method.gg. Anything a source did not say is marked "not confirmed".

local S = {}
FatchysLeather = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

local TIER_SPELLS = { 2108, 3104, 3811, 10662 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if not id then return false end
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Leatherworking
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Leatherworking" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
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
  { key = "app", title = "Apprentice  (skill 1 to 75)", need = { 0, 0 }, info = "Costs about 10 copper. No level needed in Forever.",
    list = {
      { "Kamari", "Orgrimmar", "The Drag, Kodohide Leatherworkers shop", 63.1, 45.1 },
      { "Mak", "Thunder Bluff", "Armorers building, middle rise", 42.4, 43.1 },
      { "Dan Golthas", "Undercity", "Rogues' Quarter", 71.3, 59.8 },
      { "Chaw Stronghide", "Mulgore", "Bloodhoof Village, inside the Great Tent", 45.0, 61.4 },
      { "Waldor", "The Barrens", "Wailing Caverns, small cave above the entrance", 46.0, 35.8 },
      { "Shelene Rhobart", "Tirisfal Glades", "Death's Watch Waystation, south-east of Brill", 65.4, 60.1 },
      { "Indari Sunseam", "Zephras Isle", "Shen'dar Village", 44.6, 44.6 },
      { "Emerii Tallgust", "Zephras Isle", "Valanaar", 63.8, 80.4 },
    } },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 10 }, info = "Needs Leatherworking 50 and level 10. About 5 silver.",
    list = {
      { "Karolek", "Orgrimmar", "The Drag, Kodohide Leatherworkers shop", 62.0, 45.0 },
      { "Tarn", "Thunder Bluff", "Armorers building, middle rise", 42.5, 43.0 },
      { "Arthur Moore", "Undercity", "Rogues' Quarter", 70.6, 58.5 },
      { "Brawn", "Stranglethorn Vale", "Grom'gol Base Camp", 31.6, 28.8 },
      { "Krulmoo Fullmoon", "The Barrens", "Camp Taurajo", 44.8, 59.4 },
      { "Emerii Tallgust", "Zephras Isle", "Valanaar", 63.8, 80.4 },
    } },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 125, 20 }, info = "Needs Leatherworking 125 and level 20. About 50 silver. Only one Horde trainer teaches it.",
    list = { { "Una", "Thunder Bluff", "Armorers building, middle rise", 41.7, 42.7 } } },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 200, 35 }, info = "Needs Leatherworking 200 and level 35. About 5 gold. Only one trainer teaches it.",
    list = { { "Hahrana Ironhide", "Feralas", "Camp Mojache, main building across from the inn", 74.4, 43.1 } } },
}
local SPECS = {
  { title = "Specializations  (skill 225, level 40; pick one)", info = "Each one is a quest you do with the trainer. Tribal needs a Wild Leather Vest and Helmet. Doing one blocks the other two.",
    list = {
      { "Thorkaf Dragoneye", "Badlands", "Dragonscale Leatherworking (mail armor), Kargath", 62.6, 57.5 },
      { "Brumn Winterhoof", "Arathi Highlands", "Elemental Leatherworking, on a hill north of Stromgarde Keep", 28.2, 44.9 },
      { "Se'Jib", "Stranglethorn Vale", "Tribal Leatherworking, troll hut on stilts south of the river opposite the Mizjah Ruins", 36.5, 34.1 },
    } },
}

-- ===== quests (Horde can do these) =====
-- ids = quest ids that count as the same quest; a quest with no ids is noted by name the moment you hand it in
local QUESTS = {
  { title = "Camp item and bag patterns  (Forever)", list = {
    { ids = { 97969, 97958, 97906, 97934, 97922 }, recipes = { "Camp Tent" }, n = "Camping 101: Leatherworking", lvltext = "needs Leatherworking 20", who = "Indari Sunseam", zone = "Zephras Isle, Shen'dar Village", x = 44.6, y = 44.6,
      todo = "Raise Leatherworking to 20, then speak to her.", reward = "You learn to make a Camp Tent" },
    { ids = {}, recipes = { "Light Leather Reagent Bag" }, n = "Beasts of Thunder Ridge", lvl = 10, who = "Kamari", zone = "Orgrimmar, The Drag", x = 63.1, y = 45.1,
      todo = "Bring 5 Rough Lizard Hide (from the beasts in Thunder Ridge) and 2 Cured Light Hides.", reward = "Pattern: Light Leather Reagent Bag (6 slots)" },
    { ids = { 769 }, recipes = { "Kodo Hide Bag" }, n = "Kodo Hide Bag", lvltext = "needs Leatherworking 10", who = "Veren Tallstrider", zone = "Thunder Bluff",
      todo = "Bring 4 Light Leather and 4 Coarse Thread.", reward = "Pattern: Kodo Hide Bag" },
  } },
  { title = "Wild Leather chain  (Camp Mojache, Feralas, level 45)", note = "Plan on Leatherworking 225 for the whole chain. Do Wild Leather Armor first, then Shoulders, Vest and Helmet, then Boots and Leggings. Tribal Leatherworking needs the Vest and Helmet.", list = {
    { ids = { 2854 }, n = "Wild Leather Armor", lvl = 45, who = "Jangdor Swiftstrider", zone = "Feralas, Camp Mojache", x = 74.5, y = 42.9,
      todo = "Bring 10 Thick Leather.", reward = "Opens the rest of the chain" },
    { ids = { 2855 }, recipes = { "Wild Leather Shoulders" }, n = "Wild Leather Shoulders", lvl = 45, who = "Jangdor Swiftstrider", zone = "Feralas, Camp Mojache", x = 74.5, y = 42.9,
      todo = "Bring the armor pieces and the Wildvine he asks for.", reward = "Pattern: Wild Leather Shoulders" },
    { ids = { 2856 }, recipes = { "Wild Leather Vest" }, n = "Wild Leather Vest", lvl = 45, who = "Jangdor Swiftstrider", zone = "Feralas, Camp Mojache", x = 74.5, y = 42.9,
      todo = "Bring 2 Turtle Scale Breastplates, 2 pairs of Turtle Scale Gloves and a Wildvine.", reward = "Pattern: Wild Leather Vest" },
    { ids = { 2857 }, recipes = { "Wild Leather Helmet" }, n = "Wild Leather Helmet", lvl = 45, who = "Jangdor Swiftstrider", zone = "Feralas, Camp Mojache", x = 74.5, y = 42.9,
      todo = "Bring 2 Nightscape Tunics, 2 Nightscape Headbands and a Wildvine.", reward = "Pattern: Wild Leather Helmet" },
    { ids = { 2858 }, recipes = { "Wild Leather Boots" }, n = "Wild Leather Boots", lvl = 45, who = "Jangdor Swiftstrider", zone = "Feralas, Camp Mojache", x = 74.5, y = 42.9,
      todo = "Bring the armor pieces and the Wildvine he asks for.", reward = "Pattern: Wild Leather Boots" },
    { ids = { 2859 }, recipes = { "Wild Leather Leggings" }, n = "Wild Leather Leggings", lvl = 45, who = "Jangdor Swiftstrider", zone = "Feralas, Camp Mojache", x = 74.5, y = 42.9,
      todo = "Bring Turtle Scale Helms, Turtle Scale Bracers and a Wildvine.", reward = "Pattern: Wild Leather Leggings" },
    { ids = { 2860 }, recipes = { "Wild Leather Cloak" }, n = "Master of the Wild Leather", lvl = 45, who = "Jangdor Swiftstrider", zone = "Feralas, Camp Mojache", x = 74.5, y = 42.9,
      todo = "Finish the rest of the chain first.", reward = "Pattern: Wild Leather Cloak" },
  } },
  { title = "Specialization quests  (skill 225, level 40)", note = "Pick one. Doing one locks you out of the other two.", list = {
    { ids = { 5143, 5148, 85706 }, n = "Tribal Leatherworking", lvl = 55, who = "Se'Jib", zone = "Stranglethorn Vale",
      todo = "Bring Se'Jib a Wild Leather Vest and a Wild Leather Helmet. Needs Leatherworking 225." },
    { ids = { 5145 }, n = "Dragonscale Leatherworking", lvl = 40, who = "Thorkaf Dragoneye", zone = "Badlands",
      todo = "Talk to him at skill 225. What he asks for is not confirmed here." },
    { ids = { 5146 }, n = "Elemental Leatherworking", lvl = 40, who = "Brumn Winterhoof", zone = "Arathi Highlands",
      todo = "Talk to him at skill 225. What he asks for is not confirmed here." },
  } },
  { title = "Other pattern quests  (Forever)", list = {
    { ids = { 92817 }, recipes = { "Blue Suede Armor" }, n = "Leather Technique", lvl = 35, who = "Talra", zone = "Desolace, Gelkis Village", noway = true,
      todo = "Needs Friendly with the Gelkis Clan Centaur and one Barbaric Harness to hand in. Players report it will not take a soulbound harness. You pick Pattern: Blue Suede Armor or Pattern: Mystic Thick Armor Kit.", reward = "Pattern: Blue Suede Armor (or Mystic Thick Armor Kit)" },
    { ids = { 90854 }, n = "Leather for Inclement Weather", lvl = 57, who = "Zet'gan", zone = "Elderwild, Mount Hyjal", noway = true,
      todo = "Bring 2 Rugged Armor Kits and 1 Cured Rugged Hide. You pick Forgotten Trompers, Abandoned Boots, Pattern: Tooled Leather Armor or Pattern: Supple Scorpid Vest.", reward = "Pattern: Tooled Leather Armor and Pattern: Supple Scorpid Vest" },
  } },
}

-- ===== every Leatherworking recipe (skill 1 to 300) =====
-- one per line: name (what the crafting window calls it) | skill | where you get it
-- Source: Warcraft Wiki "Forever leatherworking patterns" (Forever), Warcraft Tavern and Wowhead Forever quest pages. A "?" there is shown as "Source not confirmed".
local RECIPE_DATA = [==[
Light Leather|1|You start with it
Light Armor Kit|1|You start with it
Handstitched Leather Boots|1|You start with it
Handstitched Leather Bracers|1|You start with it
Handstitched Leather Cloak|1|You start with it
Handstitched Leather Vest|1|You start with it
Handstitched Leather Pants|15|Trainer
Camp Tent|20|Quest: Camping 101 (Indari Sunseam, Shen'dar Village)
Handstitched Leather Belt|25|Trainer
Light Leather Quiver|25|Trainer
Small Leather Ammo Pouch|25|Trainer
Light Leather Reagent Bag|30|Quest: Beasts of Thunder Ridge (Kamari, Orgrimmar)
Cured Light Hide|30|Trainer
Rugged Leather Pants|30|Drop (world or dungeon)
Black Whelp Slippers|35|Vendor
Dark Leather Boots|35|Vendor
Moonglow Boots|35|Vendor: Alliance only (Ironforge). Horde can buy it on the Auction House
Murloc Scale Shoes|35|Vendor
Embossed Leather Vest|35|Trainer
Kodo Hide Bag|35|Quest: Kodo Hide Bag (Veren Tallstrider, Thunder Bluff)
Embossed Leather Cloak|40|Trainer
Embossed Leather Gloves|40|Trainer
White Leather Jerkin|40|Drop (world or dungeon)
Light Leather Bracers|45|Trainer
Azure Gustwoven Belt|50|Vendor
Azure Gustwoven Bracers|50|Vendor
Azure Windraveled Armguards|50|Vendor
Azure Windraveled Strap|50|Vendor
Cloudy Gustwoven Belt|50|Vendor
Cloudy Gustwoven Bracers|50|Vendor
Cloudy Windraveled Armguards|50|Vendor
Cloudy Windraveled Strap|50|Vendor
Fine Leather Cloak|50|Trainer
Embossed Leather Boots|50|Trainer
Embossed Leather Pants|50|Trainer
Fine Leather Gloves|50|Drop (world or dungeon)
Azure Gustwoven Boots|55|Vendor
Azure Gustwoven Gloves|55|Vendor
Azure Windraveled Footwraps|55|Vendor
Azure Windraveled Mitts|55|Vendor
Cloudy Gustwoven Boots|55|Vendor
Cloudy Gustwoven Gloves|55|Vendor
Cloudy Windraveled Footwraps|55|Vendor
Cloudy Windraveled Mitts|55|Vendor
Fine Leather Belt|55|Trainer
Azure Gustwoven Harness|60|Vendor
Azure Gustwoven Trousers|60|Vendor
Azure Windraveled Jerkin|60|Vendor
Azure Windraveled Pants|60|Vendor
Cloudy Gustwoven Harness|60|Vendor
Cloudy Gustwoven Trousers|60|Vendor
Cloudy Windraveled Jerkin|60|Vendor
Cloudy Windraveled Pants|60|Vendor
Brawler's Leather Belt|60|Vendor
Defender's Leather Belt|60|Vendor
Fine Leather Tunic|60|Trainer
Stormrider's Leather Belt|60|Vendor
Totemic Leather Belt|60|Vendor
Trapper's Leather Belt|60|Vendor
Wisdom's Leather Belt|60|Vendor
Deviate Scale Cloak|65|Vendor
Fine Leather Boots|65|Drop (world or dungeon)
Murloc Scale Belt|65|Drop (world or dungeon)
Light Leather Pants|70|Trainer
Murloc Scale Breastplate|70|Drop (world or dungeon)
Medium Leather|75|Trainer
Cured Medium Hide|75|Trainer
Medium Armor Kit|75|Trainer
Brawler's Leather Gloves|75|Drop (world or dungeon)
Dark Leather Tunic|75|Drop (world or dungeon)
Defender's Leather Gloves|75|Drop (world or dungeon)
Gray Leather Boots|75|Trainer
Hillman's Leather Vest|75|Drop (world or dungeon)
Stormrider's Leather Gloves|75|Drop (world or dungeon)
Totemic Leather Gloves|75|Drop (world or dungeon)
Trapper's Leather Gloves|75|Drop (world or dungeon)
Wisdom's Leather Gloves|75|Drop (world or dungeon)
Brawler's Leather Armor|80|Drop: dungeon mob (various dungeons)
Defender's Leather Armor|80|Drop: dungeon mob (various dungeons)
Stormrider's Leather Armor|80|Drop: dungeon mob (various dungeons)
Totemic Leather Armor|80|Drop: dungeon mob (various dungeons)
Trapper's Leather Armor|80|Drop: dungeon mob (various dungeons)
Wisdom's Leather Armor|80|Drop: dungeon mob (various dungeons)
Forceful Medium Armor Kit|80|Vendor
Mystic Medium Armor Kit|80|Vendor
Deviate Scale Gloves|80|Vendor
Fine Leather Pants|80|Drop (world or dungeon)
Brawler's Leather Boots|85|Vendor
Dark Leather Cloak|85|Trainer
Defender's Leather Boots|85|Vendor
Stormrider's Leather Boots|85|Vendor
Totemic Leather Boots|85|Vendor
Trapper's Leather Boots|85|Vendor
Wisdom's Leather Boots|85|Vendor
Dark Leather Pants|90|Trainer
Deviate Scale Belt|90|Quest: Deviate Eradication (Ebru, The Barrens)
Nimble Leather Gloves|95|Trainer
Toughened Leather Armor|95|Trainer
Hillman's Belt|95|Drop (world or dungeon)
Dark Leather Gloves|95|Drop (world or dungeon)
Brawler's Leather Hood|100|Drop (world or dungeon)
Dark Leather Belt|100|Trainer
Defender's Leather Hood|100|Drop (world or dungeon)
Fletcher's Gloves|100|Trainer
Stormrider's Leather Hood|100|Drop (world or dungeon)
Totemic Leather Hood|100|Drop (world or dungeon)
Trapper's Leather Hood|100|Drop (world or dungeon)
Wisdom's Leather Hood|100|Drop (world or dungeon)
Brawler's Leather Pants|105|Drop: dungeon boss (Shadowfang Keep or Wailing Caverns)
Defender's Leather Pants|105|Drop: dungeon boss (Shadowfang Keep or Wailing Caverns)
Stormrider's Leather Pants|105|Drop: dungeon boss (Shadowfang Keep or Wailing Caverns)
Totemic Leather Pants|105|Drop: dungeon boss (Shadowfang Keep or Wailing Caverns)
Trapper's Leather Pants|105|Drop: dungeon boss (Shadowfang Keep or Wailing Caverns)
Wisdom's Leather Pants|105|Drop: dungeon boss (Shadowfang Keep or Wailing Caverns)
Hillman's Shoulders|105|Trainer
Brawler's Leather Tunic|110|Vendor
Defender's Leather Tunic|110|Vendor
Earthen Leather Shoulders|110|Vendor
Hillman's Leather Boots|110|Drop (world or dungeon)
Stormrider's Leather Tunic|110|Vendor
Totemic Leather Tunic|110|Vendor
Toughened Leather Gloves|110|Trainer
Trapper's Leather Tunic|110|Vendor
Wisdom's Leather Tunic|110|Vendor
Dark Leather Shoulders|115|Drop (world or dungeon)
Pilferer's Gloves|115|Drop (world or dungeon)
Heavy Earthen Gloves|120|Drop (world or dungeon)
Hillman's Leather Gloves|120|Trainer
Heavy Leather|125|Trainer
Cured Heavy Hide|125|Trainer
Heavy Armor Kit|125|Trainer
Heavy Leather Ammo Pouch|125|Trainer
Heavy Quiver|125|Trainer
Hillman's Cloak|125|Trainer
Barbaric Gloves|125|Drop (world or dungeon)
Brawler's Leather Legguards|125|Drop (world or dungeon)
Defender's Leather Kilt|125|Drop (world or dungeon)
Stormrider's Leather Kilt|125|Drop (world or dungeon)
Totemic Leather Leggings|125|Drop (world or dungeon)
Trapper's Leather Legguards|125|Drop (world or dungeon)
Wisdom's Leather Leggings|125|Drop (world or dungeon)
Brawler's Leather Helm|130|Drop: dungeon mob (various dungeons)
Defender's Leather Helm|130|Drop: dungeon mob (various dungeons)
Stormrider's Leather Helm|130|Drop: dungeon mob (various dungeons)
Totemic Leather Helm|130|Drop: dungeon mob (various dungeons)
Trapper's Leather Helm|130|Drop: dungeon mob (various dungeons)
Wisdom's Leather Helm|130|Drop: dungeon mob (various dungeons)
Green Leather Armor|130|Vendor
Barbaric Bracers|130|Vendor
Forceful Heavy Armor Kit|135|Vendor
Green Leather Belt|135|Trainer
Guardian Pants|135|Trainer
Mystic Heavy Armor Kit|135|Vendor
Tanning Rack|140|Drop (world or dungeon)
Dusky Leather Leggings|140|Drop (world or dungeon)
Raptor Hide Harness|140|Drop (world or dungeon)
Barbaric Leggings|145|Vendor
Guardian Belt|145|Drop (world or dungeon)
Thick Murloc Armor|145|Drop (world or dungeon)
Heavy Leather Ball|150|Vendor
Mender's Leather Belt|150|Vendor
Prowler's Leather Belt|150|Vendor
Skirmisher's Leather Belt|150|Vendor
Skulker's Leather Belt|150|Vendor
Skycaller's Leather Belt|150|Vendor
Stalker's Leather Belt|150|Vendor
Warden's Leather Belt|150|Vendor
Barbaric Shoulders|150|Trainer
Dusky Leather Armor|150|Trainer
Green Whelp Armor|150|Drop (world or dungeon)
Guardian Armor|150|Drop (world or dungeon)
Frost Leather Cloak|155|Trainer
Green Leather Bracers|155|Trainer
Void-Touched Leather Gauntlets|160|Source not confirmed
Void-Touched Leather Gloves|160|Source not confirmed
Dusky Bracers|160|Trainer
Gem-studded Leather Belt|160|Drop (world or dungeon)
Guardian Cloak|160|Drop (world or dungeon)
Barbaric Harness|165|Trainer
Gloves of the Greatfather|165|Drop (world or dungeon)
Green Whelp Bracers|165|Vendor
Guardian Gloves|165|Trainer
Murloc Scale Bracers|165|Drop (world or dungeon)
Dusky Belt|170|Trainer
Guardian Leather Bracers|170|Drop (world or dungeon)
Cured Thick Hide|175|Trainer
Thick Leather|175|Trainer
Azure Gustwoven Hood|175|Vendor
Azure Gustwoven Spaulders|175|Vendor
Azure Windraveled Cover|175|Vendor
Azure Windraveled Drapes|175|Vendor
Cloudy Gustwoven Hood|175|Vendor
Cloudy Gustwoven Spaulders|175|Vendor
Cloudy Windraveled Cover|175|Vendor
Cloudy Windraveled Drapes|175|Vendor
Shadowskin Gloves|175|Vendor
Barbaric Belt|175|Drop (world or dungeon)
Comfortable Leather Hat|175|Drop (world or dungeon)
Dusky Boots|175|Drop (world or dungeon)
Mender's Leather Gloves|175|Vendor
Prowler's Leather Gloves|175|Vendor
Skirmisher's Leather Gloves|175|Vendor
Skulker's Leather Gloves|175|Vendor
Skycaller's Leather Gloves|175|Vendor
Stalker's Leather Gloves|175|Vendor
Swift Boots|175|Drop (world or dungeon)
Thick Armor Kit|175|Trainer
Warden's Leather Gloves|175|Vendor
Nightscape Headband|180|Trainer
Nightscape Tunic|180|Trainer
Turtle Scale Gloves|180|Drop (world or dungeon)
Forceful Thick Armor Kit|185|Vendor
Mystic Thick Armor Kit|185|Quest reward or vendor (Wowhead lists both)
Nightscape Shoulders|185|Vendor
Turtle Scale Bracers|185|Trainer
Turtle Scale Breastplate|185|Trainer
Big Voodoo Robe|190|Drop (world or dungeon)
Big Voodoo Mask|195|Drop (world or dungeon)
Tough Scorpid Bracers|195|Drop (world or dungeon)
Tough Scorpid Breastplate|195|Drop (world or dungeon)
Wild Leather Shoulders|195|Quest: Wild Leather Shoulders (Jangdor Swiftstrider, Camp Mojache)
Faintly Glowing Leather|200|Vendor
Mender's Leather Shoes|200|Drop (world or dungeon)
Mender's Mail Boots|200|Drop (world or dungeon)
Prowler's Leather Shoes|200|Drop: dungeon boss (various dungeons)
Skirmisher's Mail Boots|200|Drop: dungeon boss, or a Merchant's Favor vendor (sources disagree)
Skulker's Leather Shoes|200|Drop: Galgann Firehammer (Uldaman), Arcanist Doan (Scarlet Monastery) or Sergeant Bly (Zul'Farrak)
Skycaller's Leather Shoes|200|Drop (world or dungeon)
Skycaller's Mail Boots|200|Drop: dungeon boss (various dungeons)
Stalker's Mail Boots|200|Drop: dungeon boss (various dungeons)
Warden's Leather Shoes|200|Drop (world or dungeon)
Quickdraw Quiver|200|Trainer
Thick Leather Ammo Pouch|200|Trainer
Tough Scorpid Gloves|200|Drop (world or dungeon)
Wild Leather Helmet|200|Quest: Wild Leather Helmet (Jangdor Swiftstrider, Camp Mojache)
Wild Leather Vest|200|Quest: Wild Leather Vest (Jangdor Swiftstrider, Camp Mojache)
Nightscape Pants|205|Trainer
Turtle Scale Helm|205|Trainer
Mender's Mail Shoulders|210|Vendor
Skirmisher's Mail Shoulders|210|Vendor
Skycaller's Mail Shoulders|210|Vendor
Stalker's Mail Shoulders|210|Vendor
Mender's Leather Shoulders|210|Vendor
Nightscape Boots|210|Trainer
Prowler's Leather Shoulders|210|Vendor
Skulker's Leather Shoulders|210|Vendor
Skycaller's Leather Shoulders|210|Vendor
Tough Scorpid Boots|210|Drop (world or dungeon)
Turtle Scale Leggings|210|Trainer
Warden's Leather Shoulders|210|Vendor
Big Voodoo Pants|215|Drop (world or dungeon)
Big Voodoo Cloak|215|Drop (world or dungeon)
Tough Scorpid Shoulders|215|Drop (world or dungeon)
Tough Scorpid Leggings|220|Drop (world or dungeon)
Wild Leather Boots|220|Quest: Wild Leather Boots (Jangdor Swiftstrider, Camp Mojache)
Dragonscale Gauntlets|225|Dragonscale Leatherworking trainer
Mender's Mail Bracers|225|Vendor
Skirmisher's Mail Bracers|225|Vendor
Skycaller's Mail Bracers|225|Vendor
Stalker's Mail Bracers|225|Vendor
Wolfshead Helm|225|Tribal Leatherworking trainer (Se'Jib)
Rugged Leather|225|Trainer
Cured Rugged Hide|225|Trainer
Glowing Gneuro-Linked Cowl|225|Vendor
Glowing Hyperconductive Scale Coif|225|Vendor
Gneuro-Conductive Channeler's Hood|225|Vendor
Rad-Resistant Scale Hood|225|Vendor
Rugged Armor Kit|225|Trainer
Mender's Leather Bracers|225|Vendor
Prowler's Leather Bracers|225|Vendor
Skulker's Leather Bracers|225|Vendor
Skycaller's Leather Bracers|225|Vendor
Tough Scorpid Helm|225|Drop (world or dungeon)
Warden's Leather Bracers|225|Vendor
Wild Leather Cloak|225|Quest: Master of the Wild Leather (Feralas)
Wild Leather Leggings|225|Quest: Wild Leather Leggings (Jangdor Swiftstrider, Camp Mojache)
Gauntlets of the Sea|230|Trainer
Charged Scorpid Belt|230|Drop: Rage Scar Yeti
Supple Scorpid Boots|230|Drop: Dunemaul Ogre
Forceful Rugged Armor Kit|235|Vendor
Mystic Rugged Armor Kit|235|Vendor
Blue Suede Shoes|235|Drop: Dark Iron Taskmaster
Green Dragonscale Breastplate|235|Vendor
Mender's Leather Boots|235|Vendor
Mender's Mail Sabatons|235|Vendor
Prowler's Leather Boots|235|Vendor
Skirmisher's Mail Sabatons|235|Vendor
Skulker's Leather Boots|235|Vendor
Skycaller's Leather Boots|235|Vendor
Skycaller's Mail Sabatons|235|Vendor
Stalker's Mail Sabatons|235|Vendor
Tooled Leather Belt|235|Drop: Highborne Apparition
Warden's Leather Boots|235|Vendor
Wicked Leather Gauntlets|235|Vendor
Blue Suede Gloves|240|Drop: Deadwood Warrior
Charged Scorpid Helm|240|Drop: Incendosaur
Chimeric Gloves|240|Vendor
Heavy Scorpid Vest|240|Drop (world or dungeon)
Supple Scorpid Leggings|240|Drop: Ravasaur
Tooled Leather Boots|240|Drop: Deadwood Shaman
Wicked Leather Bracers|240|Drop (world or dungeon)
Green Dragonscale Leggings|245|Drop (world or dungeon)
Ironfeather Shoulders|245|Vendor
Living Shoulders|245|Vendor
Runic Leather Gauntlets|245|Drop (world or dungeon)
Volcanic Leggings|245|Drop (world or dungeon)
Cacophonous Chain Shoulderguards|250|Source not confirmed
Membrane of Dark Neurosis|250|Source not confirmed
Paranoia Mantle|250|Source not confirmed
Screaming Chain Pauldrons|250|Source not confirmed
Shoulderpads of Obsession|250|Source not confirmed
Shrieking Spaulders|250|Source not confirmed
Wailing Chain Mantle|250|Source not confirmed
Feathered Breastplate|250|Tribal Leatherworking trainer (Se'Jib)
Helm of Fire|250|Elemental Leatherworking trainer (Brumn Winterhoof)
Mender's Leather Gauntlets|250|Drop: dungeon boss (various dungeons)
Mender's Mail Gauntlets|250|Drop: dungeon boss (various dungeons)
Prowler's Leather Gauntlets|250|Drop: dungeon boss (various dungeons)
Skirmisher's Mail Gauntlets|250|Drop: dungeon boss (various dungeons)
Skulker's Leather Gauntlets|250|Drop: dungeon boss (various dungeons)
Skycaller's Leather Gauntlets|250|Drop: dungeon boss (various dungeons)
Skycaller's Mail Gauntlets|250|Drop: dungeon boss (various dungeons)
Stalker's Mail Gauntlets|250|Drop: dungeon boss (various dungeons)
Warden's Leather Gauntlets|250|Drop: dungeon boss (various dungeons)
Scarlet Huntsman's Clasp|250|Drop (world or dungeon)
Scarlet Huntsman's Wristguards|250|Drop (world or dungeon)
Scarlet Infiltrator's Belt|250|Drop (world or dungeon)
Scarlet Infiltrator's Bracers|250|Drop (world or dungeon)
Charged Scorpid Shoulders|250|Drop: Swamp Talker
Chimeric Boots|250|Drop (world or dungeon)
Frostsaber Boots|250|Vendor
Heavy Scorpid Gauntlets|250|Drop (world or dungeon)
Mender's Leather Waistguard|250|Vendor
Mender's Mail Belt|250|Vendor
Prowler's Leather Waistguard|250|Vendor
Runic Leather Bracers|250|Drop (world or dungeon)
Skirmisher's Mail Belt|250|Vendor
Skulker's Leather Waistguard|250|Vendor
Skycaller's Leather Waistguard|250|Vendor
Skycaller's Mail Belt|250|Vendor
Stalker's Mail Belt|250|Vendor
Stormshroud Pants|250|Vendor
Supple Scorpid Bracers|250|Drop: Groddoc Thunderer
Warbear Harness|250|Drop (world or dungeon)
Warden's Leather Waistguard|250|Vendor
Dragonscale Breastplate|255|Dragonscale Leatherworking trainer
Heavy Scorpid Bracers|255|Vendor
Blue Suede Pants|255|Drop: Primal Ooze
Charged Scorpid Bracers|255|Drop: Tar Creeper
Charged Scorpid Gauntlets|255|Drop: Skeletal Sorcerer
Chimeric Leggings|255|Drop (world or dungeon)
Heavy Scorpid Belt|255|Drop (world or dungeon)
Heavy Scorpid Boots|255|Drop: Shadowsworn Cultist
Runic Leather Belt|255|Drop (world or dungeon)
Supple Scorpid Belt|255|Drop: Blood Elf Surveyor
Supple Scorpid Shoulders|255|Drop: Jaedenar Adept
Tooled Leather Armor|255|Vendor, or the quest Leather for Inclement Weather
Wicked Leather Headband|255|Drop (world or dungeon)
Scarlet Huntsman's Boots|260|Drop (world or dungeon)
Scarlet Huntsman's Handguards|260|Drop (world or dungeon)
Scarlet Infiltrator's Gloves|260|Drop (world or dungeon)
Scarlet Infiltrator's Shoes|260|Drop (world or dungeon)
Blue Dragonscale Breastplate|260|Vendor
Blue Suede Shoulders|260|Drop: Scarlet Hunter
Charged Scorpid Vest|260|Drop: Spitelash Siren
Frostsaber Leggings|260|Drop (world or dungeon)
Heavy Scorpid Leggings|260|Drop (world or dungeon)
Living Green Dragonscale Breastplate|260|Vendor
Living Leggings|260|Drop (world or dungeon)
Stormshroud Armor|260|Drop (world or dungeon)
Supple Scorpid Helm|260|Drop: Shadowsworn Adept
Tooled Leather Gauntlets|260|Drop: Carrion Vulture
Volcanic Breastplate|260|Drop (world or dungeon)
Warbear Woolies|260|Vendor
Wicked Leather Boots|260|Drop: Entropic Beast
Black Dragonscale Breastplate|265|Vendor
Blue Suede Armor|265|Quest: Leather Technique (Gelkis Clan Centaur)
Chimeric Vest|265|Drop (world or dungeon)
Dawn Treaders|265|Vendor
Devilsaur Gauntlets|265|Vendor
Ironfeather Breastplate|265|Drop (world or dungeon)
Might of the Timbermaw|265|Vendor
Runic Leather Headband|265|Vendor
Tooled Leather Crown|265|Drop: Scorching Elemental
Wicked Leather Pants|265|Drop (world or dungeon)
Wildthorn Mail|270|Drop (world or dungeon)
Scarlet Huntsman's Legguards|270|Drop (world or dungeon)
Scarlet Infiltrator's Trousers|270|Drop (world or dungeon)
Blue Dragonscale Shoulders|270|Drop (world or dungeon)
Blue Suede Belt|270|Drop: Spitelash Battlemaster
Charged Scorpid Leggings|270|Drop: Unliving Mossflayer
Frostsaber Gloves|270|Drop (world or dungeon)
Heavy Scorpid Helm|270|Vendor
Living Green Dragonscale Leggings|270|Source not confirmed
Masterwork Volcanic Leggings|270|Drop (world or dungeon)
Stormshroud Shoulders|270|Drop (world or dungeon)
Supple Scorpid Vest|270|Vendor, or the quest Leather for Inclement Weather
Tooled Leather Bracers|270|Drop: Putrid Gargoyle
Wicked Leather Shoulders|270|Drop: Scourge Soldier
Living Green Dragonscale Gauntlets|270|Source not confirmed
Black Dragonscale Shoulders|270|Drop (world or dungeon)
Scarlet Ammo Pouch|275|Source not confirmed
Scarlet Quiver|275|Quest reward from Pin Cushion (Wowhead says it is not available to players yet)
Blue Suede Bracers|275|Drop: Blackrock Soldier
Runic Leather Pants|275|Drop (world or dungeon)
Tooled Leather Epaulets|275|Drop: Flamekin Sprite
Wicked Leather Belt|275|Drop (world or dungeon)
Green Dragonscale Gauntlets|280|Dragonscale Leatherworking trainer
Scarlet Huntsman's Chain|280|Drop (world or dungeon)
Scarlet Huntsman's Coif|280|Drop (world or dungeon)
Scarlet Huntsman's Pauldrons|280|Drop (world or dungeon)
Scarlet Infiltrator's Bandana|280|Drop (world or dungeon)
Scarlet Infiltrator's Shoulderpads|280|Drop (world or dungeon)
Scarlet Infiltrator's Vest|280|Drop (world or dungeon)
Blue Suede Hat|280|Drop: Winterfall Den Watcher
Charged Scorpid Boots|280|Drop: Deadwind Ogre Mage
Heavy Scorpid Shoulders|280|Drop (world or dungeon)
Supple Scorpid Sabatons|280|Drop: Plaguehound
Tooled Leather Pants|280|Drop: Sky Shadow
Volcanic Shoulders|280|Drop (world or dungeon)
Wicked Leather Armor|280|Drop (world or dungeon)
Gordok Ogre Suit|285|Drop: Dire Maul
Synthetic Gordok Ogre Suit|285|Source not confirmed
Bileblister Claws|285|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Broodwatcher's Clenchers|285|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Hivethrasher's Claws|285|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Scalegut Clenchers|285|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Honed Blue Dragonscale Breastplate|285|Vendor
Masterwork Volcanic Breastplate|285|Drop (world or dungeon)
Runic Leather Armor|285|Drop (world or dungeon)
Runic Leather Shoulders|285|Drop (world or dungeon)
Winter Boots|285|Vendor: Winter Veil vendors in Orgrimmar, Undercity, Thunder Bluff and the Alliance cities
Heavy Timbermaw Belt|290|Vendor
Bileblister Girdle|290|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Broodwatcher's Belt|290|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Hivethrasher's Girdle|290|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Scalegut Belt|290|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Black Dragonscale Leggings|290|Drop (world or dungeon)
Devilcore Gauntlets|290|Drop (world or dungeon)
Devilsaur Leggings|290|Drop (world or dungeon)
Frostsaber Tunic|290|Drop (world or dungeon)
Girdle of Insight|290|Drop (world or dungeon)
Hardened Black Dragonscale Breastplate|290|Vendor
Living Breastplate|290|Drop (world or dungeon)
Mongoose Boots|290|Drop (world or dungeon)
Red Dragonscale Breastplate|290|Drop (world or dungeon)
Stormshroud Gloves|290|Drop (world or dungeon)
Swift Flight Bracers|290|Drop (world or dungeon)
Storm Gauntlets|295|Drop (world or dungeon)
Bileblister Boots|295|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Broodwatcher's Treaders|295|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Hivethrasher's Boots|295|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Scalegut Treaders|295|Vendor: Aendel Windspear (Cenarion Circle, Southwind Village, Silithus)
Corehound Boots|295|Vendor
Honed Blue Dragonscale Shoulders|295|Drop (world or dungeon)
Timbermaw Brawlers|295|Vendor
Helm of the Great Chief|300|Drop (world or dungeon)
Invulnerable Mail|300|Drop (world or dungeon)
Sewing Machine|300|Drop: Vectus (Scholomance), as a blueprint
Heavy Timbermaw Boots|300|Vendor
Elderwild Pants|300|Drop: Blackthorne Ranger (also a zone drop in The Barrow Deeps)
Elderwild Waistcord|300|Drop (the mob is not listed)
Eternity Pauldrons|300|Drop: Druid of the Claw
Mourning Handguards|300|Drop: Steelbark Ancient
Outlaw's Collar|300|Drop: Steelbark Ancient
Tranquil Wristguards|300|Drop (the mob is not listed)
Wild Leather Armor Kit|300|Drop: Druid of the Talon (also a zone drop in The Barrow Deeps)
Blue Dragonscale Leggings|300|Dragonscale Leatherworking trainer
Golden Mantle of the Dawn|300|Vendor
Grimstitch Boots|300|Vendor
Grimstitch Gloves|300|Vendor
Grimstitch Pants|300|Vendor
Grimstitch Spaulders|300|Vendor
Grovekeeper Boots|300|Vendor
Grovekeeper Gauntlets|300|Vendor
Grovekeeper Grips|300|Vendor
Grovekeeper Handguards|300|Vendor
Grovekeeper Kilt|300|Vendor
Grovekeeper Leggings|300|Vendor
Grovekeeper Legguards|300|Vendor
Grovekeeper Mantle|300|Vendor
Grovekeeper Mitts|300|Vendor
Grovekeeper Pauldrons|300|Vendor
Grovekeeper Sandals|300|Vendor
Grovekeeper Shoulderpads|300|Vendor
Grovekeeper Spaulders|300|Vendor
Grovekeeper Stompers|300|Vendor
Grovekeeper Treads|300|Vendor
Grovekeeper Trousers|300|Vendor
Spiritcaller Boots|300|Vendor
Spiritcaller Epaulets|300|Vendor
Spiritcaller Gauntlets|300|Vendor
Spiritcaller Gloves|300|Vendor
Spiritcaller Greaves|300|Vendor
Spiritcaller Grips|300|Vendor
Spiritcaller Kilt|300|Vendor
Spiritcaller Leggings|300|Vendor
Spiritcaller Mantle|300|Vendor
Spiritcaller Pants|300|Vendor
Spiritcaller Spaulders|300|Vendor
Spiritcaller Treads|300|Vendor
Wildstalker's Gauntlets|300|Vendor
Wildstalker's Greaves|300|Vendor
Wildstalker's Legguards|300|Vendor
Wildstalker's Spaulders|300|Vendor
Black Dragonscale Boots|300|Vendor
Black Dragonscale Helm|300|Drop: Blackhand Assassin
Blood Tiger Breastplate|300|Vendor
Blood Tiger Shoulders|300|Vendor
Blue Dragonscale Helm|300|Drop: The Shaper's Terrace (as listed on Method.gg)
Brilliant Chromatic Cloak|300|Drop (world or dungeon)
Chromatic Cloak|300|Drop (world or dungeon)
Chromatic Gauntlets|300|Vendor
Core Armor Kit|300|Drop (world or dungeon)
Corehound Belt|300|Vendor
Dawn Armor|300|Drop: Gordok Ogre-Mage
Devilcore Leggings|300|Drop (world or dungeon)
Girdle of Arcane Insight|300|Drop (world or dungeon)
Hardened Black Dragonscale Leggings|300|Drop (world or dungeon)
Hardened Black Dragonscale Shoulders|300|Drop (world or dungeon)
Hide of the Wild|300|Drop (world or dungeon)
Ironfeather Leggings|300|Drop: Firebrand Invoker
Lava Belt|300|Vendor
Living Crown|300|Drop: Warpwood Treant
Mastercrafted Shifting Cloak|300|Drop (world or dungeon)
Masterwork Volcanic Shoulders|300|Drop (world or dungeon)
Molten Belt|300|Vendor
Molten Helm|300|Vendor
Primal Batskin Bracers|300|Vendor
Primal Batskin Gloves|300|Vendor
Primal Batskin Jerkin|300|Vendor
Pristine Scorpid Leggings|300|Drop: Spectral Researcher
Red Dragonscale Leggings|300|Drop: Crimson Battle Mage
Shifting Cloak|300|Drop (world or dungeon)
Swift Flight Vambraces|300|Drop (world or dungeon)
Timbermaw Tunic|300|Drop: Blackmaw Druid
Warbear Helm|300|Drop: Eldreth Seether (Dire Maul)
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

-- recipes you know: read from the open Leatherworking window and remembered for next time
local seen = {}
local function scan()
  local line = try(GetTradeSkillLine)
  if line and line ~= "Leatherworking" then return end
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
  local st = sub("leatherKnown")
  for name in pairs(names) do seen[name] = true; st[name] = true end
end

local function noteTurnIn(questId)
  local title
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = try(C_QuestLog.GetTitleForQuestID, questId) end
  if type(title) ~= "string" then return end
  for _, g in ipairs(QUESTS) do
    for _, q in ipairs(g.list) do
      if q.n == title then sub("leatherQuests")[title] = true end
    end
  end
end
do
  local ef = CreateFrame("Frame")
  for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "QUEST_TURNED_IN" }) do pcall(ef.RegisterEvent, ef, ev) end
  ef:SetScript("OnEvent", function(_, ev, a) if ev == "QUEST_TURNED_IN" then pcall(noteTurnIn, a) else pcall(scan) end end)
end

function S.recipeKnown(r)
  if seen[r.name] or sub("leatherKnown")[r.name] then return true end
  return false
end

-- true, false, or nil when the addon cannot tell
local function questDone(q)
  if #q.ids > 0 and anyOf(q.ids, completed) then return true end
  if q.recipes then for _, rn in ipairs(q.recipes) do if S.recipeKnown({ name = rn }) then return true end end end
  if sub("leatherQuests")[q.n] then return true end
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
  if tier >= 4 then return GREEN .. "You have Artisan Leatherworking, the top tier.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill = nt.need[1]
  local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
  if rank and rank < needSkill then
    return "|cffe6b840Next tier (" .. NAMES[nt.key] .. ") needs Leatherworking " .. needSkill .. " (you have " .. rank .. ").|r", nt.key
  end
  return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(key)
  if openSess[key] ~= nil then return openSess[key] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.leatherOpen
  return (type(db) == "table" and db[key]) and true or false
end
local function setTierOpen(key, v)
  openSess[key] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.leatherOpen = FatchysClassHelperDB.leatherOpen or {}
    FatchysClassHelperDB.leatherOpen[key] = v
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
  if have then GameTooltip:AddLine("You know this pattern", 0.5, 0.88, 0.54) else GameTooltip:AddLine("You do not know this pattern yet", 0.88, 0.31, 0.31) end
  GameTooltip:AddLine("Needs Leatherworking skill " .. r.skill, 0.6, 0.65, 0.7)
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
  y = put(y, width, GOLD .. "LEATHERWORKING|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Leatherworking on this character.|r")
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
    y, open3 = fold(y + 12, width, "sec:recipes", GOLD .. "ALL LEATHERWORKING RECIPES|r", nil, { big = true, gap = 8 })
    if open3 then
      local anyScan = next(seen) ~= nil or next(sub("leatherKnown")) ~= nil
      local OK_ICON, NO_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t", "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"
      y = put(y, width, OK_ICON .. MUTED .. " you know it   |r" .. NO_ICON .. MUTED .. " you do not.  The number is the skill it needs and the right side says where you get it. Click a skill group to open or close it. Hover a recipe for more." .. (anyScan and "" or "  Open your Leatherworking window once so the addon can read which ones you know.") .. "|r", { small = true, gap = 6 })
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
    y = put(y + 6, width, MUTED .. "Sources: Warcraft Wiki (Forever leatherworking patterns), Method.gg, Warcraft Tavern, wow-professions.com, RankedBoost and MetaBot. Recipes marked Source not confirmed had no source on those pages. Alliance-only patterns are left out. Trainers without coordinates are marked too.|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
