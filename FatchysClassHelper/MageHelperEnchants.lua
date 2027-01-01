if select(2, UnitClass("player")) ~= "MAGE" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- MageHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
MageHelperEnchants = {
  updated = "2026-12-28",
  fire = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Conquest Capped, Method", web = { ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-14
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Conquest Capped, Method", spell = 1249057, web = { ["Spell Power"] = 6 } }, -- 2 sources 2026-12-14
    },
    shoulder = {
      { name = "Chromatic Mantle of the Dawn", item = 18182, src = "Icy Veins (Argent Dawn)", web = { ["All Resistances"] = 5 } },
      { name = "Zandalar Signet of Mojo", item = 20076, src = "RankedBoost", web = { ["Spell Power"] = 18 } },
      { name = "Power of the Scourge", item = 23545, src = "RankedBoost (Sapphiron)", web = { ["Spell Power"] = 15 } },
    },
    back = {
      { name = "Cloak - Subtlety", src = "Conquest Capped, Method", spell = 25084, web = {  } }, -- 2 sources 2026-12-14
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
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
      { name = "Gloves - Minor Haste", src = "Conquest Capped, Method", spell = 13948, web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-14
      { name = "Gloves - Fire Power", spell = 25078, src = "Mobalytics, Timesaver", web = { ["Fire Damage"] = 20 } },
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
      { name = "Enchant 2H Weapon - Spellblasting", src = "Conquest Capped, Method", spell = 1219580, web = { ["Spell Power"] = 65 } }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Revelation", src = "Conquest Capped, Method", spell = 1248805, proc = true }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Mighty Intellect", src = "Conquest Capped, Method", spell = 23804, web = { ["Intellect"] = 22 } }, -- 2 sources 2026-12-14
      { name = "Enchant 2H Weapon - Mighty Spell Power", src = "Conquest Capped", spell = 1248607, web = { ["Spell Power"] = 30 } }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Spell Power", spell = 22749, src = "Timesaver", web = { ["Spell Power"] = 30 } },
    },
    off = {
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "Method, RankedBoost", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Timesaver, Conquest Capped, Icy Veins", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
  frost = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Conquest Capped, Method", web = { ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-14
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Conquest Capped, Method", spell = 1249057, web = { ["Spell Power"] = 6 } }, -- 2 sources 2026-12-14
    },
    shoulder = {
      { name = "Chromatic Mantle of the Dawn", item = 18182, src = "Icy Veins (Argent Dawn)", web = { ["All Resistances"] = 5 } },
      { name = "Zandalar Signet of Mojo", item = 20076, src = "RankedBoost", web = { ["Spell Power"] = 18 } },
      { name = "Power of the Scourge", item = 23545, src = "RankedBoost (Sapphiron)", web = { ["Spell Power"] = 15 } },
    },
    back = {
      { name = "Cloak - Subtlety", src = "Conquest Capped, Method", spell = 25084, web = {  } }, -- 2 sources 2026-12-14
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
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
      { name = "Gloves - Minor Haste", src = "Conquest Capped, Method", spell = 13948, web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-14
      { name = "Gloves - Frost Power", spell = 25074, src = "Mobalytics, Timesaver", web = { ["Frost Damage"] = 20 } },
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
      { name = "Enchant 2H Weapon - Spellblasting", src = "Conquest Capped, Method", spell = 1219580, web = { ["Spell Power"] = 65 } }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Revelation", src = "Conquest Capped, Method", spell = 1248805, proc = true }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Mighty Intellect", src = "Conquest Capped, Method", spell = 23804, web = { ["Intellect"] = 22 } }, -- 2 sources 2026-12-14
      { name = "Enchant 2H Weapon - Mighty Spell Power", src = "Conquest Capped", spell = 1248607, web = { ["Spell Power"] = 30 } }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Spell Power", spell = 22749, src = "Timesaver", web = { ["Spell Power"] = 30 } },
    },
    off = {
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "Method, RankedBoost", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Timesaver, Conquest Capped, Icy Veins", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
  arcane = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Conquest Capped, Method", web = { ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-14
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Conquest Capped, Method", spell = 1249057, web = { ["Spell Power"] = 6 } }, -- 2 sources 2026-12-14
    },
    shoulder = {
      { name = "Chromatic Mantle of the Dawn", item = 18182, src = "Icy Veins (Argent Dawn)", web = { ["All Resistances"] = 5 } },
      { name = "Zandalar Signet of Mojo", item = 20076, src = "RankedBoost", web = { ["Spell Power"] = 18 } },
      { name = "Power of the Scourge", item = 23545, src = "RankedBoost (Sapphiron)", web = { ["Spell Power"] = 15 } },
    },
    back = {
      { name = "Cloak - Subtlety", src = "Conquest Capped, Method", spell = 25084, web = {  } }, -- 2 sources 2026-12-14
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
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Conquest Capped, Method", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-14
      { name = "Gloves - Minor Haste", src = "Conquest Capped, Method", spell = 13948, web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-14
      { name = "Gloves - Arcane Power", item = 273595, spell = 1213626, src = "Icy Veins, Mobalytics, Timesaver", web = { ["Arcane Damage"] = 20 } },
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
      { name = "Enchant 2H Weapon - Spellblasting", src = "Conquest Capped, Method", spell = 1219580, web = { ["Spell Power"] = 65 } }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Revelation", src = "Conquest Capped, Method", spell = 1248805, proc = true }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Mighty Intellect", src = "Conquest Capped, Method", spell = 23804, web = { ["Intellect"] = 22 } }, -- 2 sources 2026-12-14
      { name = "Enchant 2H Weapon - Mighty Spell Power", src = "Conquest Capped", spell = 1248607, web = { ["Spell Power"] = 30 } }, -- 2 sources 2026-12-14
      { name = "Enchant Weapon - Spell Power", spell = 22749, src = "Timesaver", web = { ["Spell Power"] = 30 } },
    },
    off = {
      { name = "Off-Hand - Superior Intellect", spell = 1219577, spellName = "Enchant Off-Hand - Superior Intellect", src = "Method, RankedBoost", web = { ["Intellect"] = 9 } },
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Timesaver, Conquest Capped, Icy Veins", web = { ["Intellect"] = 6, ["Spirit"] = 5 } },
    },
  },
}
