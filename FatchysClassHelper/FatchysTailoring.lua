-- FatchysTailoring.lua : the Tailoring tab, shared by every class.
-- It shows only for a character that has Tailoring. Sources: Warcraft Wiki (Forever tailoring patterns) and Wowhead Forever.
-- Anything a source did not say is marked "not confirmed".

local S = {}
FatchysTailor = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

local TIER_SPELLS = { 3908, 3909, 3910, 12180 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if not id then return false end
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Tailoring
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Tailoring" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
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
      { "Snang", "Orgrimmar", "The Drag, Magar's Cloth Goods (coordinates from Wowhead's Classic guide)", 63.0, 49.6 },
      { "Vhan", "Thunder Bluff", "Thunder Bluff" },
      { "Kil'hala", "The Barrens", "Crossroads (coordinates from Wowhead's Classic guide)", 52.2, 31.6 },
      { "Victor Ward", "Undercity", "Undercity" },
      { "Bowen Brisboise", "Tirisfal Glades", "Cold Hearth Manor (coordinates from Wowhead's Classic guide)", 52.6, 55.6 },
      { "Othesia Evengale", "Zephras Isle", "Both factions" },
      { "Taleen Shimmerthread", "Zephras Isle", "Both factions" },
    } },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 10 }, info = "Needs Tailoring 50 and level 10 (Wowhead's leveling guide). Wowhead labels Snang and Victor Ward Journeyman, Magar Expert and Josef Gregorian Artisan. Coordinates are only shown where Wowhead's Classic guide gave them.",
    list = {
      { "Snang", "Orgrimmar", "Orgrimmar" },
      { "Vhan", "Thunder Bluff", "Thunder Bluff" },
      { "Kil'hala", "The Barrens", "Journeyman trainer" },
      { "Victor Ward", "Undercity", "Magic Quarter (Wowhead Classic guide)", 70.2, 29.6 },
      { "Bowen Brisboise", "Tirisfal Glades", "Journeyman trainer" },
      { "Othesia Evengale", "Zephras Isle", "Both factions" },
      { "Taleen Shimmerthread", "Zephras Isle", "Both factions" },
    } },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 125, 20 }, info = "Needs Tailoring 125 and level 20. Confirmed by Wowhead's profession rank table.",
    list = {
      { "Magar", "Orgrimmar", "The Drag, Magar's Cloth Goods (coordinates from Wowhead's Classic guide)", 63.0, 49.6 },
      { "Mahani", "The Barrens", "Expert trainer" },
      { "Tepa", "Thunder Bluff", "Middle rise (Warcraft Wiki)", 44.3, 45.0 },
      { "Rhiannon Davis", "Undercity", "Magic Quarter (Wowhead Classic guide)", 70.2, 29.6 },
      { "Grarnik Goodstitch", "Stranglethorn Vale", "Expert trainer" },
    } },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 200, 35 }, info = "Needs Tailoring 200 and level 35 (Wowhead rank table).",
    list = {
      { "Josef Gregorian", "Undercity", "The only Horde Artisan trainer Wowhead lists (Magic Quarter)", 70.6, 30.6 },
      { "Timothy Worthington", "Dustwallow Marsh", "Wowhead labels him Master; which tier he teaches is not clear" },
      { "Daryl Stack", "Hillsbrad Foothills", "Wowhead labels him Master; which tier he teaches is not clear" },
    } },
}
local SPECS = {
  { title = "Pattern vendors", info = "Patterns sold for Merchant's Favor.",
    list = {
      { "Mivin Shadowweave", "Redridge Mountains", "Azeroth Commerce Authority, Three Corners (Wowhead /way 10.0, 73.0). Sells the Silk Reagent Bag pattern.", 10.0, 73.0 },
      { "Qia", "Winterspring", "Winterfall Village. Sells Pattern: Mooncloth." },
    } },
}

-- ===== quests (Horde can do these) =====
-- ids = quest ids that count as the same quest; a quest with no ids is noted by name the moment you hand it in
local QUESTS = {
  { title = "Tailoring pattern quests  (Forever)", note = "Patterns that come from quests. Green once you know the pattern (or hand the quest in).", list = {
    { ids = {  }, recipes = { "Shadoweave Mask" }, n = "The Undermarket", lvl = 50, who = "Giver not confirmed", zone = "Not confirmed", noway = true, todo = "Requires level 40. Rewards Pattern: Shadoweave Mask.", reward = "Pattern: Shadoweave Mask" },
    { ids = {  }, recipes = { "Festival Dress", "Festival Suit" }, n = "Festive Recipes", lvl = 60, who = "Lunar Festival quest", zone = "Lunar Festival (time limited)", noway = true, todo = "Requires level 50. Pick one pattern. The pattern reward needs Tailoring 205 per Wowhead.", reward = "Pattern: Festival Dress or Festival Suit" },
    { ids = { 6032 }, recipes = { "Mooncloth Boots" }, n = "Sacred Cloth", lvltext = "needs Tailoring 285 to craft", who = "Meilosh", zone = "Felwood", noway = true, todo = "Teaches Mooncloth Boots. A December hotfix says that if you are missing the recipe you can speak with Meilosh while above 240 Tailoring to learn it again. Giver and steps not fully confirmed.", reward = "Mooncloth Boots" },
  } },
}

-- ===== every Tailoring patterns (skill 1 to 300) =====
-- one per line: name (what the crafting window calls it) | skill | where you get it
local RECIPE_DATA = [==[
White Linen Shirt|1|Trainer
Linen Bag|5|Trainer
Linen Reagent Bag|5|Vendor
Brown Linen Vest|10|Trainer
Linen Belt|15|Trainer
Faction Banner|20|Quest (name not confirmed)
Simple Linen Boots|20|Trainer
Bolt of Linen Cloth|25|Source not confirmed
Blue Linen Shirt|25|Trainer
Brown Linen Pants|25|Trainer
Brown Linen Robe|25|Trainer
Heavy Linen Gloves|25|Trainer
Red Linen Robe|25|Drop (world or dungeon)
Red Linen Shirt|25|Trainer
Simple Dress|25|Trainer
White Linen Robe|25|Trainer
Brown Linen Shirt|35|Source not confirmed
Linen Cloak|35|Source not confirmed
Novice Arcanist's Sash|35|Trainer
Novice Ardent's Sash|35|Trainer
Blue Linen Vest|35|Vendor
Green Linen Bracers|35|Trainer
Red Linen Vest|35|Drop (world or dungeon)
Reinforced Linen Cape|35|Trainer
Simple Linen Pants|40|Source not confirmed
Barbaric Linen Vest|40|Trainer
Green Linen Shirt|40|Trainer
Linen Boots|40|Trainer
Blue Linen Robe|45|Vendor
Handstitched Linen Britches|45|Trainer
Azure Stormsewn Cord|50|Vendor
Azure Stormsewn Cuffs|50|Vendor
Cloudy Stormsewn Cord|50|Vendor
Cloudy Stormsewn Cuffs|50|Vendor
Red Linen Bag|50|Drop (world or dungeon)
Simple Kilt|50|Trainer
Woolen Bag|50|Trainer
Azure Stormsewn Handwraps|55|Vendor
Azure Stormsewn Shoes|55|Vendor
Cloudy Stormsewn Handwraps|55|Vendor
Cloudy Stormsewn Shoes|55|Vendor
Bolt of Woolen Cloth|55|Trainer
Soft-soled Linen Boots|55|Trainer
Woolen Cape|55|Trainer
Azure Stormsewn Leggings|60|Vendor
Azure Stormsewn Vest|60|Vendor
Cloudy Stormsewn Leggings|60|Vendor
Cloudy Stormsewn Vest|60|Vendor
Flame Boots|60|Vendor
Green Woolen Vest|60|Trainer
Heavy Woolen Gloves|60|Trainer
Pearly Boots|60|Vendor
Pristine Boots|60|Vendor
Shadow Boots|60|Vendor
Shining Boots|60|Vendor
Silky Boots|60|Vendor
Woolen Reagent Bag|70|Vendor
Colorful Kilt|70|Drop (world or dungeon)
Pearl-clasped Cloak|70|Trainer
Woolen Boots|70|Trainer
Filigreed Flame Gown|75|Drop (world or dungeon)
Filigreed Pearly Gown|75|Drop (world or dungeon)
Filigreed Pristine Gown|75|Drop (world or dungeon)
Filigreed Shadow Gown|75|Drop (world or dungeon)
Filigreed Shining Gown|75|Drop (world or dungeon)
Filigreed Silky Gown|75|Drop (world or dungeon)
Red Woolen Boots|75|Drop (world or dungeon)
Blue Overalls|75|Vendor
Flame Gloves|75|Vendor
Green Woolen Bag|75|Drop (world or dungeon)
Pearly Gloves|75|Vendor
Pristine Gloves|75|Vendor
Shadow Gloves|75|Vendor
Shining Gloves|75|Vendor
Silky Gloves|75|Vendor
Gray Woolen Shirt|80|Trainer
Gray Woolen Robe|80|Drop (world or dungeon)
Heavy Woolen Cloak|80|Drop (world or dungeon)
Double-stitched Woolen Shoulders|85|Trainer
Flame Sash|85|Vendor
Heavy Woolen Pants|85|Trainer
Pearly Sash|85|Vendor
Pristine Sash|85|Vendor
Shadow Sash|85|Vendor
Shining Sash|85|Vendor
Silky Sash|85|Vendor
Stylish Red Shirt|85|Trainer
White Woolen Dress|85|Trainer
Greater Adept's Robe|90|Vendor
Red Woolen Bag|90|Drop (world or dungeon)
Reinforced Woolen Shoulders|95|Drop (world or dungeon)
Stylish Blue Shirt|95|Drop (world or dungeon)
Stylish Green Shirt|95|Drop (world or dungeon)
Filigreed Flame Leggings|100|Drop (world or dungeon)
Filigreed Pearly Leggings|100|Drop (world or dungeon)
Filigreed Pristine Leggings|100|Drop (world or dungeon)
Filigreed Shadow Leggings|100|Drop (world or dungeon)
Filigreed Shining Leggings|100|Drop (world or dungeon)
Filigreed Silky Leggings|100|Drop (world or dungeon)
Bolt of Silk Cloth|100|Trainer
Flame Circlet|100|Vendor
Pearly Circlet|100|Vendor
Phoenix Gloves|100|Drop (world or dungeon)
Phoenix Pants|100|Drop (world or dungeon)
Pristine Circlet|100|Vendor
Shadow Circlet|100|Vendor
Shining Circlet|100|Vendor
Silky Circlet|100|Vendor
Spidersilk Boots|100|Trainer
Gloves of Meditation|105|Trainer
Bright Yellow Shirt|110|Vendor
Flame Gown|110|Vendor
Lesser Wizard's Robe|110|Trainer
Pearly Gown|110|Vendor
Pristine Gown|110|Vendor
Shadow Gown|110|Vendor
Shining Gown|110|Vendor
Silky Gown|110|Vendor
Spider Silk Slippers|115|Drop (world or dungeon)
Azure Silk Pants|115|Trainer
Azure Silk Hood|120|Trainer
Dark Silk Shirt|120|Vendor
Azure Silk Gloves|120|Vendor
Hands of Darkness|120|Drop (world or dungeon)
Phoenix Bindings|125|Vendor
Filigreed Flame Circlet|125|Drop (world or dungeon)
Filigreed Pearly Circlet|125|Drop (world or dungeon)
Filigreed Pristine Circlet|125|Drop (world or dungeon)
Filigreed Shadow Circlet|125|Drop (world or dungeon)
Filigreed Shining Circlet|125|Drop (world or dungeon)
Filigreed Silky Circlet|125|Drop (world or dungeon)
Silk Reagent Bag|125|Quest reward (Magram or Gelkis in Desolace), or vendor: Mivin Shadowweave for Merchant's Favor
Silk Headband|125|Trainer
White Swashbuckler's Shirt|125|Trainer
Azure Silk Vest|125|Trainer
Flame Leggings|125|Vendor
Pearly Leggings|125|Vendor
Pristine Leggings|125|Vendor
Robes of Arcana|125|Drop (world or dungeon)
Shadow Leggings|125|Vendor
Shining Leggings|125|Vendor
Silky Leggings|125|Vendor
Small Silk Pack|125|Trainer
Truefaith Gloves|125|Drop (world or dungeon)
Enchanter's Cowl|130|Vendor
Green Silk Armor|130|Drop (world or dungeon)
Formal White Shirt|135|Trainer
Earthen Vest|135|Trainer
Shadow Hood|135|Drop (world or dungeon)
Spinning Wheel|140|Blueprint drop: Unstable Sentinel, City of Dalaran
Bolt of Mageweave|140|Trainer
White Wedding Dress|140|Vendor
Red Swashbuckler's Shirt|140|Trainer
Tuxedo Jacket|140|Vendor
Azure Silk Belt|140|Trainer
Azure Silk Cloak|140|Vendor
Boots of the Enchanter|140|Drop (world or dungeon)
Crimson Silk Belt|140|Trainer
Earthen Leggings|140|Source not confirmed
Green Silk Pack|140|Drop (world or dungeon)
Tuxedo Pants|140|Vendor
Crimson Silk Cloak|145|Vendor
Earthen Silk Slippers|145|Source not confirmed
Green Silken Shoulders|145|Trainer
Spider Belt|145|Drop (world or dungeon)
Black Slippers|150|Trainer
Fiery Slippers|150|Trainer
Frothing Slippers|150|Trainer
Gilded Slippers|150|Trainer
Golden Slippers|150|Trainer
Radiant Slippers|150|Trainer
Extraplanar Spidersilk Boots|150|Source not confirmed
Rich Purple Silk Shirt|150|Drop (world or dungeon)
Crimson Silk Vest|150|Trainer
Black Silk Pack|150|Drop (world or dungeon)
Earthen Silk Hood|150|Drop: Slitherblade Sea Witch (1.2%)
Invoker's Cord|150|Drop (world or dungeon)
Invoker's Mantle|150|Drop (world or dungeon)
Long Silken Cloak|150|Trainer
Green Holiday Shirt|155|Drop (world or dungeon)
Azure Shoulders|155|Drop (world or dungeon)
Crimson Silk Shoulders|155|Drop (world or dungeon)
Robe of Power|155|Trainer
Crimson Silk Pantaloons|160|Trainer
Earthen Silk Belt|160|Drop (world or dungeon)
Earthen Silk Gloves|160|Source not confirmed
Black Swashbuckler's Shirt|165|Vendor
Black Handwraps|165|Vendor
Earthen Silk Cuffs|165|Drop (world or dungeon)
Fiery Handwraps|165|Vendor
Frothing Handwraps|165|Vendor
Gilded Handwraps|165|Source not confirmed
Golden Handwraps|165|Vendor
Icy Cloak|165|Vendor
Radiant Handwraps|165|Vendor
Star Belt|165|Drop (world or dungeon)
Black Mageweave Leggings|170|Trainer
Black Mageweave Vest|170|Trainer
Crimson Silk Robe|170|Vendor
Earthen Silk Shoulders|170|Drop (world or dungeon)
Azure Stormsewn Cowl|175|Vendor
Azure Stormsewn Epaulets|175|Vendor
Cloudy Stormsewn Cowl|175|Vendor
Cloudy Stormsewn Epaulets|175|Vendor
Black Mageweave Robe|175|Trainer
Crimson Silk Gloves|175|Trainer
Shadoweave Pants|175|Trainer
Orange Mageweave Shirt|180|Trainer
White Bandit Mask|180|Drop (world or dungeon)
Black Mageweave Gloves|180|Trainer
Red Mageweave Pants|180|Drop (world or dungeon)
Red Mageweave Vest|180|Drop (world or dungeon)
Shadoweave Robe|180|Trainer
Orange Martial Shirt|185|Vendor
Black Cord|190|Source not confirmed
Fiery Cord|190|Source not confirmed
Frothing Cord|190|Source not confirmed
Gilded Cord|190|Source not confirmed
Golden Cord|190|Source not confirmed
Radiant Cord|190|Source not confirmed
Lavender Mageweave Shirt|190|Vendor
Mageweave Reagent Bag|190|Vendor
Black Mageweave Boots|190|Trainer
Black Mageweave Headband|190|Trainer
Black Mageweave Shoulders|190|Trainer
Cindercloth Robe|190|Trainer
Dreamweave Gloves|190|Trainer
Dreamweave Vest|190|Trainer
Enchanted Mageweave Pouch|190|Vendor
Mageweave Bag|190|Trainer
Red Mageweave Gloves|190|Drop (world or dungeon)
Shadoweave Gloves|190|Trainer
Pink Mageweave Shirt|195|Vendor
Simple Black Dress|195|Trainer
Netherflame Shoulders|195|Vendor
Netherfroth Shoulders|195|Vendor
Nethergeld Shoulders|195|Vendor
Netherlight Shoulders|195|Vendor
Netherpearl Shoulders|195|Vendor
Nethershine Shoulders|195|Vendor
Red Mageweave Bag|195|Trainer
Red Mageweave Shoulders|195|Drop (world or dungeon)
Shadoweave Shoulders|195|Trainer
Hyperconductive Arcano-Filament|200|Vendor
Tuxedo Shirt|200|Vendor
Cindercloth Boots|200|Trainer
Red Mageweave Headband|200|Drop (world or dungeon)
Shadoweave Boots|200|Trainer
Bolt of Runecloth|205|Trainer
Dreamweave Circlet|205|Trainer
Netherflame Cuffs|205|Vendor
Netherfroth Cuffs|205|Vendor
Nethergeld Cuffs|205|Vendor
Netherlight Cuffs|205|Vendor
Netherpearl Cuffs|205|Vendor
Nethershine Cuffs|205|Vendor
Frostweave Robe|210|Drop (world or dungeon)
Frostweave Tunic|210|Drop (world or dungeon)
Runecloth Belt|210|Trainer
Black Waistcord|215|Vendor
Cindercloth Vest|215|Drop (world or dungeon)
Earthenweave Cord|215|Source not confirmed
Earthenweave Gloves|215|Source not confirmed
Fiery Waistcord|215|Vendor
Frostweave Gloves|215|Drop (world or dungeon)
Frothing Waistcord|215|Vendor
Ghostweave Cord|215|Source not confirmed
Gilded Waistcord|215|Vendor
Golden Waistcord|215|Vendor
Radiant Waistcord|215|Vendor
Runecloth Bag|215|Drop: Ice Thistle Yeti (Winterspring), or vendor
Runecloth Reagent Bag|215|Vendor
Runecloth Robe|215|Vendor
Runecloth Tunic|215|Drop (world or dungeon)
Soul Pouch|215|Vendor
Ghostweave Belt|220|Drop (world or dungeon)
Runecloth Cloak|220|Vendor
Gneuro-Linked Arcano-Filament Monocle|225|Vendor
Brightcloth Gloves|225|Drop (world or dungeon)
Brightcloth Robe|225|Drop (world or dungeon)
Cindercloth Gloves|225|Drop (world or dungeon)
Earthenweave Boots|225|Source not confirmed
Ghostweave Gloves|225|Drop (world or dungeon)
Ghostweave Vest|225|Drop (world or dungeon)
Brightcloth Cloak|230|Drop (world or dungeon)
Cenarion Herb Bag|230|Vendor
Cindercloth Cloak|230|Drop (world or dungeon)
Enchanted Runecloth Bag|230|Vendor
Felcloth Pants|230|Vendor
Runecloth Gloves|230|Vendor
Wizardweave Leggings|230|Drop (world or dungeon)
Mooncloth|230|Vendor: Qia, Winterspring
Black Gloves|235|Source not confirmed
Fiery Gloves|235|Source not confirmed
Frothing Gloves|235|Source not confirmed
Gilded Gloves|235|Drop: Archaedas, Uldaman
Golden Gloves|235|Source not confirmed
Radiant Gloves|235|Source not confirmed
Black Sandals|235|Vendor
Cindercloth Pants|235|Drop (world or dungeon)
Fiery Sandals|235|Vendor
Frostweave Pants|235|Drop (world or dungeon)
Frothing Sandals|235|Vendor
Gilded Sandals|235|Vendor
Golden Sandals|235|Vendor
Radiant Sandals|235|Vendor
Runecloth Boots|235|Vendor
Admiral's Hat|240|Vendor
Earthenweave Mantle|240|Source not confirmed
Felcloth Boots|240|Drop (world or dungeon)
Runecloth Pants|240|Drop (world or dungeon)
Shadoweave Mask|245|Quest reward: The Undermarket (level 50)
Brightcloth Pants|245|Drop (world or dungeon)
Earthenweave Leggings|245|Source not confirmed
Felcloth Hood|245|Drop (world or dungeon)
Ghostweave Pants|245|Drop (world or dungeon)
Robe of Winter Night|245|Drop (world or dungeon)
Mooncloth Leggings|245|Drop (world or dungeon)
Festival Dress|250|Quest reward: Festive Recipes (Lunar Festival, pick one)
Festival Suit|250|Quest reward: Festive Recipes (Lunar Festival, pick one)
Fractured Mind Pauldrons|250|Source not confirmed
Mantle of Insanity|250|Source not confirmed
Shoulderpads of the Deranged|250|Source not confirmed
Green Winter Clothes|250|Source not confirmed
Red Winter Clothes|250|Source not confirmed
Crusader's Knapsack|250|Unconfirmed in Forever (Season of Discovery pattern)
Scarlet Augur's Cuffs|250|Drop (world or dungeon)
Scarlet Augur's Strap|250|Drop (world or dungeon)
Earthenweave Vest|250|Drop: Suffering Highborne (1.5%)
Ghostweave Mantle|250|Source not confirmed
Runecloth Cuffs|250|Vendor
Runecloth Headband|250|Drop (world or dungeon)
Ghostweave Boots|255|Source not confirmed
Big Bag of Enchantment|255|Drop (world or dungeon)
Earthenweave Cuffs|255|Source not confirmed
Mooncloth Bag|255|Drop (world or dungeon)
Mooncloth Reagent Bag|255|Vendor
Satchel of Cenarius|255|Vendor
Wisdom of the Timbermaw|255|Vendor
Wizardweave Robe|255|Drop (world or dungeon)
Scarlet Augur's Mitts|260|Drop (world or dungeon)
Scarlet Augur's Soles|260|Drop (world or dungeon)
Earthenweave Crown|260|Source not confirmed
Felcloth Robe|260|Drop (world or dungeon)
Ghostweave Hood|260|Drop: Withered Protector (1.7%)
Runecloth Shoulders|260|Drop (world or dungeon)
Wizardweave Turban|260|Drop (world or dungeon)
Felcloth Shoulders|265|Drop (world or dungeon)
Scarlet Augur's Leggings|270|Drop (world or dungeon)
Mooncloth Vest|270|Drop (world or dungeon)
Cloak of Fire|275|Drop (world or dungeon)
Mooncloth Robe|275|Vendor
Mooncloth Shoulders|275|Drop (world or dungeon)
Scarlet Augur's Hood|280|Drop (world or dungeon)
Scarlet Augur's Mantle|280|Drop (world or dungeon)
Scarlet Augur's Vestments|280|Drop (world or dungeon)
Cloak of Warding|280|Drop (world or dungeon)
Felcloth Gloves|280|Drop (world or dungeon)
Inferno Gloves|280|Drop (world or dungeon)
Mooncloth Circlet|280|Drop (world or dungeon)
Mooncloth Gloves|280|Drop (world or dungeon)
Felcloth Bag|285|Source not listed on Wowhead
Gordok Ogre Suit|285|Source not confirmed
Synthetic Gordok Ogre Suit|285|Source not confirmed
Mooncloth Boots|285|Quest reward: Sacred Cloth (Meilosh, Felwood)
Swarmtender's Gloves|285|Vendor
Venomspew Gloves|285|Vendor
Runed Stygian Belt|285|Drop (world or dungeon)
Runed Stygian Boots|285|Drop (world or dungeon)
Runed Stygian Leggings|285|Drop (world or dungeon)
Argent Boots|290|Vendor
Swarmtender's Cord|290|Vendor
Venomspew Cord|290|Vendor
Crimson Dawnwoven Bag|290|Unconfirmed in Forever (Season of Discovery pattern)
Mantle of the Timbermaw|290|Vendor
Incandescent Mooncloth Leggings|290|Drop (world or dungeon)
Swarmtender's Footpads|295|Vendor
Venomspew Footpads|295|Vendor
Belt of the Archmage|295|Drop: Knot Thimblejack's Cache, Dire Maul
Gloves of Spell Mastery|295|Drop (world or dungeon)
Robe of the Archmage|295|Drop (world or dungeon)
Robe of the Void|295|Drop (world or dungeon)
Truefaith Vestments|295|Drop (world or dungeon)
Loom|300|Drop: Blueprint from Baroness Anastari, Stratholme
Argent Shoulders|300|Vendor
Cloak of Earth and Sky|300|Source not confirmed
Fel Cape|300|Source not confirmed
Felblood Soul Bag|300|Source not confirmed
Mana-infused Cord|300|Source not confirmed
Rime-encrusted Boots|300|Source not confirmed
Robes of Fiery Devastation|300|Drop: Blackthorne Ranger (33%)
Bloodvine Boots|300|Vendor
Bloodvine Leggings|300|Vendor
Bloodvine Vest|300|Vendor
Bottomless Bag|300|Drop (world or dungeon)
Bottomless Reagent Bag|300|Drop: Venom Belcher, Stratholme (3.6%)
Core Felcloth Bag|300|Drop (world or dungeon)
Embroidered Belt of the Archmage|300|Drop (world or dungeon)
Flarecore Gloves|300|Vendor
Flarecore Leggings|300|Vendor
Flarecore Mantle|300|Vendor
Flarecore Robe|300|Vendor
Gaea's Embrace|300|Vendor
Glacial Cloak|300|Not available to players (Wowhead)
Glacial Gloves|300|Not available to players (Wowhead)
Glacial Vest|300|Not available to players (Wowhead)
Glacial Wrists|300|Not available to players (Wowhead)
Incandescent Mooncloth Circlet|300|Drop (world or dungeon)
Incandescent Mooncloth Robe|300|Vendor
Incandescent Mooncloth Vest|300|Drop (world or dungeon)
Leather-Reinforced Runecloth Bag|300|Vendor
Sylvan Crown|300|Vendor
Sylvan Shoulders|300|Vendor
Sylvan Vest|300|Vendor
Boots of Conviction|300|Vendor
Demonheart Boots|300|Vendor
Demonheart Gloves|300|Vendor
Demonheart Leggings|300|Vendor
Demonheart Spaulders|300|Vendor
Gloves of Conviction|300|Vendor
Handguards of Conviction|300|Vendor
Leggings of Conviction|300|Vendor
Manaflare Boots|300|Vendor
Manaflare Gloves|300|Vendor
Manaflare Mantle|300|Vendor
Manaflare Pants|300|Vendor
Mantle of Conviction|300|Vendor
Pants of Conviction|300|Vendor
Pauldrons of Conviction|300|Vendor
Treads of Conviction|300|Vendor
Flarecore Wraps|300|Drop (world or dungeon)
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

-- recipes you know: read from the open Tailoring window and remembered for next time
local seen = {}
local function scan()
  local line = try(GetTradeSkillLine)
  if line and line ~= "Tailoring" then return end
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
  local st = sub("tailorKnown")
  for name in pairs(names) do seen[name] = true; st[name] = true end
end

local function noteTurnIn(questId)
  local title
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = try(C_QuestLog.GetTitleForQuestID, questId) end
  if type(title) ~= "string" then return end
  for _, g in ipairs(QUESTS) do
    for _, q in ipairs(g.list) do
      if q.n == title then sub("tailorQuests")[title] = true end
    end
  end
end
do
  local ef = CreateFrame("Frame")
  for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "QUEST_TURNED_IN" }) do pcall(ef.RegisterEvent, ef, ev) end
  ef:SetScript("OnEvent", function(_, ev, a) if ev == "QUEST_TURNED_IN" then pcall(noteTurnIn, a) else pcall(scan) end end)
end

function S.recipeKnown(r)
  if seen[r.name] or sub("tailorKnown")[r.name] then return true end
  return false
end

-- true, false, or nil when the addon cannot tell
local function questDone(q)
  if #q.ids > 0 and anyOf(q.ids, completed) then return true end
  if q.recipes then for _, rn in ipairs(q.recipes) do if S.recipeKnown({ name = rn }) then return true end end end
  if sub("tailorQuests")[q.n] then return true end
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
  if tier >= 4 then return GREEN .. "You have Artisan Tailoring, the top tier.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill = nt.need[1]
  local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
  if rank and rank < needSkill then
    return "|cffe6b840Next tier (" .. NAMES[nt.key] .. ") needs Tailoring " .. needSkill .. " (you have " .. rank .. ").|r", nt.key
  end
  return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(key)
  if openSess[key] ~= nil then return openSess[key] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.tailorOpen
  return (type(db) == "table" and db[key]) and true or false
end
local function setTierOpen(key, v)
  openSess[key] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.tailorOpen = FatchysClassHelperDB.tailorOpen or {}
    FatchysClassHelperDB.tailorOpen[key] = v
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
  GameTooltip:AddLine("Tailoring skill " .. r.skill, 0.6, 0.65, 0.7)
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
  y = put(y, width, GOLD .. "TAILORING|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Tailoring on this character.|r")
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
    y, open3 = fold(y + 12, width, "sec:recipes", GOLD .. "ALL TAILORING PATTERNS|r", nil, { big = true, gap = 8 })
    if open3 then
      local anyScan = next(seen) ~= nil or next(sub("tailorKnown")) ~= nil
      local OK_ICON, NO_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t", "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"
      y = put(y, width, OK_ICON .. MUTED .. " you know it   |r" .. NO_ICON .. MUTED .. " you do not.  The number is the skill the lists give (older recipes: where skill-ups start; new Forever recipes: the skill they need). The right side says where you get it. Click a skill group to open or close it. Hover a pattern for more." .. (anyScan and "" or "  Open your Tailoring window once so the addon can read which ones you know.") .. "|r", { small = true, gap = 6 })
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
    y = put(y + 6, width, MUTED .. "Sources: Warcraft Wiki (Forever tailoring patterns) for the list and Wowhead Forever (tailoring overview, item and quest pages) for trainers and quests. Some trainers have no coordinates because Wowhead's table has none. Many drop and vendor sources do not name the mob or NPC.|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
