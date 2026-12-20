if select(2, UnitClass("player")) ~= "SHAMAN" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- ShamanHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
-- These first lists start from the Paladin / Priest tables (same Forever enchants) with caster or melee-only entries removed; the nightly update replaces them with class guides.
ShamanHelperEnchants = {
  updated = "2026-12-18",
  ele = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Icy Veins", spell = 273631, web = { ["Spell Power"] = 6 } }, -- Icy Veins 2026-12-18
    },
    back = {
      { name = "Cloak - Greater Resistance", src = "Icy Veins", spell = 273551, web = { ["All Resistances"] = 5 } }, -- Icy Veins 2026-12-18
    },
    chest = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Chest - Greater Stats", src = "Icy Veins", spell = 273558, web = { ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- Icy Veins 2026-12-18
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", src = "Icy Veins", spell = 273606, web = { ["Spell Power"] = 16 } }, -- Icy Veins 2026-12-18
    },
    hands = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Gloves - Minor Haste", src = "Icy Veins", spell = 273544, web = { ["Haste %"] = 1 } }, -- Icy Veins 2026-12-18
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Boots - Speed", src = "Icy Veins", spell = 289559, web = {  } }, -- Icy Veins 2026-12-18
    },
    main = {
      { name = "Enchant Weapon - Revelation", src = "Icy Veins", spell = 273629, web = {  } }, -- Icy Veins 2026-12-18
    },
  },
  enh = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Voracity (Strength)", src = "RankedBoost (melee)", item = 11645, web = { ["Strength"] = 8 } }, -- 2 sources 2026-12-13
    },
    neck = {
      { name = "Necklace - Spell Power", item = 273631, src = "Icy Veins", spell = 1249057, web = { ["Spell Power"] = 6 } }, -- 2 sources 2026-12-11
      { name = "Necklace - Strength", src = "Method, RankedBoost (melee)", spell = 1249019, web = { ["Strength"] = 5 } }, -- 2 sources 2026-12-13
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, src = "Icy Veins, Timesaver", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- 2 sources 2026-12-11
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", item = 273606, src = "Icy Veins, Timesaver", spell = 1220624, web = { ["Spell Power"] = 16 } }, -- 2 sources 2026-12-11
      { name = "Bracer - Superior Strength", src = "Method, RankedBoost (melee)", spell = 20010, web = { ["Strength"] = 9 } }, -- 2 sources 2026-12-11
    },
    hands = {
      { name = "Gloves - Superior Strength", item = 273623, src = "Icy Veins (Unsealed Wrath), Timesaver", spell = 1248640, web = { ["Strength"] = 15 } }, -- 2 sources 2026-12-11
    },
    legs = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Voracity (Strength)", src = "RankedBoost (melee)", item = 11645, web = { ["Strength"] = 8 } }, -- 2 sources 2026-12-13
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins (armor kit)", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-11
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "2H Weapon - Spellblasting", item = 273601, src = "Icy Veins (Shockadin), Timesaver", spell = 1219580, web = { ["Spell Power"] = 65 } }, -- 2 sources 2026-12-11
      { name = "2H Weapon - Strength", src = "Method, RankedBoost", spell = 1248668, web = { ["Strength"] = 25 } }, -- 2 sources 2026-12-13
      { name = "Iron Counterweight", item = 6043, src = "Icy Veins (cheap Shockadin)", web = { ["Haste %"] = 3 } }, -- 2 sources 2026-12-13
    },
  },
  resto = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
    },
    neck = {
      { name = "Necklace - Spell Power", src = "Icy Veins", spell = 273631, web = { ["Spell Power"] = 6 } }, -- Icy Veins 2026-12-18
    },
    back = {
      { name = "Cloak - Greater Resistance", src = "Icy Veins", spell = 273551, web = { ["All Resistances"] = 5 } }, -- Icy Veins 2026-12-18
    },
    chest = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Chest - Greater Stats", src = "Icy Veins", spell = 273558, web = { ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- Icy Veins 2026-12-18
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", src = "Icy Veins", spell = 273606, web = { ["Spell Power"] = 16 } }, -- Icy Veins 2026-12-18
    },
    hands = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Gloves - Minor Haste", src = "Icy Veins", spell = 273544, web = { ["Haste %"] = 1 } }, -- Icy Veins 2026-12-18
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Spell Damage"] = 8 } }, -- Icy Veins 2026-12-18
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-18
      { name = "Boots - Speed", src = "Icy Veins", spell = 289559, web = {  } }, -- Icy Veins 2026-12-18
    },
    main = {
      { name = "Enchant Weapon - Revelation", src = "Icy Veins", spell = 273629, web = {  } }, -- Icy Veins 2026-12-18
    },
  },
}
