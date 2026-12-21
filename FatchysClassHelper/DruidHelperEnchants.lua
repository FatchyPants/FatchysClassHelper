if select(2, UnitClass("player")) ~= "DRUID" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- DruidHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
-- First lists start from the Mage, Priest and Rogue tables (same Forever enchants); the weekly full update replaces them with class guides.
DruidHelperEnchants = {
  updated = "2026-12-21",
  balance = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Conquest Capped, Method", web = { ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-14
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Conquest Capped, Method", spell = 1249057, web = { ["Spell Power"] = 6 } }, -- 2 sources 2026-12-14
    },
    shoulder = {
      { name = "Zandalar Signet of Mojo", item = 20076, src = "RankedBoost", web = { ["Spell Power"] = 18 } },
      { name = "Power of the Scourge", item = 23545, src = "RankedBoost (Sapphiron)", web = { ["Spell Power"] = 15 } },
    },
    back = {
      { name = "Cloak - Subtlety", src = "Conquest Capped, Method", spell = 25084, web = {  } }, -- 2 sources 2026-12-14
      { name = "Cloak - Greater Resistance", src = "Conquest Capped, Method", spell = 20014, web = { ["All Resistances"] = 5 } }, -- 2 sources 2026-12-14
      { name = "Cloak - Superior Defense", spell = 20015, src = "Timesaver", web = { ["Bonus Armor"] = 70 } },
    },
    chest = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
      { name = "Chest - Greater Stats", src = "Conquest Capped, Method", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- 2 sources 2026-12-14
      { name = "Chest - Major Intellect", item = 273560, src = "Timesaver", web = { ["Intellect"] = 10 } },
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", src = "Conquest Capped, Method", spell = 1220624, web = { ["Spell Power"] = 16 } }, -- 2 sources 2026-12-14
      { name = "Bracer - Superior Intellect", src = "Conquest Capped, Method", spell = 1248661, web = { ["Intellect"] = 9 } }, -- 2 sources 2026-12-14
    },
    hands = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
      { name = "Gloves - Minor Haste", src = "Conquest Capped, Method", spell = 13948, web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-14
      { name = "Gloves - Arcane Power", src = "Timesaver" },
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Conquest Capped, Method", web = { ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-14
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
      { name = "Boots - Speed", src = "Conquest Capped, Method", spell = 1328948, web = {  } }, -- 2 sources 2026-12-14
    },
    main = {
      { name = "Enchant 2H Weapon - Spellblasting", src = "Conquest Capped, Method", spell = 1219580, web = { ["Spell Power"] = 65 } }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Revelation", src = "Conquest Capped, Method", spell = 1248805, web = {  } }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Mighty Intellect", src = "Conquest Capped, Method", spell = 23804, web = { ["Intellect"] = 22 } }, -- 2 sources 2026-12-14
      { name = "Enchant 2H Weapon - Mighty Spell Power", src = "Conquest Capped", spell = 1248607, web = { ["Spell Power"] = 30 } }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Spell Power", spell = 22749, src = "Timesaver", web = { ["Spell Power"] = 30 } },
    },
    off = {
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "Method, RankedBoost", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", src = "Timesaver" },
    },
  },
  feral = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Voracity (Strength)", src = "Mobalytics", item = 11645, web = { ["Strength"] = 8 } },
    },
    neck = {
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    legs = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Voracity (Strength)", src = "Mobalytics", item = 11645, web = { ["Strength"] = 8 } },
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "2H Weapon - Strength", src = "Method, RankedBoost", spell = 1248668, web = { ["Strength"] = 25 } }, -- 2 sources 2026-12-13
      { name = "2H Weapon - Agility", src = "Timesaver", web = { ["Agility"] = 25 } },
      { name = "2H Weapon - Superior Impact", src = "Icy Veins" },
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, src = "Icy Veins, Timesaver", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } },
    },
    wrist = {
      { name = "Bracer - Superior Agility", src = "Icy Veins, Timesaver" },
      { name = "Bracer - Superior Strength", src = "LootGuard", spell = 20010, web = { ["Strength"] = 9 } },
    },
    hands = {
      { name = "Gloves - Superior Strength", item = 273623, src = "Icy Veins", spell = 1248640, web = { ["Strength"] = 15 } },
      { name = "Gloves - Superior Agility", spell = 25080, src = "Timesaver", web = { ["Agility"] = 15 } },
      { name = "Gloves - Greater Agility", src = "LootGuard", spell = 20012, web = { ["Agility"] = 7 } },
    },
  },
  resto = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
    },
    neck = {
      { name = "Enchant Necklace - Healing Power", src = "Icy Veins", item = 273632, spell = 1249058, web = { ["Healing Power"] = 6 } }, -- Icy Veins 2026-12-18
    },
    shoulder = {
      { name = "Zandalar Signet of Serenity", item = 20078, src = "RankedBoost", web = { ["Healing Power"] = 33 } },
      { name = "Resilience of the Scourge", item = 23547, src = "RankedBoost (Sapphiron)", web = { ["Healing Power"] = 31 } },
      { name = "Chromatic Mantle of the Dawn", item = 18182, src = "Method", web = { ["All Resistances"] = 5 } },
    },
    back = {
      { name = "Cloak - Superior Defense", src = "Icy Veins", item = 273552, spell = 20015, web = { ["Armor"] = 70 } }, -- Icy Veins 2026-12-18
      { name = "Cloak - Greater Resistance", src = "Icy Veins", item = 273551, spell = 20014, web = { ["All Resistances"] = 5 } }, -- Icy Veins 2026-12-18
    },
    chest = {
      { name = "Chest - Greater Stats", src = "Icy Veins", item = 273558, spell = 20025, web = { ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Chest - Major Intellect", item = 273560, src = "Mobalytics", web = { ["Intellect"] = 10 } },
    },
    wrist = {
      { name = "Bracer - Healing Power", src = "Icy Veins", item = 273575, spell = 23802, web = { ["Healing Power"] = 16 } }, -- Icy Veins 2026-12-18
    },
    hands = {
      { name = "Gloves - Healing Power", item = 273582, spell = 25079, src = "Icy Veins, Timesaver, Mobalytics", web = { ["Healing Power"] = 35, ["Spell Damage"] = 12 } },
      { name = "Gloves - Minor Haste", src = "Icy Veins", item = 273544, spell = 13948, web = { ["Haste %"] = 1 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Lesser Arcanum of Voracity", item = 11649, src = "Icy Veins", web = {  } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
    },
    feet = {
      { name = "Boots - Speed", src = "Icy Veins", spell = 1328948, web = {  } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Boots - Spirit", spell = 20024, src = "Timesaver", web = { ["Spirit"] = 5 } },
    },
    main = {
      { name = "Enchant 2H Weapon - Mighty Healing Power", src = "Icy Veins", item = 273622, web = { ["Healing Power"] = 100, ["Spell Damage"] = 34 } }, -- Icy Veins, RankedBoost 2026-12-19
      { name = "Enchant Weapon - Insight", src = "Icy Veins", item = 273627, web = {  } }, -- Icy Veins 2026-12-18
      { name = "Enchant Weapon - Mighty Spirit", src = "Icy Veins", item = 273576, spell = 23803, web = { ["Spirit"] = 20 } }, -- Icy Veins 2026-12-18
      { name = "Enchant Weapon - Healing Power", spell = 22750, src = "RankedBoost (one-hand)", web = { ["Healing Power"] = 55, ["Spell Damage"] = 19 } },
    },
    off = {
      { name = "Off-Hand - Excellent Spirit", spell = 1219578, spellName = "Enchant Off-Hand - Excellent Spirit", src = "Method" },
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "Method, RankedBoost", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", src = "Timesaver" },
    },
  },
}
