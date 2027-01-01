if select(2, UnitClass("player")) ~= "PRIEST" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- PriestHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
PriestHelperEnchants = {
  updated = "2026-12-28",
  holy = {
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
      { name = "Chest - Major Intellect", item = 273560, spell = 20028, src = "Icy Veins (raid), Timesaver", web = { ["Intellect"] = 10 } },
    },
    wrist = {
      { name = "Bracer - Healing Power", src = "Icy Veins", item = 273575, spell = 23802, web = { ["Healing Power"] = 16 } }, -- Icy Veins 2026-12-18
    },
    hands = {
      { name = "Gloves - Minor Haste", src = "Icy Veins", item = 273544, spell = 13948, web = { ["Haste %"] = 1 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Gloves - Healing Power", spell = 25079, src = "Timesaver", web = { ["Healing Power"] = 35, ["Spell Damage"] = 12 } },
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Lesser Arcanum of Voracity", item = 11649, src = "Icy Veins", web = { ["Spirit"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
    },
    feet = {
      { name = "Boots - Speed", src = "Icy Veins", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Boots - Spirit", spell = 20024, src = "Timesaver", web = { ["Spirit"] = 5 } },
    },
    main = {
      { name = "Enchant 2H Weapon - Mighty Healing Power", src = "Icy Veins", item = 273622, web = { ["Healing Power"] = 100, ["Spell Damage"] = 34 } }, -- Icy Veins, RankedBoost 2026-12-19
      { name = "Enchant Weapon - Insight", src = "Icy Veins", item = 273627, proc = true }, -- Icy Veins 2026-12-18
      { name = "Enchant Weapon - Mighty Spirit", src = "Icy Veins", item = 273576, spell = 23803, web = { ["Spirit"] = 20 } }, -- Icy Veins 2026-12-18
      { name = "Enchant Weapon - Healing Power", spell = 22750, src = "RankedBoost (one-hand)", web = { ["Healing Power"] = 55, ["Spell Damage"] = 19 } },
    },
    off = {
      { name = "Off-Hand - Excellent Spirit", spell = 1219578, spellName = "Enchant Off-Hand - Excellent Spirit", src = "Method" },
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "Method, RankedBoost", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Timesaver", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
  disc = {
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
      { name = "Chest - Major Intellect", item = 273560, spell = 20028, src = "Icy Veins (raid), Timesaver", web = { ["Intellect"] = 10 } },
    },
    wrist = {
      { name = "Bracer - Healing Power", src = "Icy Veins", item = 273575, spell = 23802, web = { ["Healing Power"] = 16 } }, -- Icy Veins 2026-12-18
    },
    hands = {
      { name = "Gloves - Minor Haste", src = "Icy Veins", item = 273544, spell = 13948, web = { ["Haste %"] = 1 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Gloves - Healing Power", spell = 25079, src = "Timesaver", web = { ["Healing Power"] = 35, ["Spell Damage"] = 12 } },
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Lesser Arcanum of Voracity", item = 11649, src = "Icy Veins", web = { ["Spirit"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
    },
    feet = {
      { name = "Boots - Speed", src = "Icy Veins", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Boots - Spirit", spell = 20024, src = "Timesaver", web = { ["Spirit"] = 5 } },
    },
    main = {
      { name = "Enchant 2H Weapon - Mighty Healing Power", src = "Icy Veins", item = 273622, web = { ["Healing Power"] = 100, ["Spell Damage"] = 34 } }, -- Icy Veins, RankedBoost 2026-12-19
      { name = "Enchant Weapon - Insight", src = "Icy Veins", item = 273627, proc = true }, -- Icy Veins 2026-12-18
      { name = "Enchant Weapon - Mighty Spirit", src = "Icy Veins", item = 273576, spell = 23803, web = { ["Spirit"] = 20 } }, -- Icy Veins 2026-12-18
      { name = "Enchant Weapon - Healing Power", spell = 22750, src = "RankedBoost (one-hand)", web = { ["Healing Power"] = 55, ["Spell Damage"] = 19 } },
    },
    off = {
      { name = "Off-Hand - Excellent Spirit", spell = 1219578, spellName = "Enchant Off-Hand - Excellent Spirit", src = "Method" },
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "Method, RankedBoost", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Timesaver", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
  shadow = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Icy Veins", item = 273631, spell = 1249057, web = { ["Spell Power"] = 6 } }, -- Icy Veins 2026-12-18
    },
    shoulder = {
      { name = "Zandalar Signet of Mojo", item = 20076, src = "RankedBoost", web = { ["Spell Power"] = 18 } },
      { name = "Power of the Scourge", item = 23545, src = "RankedBoost (Sapphiron)", web = { ["Spell Power"] = 15 } },
      { name = "Shadow Mantle of the Dawn", item = 18173, src = "Icy Veins (raid), LepreStore", web = { ["Shadow Resistance"] = 5 } },
    },
    back = {
      { name = "Cloak - Greater Resistance", src = "Icy Veins", item = 273551, spell = 20014, web = { ["All Resistances"] = 5 } }, -- Icy Veins 2026-12-18
      { name = "Cloak - Lesser Shadow Resistance", spell = 13522, src = "Icy Veins (raid), LepreStore", web = { ["Shadow Resistance"] = 10 } },
      { name = "Cloak - Superior Defense", src = "Timesaver", item = 273552, spell = 20015, web = { ["Armor"] = 70 } }, -- Timesaver 2026-12-28
    },
    chest = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Chest - Greater Stats", src = "Icy Veins", item = 273558, spell = 20025, web = { ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- Icy Veins 2026-12-18
      { name = "Chest - Major Intellect", item = 273560, spell = 20028, src = "Timesaver", web = { ["Intellect"] = 10 } }, -- Timesaver 2026-12-28
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", src = "Icy Veins", item = 273606, spell = 1220624, web = { ["Spell Power"] = 16 } }, -- Icy Veins 2026-12-18
    },
    hands = {
      { name = "Gloves - Shadow Power", spell = 25073, src = "Timesaver", web = { ["Shadow Damage"] = 20 } },
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Gloves - Minor Haste", src = "Icy Veins", item = 273544, spell = 13948, web = { ["Haste %"] = 1 } }, -- Icy Veins 2026-12-18
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Boots - Speed", src = "Icy Veins", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Boots - Spirit", spell = 20024, src = "Timesaver", web = { ["Spirit"] = 5 } },
    },
    main = {
      { name = "Enchant Weapon - Revelation", src = "Icy Veins", item = 273629, spell = 1248805, proc = true }, -- Icy Veins 2026-12-18
      { name = "Enchant Weapon - Spell Power", spell = 22749, src = "Timesaver", web = { ["Spell Power"] = 30 } },
      { name = "Enchant 2H Weapon - Spellblasting", item = 273601, src = "Icy Veins, Mobalytics", web = { ["Spell Power"] = 65 } },
    },
    off = {
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "Method, RankedBoost", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Timesaver", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
}
