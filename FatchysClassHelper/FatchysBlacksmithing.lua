-- FatchysBlacksmithing.lua : the Blacksmith tab, shared by every class.
-- It shows only for a character that has Blacksmithing: where the trainers are, and the Blacksmithing quests a Horde can do.
-- Trainer places and quest start places are from Wowhead Forever and outof.games (Forever).

local S = {}
FatchysSmith = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

-- ===== does this character have Blacksmithing, and how far along =====
local TIER_SPELLS = { 2018, 3100, 3538, 9785 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Blacksmithing
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Blacksmithing" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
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
-- need = { skill, level } to train that tier
local TIERS = {
  { key = "app", title = "Apprentice  (skill 1 to 75)", need = { 0, 1 }, info = "Anyone can learn it, no level needed in Forever.",
    list = {
      { "Ug'thok", "Orgrimmar", "Valley of Honor", 80.8, 23.7 },
      { "Thrag Stonehoof", "Thunder Bluff", "Karn's Smithy", 39.4, 56.7 },
      { "Basil Frye", "Undercity", "War Quarter", 60.2, 29.1 },
      { "Dwukk", "Durotar", "Razor Hill", 52.0, 40.7 },
      { "Gur'dok", "Riverglades", "Rog'mar", 60.0, 46.3 },
      { "Guillaume Sorouy", "Silverpine Forest", "The Sepulcher, inside the crypt", 43.2, 41.1 },
      { "Angus Hammerhand", "Tirisfal Glades", "Bandarion Keep", 21.2, 45.7 },
      { "Aedi Thriceforged", "Zephras Isle", "Shen'dar Village", 44.9, 44.4 },
      { "Daeann Steelwind", "Zephras Isle", "Valanaar", 65.5, 80.3 },
    } },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 10 }, info = "Needs Blacksmithing 50 and level 10.",
    list = {
      { "Snarl", "Orgrimmar", "Valley of Honor, outside the Burning Anvil", 79.6, 23.3 },
      { "Karn Stonehoof", "Thunder Bluff", "Karn's Smithy", 39.4, 55.1 },
      { "James Van Brunt", "Undercity", "War Quarter", 61.3, 30.6 },
      { "Traugh", "The Barrens", "The Crossroads", 51.3, 28.9 },
      { "Angus Hammerhand", "Tirisfal Glades", "Bandarion Keep", 21.2, 45.7 },
      { "Daeann Steelwind", "Zephras Isle", "Valanaar", 65.5, 80.3 },
    } },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 125, 20 }, info = "Needs Blacksmithing 125 and level 20.",
    list = {
      { "Saru Steelfury", "Orgrimmar", "Valley of Honor, inside the Burning Anvil", 82.4, 23.0 },
    } },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 200, 35 }, info = "Needs Blacksmithing 200 and level 35. Only this one trainer teaches it.",
    list = {
      { "Brikk Keencraft", "Stranglethorn Vale", "Booty Bay, in the house at the end of the trail behind the shops", 29.0, 75.6 },
    } },
}

local SPECS = {
  { title = "Specialization  (skill 200, level 40)", info = "Pick one. You learn it by doing the quest below.",
    list = {
      { "Okothos Ironrager", "Orgrimmar", "Armorsmith trainer, Valley of Honor", 79.8, 24.1 },
      { "Borgosh Corebender", "Orgrimmar", "Weaponsmith trainer, Valley of Honor", 79.4, 23.7 },
    } },
  { title = "Weaponsmith branches  (Weaponsmith first, skill 200)", info = "All three are in Everlook, Winterspring.",
    list = {
      { "Seril Scourgebane", "Winterspring", "Master Swordsmith", 61.2, 37.2 },
      { "Kilram", "Winterspring", "Master Axesmith", 61.2, 37.0 },
      { "Lilith the Lithe", "Winterspring", "Master Hammersmith", 61.2, 37.2 },
    } },
}

-- ===== quests (Horde can do these) =====
-- ids = every quest id that counts as the same quest in Forever; lvl = level you can pick it up
local QUESTS = {
  { title = "Become an Armorsmith or Weaponsmith  (level 40)", list = {
    { ids = { 5301, 85712 }, n = "The Art of the Armorsmith", lvl = 40, who = "Okothos Ironrager", zone = "Orgrimmar", x = 79.8, y = 23.8,
      todo = "Make 4 Ornate Mithril Helms, 2 Ornate Mithril Boots and 1 Ornate Mithril Breastplate and hand them in." },
    { ids = { 5302, 82665 }, n = "The Way of the Weaponsmith", lvl = 40, who = "Borgosh Corebender", zone = "Orgrimmar", x = 79.6, y = 23.6,
      todo = "Make 4 Moonsteel Broadswords, 4 Massive Iron Axes, 2 Heavy Mithril Axes and 2 Big Black Maces and hand them in." },
  } },
  { title = "Weaponsmith branches in Everlook, Winterspring  (level 60)", list = {
    { ids = { 5307 }, n = "Corruption (Master Swordsmith)", lvl = 60, who = "Seril Scourgebane", zone = "Winterspring", x = 61.2, y = 37.2,
      todo = "Kill the Black Guard Swordsmith in Stratholme, take the Insignia of the Black Guard back to Seril." },
    { ids = { 5306 }, n = "Snakestone of the Shadow Huntress (Master Axesmith)", lvl = 60, who = "Kilram", zone = "Winterspring", x = 61.2, y = 37.0,
      todo = "Kill Shadow Hunter Vosh'gajin in Blackrock Spire, take his Snakestone back to Kilram." },
    { ids = { 5305 }, n = "Sweet Serenity (Master Hammersmith)", lvl = 60, who = "Lilith the Lithe", zone = "Winterspring", x = 61.2, y = 37.2,
      todo = "Kill the Crimson Hammersmith in Stratholme, take his Apron back to Lilith." },
  } },
  { title = "Barbaric Iron plans  (Orgrimmar, levels 32 to 36)", list = {
    { ids = { 2751 }, n = "Barbaric Battlements", lvl = 32, who = "Orokk Omosh", zone = "Orgrimmar", x = 79.4, y = 22.4,
      todo = "Bring 2 Patterned Bronze Bracers, 2 Bronze Greatswords and 2 Sharp Claws.", reward = "Plans: Barbaric Iron Breastplate" },
    { ids = { 2752 }, n = "On Iron Pauldrons", lvl = 32, who = "Orokk Omosh", zone = "Orgrimmar", x = 79.4, y = 22.4,
      todo = "Bring 4 Bronze Battleaxes and 4 Bronze Warhammers.", reward = "Plans: Barbaric Iron Shoulders" },
    { ids = { 2753 }, n = "Trampled Under Foot", lvl = 36, who = "Orokk Omosh", zone = "Orgrimmar", x = 79.4, y = 22.4,
      todo = "Bring 4 Green Iron Helms, 4 Green Iron Bracers and 2 Green Iron Leggings.", reward = "Plans: Barbaric Iron Boots" },
    { ids = { 2754 }, n = "Horns of Frenzy", lvl = 36, who = "Orokk Omosh", zone = "Orgrimmar", x = 79.4, y = 22.4,
      todo = "Bring 2 Solid Iron Mauls, 2 Silvered Bronze Boots and 2 Silvered Bronze Gauntlets.", reward = "Plans: Barbaric Iron Helm" },
    { ids = { 2755 }, n = "Joys of Omosh", lvl = 36, who = "Orokk Omosh", zone = "Orgrimmar", x = 79.4, y = 22.4,
      todo = "Watch and learn the Omosh Dance of Joy.", reward = "Plans: Barbaric Iron Gloves" },
  } },
  { title = "Orcish War Leggings  (Orgrimmar, level 40)", list = {
    { ids = { 2756 }, n = "The Old Ways", lvl = 40, who = "Aturk the Anvil", zone = "Orgrimmar", x = 80.6, y = 23.2,
      todo = "Bring 4 Steel Breastplates and 4 Steel Plate Helms.", reward = "Plans: Orcish War Leggings" },
  } },
  { title = "Mithril chain: Booty Bay, Stranglethorn, Gadgetzan  (levels 40 to 50)", list = {
    { ids = { 2757 }, n = "Booty Bay or Bust!", lvl = 40, who = "Ox", zone = "Orgrimmar", x = 80.4, y = 23.2,
      todo = "Go and speak with McGavan in Booty Bay (Stranglethorn Vale, 28.8, 75.4)." },
    { ids = { 2760 }, n = "The Mithril Order", lvl = 40, who = "McGavan", zone = "Stranglethorn Vale", x = 28.8, y = 75.4,
      todo = "Speak with Galvan the Ancient in Stranglethorn Vale (50.6, 20.4)." },
    { ids = { 2761 }, n = "Smelt On, Smelt Off", lvl = 45, who = "Galvan the Ancient", zone = "Stranglethorn Vale", x = 50.6, y = 20.4,
      todo = "Bring 40 Mithril Bars and 40 Iron Bars.", reward = "Plans: Ornate Mithril Pants" },
    { ids = { 2762 }, n = "The Great Silver Deceiver", lvl = 45, who = "Galvan the Ancient", zone = "Stranglethorn Vale", x = 50.6, y = 20.4,
      todo = "Bring 40 Mithril Bars and 5 Truesilver Bars.", reward = "Plans: Ornate Mithril Gloves" },
    { ids = { 2763 }, n = "The Art of the Imbue", lvl = 45, who = "Galvan the Ancient", zone = "Stranglethorn Vale", x = 50.6, y = 20.4,
      todo = "Bring 40 Mithril Bars and 4 Citrines.", reward = "Plans: Ornate Mithril Shoulders" },
    { ids = { 2764 }, n = "Galvan's Finest Pupil", lvl = 45, who = "Galvan the Ancient", zone = "Stranglethorn Vale", x = 50.6, y = 20.4,
      todo = "Speak with Trenton Lighthammer in Gadgetzan (Tanaris, 51.4, 28.6)." },
    { ids = { 2771 }, n = "A Good Head On Your Shoulders", lvl = 45, who = "Trenton Lighthammer", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 2 Mithril Coifs and 1 Ornate Mithril Shoulder.", reward = "Ornate Mithril Helm" },
    { ids = { 2772 }, n = "The World At Your Feet", lvl = 45, who = "Trenton Lighthammer", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 2 Heavy Mithril Boots and 1 Ornate Mithril Pants.", reward = "Ornate Mithril Boots" },
    { ids = { 2773 }, n = "The Mithril Kid", lvl = 45, who = "Trenton Lighthammer", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 2 Heavy Mithril Breastplates and 1 Ornate Mithril Gloves.", reward = "Ornate Mithril Breastplate" },
    { ids = { 3321 }, n = "Did You Lose This?", lvl = 50, who = "Trenton Lighthammer", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Wait for Trenton to finish his work.", reward = "Glimmering Mithril Insignia" },
    { ids = { 2765 }, n = "Expert Blacksmith!", lvl = 45, who = "Galvan the Ancient", zone = "Stranglethorn Vale", x = 50.6, y = 20.4,
      todo = "Claim your reward from Galvan.", reward = "Signet of Expertise" },
  } },
  { title = "Imperial Plate plans from Derotain Mudsipper  (Gadgetzan, level 60)", list = {
    { ids = { 7652 }, n = "A Blue Light Bargain", lvl = 60, who = "Derotain Mudsipper", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "He offers the Imperial Plate recipes for thorium bars. The quests below are the pieces." },
    { ids = { 7655 }, n = "Imperial Plate Bracer", lvl = 60, who = "Derotain Mudsipper", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 20 Thorium Bars.", reward = "Plans: Imperial Plate Bracers" },
    { ids = { 7653 }, n = "Imperial Plate Belt", lvl = 60, who = "Derotain Mudsipper", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 20 Thorium Bars.", reward = "Plans: Imperial Plate Belt" },
    { ids = { 7659 }, n = "Imperial Plate Shoulders", lvl = 60, who = "Derotain Mudsipper", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 20 Thorium Bars.", reward = "Plans: Imperial Plate Shoulders" },
    { ids = { 7654 }, n = "Imperial Plate Boots", lvl = 60, who = "Derotain Mudsipper", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 40 Thorium Bars.", reward = "Plans: Imperial Plate Boots" },
    { ids = { 7657 }, n = "Imperial Plate Helm", lvl = 60, who = "Derotain Mudsipper", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 50 Thorium Bars.", reward = "Plans: Imperial Plate Helm" },
    { ids = { 7656 }, n = "Imperial Plate Chest", lvl = 60, who = "Derotain Mudsipper", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 60 Thorium Bars.", reward = "Plans: Imperial Plate Chest" },
    { ids = { 7658 }, n = "Imperial Plate Leggings", lvl = 60, who = "Derotain Mudsipper", zone = "Tanaris", x = 51.4, y = 28.6,
      todo = "Bring 60 Thorium Bars.", reward = "Plans: Imperial Plate Leggings" },
  } },
  { title = "Armorsmith quests in Winterspring  (level 60)", list = {
    { ids = { 5103 }, n = "Hot Fiery Death", lvl = 60, start = "Start: Human Remains in Blackrock Spire (from level 55). Hand in: Malyfous Darkhammer, Everlook, Winterspring (61.0, 38.8)",
      who = "Malyfous Darkhammer", zone = "Winterspring", x = 61.0, y = 38.8,
      todo = "Pick up the gauntlets from the Human Remains and take them to Malyfous. It leads to Fiery Plate Gauntlets below." },
    { ids = { 5124 }, n = "Fiery Plate Gauntlets", lvl = 60, who = "Malyfous Darkhammer", zone = "Winterspring", x = 61.0, y = 38.8, need = "Armorsmith",
      todo = "Bring 6 Enchanted Thorium Bars, 2 Essence of Fire, 4 Star Rubies and the Unfired Plate Gauntlets.", reward = "Plans: Fiery Plate Gauntlets" },
    { ids = { 5127 }, n = "Lorax's Tale, then The Demon Forge", lvl = 60, who = "Lorax", zone = "Winterspring", x = 63.9, y = 73.8, need = "Armorsmith",
      todo = "Listen to Lorax, then kill Goraluk Anvilcrack in Upper Blackrock Spire and bring Lorax the Soul Stained Pike and the Unforged Rune Covered Breastplate.", reward = "Plans: Demon Forged Breastplate" },
  } },
  { title = "New in Forever  (quest ids not found, so done is judged by the recipe)", list = {
    { ids = { 96874 }, recipes = { "Rough Copper Chain Boots" }, n = "This Is Spinal Axe", lvl = 10, who = "Ug'thok", zone = "Orgrimmar", x = 80.8, y = 23.7,
      todo = "Bring Ug'thok the items he asks for.", reward = "Plans: Rough Copper Chain Boots" },
    { ids = { 92818 }, recipes = { "Iron Morningstar", "Hard Gold Gauntlet" }, n = "Big, No, MASSIVE Iron Axes", lvl = 35, start = "Start: Grolkar, Magram Village (Desolace). Needs Friendly with the Magram Clan Centaur and 2 Massive Iron Axes", who = "Grolkar", zone = "Desolace", noway = true,
      todo = "You pick one plan as the reward. Both plans are also sold in Desolace for Carved Centaur Totems, by Gorhak (15 totems) and Molkar (60 totems).", reward = "Plans: Iron Morningstar or Plans: Hard Gold Gauntlet" },
  } },
  { title = "Dungeon quests  (level 60)", list = {
    { ids = { 7649 }, n = "Enchanted Thorium Platemail: Volume I", lvl = 60, start = "Start: the Enchanted Thorium Platemail book (you combine two halves)", who = "Lorekeeper Lydros", zone = "Dire Maul", x = 0, y = 0, noway = true,
      todo = "Combine the Top and Bottom Half of Advanced Armorsmithing: Volume I. The halves drop from Goraluk Anvilcrack (Upper Blackrock Spire) and King Gordok (Dire Maul North). Hand the book to Lorekeeper Lydros in the Athenaeum, Dire Maul West.", reward = "Plans: Enchanted Thorium Breastplate" },
    { ids = { 7650 }, n = "Enchanted Thorium Platemail: Volume II", lvl = 60, start = "Start: the Enchanted Thorium Platemail book (you combine two halves)", who = "Lorekeeper Lydros", zone = "Dire Maul", x = 0, y = 0, noway = true,
      todo = "Combine the Top and Bottom Half of Advanced Armorsmithing: Volume II. The top half drops from Rattlegore in Scholomance; where the bottom half drops is not confirmed. Hand the book to Lorekeeper Lydros in the Athenaeum, Dire Maul West.", reward = "Plans: Enchanted Thorium Leggings" },
    { ids = { 7651 }, n = "Enchanted Thorium Platemail: Volume III", lvl = 60, start = "Start: the Enchanted Thorium Platemail book (you combine two halves)", who = "Lorekeeper Lydros", zone = "Dire Maul", x = 0, y = 0, noway = true,
      todo = "Combine the Top and Bottom Half of Advanced Armorsmithing: Volume III; where the halves drop is not confirmed. Hand the book to Lorekeeper Lydros in the Athenaeum, Dire Maul West.", reward = "Plans: Enchanted Thorium Helm" },
  } },
}

-- ===== every Blacksmithing recipe (skill 1 to 300) =====
-- one per line: name (what the crafting window calls it) | skill | where you get it | 1 if epic
-- List and sources: Warcraft Wiki "Forever blacksmithing plans", Warcraft Tavern (Forever plans guide), Wowhead Forever. Purple = marked Epic on RankedBoost (Forever). Quality changed in Forever, so no Classic guesses: any recipe you open in your crafting window also turns purple if the game itself says it is epic.
local RECIPE_DATA = [==[
Copper Rod|1|Learned automatically|0
Rough Copper Vest|1|Trainer (you start with it)|0
Rough Sharpening Stone|1|Trainer (you start with it)|0
Rough Weightstone|15|Trainer|0
Copper Chain Pants|15|Trainer|0
Copper Mace|15|Trainer|0
Copper Bracers|20|Trainer|0
Sharpening Wheel|20|Trainer|0
Copper Axe|20|Trainer|0
Copper Chain Boots|20|Trainer|0
Rough Grinding Stone|25|Trainer|0
Copper Claymore|25|Trainer|0
Copper Dagger|25|Trainer|0
Copper Shortsword|25|Trainer|0
Copper Battle Axe|30|Trainer|0
Copper Chain Belt|30|Trainer|0
Copper Chain Vest|30|World drop|0
Gemmed Copper Boots|35|Trainer|0
Glowing Copper Boots|35|Trainer|0
Strange Copper Boots|35|Trainer|0
Gemmed Copper Gauntlets|35|World drop|0
Runed Copper Gauntlets|35|Trainer|0
Runed Copper Pants|35|Trainer|0
Coarse Sharpening Stone|40|Trainer|0
Coarse Weightstone|40|Trainer|0
Heavy Copper Maul|40|Trainer|0
Acolyte's Chain Belt|45|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Crusader's Chain Belt|45|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Guard's Chain Belt|45|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Protector's Chain Belt|45|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Runed Copper Belt|45|Trainer|0
Thick War Axe|45|Trainer|0
Veteran's Chain Belt|45|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Coarse Grinding Stone|50|Trainer|0
Azure Skyforged Chain|50|Vendor: Nightclaw Druids, Zephras Isle, Friendly|0
Azure Skyforged Wristguards|50|Vendor: Nightclaw Druids, Zephras Isle, Friendly|0
Cloudy Skyforged Chain|50|Vendor: Nightclaw Druids, Zephras Isle, Friendly|0
Cloudy Skyforged Wristguards|50|Vendor: Nightclaw Druids, Zephras Isle, Friendly|0
Rough Copper Chain Boots|50|Quest: This Is Spinal Axe, Ug'thok|0
Azure Skyforged Gauntlets|55|Vendor: Nightclaw Druids, Zephras Isle, Friendly|0
Azure Skyforged Greaves|55|Vendor: Nightclaw Druids, Zephras Isle, Friendly|0
Cloudy Skyforged Gauntlets|55|Vendor: Nightclaw Druids, Zephras Isle, Friendly|0
Cloudy Skyforged Greaves|55|Vendor: Nightclaw Druids, Zephras Isle, Friendly|0
Azure Skyforged Chainmail|60|Vendor: Nightclaw Druids, Zephras Isle, Honored|0
Azure Skyforged Legguards|60|Vendor: Nightclaw Druids, Zephras Isle, Honored|0
Cloudy Skyforged Chainmail|60|Vendor: Nightclaw Druids, Zephras Isle, Honored|0
Cloudy Skyforged Legguards|60|Vendor: Nightclaw Druids, Zephras Isle, Honored|0
Runed Copper Bracers|65|Trainer|0
Rough Bronze Boots|70|Trainer|0
Heavy Copper Broadsword|70|Trainer|0
Silver Skeleton Key|75|Trainer|0
Silver Rod|75|Trainer|0
Guard's Chain Shirt|80|World drop|0
Runed Copper Breastplate|80|World drop|0
Acolyte's Gloves|80|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Big Bronze Knife|80|Trainer|0
Brass Knuckles|80|World drop|0
Crusader's Gloves|80|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Guard's Gloves|80|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Protector's Gloves|80|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Veteran's Gloves|80|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Rough Bronze Cuirass|80|Trainer|0
Rough Bronze Leggings|80|Trainer|0
Acolyte's Chain Shirt|85|Drop: Fel Steed|0
Crusader's Chain Shirt|85|Drop: Sneed or Deviate Faerie Dragon|0
Protector's Chain Shirt|85|Drop: Sneed or Deviate Faerie Dragon|0
Veteran's Chain Shirt|85|Drop: Lord Cobrahn or Deviate Faerie Dragon|0
Acolyte's Boots|85|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Bronze Mace|85|Trainer|0
Crusader's Boots|85|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Guard's Boots|85|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Pearl-handled Dagger|85|Trainer|0
Protector's Boots|85|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Rough Bronze Shoulders|85|Trainer|0
Veteran's Boots|85|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Bronze Axe|90|Trainer|0
Acolyte's Silvered Chain Helm|95|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Bronze Dory|95|World drop|0
Bronze Shortsword|95|Trainer|0
Crusader's Silvered Chain Helm|95|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Guard's Silvered Chain Helm|95|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Patterned Bronze Bracers|95|Trainer|0
Protector's Silvered Chain Helm|95|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Veteran's Silvered Chain Helm|95|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Acolyte's Chain Leggings|100|Drop: Edwin VanCleef, The Deadmines|0
Crusader's Chain Leggings|100|Drop: Edwin VanCleef, The Deadmines|0
Guard's Chain Leggings|100|Drop (Wowhead does not list the mob)|0
Protector's Chain Leggings|100|Drop (Wowhead does not list the mob)|0
Veteran's Chain Leggings|100|Drop: Edwin VanCleef, The Deadmines|0
Blackfathom Sharpening Stone|100|Source not confirmed|0
Heavy Sharpening Stone|100|Trainer|0
Heavy Weightstone|100|Trainer|0
Heavy Grinding Stone|100|Trainer|0
Sterling Silver Boots|100|World drop|0
Bronze Warhammer|100|Trainer|0
Bronze Greatsword|105|Trainer|0
Heavy Bronze Mace|105|Trainer|0
Silvered Bronze Boots|105|Trainer|0
Sterling Silver Gauntlet|105|World drop|0
Sterling Silver Leggings|105|World drop|0
Cracked Blacksmith Hammer|110|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Acolyte's Silvered Chain Shirt|110|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Bronze Battle Axe|110|Trainer|0
Crusader's Silvered Chain Shirt|110|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Guard's Silvered Chain Shirt|110|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Protector's Silvered Chain Shirt|110|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Silvered Bronze Gauntlets|110|Trainer|0
Sterling Silver Shoulders|110|World drop|0
Veteran's Silvered Chain Shirt|110|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Shining Silver Breastplate|120|Trainer|0
Iron Buckle|125|Trainer|0
Golden Skeleton Key|125|Trainer|0
Golden Rod|125|Trainer|0
Deadly Bronze Poniard|125|World drop|0
Silvered Bronze Shoulders|125|World drop|0
Acolyte's Silvered Chain Leggings|125|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Crusader's Silvered Chain Leggings|125|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Guard's Silvered Chain Leggings|125|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Protector's Silvered Chain Leggings|125|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Sterling Silver Breastplate|125|World drop|0
Veteran's Silvered Chain Leggings|125|Vendor: Merchant's Favor, Gor'mak (Barrens)|0
Acolyte's Chain Helm|130|Drop: Baron Aquanis|0
Crusader's Chain Helm|130|Drop: Baron Aquanis|0
Guard's Chain Helm|130|Drop: Dextren Ward|0
Protector's Chain Helm|130|Drop: Baron Aquanis|0
Veteran's Chain Helm|130|Drop: Baron Aquanis|0
Silvered Bronze Breastplate|130|World drop|0
Green Iron Leggings|130|Trainer|0
Iron Fists|130|World drop|0
Anvil|140|Drop: Gilnid, The Deadmines|0
Iridescent Hammer|140|World drop|0
Green Iron Bracers|140|Trainer|0
Green Iron Boots|145|World drop|0
Mighty Iron Hammer|145|World drop|0
Green Iron Helm|145|Trainer|0
Hard Gold Cuirass|145|World drop|0
Mantle of the Second War|150|Vendor|0
Justicar's Belt|150|Trainer|0
Officer's Belt|150|Trainer|0
Prefect's Belt|150|Trainer|0
Sentinel's Belt|150|Trainer|0
Warder's Belt|150|Trainer|0
Green Iron Gauntlets|150|World drop|0
Iron Shield Spike|150|World drop|0
Hard Gold Boots|150|World drop|0
Silvered Bronze Leggings|155|World drop|0
Solid Iron Maul|155|Vendor|0
Glinting Steel Dagger|155|Trainer|0
Green Iron Hauberk|155|Trainer|0
Barbaric Iron Breastplate|160|Quest: Orokk Omosh, Orgrimmar|0
Barbaric Iron Shoulders|160|Quest: Orokk Omosh, Orgrimmar|0
Green Iron Shoulders|160|World drop|0
Hardened Iron Shortsword|160|Vendor|0
Golden Scale Bracers|160|Trainer|0
Hard Gold Bracers|160|Drop: Slitherblade Naga|0
Steel Spear|160|World drop|0
Iron Counterweight|165|World drop|0
Hard Gold Leggings|165|Drop: Kurzen Jungle Fighter|0
Iron Morningstar|165|Quest: Desolace (or centaur vendors)|0
Golden Iron Destroyer|170|World drop|0
Golden Scale Leggings|170|World drop|0
Hard Gold Coif|170|World drop|0
Shifting Silver Breastplate|175|Source not confirmed|0
Solid Grinding Stone|175|Trainer|0
Solid Sharpening Stone|175|Trainer|0
Solid Weightstone|175|Trainer|0
Truesilver Skeleton Key|175|Trainer|0
Barbaric Iron Helm|175|Quest: Orokk Omosh, Orgrimmar|0
Golden Scale Shoulders|175|World drop|0
Jade Serpentblade|175|World drop|0
Truesilver Rod|175|Trainer|0
Cloudy Skyforged Helm|175|Vendor: Earthen Ring, Friendly|0
Cloudy Skyforged Pauldrons|175|Vendor: Earthen Ring, Friendly|0
Hard Gold Gauntlet|175|Quest: Desolace (or centaur vendors)|0
Hard Gold Pauldrons|175|World drop|0
Justicar's Gauntlet|175|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Officer's Gauntlet|175|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Prefect's Gauntlet|175|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Sentinel's Gauntlet|175|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Steel Breastplate|175|Trainer|0
Warder's Gauntlet|175|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Barbaric Iron Boots|180|Quest: Orokk Omosh, Orgrimmar|0
Moonsteel Broadsword|180|Vendor|0
Heavy Mithril Gauntlet|180|Trainer|0
Heavy Mithril Shoulder|180|Trainer|0
Mithril Shortsword|180|World drop|0
Barbaric Iron Gloves|185|Quest: Orokk Omosh, Orgrimmar|0
Massive Iron Axe|185|Vendor|0
Polished Steel Boots|185|World drop|0
Mithril Plate Pants|185|Trainer|0
Heavy Mithril Axe|185|Trainer|0
Edge of Winter|190|World drop|0
Golden Scale Coif|190|Vendor|0
Searing Golden Blade|190|World drop|0
Steel Weapon Chain|190|World drop|0
Mithril Warhammer|190|Vendor|0
Steel Plate Helm|190|Trainer|0
Golden Scale Cuirass|195|World drop|0
Mithril Blacksmith Hammer|195|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Mithril Claws|195|World drop|0
Mithril Claymore|195|Drop: Woodpaw Mongrel|0
Ornate Mithril Pants|195|Quest: Galvan the Ancient, Stranglethorn|0
Shining Mithril Breastplate|195|Drop: Outcast Necromancer|0
Shining Mithril Pauldrons|195|Drop: Daggerspine Sorceress|0
Low-Background Truesilver Plates|200|Vendor|0
Frost Tiger Blade|200|World drop|0
Golden Scale Boots|200|World drop|0
Inlaid Mithril Cylinder|200|Made by a blacksmith|0
Shadow Crescent Axe|200|World drop|0
Justicar's Boots|200|Drop: Herod, High Inquisitor Whitemane, Sandarr Dunereaver or Theka the Martyr|0
Officer's Boots|200|Drop: Herod, High Inquisitor Whitemane or Sandarr Dunereaver|0
Prefect's Boots|200|Drop: High Inquisitor Whitemane or Sandarr Dunereaver|0
Warder's Boots|200|Drop: High Inquisitor Whitemane or Obsidian Sentinel|0
Shining Mithril Boots|200|World drop|0
Truesilver Gauntlets|200|Trainer|0
Golden Scale Gauntlets|205|Quest|0
Heavy Mithril Breastplate|205|Trainer|0
Mithril Coif|205|Trainer|0
Big Black Mace|205|Trainer|0
Heavy Mithril Pants|210|World drop|0
Heavy Mithril Boots|210|Trainer|0
Justicar's Pauldrons|210|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Mithril Stiletto|210|World drop|0
Officer's Pauldrons|210|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Prefect's Pauldrons|210|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Sentinel's Pauldrons|210|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Warder's Pauldrons|210|Vendor: Merchant's Favor, Gor'mak (Barrens), Friendly|0
Mithril Plate Bracers|215|Vendor|0
Mithril Shield Spike|215|World drop|0
Charged Mithril Battleaxe|215|Drop: Gordunni Brute|0
Ornate Mithril Gloves|220|Quest: Galvan the Ancient, Stranglethorn|0
Blue Glittering Axe|220|World drop|0
Shining Mithril Gauntlet|220|Drop: Southsea Pirate|0
Shining Mithril Pants|220|Drop: Witherbark Sadist|0
Truesilver Breastplate|220|Trainer|0
Ornate Mithril Shoulders|225|Quest: Galvan the Ancient, Stranglethorn|0
Reflective Truesilver Braincage|225|Vendor|0
Tempered Interference-Negating Helmet|225|Vendor|0
Wicked Mithril Blade|225|World drop|0
Dense Grinding Stone|225|Trainer|0
Dense Sharpening Stone|225|Trainer|0
Dense Weightstone|225|Trainer|0
Justicar's Wristguards|225|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Officer's Wristguards|225|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Prefect's Wristguards|225|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Sentinel's Wristguards|225|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Warder's Wristguards|225|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Orcish War Leggings|230|Quest: Aturk the Anvil, Orgrimmar|0
Mithril Plate Shoulders|235|World drop|0
Mithril Spurs|235|World drop|0
Shining Mithril Helm|235|Drop: Naga Explorer|0
The Shatterer|235|Trainer|0
Ornate Mithril Breastplate|240|Quest: Trenton Lighthammer, Tanaris|0
Dazzling Mithril Rapier|240|World drop|0
Blessed Plate Boots|240|Drop: Dark Iron Taskmaster (Searing Gorge)|0
Blessed Plate Pauldrons|240|Drop: any mob in Azshara|0
Justicar's Sabatons|240|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Officer's Sabatons|240|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Prefect's Sabatons|240|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Sentinel's Sabatons|240|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Warder's Sabatons|240|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Heavy Mithril Helm|245|World drop|0
Ornate Mithril Boots|245|Quest: Trenton Lighthammer, Tanaris|0
Ornate Mithril Helm|245|Quest: Trenton Lighthammer, Tanaris|0
Phantom Blade|245|Source not confirmed|0
Runed Mithril Hammer|245|World drop|0
Blessed Plate Gauntlet|245|Drop: Deadwood Warrior (Felwood)|0
Baleful Pauldrons|250|Source not confirmed|0
Fearmonger's Shoulderguards|250|Source not confirmed|0
Shoulderplates of Dread|250|Source not confirmed|0
Thorium Armor|250|World drop|0
Thorium Belt|250|World drop|0
Arcanite Rod|250|Trainer|0
Arcanite Skeleton Key|250|Trainer|0
Blight|250|Source not confirmed|0
Justicar's Gloves|250|Drop: Ruuzlu or Witch Doctor Zum'rah, Zul'Farrak|0
Officer's Gloves|250|Drop: Chief Ukorz Sandscalp, Zul'Farrak|0
Prefect's Gloves|250|Drop: Witch Doctor Zum'rah or Theka the Martyr, Zul'Farrak|0
Sentinel's Gloves|250|Drop: Archaedas, Ruuzlu or Chief Ukorz Sandscalp|0
Warder's Gloves|250|Drop: Ruuzlu, Zul'Farrak|0
Scarlet Soldier's Protectors|250|World drop|0
Scarlet Soldier's Waistguard|250|World drop|0
Justicar's Waistguard|250|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Officer's Waistguard|250|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Sentinel's Waistguard|250|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Thorium Cestus|250|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Thorium Greatmace|250|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Warder's Waistguard|250|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Thorium Bracers|255|World drop|0
Ebon Shiv|255|Vendor|0
Blessed Plate Bracers|255|Drop: any mob in Felwood|0
Imperial Plate Gauntlets|255|Drop: Blood Elf Reclaimer, Azshara|0
Radiant Belt|260|World drop|0
Truesilver Champion|260|Trainer|0
Scarlet Soldier's Grips|260|World drop|0
Scarlet Soldier's Stompers|260|World drop|0
Thorium Poleaxe|260|Drop: Anvilrage Soldier, Blackrock Depths|0
Dark Iron Pulverizer|265|Drop: Grizzle, Blackrock Depths|0
Imperial Plate Belt|265|Quest: Derotain Mudsipper, Tanaris|0
Imperial Plate Shoulders|265|Quest: Derotain Mudsipper, Tanaris|0
Dark Iron Mail|270|World drop|0
Imperial Plate Bracers|270|Quest: Derotain Mudsipper, Tanaris|0
Radiant Breastplate|270|World drop|0
Prefect's Waistguard|270|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Arcanite Blacksmith Hammer|270|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Scarlet Soldier's Legplates|270|World drop|0
Blessed Plate Belt|270|Drop: Plaguehound Runt|0
Blessed Plate Leggings|270|Drop: Raging Owlbeast (Winterspring)|0
Bold Dirk|270|Vendor|0
Dark Iron Sunderer|275|World drop|0
Thorium Shield Spike|275|World drop|0
Dawn's Edge|275|Quest: Master Axesmith, Kilram|0
Ornate Thorium Handaxe|275|Vendor|0
Blessed Plate Helm|275|Drop: Scarlet Sentinel (Western Plaguelands)|0
Dark Iron Shoulders|280|World drop|0
Thorium Boots|280|World drop|0
Thorium Helm|280|World drop|0
Blazing Rapier|280|Quest: Master Swordsmith, Seril|0
Enchanted Battlehammer|280|Quest: Master Hammersmith, Lilith|0
Huge Thorium Battleaxe|280|Vendor|0
Scarlet Soldier's Chestplate|280|World drop|0
Scarlet Soldier's Helmet|280|World drop|0
Scarlet Soldier's Spaulders|280|World drop|0
Blessed Plate Chest|280|Drop: Wormwing Harpy (Mount Hyjal)|0
Finely-Enchanted Battlehammer|280|Wowhead says this plan is not available to players (needs Master Hammersmith)|0
Dark Iron Plate|285|World drop|0
Demon Forged Breastplate|285|Quest: Lorax, Winterspring (Armorsmith)|0
Radiant Gloves|285|World drop|0
Serenity|285|World drop|0
Clutchlord's Grips|285|Vendor|0
Goregasher Grips|285|Vendor|0
Tempered Dark Iron Plate|285|World drop|0
Dawnbringer Shoulders|290|Vendor: Argent Dawn, Revered|0
Fiery Plate Gauntlets|290|Quest: Malyfous, Winterspring (Armorsmith)|0
Girdle of the Dawn|290|Vendor: Argent Dawn, Honored|0
Radiant Boots|290|World drop|0
Corruption|290|Drop: Stratholme|0
Volcanic Hammer|290|World drop|0
Clutchlord's Support|290|Vendor|0
Goregasher Support|290|Vendor|0
Fiery Plate Gauntlets of the Hidden Technique|290|Source not confirmed|0
Dark Iron Bracers|295|Vendor: Thorium Brotherhood, Friendly|0
Fiery Chain Girdle|295|Vendor: Thorium Brotherhood, Honored|0
Imperial Plate Boots|295|Quest: Derotain Mudsipper, Tanaris|0
Imperial Plate Helm|295|Quest: Derotain Mudsipper, Tanaris|0
Radiant Circlet|295|World drop|0
Clutchlord's Stompers|295|Vendor|0
Goregasher Stompers|295|Vendor|0
Tempest Gauntlets|295|World drop|0
Elemental Sharpening Stone|300|World drop|0
Annihilator|300|World drop|0
Blackguard|300|Vendor: Thorium Brotherhood, Exalted|0
Ebon Hand|300|Vendor: Thorium Brotherhood, Exalted|0
Imperial Plate Chest|300|Quest: Derotain Mudsipper, Tanaris|0
Nightfall|300|Vendor: Thorium Brotherhood, Exalted|0
Runic Plate Boots|300|World drop|0
Runic Plate Shoulders|300|World drop|0
Thorium Leggings|300|World drop|0
Imperial Plate Leggings|300|Quest: Derotain Mudsipper, Tanaris|0
Radiant Leggings|300|World drop|0
Runic Plate Helm|300|World drop|0
Runic Breastplate|300|World drop|0
Runic Plate Leggings|300|World drop|0
Azerothium Legplates|300|Drop (Wowhead does not list the mob)|1
Depleted Thorium Sabatons|300|Drop: Steelbark Ancient|0
Evergreen Shield|300|Drop: Steelbark Ancient|0
Forest Defender's Axe|300|Drop: Druid of the Claw|1
Greenhammer|300|Drop: Druid of the Claw|0
Heavy Thorium Gauntlets|300|Drop (Wowhead does not list the mob)|0
Ironwood Blade|300|Drop: Druid of the Claw|0
Whitesoul Helm|300|World drop|0
Gauntlets of Glory|300|Vendor: Guardians of Hyjal|1
Greaves of Glory|300|Vendor: Guardians of Hyjal|1
Handguards of Glory|300|Vendor: Guardians of Hyjal|0
Justice Epaulets|300|Vendor: Guardians of Hyjal|1
Justice Gauntlets|300|Vendor: Guardians of Hyjal|1
Justice Gloves|300|Vendor: Guardians of Hyjal|0
Justice Greaves|300|Vendor: Guardians of Hyjal|1
Justice Handguards|300|Vendor: Guardians of Hyjal|0
Justice Leggings|300|Vendor: Guardians of Hyjal|1
Justice Legguards|300|Vendor: Guardians of Hyjal|1
Justice Legplates|300|Vendor: Guardians of Hyjal|0
Justice Pauldrons|300|Vendor: Guardians of Hyjal|1
Justice Sabatons|300|Vendor: Guardians of Hyjal|1
Justice Spaulders|300|Vendor: Guardians of Hyjal|1
Justice Treads|300|Vendor: Guardians of Hyjal|0
Legguards of Glory|300|Vendor: Guardians of Hyjal|1
Legplates of Glory|300|Vendor: Guardians of Hyjal|1
Pauldrons of Glory|300|Vendor: Guardians of Hyjal|1
Sabatons of Glory|300|Vendor: Guardians of Hyjal|1
Shoulders of Glory|300|Vendor: Guardians of Hyjal|1
Arcanite Champion|300|World drop|0
Arcanite Reaper|300|Drop: Bannok Grimaxe, Lower Blackrock Spire|0
Bagh Nakh|300|Vendor: Timbermaw Hold, Revered|0
Black Amnesty|300|Vendor: Thorium Brotherhood, Revered|0
Black Grasp of the Destroyer|300|World drop|0
Blackfury|300|Vendor: Thorium Brotherhood, Revered|0
Bloodsoul Breastplate|300|Vendor|0
Bloodsoul Gauntlets|300|Vendor|0
Bloodsoul Shoulders|300|Vendor|0
Breastplate of Salvation|300|Drop: Legashi Summoner, Blackmaw Hold|0
Champion's Legplates|300|Source not confirmed|0
Dark Iron Boots|300|Vendor: Thorium Brotherhood, Exalted|0
Dark Iron Destroyer|300|Vendor: Thorium Brotherhood, Honored|0
Dark Iron Gauntlets|300|Vendor: Thorium Brotherhood, Revered|0
Dark Iron Helm|300|Vendor: Thorium Brotherhood, Honored|0
Dark Iron Leggings|300|Vendor: Thorium Brotherhood, Revered|0
Dark Iron Reaver|300|Vendor: Thorium Brotherhood, Honored|0
Darkrune Breastplate|300|World drop|0
Darkrune Gauntlets|300|World drop|0
Darkrune Helm|300|World drop|0
Darksoul Breastplate|300|Vendor|0
Darksoul Leggings|300|Vendor|0
Darksoul Shoulders|300|Vendor|0
Enchanted Thorium Breastplate|300|Quest: Lorekeeper Lydros, Dire Maul|0
Enchanted Thorium Helm|300|Quest: Lorekeeper Lydros, Dire Maul|0
Enchanted Thorium Leggings|300|Quest: Lorekeeper Lydros, Dire Maul|0
Enriched Thorium Breastplate|300|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Enriched Thorium Helm|300|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Enriched Thorium Leggings|300|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Fiery Chain Shoulders|300|Vendor: Thorium Brotherhood, Revered|0
Frostguard|300|World drop|0
Gloves of the Dawn|300|Vendor: Argent Dawn, Revered|0
Hammer of the Titans|300|World drop|0
Hardened Frostguard|300|World drop|0
Heartseeker|300|World drop|0
Heavy Obsidian Belt|300|Source not confirmed|0
Icebane Bracers|300|Vendor: needs Hydraxian Waterlords Revered|0
Icebane Breastplate|300|Vendor: needs Argent Dawn Exalted|0
Icebane Gauntlets|300|Source not confirmed|0
Invincible Mail|300|World drop|0
Ironvine Belt|300|Source not confirmed|0
Ironvine Breastplate|300|Vendor: Vargus, Silithus (needs Cenarion Circle Revered)|0
Ironvine Gloves|300|Source not confirmed|0
Jagged Obsidian Shield|300|Vendor|0
Legionite Glaive|300|Vendor: Merchant's Favor, Gor'mak (Barrens), Honored|0
Light Obsidian Belt|300|Source not confirmed|0
Lionheart Helm|300|World drop|1
Martyr's Legplates|300|Drop: Gordok Brute, Dire Maul|1
Masterwork Stormhammer|300|World drop|0
Obsidian Mail Tunic|300|Vendor|0
Persuader|300|World drop|1
Refined Arcanite Champion|300|World drop|0
Refined Arcanite Reaper|300|World drop|0
Sageblade|300|World drop|1
Sageblade of the Archmagus|300|World drop|0
Skyrider's Masterwork Stormhammer|300|World drop|0
Stalwart Helm|300|Drop: Bloodaxe Veteran, Blackrock Spire|1
Stormcarver|300|Vendor: Timbermaw Hold, Revered|0
Stronger-hold Gauntlets|300|World drop|0
Stronghold Gauntlets|300|World drop|1
Thick Obsidian Breastplate|300|World drop|0
Titanic Leggings|300|World drop|0
Warcrest of the Great Chief|300|World drop|0
Sulfuron Hammer|300|Quest|0
Master Forge|0|Drop: Golem Lord Argelmach, Blackrock Depths|0
]==]
local RECIPE_TIERS = {
  { title = "Apprentice recipes (skill 1 to 75)" }, { title = "Journeyman recipes (skill 76 to 150)" },
  { title = "Expert recipes (skill 151 to 225)" }, { title = "Artisan recipes (skill 226 to 300)" },
}
local RECIPES = { {}, {}, {}, {} }
do
  for line in RECIPE_DATA:gmatch("[^\n]+") do
    local name, skill, src, e = line:match("^(.-)|(%d+)|(.-)|(%d)$")
    if name then
      skill = tonumber(skill)
      local sortSkill = skill
      if skill == 0 then sortSkill = 300; skill = nil end
      local t = (sortSkill <= 75 and 1) or (sortSkill <= 150 and 2) or (sortSkill <= 225 and 3) or 4
      local list = RECIPES[t]
      list[#list + 1] = { name = name, skill = skill, sort = sortSkill, src = src, epic = (e == "1") }
    end
  end
  for _, list in ipairs(RECIPES) do
    table.sort(list, function(a, b) if a.sort ~= b.sort then return a.sort < b.sort end return a.name < b.name end)
  end
end
-- recipes a quest teaches on the spot (so the spell shows even before the crafting window is opened)
local DIRECT = {
  ["Ornate Mithril Helm"] = { spell = 9980, ids = { 2771 } },
  ["Ornate Mithril Boots"] = { spell = 9979, ids = { 2772 } },
  ["Ornate Mithril Breastplate"] = { spell = 9972, ids = { 2773 } },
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

local function itemCount(id)
  local fn = (C_Item and C_Item.GetItemCount) or GetItemCount
  return tonumber(try(fn, id, true)) or 0
end

-- recipes you know: read from the open Blacksmithing window, and remembered for next time
local function charKey() return tostring(try(UnitName, "player")) .. "-" .. tostring(try(GetRealmName)) end
local function store()
  if type(FatchysClassHelperDB) ~= "table" then return {} end
  FatchysClassHelperDB.smithKnown = FatchysClassHelperDB.smithKnown or {}
  local k = charKey()
  FatchysClassHelperDB.smithKnown[k] = FatchysClassHelperDB.smithKnown[k] or {}
  return FatchysClassHelperDB.smithKnown[k]
end
local seen = {}
local links = {}
local function linkStore()
  if type(FatchysClassHelperDB) ~= "table" then return {} end
  FatchysClassHelperDB.smithLinks = FatchysClassHelperDB.smithLinks or {}
  return FatchysClassHelperDB.smithLinks
end
local function scan()
  local line = try(GetTradeSkillLine)
  if line and line ~= "Blacksmithing" then return end
  local names = {}
  local n = tonumber(try(GetNumTradeSkills)) or 0
  for i = 1, n do
    local ok, name, kind = pcall(GetTradeSkillInfo, i)
    if ok and name and kind ~= "header" then
      names[name] = true
      local okL, l = pcall(GetTradeSkillItemLink, i)
      if okL and type(l) == "string" then links[name] = l end
    end
  end
  if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeInfo then
    local ids = try(C_TradeSkillUI.GetAllRecipeIDs)
    if type(ids) == "table" then
      for _, id in ipairs(ids) do
        local info = try(C_TradeSkillUI.GetRecipeInfo, id)
        if type(info) == "table" and info.learned and info.name then
          names[info.name] = true
          local l = try(C_TradeSkillUI.GetRecipeItemLink, id)
          if type(l) == "string" then links[info.name] = l end
        end
      end
    end
  end
  local st = store()
  for name in pairs(names) do seen[name] = true; st[name] = true end
  local ls = linkStore()
  for name, l in pairs(links) do ls[name] = l end
end
do
  local ef = CreateFrame("Frame")
  for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE" }) do pcall(ef.RegisterEvent, ef, ev) end
  ef:SetScript("OnEvent", function() pcall(scan) end)
end

-- true when this character knows the recipe
function S.recipeKnown(r)
  if seen[r.name] or store()[r.name] then return true end
  local d = DIRECT[r.name]
  if d and (spellKnown(d.spell) or anyOf(d.ids, completed)) then return true end
  return false
end

-- plan item ids known from outof.games (Forever); the addon finds the rest itself by scanning the game's item data once
local PLAN_SEED = {
  ["Sageblade"] = 22389,
  ["Sageblade of the Archmagus"] = 228315,
  ["Invincible Mail"] = 228312,
  ["Persuader"] = 22390,
  ["Sulfuron Hammer"] = 18592,
  ["Stronger-hold Gauntlets"] = 228250,
  ["Stronghold Gauntlets"] = 12720,
  ["Lionheart Helm"] = 12717,
  ["Titanic Leggings"] = 22388,
  ["Breastplate of Salvation"] = 251453,
  ["Champion's Legplates"] = 251450,
  ["Martyr's Legplates"] = 251452,
  ["Stalwart Helm"] = 251451,
  ["Reflective Truesilver Braincage"] = 215383,
  ["Tempered Interference-Negating Helmet"] = 215155,
  ["Azerothium Legplates"] = 279314,
  ["Depleted Thorium Sabatons"] = 279312,
  ["Evergreen Shield"] = 279311,
  ["Forest Defender's Axe"] = 279309,
  ["Gauntlets of Glory"] = 274013,
  ["Greaves of Glory"] = 274015,
  ["Greenhammer"] = 279310,
  ["Handguards of Glory"] = 274017,
  ["Heavy Thorium Gauntlets"] = 279313,
  ["Ironwood Blade"] = 279308,
  ["Justice Epaulets"] = 273982,
  ["Justice Gauntlets"] = 273977,
  ["Justice Gloves"] = 273981,
  ["Justice Greaves"] = 273979,
  ["Justice Handguards"] = 273985,
  ["Justice Leggings"] = 273976,
  ["Justice Legguards"] = 273984,
  ["Justice Legplates"] = 273980,
  ["Justice Pauldrons"] = 273986,
  ["Justice Sabatons"] = 273987,
  ["Justice Spaulders"] = 273978,
  ["Justice Treads"] = 273983,
  ["Legguards of Glory"] = 274016,
  ["Legplates of Glory"] = 274012,
  ["Pauldrons of Glory"] = 274018,
  ["Sabatons of Glory"] = 274019,
  ["Shoulders of Glory"] = 274014,
  ["Thick Obsidian Breastplate"] = 22222,
  ["Black Grasp of the Destroyer"] = 22220,
  ["Dark Iron Destroyer"] = 17060,
  ["Arcanite Champion"] = 12834,
}
local planIds = {}
local function planStore()
  if type(FatchysClassHelperDB) ~= "table" then return {} end
  FatchysClassHelperDB.smithPlans = FatchysClassHelperDB.smithPlans or {}
  return FatchysClassHelperDB.smithPlans
end
local function planId(name) return planIds[name] or planStore()[name] or PLAN_SEED[name] end

-- read a plan's name, remember it as "recipe name -> plan item id"
local function learnPlan(id)
  local name
  local fn = C_Item and C_Item.GetItemNameByID
  if fn then name = try(fn, id) end
  if type(name) ~= "string" then
    local gi = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local a = try(gi, id)
    if type(a) == "string" then name = a elseif type(a) == "table" then name = a.itemName end
  end
  if type(name) == "string" then
    local n = name:match("^Ancient Plans: (.+)$") or name:match("^Plans: (.+)$")
    if n then
      planIds[n] = planIds[n] or id
      local st = planStore()
      st[n] = st[n] or id
      return true
    end
  end
  return false
end

-- one quiet pass over the game's item list: every Blacksmithing plans item (class 9, subclass 4), done in small slices
local scanTried = false
function S.scanPlans()
  if scanTried then return end
  scanTried = true
  local have = 0
  for _ in pairs(planStore()) do have = have + 1 end
  if have >= 250 then return end
  if not (C_Timer and C_Timer.After) then return end
  local inst = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  if type(inst) ~= "function" then return end
  local found, nextId, LAST = {}, 1, 300000
  local function names()
    local idx = 1
    local function req()
      for i = idx, math.min(idx + 24, #found) do
        local id = found[i]
        if not learnPlan(id) and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
      end
      idx = idx + 25
      if idx <= #found then C_Timer.After(0.15, req)
      else
        C_Timer.After(2, function() for _, id in ipairs(found) do learnPlan(id) end end)
        C_Timer.After(6, function() for _, id in ipairs(found) do learnPlan(id) end end)
      end
    end
    req()
  end
  local function chunk()
    local stop = math.min(nextId + 5999, LAST)
    for id = nextId, stop do
      local ok, _, _, _, _, _, classID, subID = pcall(inst, id)
      if ok and classID == 9 and subID == 4 then found[#found + 1] = id end
    end
    nextId = stop + 1
    if nextId <= LAST then C_Timer.After(0, chunk) else names() end
  end
  C_Timer.After(1, chunk)
end

-- an item link for the crafted item (from your crafting window), else the plans item, else whatever the game has cached
local function recipeLink(r)
  local l = links[r.name] or linkStore()[r.name]
  if l then return l end
  local pid = planId(r.name)
  if pid then return "item:" .. pid end
  local gi = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  local ok, a, b = pcall(gi, r.name)
  if ok then
    if type(a) == "table" and type(a.hyperlink) == "string" then return a.hyperlink end
    if type(b) == "string" and b:find("|H") then return b end
  end
  return nil
end
local EPIC_COLOR = "|cffa335ee"
local function isEpic(r)
  if r.epic then return true end
  local l = links[r.name] or linkStore()[r.name]
  return l and l:find("|cffa335ee", 1, true) and true or false
end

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

-- ===== drawing =====
local root, rows, nRows = nil, {}, 0
local lastParent

local GOLD, MUTED, GREEN, RED, BLUE = "|cffffd100", "|cff8b93a7", "|cff7fe08a", "|cffe05050", "|cff66ccff"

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
    -- raised "card" look for collapsible headers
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
      if self.link and IsShiftKeyDown and IsShiftKeyDown() then insertLink(self.link) return end
      if self.act then self.act() end
    end)
    rows[nRows] = b
  end
  b.act = nil
  b.tipfn = nil
  b.link = nil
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
  if opts.link then b.link = opts.link end
  b:Show()
  return y + h + (opts.gap or 2)
end

-- hover: the real item tooltip when the game gave us a link, otherwise what we know about the recipe
local function recipeTip(self, r, have)
  if not GameTooltip then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  local l = recipeLink(r)
  self.link = l
  if l and l:find("^item:") then self.link = "|cffffffff|H" .. l .. "::::::::60|h[Plans: " .. r.name .. "]|h|r" end
  local shown = false
  if l and GameTooltip.SetHyperlink then shown = pcall(GameTooltip.SetHyperlink, GameTooltip, l) end
  if not shown then GameTooltip:SetText(r.name, 1, 0.83, 0.37) end
  GameTooltip:AddLine(" ")
  if have then GameTooltip:AddLine("You know this recipe", 0.5, 0.88, 0.54) else GameTooltip:AddLine("You do not know this recipe yet", 0.88, 0.31, 0.31) end
  if r.skill then GameTooltip:AddLine("Needs Blacksmithing skill " .. r.skill, 0.6, 0.65, 0.7) end
  GameTooltip:AddLine("Where: " .. r.src, 0.6, 0.65, 0.7, true)
  if l then GameTooltip:AddLine("Shift-click to link it in chat", 0.4, 0.45, 0.5) else GameTooltip:AddLine("No item data for this one yet (trainer recipes show the full tooltip once you open your Blacksmithing window).", 0.4, 0.45, 0.5, true) end
  GameTooltip:Show()
end

function S.hide()
  if root then root:Hide() end
end

local function coordText(x, y) return string.format("%.1f, %.1f", x, y) end

local function trainerRows(y, width, list, mark)
  for _, t in ipairs(list) do
    local name, zone, sub, x, yy = t[1], t[2], t[3], t[4], t[5]
    local line = (mark and (GREEN .. "> |r") or "") .. "|cffffffff" .. name .. "|r  " .. MUTED .. zone .. ", " .. sub .. "  (" .. coordText(x, yy) .. ")|r"
    y = put(y, width, line, { indent = 14, act = function() waypoint(zone, x, yy, name) end })
  end
  return y
end

-- the next tier this character can go to, as a line of text
local function nextLine(tier, rank, level)
  if tier >= 4 then return GREEN .. "You have Artisan Blacksmithing, the top tier. Only the specializations below are left.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill, needLevel = nt.need[1], nt.need[2]
  local why = {}
  if rank and rank < needSkill then why[#why + 1] = "skill " .. needSkill .. " (you have " .. rank .. ")" end
  if level and level < needLevel then why[#why + 1] = "level " .. needLevel .. " (you are " .. level .. ")" end
  if #why == 0 then
    local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
    return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
  end
  return "|cffe6b840Next tier needs " .. table.concat(why, " and ") .. ".|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(ti)
  if openSess[ti] ~= nil then return openSess[ti] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.smithOpen
  return (type(db) == "table" and db[ti]) and true or false
end
local function setTierOpen(ti, v)
  openSess[ti] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.smithOpen = FatchysClassHelperDB.smithOpen or {}
    FatchysClassHelperDB.smithOpen[ti] = v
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

function S.render(parent, width, setHeight)
  width = tonumber(width) or 800
  lastArgs = { parent, width, setHeight }
  pcall(S.scanPlans)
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
  y = put(y, width, GOLD .. "BLACKSMITHING|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Blacksmithing on this character.|r")
  else
    local tname = ({ "Apprentice", "Journeyman", "Expert", "Artisan" })[tier]
    local sk = rank and (rank .. " / " .. (maxRank or TIER_CAP[tier])) or ("up to " .. TIER_CAP[tier])
    y = put(y, width, "Your skill: |cffffffff" .. sk .. "|r   " .. MUTED .. "(" .. tname .. ")|r", { gap = 2 })
    local txt, nextKey = nextLine(tier, rank, level)
    y = put(y, width, txt, { gap = 6 })
    y = put(y, width, MUTED .. "Click any line with a place on it to set a waypoint (needs the TomTom addon, otherwise it prints where to go).|r", { small = true, gap = 8 })

    local open1
    y, open1 = fold(y + 4, width, "sec:trainers", GOLD .. "TRAINERS|r", nil, { big = true, gap = 8 })
    if open1 then
      y = put(y, width, MUTED .. "Learn each tier in turn. The green > marks where your next tier is taught.|r", { small = true, gap = 6 })
      for _, t in ipairs(TIERS) do
        local isNext = (t.key == nextKey)
        local o
        y, o = fold(y + 2, width, "tr:" .. t.title, (isNext and (GREEN .. "> ") or "|cffe6b840") .. t.title .. "|r", nil, { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
        if o then
          y = put(y, width, MUTED .. t.info .. "|r", { indent = 14, small = true, gap = 2 })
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
    y = put(y, width, MUTED .. "Quests a Horde can do. |r" .. GREEN .. "Green|r" .. MUTED .. " is a quest you have finished, |r" .. RED .. "red|r" .. MUTED .. " is one you have not. The start place is under each name.|r", { small = true, gap = 6 })
    for _, g in ipairs(QUESTS) do
      local gDone = 0
      for _, q in ipairs(g.list) do
        local d = #q.ids > 0 and anyOf(q.ids, completed)
        if not d and q.recipes then for _, rn in ipairs(q.recipes) do if S.recipeKnown({ name = rn }) then d = true end end end
        if d then gDone = gDone + 1 end
      end
      local o
      y, o = fold(y + 4, width, "qg:" .. g.title, "|cffe6b840" .. g.title .. "|r", gDone .. " of " .. #g.list .. " done", { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
      for _, q in ipairs(o and g.list or {}) do
        local done = false
        if #q.ids > 0 then done = anyOf(q.ids, completed) end
        if not done and q.recipes then
          for _, rn in ipairs(q.recipes) do if S.recipeKnown({ name = rn }) then done = true end end
        end
        local tag = ""
        if not done and #q.ids > 0 and anyOf(q.ids, inLog) then tag = BLUE .. "[in log]  |r" end
        local col = done and GREEN or RED
        local extra = ""
        if q.need then extra = "  " .. MUTED .. "(" .. q.need .. " only)|r" end
        if not done and level > 0 and level < q.lvl then extra = extra .. "  " .. RED .. "(you are level " .. level .. ")|r" end
        local where
        if q.start then where = q.start
        elseif q.x then where = "Start: " .. q.who .. ", " .. q.zone .. " (" .. coordText(q.x, q.y) .. ")"
        else where = "Start: " .. q.who end
        local head = tag .. col .. q.n .. "|r  " .. MUTED .. "level " .. q.lvl .. "|r" .. extra
        local act = (q.x and not q.noway) and function() waypoint(q.zone, q.x, q.y, q.who) end or nil
        y = put(y, width, head, { indent = 14, act = act, gap = 0 })
        y = put(y, width, MUTED .. where .. "|r", { indent = 28, small = true, act = act, gap = 0 })
        y = put(y, width, MUTED .. q.todo .. (q.reward and ("  Reward: " .. q.reward .. ".") or "") .. "|r", { indent = 28, small = true, gap = 4 })
      end
    end
    end
    local open3
    y, open3 = fold(y + 12, width, "sec:recipes", GOLD .. "ALL BLACKSMITHING RECIPES|r", nil, { big = true, gap = 8 })
    if open3 then
    local anyScan = next(seen) ~= nil or next(store()) ~= nil
    local OK_ICON, NO_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t", "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"
    y = put(y, width, OK_ICON .. MUTED .. " you know it   |r" .. NO_ICON .. MUTED .. " you do not   |r" .. EPIC_COLOR .. "Purple|r" .. MUTED .. " is an epic.  The right side says where you get it. Click a skill group to open or close it. Hover a recipe to see the item, Shift-click to link it in chat." .. (anyScan and "" or "  Open your Blacksmithing window once so the addon can read which recipes you know.") .. "|r", { small = true, gap = 6 })
    for ti, list in ipairs(RECIPES) do
      local known = 0
      for _, r in ipairs(list) do if S.recipeKnown(r) then known = known + 1 end end
      local isOpen = tierOpen(ti)
      y = put(y + 6, width, (isOpen and "|cffffffff[-]|r " or "|cffffffff[+]|r ") .. "|cffe6b840" .. RECIPE_TIERS[ti].title .. "|r  " .. MUTED .. known .. " of " .. #list .. " known|r", {
        indent = 4, gap = 5, card = true, isOpen = isOpen,
        act = function() setTierOpen(ti, not tierOpen(ti)); if lastArgs then S.render(lastArgs[1], lastArgs[2], lastArgs[3]) end end })
      for _, r in ipairs(isOpen and list or {}) do
        local have = S.recipeKnown(r)
        local col = isEpic(r) and EPIC_COLOR or "|cffffd45e"
        local sk = r.skill and ("  " .. MUTED .. r.skill .. "|r") or ""
        local srcCol = (r.src:find("^Source not") and "|cff6b7080") or (r.src:find("^Alliance") and RED) or MUTED
        y = put(y, width, (have and OK_ICON or NO_ICON) .. " " .. col .. r.name .. "|r" .. sk, {
          indent = 14, gap = 0, right = srcCol .. r.src .. "|r",
          tip = function(self) recipeTip(self, r, have) end })
      end
    end
    end
    y = put(y + 6, width, MUTED .. "Trainer places: Wowhead Forever, outof.games and Warcraft Tavern (Forever). Quests and rewards: Wowhead Forever, Warcraft Wiki and MetaBot. Trainers on Zephras Isle and Riverglades are new in Forever.|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
