if select(2, UnitClass("player")) ~= "WARLOCK" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- WarlockHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
WarlockHelperEnchants = {
  updated = "2026-12-26",
  affl = {
    head = {
      { name = "Arcanum of Focus", src = "Conquest Capped, Icy Veins", item = 18330, web = { ["Spell Damage"] = 8 } },
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Conquest Capped, Method, Icy Veins", spell = 1249057, web = { ["Spell Power"] = 6 } },
    },
    back = {
      { name = "Cloak - Subtlety", src = "Conquest Capped, Method", spell = 25084, web = {  } },
      { name = "Cloak - Greater Resistance", src = "Conquest Capped, Method", spell = 20014, web = { ["All Resistances"] = 5 } },
    },
    chest = {
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
      { name = "Chest - Major Intellect", item = 273560, spell = 20028, src = "Method", web = { ["Intellect"] = 10 } },
      { name = "Chest - Greater Stats", src = "Conquest Capped, Method", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } },
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", src = "Conquest Capped, Method, Icy Veins", spell = 1220624, web = { ["Spell Power"] = 16 } },
      { name = "Bracer - Superior Intellect", src = "Mobalytics, Method, Conquest Capped", spell = 1248661, web = { ["Intellect"] = 9 } },
    },
    hands = {
      { name = "Gloves - Shadow Power", src = "Method", spell = 25073, web = { ["Shadow Damage"] = 20 } },
      { name = "Gloves - Minor Haste", src = "Conquest Capped, Icy Veins", spell = 13948, web = { ["Haste %"] = 1 } },
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
    },
    legs = {
      { name = "Arcanum of Focus", src = "Conquest Capped, Icy Veins", item = 18330, web = { ["Spell Damage"] = 8 } },
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
      { name = "Boots - Speed", src = "Conquest Capped, Mobalytics, Icy Veins", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- run speed 8%, 2 sources (Wowhead, Icy Veins) 2026-12-27
      { name = "Boots - Greater Stamina", src = "Method", spell = 20020, web = { ["Stamina"] = 7 } },
    },
    main = {
      { name = "Enchant 2H Weapon - Spellblasting", src = "Mobalytics, Method, Conquest Capped, Icy Veins", spell = 1219580, web = { ["Spell Power"] = 65 } },
      { name = "Enchant Weapon - Spell Power", src = "Conquest Capped, Method, Icy Veins", spell = 22749, web = { ["Spell Power"] = 30 } },
      { name = "Enchant Weapon - Revelation", src = "Conquest Capped", spell = 1248805, proc = true },
      { name = "Enchant Weapon - Mighty Intellect", src = "Conquest Capped", spell = 23804, web = { ["Intellect"] = 22 } },
    },
    off = {
      { name = "Off-Hand - Superior Intellect", src = "Conquest Capped", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Icy Veins", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
  demo = {
    head = {
      { name = "Arcanum of Focus", src = "Conquest Capped, Icy Veins", item = 18330, web = { ["Spell Damage"] = 8 } },
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Conquest Capped, Method, Icy Veins", spell = 1249057, web = { ["Spell Power"] = 6 } },
    },
    back = {
      { name = "Cloak - Subtlety", src = "Conquest Capped, Method", spell = 25084, web = {  } },
      { name = "Cloak - Greater Resistance", src = "Conquest Capped, Method", spell = 20014, web = { ["All Resistances"] = 5 } },
    },
    chest = {
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
      { name = "Chest - Major Intellect", item = 273560, spell = 20028, src = "Method", web = { ["Intellect"] = 10 } },
      { name = "Chest - Greater Stats", src = "Conquest Capped, Method", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } },
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", src = "Conquest Capped, Method, Icy Veins", spell = 1220624, web = { ["Spell Power"] = 16 } },
      { name = "Bracer - Superior Intellect", src = "Mobalytics, Method, Conquest Capped", spell = 1248661, web = { ["Intellect"] = 9 } },
    },
    hands = {
      { name = "Gloves - Shadow Power", src = "Method", spell = 25073, web = { ["Shadow Damage"] = 20 } },
      { name = "Gloves - Minor Haste", src = "Conquest Capped, Icy Veins", spell = 13948, web = { ["Haste %"] = 1 } },
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
    },
    legs = {
      { name = "Arcanum of Focus", src = "Conquest Capped, Icy Veins", item = 18330, web = { ["Spell Damage"] = 8 } },
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
      { name = "Boots - Speed", src = "Conquest Capped, Mobalytics, Icy Veins", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- run speed 8%, 2 sources (Wowhead, Icy Veins) 2026-12-27
      { name = "Boots - Greater Stamina", src = "Method", spell = 20020, web = { ["Stamina"] = 7 } },
    },
    main = {
      { name = "Enchant 2H Weapon - Spellblasting", src = "Mobalytics, Method, Conquest Capped, Icy Veins", spell = 1219580, web = { ["Spell Power"] = 65 } },
      { name = "Enchant Weapon - Spell Power", src = "Conquest Capped, Method, Icy Veins", spell = 22749, web = { ["Spell Power"] = 30 } },
      { name = "Enchant Weapon - Revelation", src = "Conquest Capped", spell = 1248805, proc = true },
      { name = "Enchant Weapon - Mighty Intellect", src = "Conquest Capped", spell = 23804, web = { ["Intellect"] = 22 } },
    },
    off = {
      { name = "Off-Hand - Superior Intellect", src = "Conquest Capped", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Icy Veins", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
  destro = {
    head = {
      { name = "Arcanum of Focus", src = "Conquest Capped, Icy Veins", item = 18330, web = { ["Spell Damage"] = 8 } },
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Conquest Capped, Method, Icy Veins", spell = 1249057, web = { ["Spell Power"] = 6 } },
    },
    back = {
      { name = "Cloak - Subtlety", src = "Conquest Capped, Method", spell = 25084, web = {  } },
      { name = "Cloak - Greater Resistance", src = "Conquest Capped, Method", spell = 20014, web = { ["All Resistances"] = 5 } },
    },
    chest = {
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
      { name = "Chest - Major Intellect", item = 273560, spell = 20028, src = "Method", web = { ["Intellect"] = 10 } },
      { name = "Chest - Greater Stats", src = "Conquest Capped, Method", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } },
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", src = "Conquest Capped, Method, Icy Veins", spell = 1220624, web = { ["Spell Power"] = 16 } },
      { name = "Bracer - Superior Intellect", src = "Mobalytics, Method, Conquest Capped", spell = 1248661, web = { ["Intellect"] = 9 } },
    },
    hands = {
      { name = "Gloves - Fire Power", src = "Timesaver (Destruction), MythicSim", spell = 25074, web = { ["Fire Damage"] = 20 } },
      { name = "Gloves - Shadow Power", src = "Method", spell = 25073, web = { ["Shadow Damage"] = 20 } },
      { name = "Gloves - Minor Haste", src = "Conquest Capped, Icy Veins", spell = 13948, web = { ["Haste %"] = 1 } },
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
    },
    legs = {
      { name = "Arcanum of Focus", src = "Conquest Capped, Icy Veins", item = 18330, web = { ["Spell Damage"] = 8 } },
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", src = "Conquest Capped, Icy Veins", item = 252487, web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } },
      { name = "Boots - Speed", src = "Conquest Capped, Mobalytics, Icy Veins", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- run speed 8%, 2 sources (Wowhead, Icy Veins) 2026-12-27
      { name = "Boots - Greater Stamina", src = "Method", spell = 20020, web = { ["Stamina"] = 7 } },
    },
    main = {
      { name = "Enchant 2H Weapon - Spellblasting", src = "Mobalytics, Method, Conquest Capped, Icy Veins", spell = 1219580, web = { ["Spell Power"] = 65 } },
      { name = "Enchant Weapon - Spell Power", src = "Conquest Capped, Method, Icy Veins", spell = 22749, web = { ["Spell Power"] = 30 } },
      { name = "Enchant Weapon - Revelation", src = "Conquest Capped", spell = 1248805, proc = true },
      { name = "Enchant Weapon - Mighty Intellect", src = "Conquest Capped", spell = 23804, web = { ["Intellect"] = 22 } },
    },
    off = {
      { name = "Off-Hand - Superior Intellect", src = "Conquest Capped", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Icy Veins", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
}
