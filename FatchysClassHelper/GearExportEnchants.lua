if select(2, UnitClass("player")) ~= "PALADIN" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- GearExportEnchants.lua : enchant / armor kit suggestions per slot for GearExport. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values looked up 2026-12-11 on WoW Forever pages (mostly Wowhead Forever). The addon uses them only
-- when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
GearExportEnchants = {
  updated = "2026-12-30",
  prot = {
    head = {
      { name = "Arcanum of Protection", item = 18331, src = "Dire Maul (Conquest Capped)", web = { ["Dodge %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Healing Power"] = 8, ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-13
      { name = "Arcanum of Rapidity", item = 18329, src = "Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Tenacity", src = "RankedBoost (tank option)", item = 11643, web = { ["Bonus Armor"] = 125 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Voracity", item = 11646, src = "Icy Veins, Wowhead Forever", web = { ["Stamina"] = 8 } }, -- 2 sources 2026-12-27 (11646 = Stamina)
      { name = "Lesser Arcanum of Constitution", item = 11642, src = "Mobalytics, wowtbc.gg, RankedBoost", web = { ["Health"] = 150 } }, -- 3 sources 2026-12-27 (+150 health; item id not found)
    },
    neck = {
      { name = "Necklace - Deflection", item = 273634, src = "Icy Veins, Method", spell = 1249060, web = { ["Defense"] = 5 } }, -- 2 sources 2026-12-11
      { name = "Necklace - Spell Power", item = 273631, src = "Icy Veins, Method", spell = 1249057, web = { ["Spell Power"] = 6 } }, -- 2 sources 2026-12-11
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
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins, Method (armor kit)", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-11
      { name = "Wild Leather Armor Kit", item = 279258, src = "Icy Veins (armor kit), in-game tooltip", web = { ["Defense"] = 4, ["Stamina"] = 10 } }, -- confirmed from the in-game tooltip 2026-12-27,
    },
    wrist = {
      { name = "Bracer - Superior Deflection", item = 273626, src = "Icy Veins, Method", spell = 1248665, web = { ["Defense"] = 9 } }, -- 2 sources 2026-12-11
      { name = "Bracer - Greater Spellpower", item = 273606, src = "Icy Veins, Method", spell = 1220624, web = { ["Spell Power"] = 16 } }, -- 2 sources 2026-12-11
      { name = "Bracer - Superior Stamina", src = "Conquest Capped", spell = 20011, web = { ["Stamina"] = 9 } }, -- 2 sources 2026-12-12
      { name = "Bracer - Greater Stamina", src = "Method", spell = 13945, web = { ["Stamina"] = 7 } }, -- 2 sources 2026-12-12
    },
    hands = {
      { name = "Gloves - Holy Power", item = 273594, src = "Icy Veins, Method", spell = 1213622, web = { ["Holy Damage"] = 20 } }, -- 2 sources 2026-12-12
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins, Method (armor kit)", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-11
      { name = "Wild Leather Armor Kit", item = 279258, src = "Icy Veins (armor kit), in-game tooltip", web = { ["Defense"] = 4, ["Stamina"] = 10 } }, -- confirmed from the in-game tooltip 2026-12-27,
    },
    legs = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Method (armor kit)", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-11
      { name = "Wild Leather Armor Kit", item = 279258, src = "Icy Veins (armor kit), in-game tooltip", web = { ["Defense"] = 4, ["Stamina"] = 10 } }, -- confirmed from the in-game tooltip 2026-12-27,
      { name = "Arcanum of Protection", item = 18331, src = "Conquest Capped", web = { ["Dodge %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins", web = { ["Healing Power"] = 8, ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-13
      { name = "Arcanum of Rapidity", item = 18329, src = "Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins (armor kit)", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-11
      { name = "Wild Leather Armor Kit", item = 279258, src = "Icy Veins (armor kit), in-game tooltip", web = { ["Defense"] = 4, ["Stamina"] = 10 } }, -- confirmed from the in-game tooltip 2026-12-27,
      { name = "Boots - Greater Stamina", src = "Method, Conquest Capped", spell = 20020, web = { ["Stamina"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Boots - Greater Agility", src = "Method", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Boots - Speed", src = "Wowhead (+8% run speed)", spell = 1328948, web = { ["Run Speed %"] = 8 } }, -- 2 sources 2026-12-27,
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins, Method", spell = 20034, proc = true },
      { name = "Weapon - Fiery", src = "Method (cheaper)", spell = 13898, spellName = "Enchant Weapon - Fiery Weapon", proc = true },
      { name = "Weapon - Spell Power", src = "Conquest Capped, Icy Veins", item = 273570, spell = 22749, web = { ["Spell Power"] = 30 } }, -- 2 sources 2026-12-13; key fixed to Spell Power 2026-12-29 (outof.games, RankedBoost)
    },
    off = {
      { name = "Shield - Lesser Block", item = 273513, src = "Icy Veins, Method", spell = 13689, web = { ["Block %"] = 2 } }, -- 2 sources 2026-12-13
      { name = "Shield - Greater Stamina", src = "Conquest Capped", spell = 20017, web = { ["Stamina"] = 9 } }, -- 2 sources 2026-12-12
      { name = "Shield - Excellent Stamina", item = 273602, src = "Icy Veins", web = { ["Stamina"] = 12 } }, -- 1 source 2026-12-27 (RankedBoost)
      { name = "Thorium Shield Spike", item = 12645, src = "Icy Veins", proc = true },
    },
  },
  ret = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
      { name = "Lesser Arcanum of Voracity (Strength)", src = "RankedBoost (melee)", item = 11645, web = { ["Strength"] = 8 } }, -- 2 sources 2026-12-13
    },
    neck = {
      { name = "Necklace - Spell Power", item = 273631, src = "Icy Veins", spell = 1249057, web = { ["Spell Power"] = 6 } }, -- 2 sources 2026-12-11
      { name = "Necklace - Strength", src = "Method, RankedBoost (melee)", spell = 1249019, web = { ["Strength"] = 5 } }, -- 2 sources 2026-12-13
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    shoulder = {
      { name = "Might of the Scourge", src = "RankedBoost (Sapphiron)", item = 23548, web = { ["Attack Power"] = 26, ["Crit %"] = 1 } }, -- 2 sources 2026-12-14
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
      { name = "Gloves - Holy Power", item = 273594, src = "Icy Veins (Shockadin)", spell = 1213622, web = { ["Holy Damage"] = 20 } }, -- 2 sources 2026-12-12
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
  holy = {
    head = {
      { name = "Lesser Arcanum of Voracity", item = 11648, src = "Icy Veins", web = { ["Intellect"] = 8 } }, -- 1 source 2026-12-27 (11648 = Intellect, Warcraft DB),
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins, Wowhead Forever", web = { ["Healing Power"] = 8, ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-27
    },
    neck = {
      { name = "Necklace - Healing Power", src = "Icy Veins, Wowhead Forever", item = 273632, spell = 1249058, web = { ["Healing Power"] = 11, ["Spell Damage"] = 4 } }, -- 2 sources 2026-12-27 (Wowhead: healing 11, damage 4)
    },
    shoulder = {
      { name = "Chromatic Mantle of the Dawn", item = 18182, src = "Icy Veins", web = { ["All Resistances"] = 5 } },
      { name = "Zandalar Signet of Serenity", item = 20078, src = "RankedBoost", web = { ["Healing Power"] = 33 } },
      { name = "Resilience of the Scourge", item = 23547, src = "RankedBoost (Sapphiron)", web = { ["Healing Power"] = 31 } },
    },
    back = {
      { name = "Cloak - Superior Defense", spell = 20015, src = "Timesaver", web = { ["Bonus Armor"] = 70 } },
      { name = "Cloak - Greater Resistance", src = "Icy Veins", item = 273551, web = { ["All Resistances"] = 5 } },
    },
    chest = {
      { name = "Chest - Major Intellect", item = 273560, spell = 20028, src = "Icy Veins", web = { ["Intellect"] = 10 } }, -- 1 source 2026-12-27 (RankedBoost),
    },
    wrist = {
      { name = "Bracer - Healing Power", src = "Icy Veins, Wowhead Forever", item = 273575, web = { ["Healing Power"] = 24, ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-27 (Wowhead: healing 24, damage 8)
    },
    hands = {
      { name = "Gloves - Healing Power", src = "Icy Veins", item = 273582, web = { ["Healing Power"] = 35, ["Spell Damage"] = 12 } }, -- 2 sources 2026-12-27,
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins, Wowhead Forever", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-27
    },
    legs = {
      { name = "Lesser Arcanum of Voracity", item = 11648, src = "Icy Veins", web = { ["Intellect"] = 8 } }, -- 1 source 2026-12-27 (11648 = Intellect, Warcraft DB),
      { name = "Arcanum of Focus", item = 18330, src = "Icy Veins, Wowhead Forever", web = { ["Healing Power"] = 8, ["Spell Damage"] = 8 } }, -- 2 sources 2026-12-27
    },
    feet = {
      { name = "Mystic Rugged Armor Kit", item = 252487, src = "Icy Veins, Wowhead Forever", web = { ["Spell Power"] = 6, ["Bonus Armor"] = 40 } }, -- 2 sources 2026-12-27
      { name = "Boots - Speed", src = "Icy Veins", item = 289559, web = { ["Run Speed %"] = 8 } }, -- 2 sources 2026-12-27,
      { name = "Boots - Greater Stamina", src = "Timesaver, Mobalytics", spell = 20020, web = { ["Stamina"] = 7 } }, -- 2 sources 2026-12-23
    },
    main = {
      { name = "Weapon - Healing Power", src = "Icy Veins, Method", item = 273571, spell = 22750, web = { ["Healing Power"] = 55, ["Spell Damage"] = 19 } },
      { name = "Weapon - Mighty Spirit", src = "Conquest Capped", spell = 23803, web = { ["Spirit"] = 20 } }, -- 1 source 2026-12-30 (classic value),
      { name = "Weapon - Mighty Intellect", src = "Icy Veins", item = 273577, web = { ["Intellect"] = 22 } }, -- 1 source 2026-12-27 (RankedBoost),
      { name = "Weapon - Revelation", src = "Icy Veins", item = 273629, proc = true }, -- triggered effect: next spell +100% crit chance,
      { name = "2H Weapon - Mighty Healing Power", src = "Icy Veins", item = 273622, web = { ["Healing Power"] = 100, ["Spell Damage"] = 34 } },
    },
    off = {
      { name = "Shield - Critical Strike", src = "Icy Veins, Method", item = 273605, spell = 1220623, web = { ["Crit %"] = 1 } }, -- 1 source 2026-12-27 (RankedBoost),
      { name = "Off-Hand - Wisdom", item = 273600, spell = 1219579, src = "Icy Veins", web = { ["Intellect"] = 6, ["Spirit"] = 5 } }, -- 1 source 2026-12-27 (RankedBoost),
      { name = "Off-Hand - Excellent Spirit", src = "Timesaver, Wowhead Forever", item = 273599, spell = 1219578, web = { ["Spirit"] = 12 } }, -- VERIFIED 2026-12-29 Wowhead Forever (renamed from Superior Spirit),
    },
  },
}
