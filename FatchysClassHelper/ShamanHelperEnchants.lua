if select(2, UnitClass("player")) ~= "SHAMAN" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- ShamanHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
-- Re-verified 2026-12-27 against Icy Veins, Mobalytics, Method, Timesaver, RankedBoost (item = enchant item, spell = enchant spell id).
ShamanHelperEnchants = {
  updated = "2026-12-27",
  ele = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins, Mobalytics", web = { ["Spell Damage"] = 8 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    neck = {
      { name = "Necklace - Spell Power", item = 273631, src = "Icy Veins, Mobalytics", spell = 1249057, web = { ["Spell Power"] = 6 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    back = {
      { name = "Cloak - Greater Resistance", item = 273551, src = "Icy Veins says Lesser Shadow Resistance (id not found); Greater Resistance is the available pick", spell = 20014, web = { ["All Resistances"] = 5 } }, -- Icy Veins 2026-12-27
    },
    chest = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins, Mobalytics", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Chest - Greater Stats", item = 273558, src = "Mobalytics", spell = 20025, web = { ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", item = 273606, src = "Icy Veins, Mobalytics", spell = 1220624, web = { ["Spell Power"] = 16 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    hands = {
      { name = "Gloves - Natural Power", src = "Icy Veins, Mobalytics, RankedBoost", spell = 1248645, web = { ["Nature Damage"] = 20 } }, -- Icy Veins, Mobalytics, RankedBoost 2026-12-27 (spell id on Wowhead 2026-12-20)
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins 2026-12-27
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins, Mobalytics", web = { ["Spell Damage"] = 8 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Boots - Speed", item = 289559, src = "Mobalytics", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    main = {
      { name = "Enchant Weapon - Revelation", item = 273629, src = "Icy Veins, Mobalytics", spell = 1248805, proc = true }, -- Icy Veins, Mobalytics 2026-12-20
    },
  },
  enh = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins, Mobalytics", web = { ["Haste %"] = 1 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Lesser Arcanum of Voracity (Strength)", src = "RankedBoost (melee)", item = 11645, web = { ["Strength"] = 8 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    neck = {
      { name = "Necklace - Strength", src = "Icy Veins, Mobalytics, Method", spell = 1249019, web = { ["Strength"] = 5 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Necklace - Spell Power", item = 273631, src = "Icy Veins", spell = 1249057, web = { ["Spell Power"] = 6 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Mobalytics, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, src = "Icy Veins, Mobalytics, Timesaver", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    wrist = {
      { name = "Bracer - Greater Spellpower", item = 273606, src = "Icy Veins, Mobalytics, Timesaver", spell = 1220624, web = { ["Spell Power"] = 16 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Bracer - Superior Strength", src = "Mobalytics, Method, RankedBoost (melee)", spell = 20010, web = { ["Strength"] = 9 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    hands = {
      { name = "Gloves - Superior Strength", item = 273623, src = "Icy Veins, Mobalytics, Timesaver", spell = 1248640, web = { ["Strength"] = 15 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    legs = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins, Mobalytics", web = { ["Haste %"] = 1 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Lesser Arcanum of Voracity (Strength)", src = "RankedBoost (melee)", item = 11645, web = { ["Strength"] = 8 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Mobalytics, Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins (armor kit)", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins, Mobalytics", spell = 20034, proc = true }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "2H Weapon - Spellblasting", item = 273601, src = "Icy Veins, Timesaver", spell = 1219580, web = { ["Spell Power"] = 65 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "2H Weapon - Strength", src = "Method, RankedBoost", spell = 1248668, web = { ["Strength"] = 25 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Iron Counterweight", item = 6043, src = "Icy Veins (cheap)", web = { ["Haste %"] = 3 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
  },
  resto = {
    head = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins, Mobalytics", web = { ["Spell Damage"] = 8 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    neck = {
      { name = "Necklace - Healing Power", item = 273632, src = "Icy Veins, Mobalytics", spell = 1249058, web = { ["Healing Power"] = 6 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    back = {
      { name = "Cloak - Greater Resistance", item = 273551, src = "Mobalytics (Icy Veins: Lesser Shadow Resistance)", spell = 20014, web = { ["All Resistances"] = 5 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    chest = {
      { name = "Chest - Major Intellect", item = 273560, spell = 20028, src = "Icy Veins, Mobalytics", web = { ["Intellect"] = 10 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Chest - Greater Stats", item = 273558, src = "Icy Veins", spell = 20025, web = { ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    wrist = {
      { name = "Bracer - Healing Power", item = 273575, src = "Icy Veins, Mobalytics", spell = 23802, web = { ["Healing Power"] = 16 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    hands = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins, Mobalytics (Tier 1)", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Gloves - Healing Power", item = 273582, src = "Mobalytics (pre-raid), Timesaver", spell = 25079, web = { ["Healing Power"] = 35, ["Spell Damage"] = 12 } }, -- Mobalytics, Timesaver, RankedBoost 2026-12-27
    },
    legs = {
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins, Mobalytics", web = { ["Spell Damage"] = 8 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    feet = {
      { name = "Boots - Speed", item = 289559, src = "Icy Veins, Mobalytics", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- Icy Veins, Mobalytics 2026-12-20
    },
    main = {
      { name = "2H Weapon - Mighty Healing Power", item = 273622, src = "Icy Veins, Mobalytics (Tier 1)", web = { ["Healing Power"] = 100, ["Spell Damage"] = 34 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Weapon - Healing Power", item = 273571, src = "Mobalytics (one-hander)", spell = 22750, web = { ["Healing Power"] = 55, ["Spell Damage"] = 19 } }, -- Icy Veins, Mobalytics 2026-12-20
      { name = "Enchant Weapon - Insight", item = 273627, src = "Icy Veins", proc = true }, -- Icy Veins, Mobalytics 2026-12-20
    },
  },
}
