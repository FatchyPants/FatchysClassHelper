if select(2, UnitClass("player")) ~= "DRUID" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- DruidHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
-- First lists start from the Mage, Priest and Rogue tables (same Forever enchants); the weekly full update replaces them with class guides.
DruidHelperEnchants = {
  updated = "2026-12-29",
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
      { name = "Cloak - Subtlety", src = "Conquest Capped, Method", spell = 25084, web = {  } }, -- 2 sources; spell id confirmed 2026-12-22
      { name = "Cloak - Greater Resistance", src = "Conquest Capped, Method", spell = 20014, web = { ["All Resistances"] = 5 } }, -- 2 sources 2026-12-14
    },
    chest = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
      { name = "Chest - Greater Stats", src = "Conquest Capped, Method", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- 2 sources 2026-12-14
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", src = "Conquest Capped, Method", spell = 1220624, web = { ["Spell Power"] = 16 } }, -- 2 sources 2026-12-14
      { name = "Bracer - Superior Intellect", src = "Conquest Capped, Method", spell = 1248661, web = { ["Intellect"] = 9 } }, -- 2 sources 2026-12-14
    },
    hands = {
      { name = "Gloves - Arcane Power", item = 273595, spell = 1213626, src = "Conquest Capped, Method, Warcraft Tavern", web = { ["Arcane Damage"] = 20 } }, -- 3 sources 2026-12-22
      { name = "Gloves - Natural Power", src = "Warcraft Tavern (4+ targets)", spell = 1248645 }, -- spell verified on Wowhead 2026-12-20
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Conquest Capped, Method", web = { ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-14
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
      { name = "Boots - Speed", src = "Conquest Capped, Method", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- 2 sources 2026-12-14
    },
    main = {
      { name = "Enchant 2H Weapon - Spellblasting", src = "Conquest Capped, Method", spell = 1219580, web = { ["Spell Power"] = 65 } }, -- 2 sources 2026-12-22
      { name = "Enchant 2H Weapon - Mighty Spell Power", src = "Conquest Capped, Method", spell = 1248607, web = { ["Spell Power"] = 55 } }, -- 2 sources 2026-12-22
      { name = "Enchant Weapon - Spell Power", spell = 22749, src = "Conquest Capped, Method (one-hand)", web = { ["Spell Power"] = 30 } },
      { name = "Enchant Weapon - Revelation", src = "Conquest Capped, Warcraft Tavern (one-hand)", spell = 1248805, proc = true },
      { name = "Enchant Weapon - Mighty Intellect", src = "Conquest Capped", spell = 23804, web = { ["Intellect"] = 22 } },
    },
    off = {
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "Conquest Capped, Method, RankedBoost", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Conquest Capped, Warcraft Tavern", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
  feral = {
    head = {
      { name = "Lesser Arcanum of Voracity (Strength)", src = "Conquest Capped, Method, Mobalytics", item = 11645, web = { ["Strength"] = 8 } },
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins (not re-found 2026-12-22)", web = { ["Haste %"] = 1 } },
    },
    neck = {
      { name = "Necklace - Agility", src = "Method, Conquest Capped", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-22
      { name = "Necklace - Strength", src = "Conquest Capped", spell = 1249019 },
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    legs = {
      { name = "Lesser Arcanum of Voracity (Strength)", src = "Conquest Capped, Method, Mobalytics", item = 11645, web = { ["Strength"] = 8 } },
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins (not re-found 2026-12-22)", web = { ["Haste %"] = 1 } },
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Timesaver, Conquest Capped", spell = 20023, web = { ["Agility"] = 7 } },
      { name = "Forceful Rugged Armor Kit", item = 252488, src = "Conquest Capped" },
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath), Conquest Capped", spell = 20034, proc = true },
      { name = "2H Weapon - Strength", src = "Method, RankedBoost, Conquest Capped", spell = 1248668, web = { ["Strength"] = 25 } },
      { name = "2H Weapon - Agility", src = "Timesaver, Conquest Capped", spell = 27837, web = { ["Agility"] = 25 } },
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, src = "Conquest Capped, Method, Icy Veins, Timesaver", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } },
      { name = "Forceful Rugged Armor Kit", item = 252488, src = "Conquest Capped" },
    },
    wrist = {
      { name = "Bracer - Superior Agility", item = 273620, spell = 1248599, src = "Icy Veins, Timesaver, Conquest Capped", web = { ["Agility"] = 9 } },
      { name = "Bracer - Superior Strength", src = "Conquest Capped, LootGuard", spell = 20010, web = { ["Strength"] = 9 } },
      { name = "Bracer - Greater Agility", src = "Conquest Capped", spell = 1248500, web = { ["Agility"] = 7 } },
    },
    hands = {
      { name = "Gloves - Superior Strength", item = 273623, src = "Icy Veins, Conquest Capped, Method", spell = 1248640, web = { ["Strength"] = 15 } },
      { name = "Gloves - Superior Agility", item = 273583, spell = 25080, src = "Timesaver, Conquest Capped", web = { ["Agility"] = 15 } },
    },
  },
  resto = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Lesser Arcanum of Voracity (Spirit)", item = 11649, src = "MythicSim, Icy Veins, Method (as Lesser Arcane Amalgamation)", web = { ["Spirit"] = 8 } }, -- id and +8 Spirit confirmed 2026-12-29 (warcraft.wiki.gg, RankedBoost, MythicSim)
    },
    neck = {
      { name = "Enchant Necklace - Healing Power", src = "Icy Veins, Conquest Capped, Method", item = 273632, spell = 1249058, web = { ["Healing Power"] = 6 } },
      { name = "Necklace - Spell Power", src = "Conquest Capped", spell = 1249057, web = { ["Spell Power"] = 6 } },
    },
    shoulder = {
      { name = "Zandalar Signet of Serenity", item = 20078, src = "RankedBoost", web = { ["Healing Power"] = 33 } },
      { name = "Resilience of the Scourge", item = 23547, src = "RankedBoost (Sapphiron)", web = { ["Healing Power"] = 31 } },
      { name = "Chromatic Mantle of the Dawn", item = 18182, src = "Method", web = { ["All Resistances"] = 5 } },
    },
    back = {
      { name = "Cloak - Greater Resistance", src = "Conquest Capped, Method, Icy Veins", item = 273551, spell = 20014, web = { ["All Resistances"] = 5 } },
      { name = "Cloak - Subtlety", src = "Conquest Capped, Method", spell = 25084, web = {  } },
      { name = "Cloak - Superior Defense", src = "Icy Veins (not re-found 2026-12-22)", item = 273552, spell = 20015, web = { ["Armor"] = 70 } },
    },
    chest = {
      { name = "Chest - Major Intellect", item = 273560, spell = 20028, src = "Conquest Capped, Method, Mobalytics", web = { ["Intellect"] = 10 } },
      { name = "Chest - Greater Stats", src = "Conquest Capped, Method, Icy Veins", item = 273558, spell = 20025, web = { ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } },
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
    },
    wrist = {
      { name = "Bracer - Healing Power", src = "Icy Veins, Conquest Capped, Method", item = 273575, spell = 23802, web = { ["Healing Power"] = 24, ["Spell Damage"] = 8 } },
      { name = "Bracer - Lesser Healing Power", src = "Conquest Capped", spell = 1248498, web = { ["Healing Power"] = 16 } },
      { name = "Bracer - Superior Intellect", src = "Method, Conquest Capped", spell = 1248661, web = { ["Intellect"] = 9 } },
    },
    hands = {
      { name = "Gloves - Healing Power", item = 273582, spell = 25079, src = "Icy Veins, Timesaver, Mobalytics", web = { ["Healing Power"] = 35, ["Spell Damage"] = 12 } },
      { name = "Gloves - Minor Haste", src = "Icy Veins", item = 273544, spell = 13948, web = { ["Haste %"] = 1 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Lesser Arcanum of Voracity (Spirit)", item = 11649, src = "MythicSim, Icy Veins, Method", web = { ["Spirit"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
    },
    feet = {
      { name = "Boots - Spirit", spell = 20024, src = "Conquest Capped, Method, Timesaver", web = { ["Spirit"] = 5 } },
      { name = "Boots - Speed", src = "Icy Veins, Conquest Capped, Method", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- run speed 8%, 2 sources (Wowhead, Icy Veins) 2026-12-27
      { name = "Boots - Greater Stamina", spell = 20020, src = "Method" },
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
    },
    main = {
      { name = "Enchant 2H Weapon - Mighty Healing Power", src = "Icy Veins, Conquest Capped, Method", item = 273622, spell = 1248636, web = { ["Healing Power"] = 100, ["Spell Damage"] = 34 } },
      { name = "Enchant Weapon - Insight", src = "Icy Veins, Conquest Capped, Method", item = 273627, spell = 1248757, proc = true },
      { name = "Enchant Weapon - Mighty Spirit", src = "Icy Veins, Conquest Capped", item = 273576, spell = 23803, web = { ["Spirit"] = 22 } },
      { name = "Enchant Weapon - Healing Power", spell = 22750, src = "RankedBoost (one-hand)", web = { ["Healing Power"] = 55, ["Spell Damage"] = 19 } },
    },
    off = {
      { name = "Off-Hand - Excellent Spirit", spell = 1219578, spellName = "Enchant Off-Hand - Excellent Spirit", src = "Method, Conquest Capped" },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Conquest Capped, Timesaver", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "RankedBoost (not on Method/CC resto lists)", web = { ["Intellect"] = 9 } },
    },
  },
}
