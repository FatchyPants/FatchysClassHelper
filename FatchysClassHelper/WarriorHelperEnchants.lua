if select(2, UnitClass("player")) ~= "WARRIOR" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- WarriorHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
-- These first lists start from the Paladin / Priest tables (same Forever enchants) with caster or melee-only entries removed; the nightly update replaces them with class guides.
WarriorHelperEnchants = {
  updated = "2026-12-31",
  arms = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Voracity (Strength)", src = "RankedBoost (melee)", item = 11645, web = { ["Strength"] = 8 } }, -- 2 sources 2026-12-13
    },
    neck = {
      { name = "Necklace - Strength", src = "Method, RankedBoost (melee)", spell = 1249019, web = { ["Strength"] = 5 } }, -- 2 sources 2026-12-13
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    shoulder = {
      { name = "Might of the Scourge", src = "RankedBoost (Sapphiron)", item = 23548, web = { ["Attack Power"] = 26, ["Crit %"] = 1 } }, -- 2 sources 2026-12-14
      { name = "Zandalar Signet of Might", item = 20077, src = "RankedBoost", web = { ["Attack Power"] = 30 } },
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, src = "Icy Veins, Timesaver", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- 2 sources 2026-12-11
    },
    wrist = {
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
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Boots - Speed", src = "Icy Veins, Conquest Capped", item = 289559, spell = 1328948 }, -- 2 sources 2026-12-21
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "2H Weapon - Strength", src = "Method, RankedBoost", spell = 1248668, web = { ["Strength"] = 25 } }, -- 2 sources 2026-12-13
      { name = "Weapon - Agility", spell = 23800, src = "Wowhead", web = { ["Agility"] = 25 } },
    },
  },
  fury = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Voracity (Strength)", src = "RankedBoost (melee)", item = 11645, web = { ["Strength"] = 8 } }, -- 2 sources 2026-12-13
    },
    neck = {
      { name = "Necklace - Strength", src = "Method, RankedBoost (melee)", spell = 1249019, web = { ["Strength"] = 5 } }, -- 2 sources 2026-12-13
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    shoulder = {
      { name = "Might of the Scourge", src = "RankedBoost (Sapphiron)", item = 23548, web = { ["Attack Power"] = 26, ["Crit %"] = 1 } }, -- 2 sources 2026-12-14
      { name = "Zandalar Signet of Might", item = 20077, src = "RankedBoost", web = { ["Attack Power"] = 30 } },
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, src = "Icy Veins, Timesaver", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- 2 sources 2026-12-11
    },
    wrist = {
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
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Boots - Speed", src = "Icy Veins, Conquest Capped", item = 289559, spell = 1328948 }, -- 2 sources 2026-12-21
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "2H Weapon - Strength", src = "Method, RankedBoost", spell = 1248668, web = { ["Strength"] = 25 } }, -- 2 sources 2026-12-13
      { name = "Weapon - Agility", spell = 23800, src = "Wowhead", web = { ["Agility"] = 25 } },
    },
  },
  prot = {
    head = {
      { name = "Lesser Arcanum of Constitution", item = 11642, src = "Icy Veins, Mobalytics, Conquest Capped" }, -- 3 sources 2026-12-31
      { name = "Arcanum of Protection", item = 18331, src = "Dire Maul (Conquest Capped)", web = { ["Dodge %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Arcanum of Rapidity", item = 18329, src = "Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Tenacity", src = "RankedBoost (tank option)", item = 11643, web = { ["Bonus Armor"] = 125 } }, -- 2 sources 2026-12-13
    },
    neck = {
      { name = "Necklace - Deflection", item = 273634, src = "Icy Veins, Method", spell = 1249060, web = { ["Defense"] = 5 } }, -- 2 sources 2026-12-11
      { name = "Necklace - Agility", src = "Wowhead", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    shoulder = {
      { name = "Chromatic Mantle of the Dawn", item = 18182, src = "Icy Veins", web = { ["All Resistances"] = 5 } }, -- 2 sources 2026-12-14
      { name = "Fortitude of the Scourge", src = "RankedBoost (Sapphiron)", item = 23549, web = { ["Stamina"] = 16, ["Bonus Armor"] = 100 } }, -- 2 sources 2026-12-14
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
      { name = "Cloak - Dodge", src = "Method, RankedBoost (tank)", spell = 25086, web = { ["Dodge %"] = 1 } },
      { name = "Cloak - Superior Defense", src = "Method", spell = 20015, web = { ["Bonus Armor"] = 70 } }, -- 2 sources 2026-12-12
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, src = "Icy Veins, Method", spell = 20025, web = { ["Stamina"] = 4, ["Strength"] = 4, ["Agility"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } }, -- 2 sources 2026-12-11
      { name = "Chest - Major Stamina", src = "Conquest Capped", spell = 20026, web = { ["Stamina"] = 10 } }, -- 2 sources 2026-12-12
    },
    wrist = {
      { name = "Bracer - Superior Stamina", src = "Mobalytics, Conquest Capped, Icy Veins", spell = 20011, web = { ["Stamina"] = 9 } }, -- 3 sources 2026-12-31
      { name = "Bracer - Superior Deflection", item = 273626, src = "Icy Veins, Method", spell = 1248665, web = { ["Defense"] = 9 } }, -- 2 sources 2026-12-11
      { name = "Bracer - Greater Stamina", src = "Method", spell = 13945, web = { ["Stamina"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Bracer - Superior Agility", item = 273620, spell = 1248599, src = "Timesaver", web = { ["Agility"] = 9 } },
    },
    hands = {
      { name = "Gloves - Superior Strength", item = 273623, src = "Icy Veins, Conquest Capped, Wowhead", spell = 1248640, web = { ["Strength"] = 15 } }, -- 3 sources 2026-12-31
      { name = "Gloves - Superior Agility", item = 273583, spell = 25080, src = "Timesaver", web = { ["Agility"] = 15 } },
      { name = "Gloves - Greater Agility", src = "Wowhead", spell = 20012 },
    },
    legs = {
      { name = "Lesser Arcanum of Constitution", item = 11642, src = "Icy Veins, Conquest Capped, MythicSim" }, -- 3 sources 2026-12-31
      { name = "Arcanum of Protection", item = 18331, src = "Conquest Capped", web = { ["Dodge %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Arcanum of Rapidity", item = 18329, src = "Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
    },
    feet = {
      { name = "Boots - Greater Stamina", src = "Method, Conquest Capped", spell = 20020, web = { ["Stamina"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Boots - Greater Agility", src = "Method", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Boots - Speed", src = "Wowhead (+8% run speed)", spell = 1328948 },
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins, Method", spell = 20034, proc = true },
      { name = "Weapon - Fiery", src = "Method (cheaper)", spell = 13898, spellName = "Enchant Weapon - Fiery Weapon", proc = true },
      { name = "Weapon - Strength", src = "Conquest Capped", spell = 23799, web = { ["Strength"] = 15 } },
      { name = "Weapon - Agility", src = "Wowhead", spell = 23800 },
    },
    off = {
      { name = "Shield - Excellent Stamina", item = 273602, src = "Icy Veins, Mobalytics" }, -- 2 sources 2026-12-24
      { name = "Shield - Lesser Block", item = 273513, src = "Icy Veins, Method", spell = 13689, web = { ["Block %"] = 2 } }, -- 2 sources 2026-12-13
      { name = "Shield - Greater Stamina", src = "Conquest Capped", spell = 20017, web = { ["Stamina"] = 9 } }, -- 2 sources 2026-12-12
      { name = "Thorium Shield Spike", item = 12645, src = "Icy Veins", proc = true },
    },
  },
}
