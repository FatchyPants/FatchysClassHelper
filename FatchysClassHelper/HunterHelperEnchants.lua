if select(2, UnitClass("player")) ~= "HUNTER" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- HunterHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
-- First lists start from the Mage, Priest and Rogue tables (same Forever enchants); the weekly full update replaces them with class guides.
HunterHelperEnchants = {
  updated = "2026-12-22",
  bm = {
    head = {
      { name = "Lesser Arcanum of Voracity (Agility)", item = 11647, src = "Mobalytics, Conquest Capped, Icy Veins", web = { ["Agility"] = 8 } }, -- 4 sources 2026-12-21
      { name = "Arcanum of Rapidity", item = 18329, src = "wowforever.be, Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-21
    },
    neck = {
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    legs = {
      { name = "Lesser Arcanum of Voracity (Agility)", item = 11647, src = "Mobalytics, Conquest Capped, Icy Veins", web = { ["Agility"] = 8 } }, -- 4 sources 2026-12-21
      { name = "Arcanum of Rapidity", item = 18329, src = "wowforever.be, Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-21
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, spell = 20025, src = "Mobalytics", web = { ["Strength"] = 4, ["Agility"] = 4, ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } },
    },
    wrist = {
      { name = "Bracer - Superior Agility", item = 273620, spell = 1248599, src = "Mobalytics", web = { ["Agility"] = 9 } },
    },
    hands = {
      { name = "Gloves - Greater Agility", spell = 20012, src = "Mobalytics", web = { ["Agility"] = 7 } },
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Boots - Speed", item = 289559, spell = 1328948, src = "Mobalytics" },
    },
    main = {
      { name = "2H Weapon - Agility", src = "Timesaver", spell = 27837, web = { ["Agility"] = 25 } },
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "Weapon - Agility", spell = 23800, src = "Wowhead", web = { ["Agility"] = 25 } },
    },
  },
  mm = {
    head = {
      { name = "Lesser Arcanum of Voracity (Agility)", item = 11647, src = "Mobalytics, Conquest Capped, Icy Veins", web = { ["Agility"] = 8 } }, -- 4 sources 2026-12-21
      { name = "Arcanum of Rapidity", item = 18329, src = "wowforever.be, Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-21
    },
    neck = {
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    legs = {
      { name = "Lesser Arcanum of Voracity (Agility)", item = 11647, src = "Mobalytics, Conquest Capped, Icy Veins", web = { ["Agility"] = 8 } }, -- 4 sources 2026-12-21
      { name = "Arcanum of Rapidity", item = 18329, src = "wowforever.be, Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-21
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, spell = 20025, src = "Mobalytics", web = { ["Strength"] = 4, ["Agility"] = 4, ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } },
    },
    wrist = {
      { name = "Bracer - Superior Agility", item = 273620, spell = 1248599, src = "Mobalytics", web = { ["Agility"] = 9 } },
    },
    hands = {
      { name = "Gloves - Greater Agility", spell = 20012, src = "Mobalytics", web = { ["Agility"] = 7 } },
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Boots - Speed", item = 289559, spell = 1328948, src = "Mobalytics" },
    },
    main = {
      { name = "2H Weapon - Agility", src = "Timesaver", spell = 27837, web = { ["Agility"] = 25 } },
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "Weapon - Agility", spell = 23800, src = "Wowhead", web = { ["Agility"] = 25 } },
    },
  },
  sv = {
    head = {
      { name = "Lesser Arcanum of Voracity (Agility)", item = 11647, src = "Mobalytics, Conquest Capped, Icy Veins", web = { ["Agility"] = 8 } }, -- 4 sources 2026-12-21
      { name = "Arcanum of Rapidity", item = 18329, src = "wowforever.be, Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-21
    },
    neck = {
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    legs = {
      { name = "Lesser Arcanum of Voracity (Agility)", item = 11647, src = "Mobalytics, Conquest Capped, Icy Veins", web = { ["Agility"] = 8 } }, -- 4 sources 2026-12-21
      { name = "Arcanum of Rapidity", item = 18329, src = "wowforever.be, Method", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-21
    },
    chest = {
      { name = "Chest - Greater Stats", item = 273558, spell = 20025, src = "Mobalytics", web = { ["Strength"] = 4, ["Agility"] = 4, ["Stamina"] = 4, ["Intellect"] = 4, ["Spirit"] = 4 } },
    },
    wrist = {
      { name = "Bracer - Superior Agility", item = 273620, spell = 1248599, src = "Mobalytics", web = { ["Agility"] = 9 } },
    },
    hands = {
      { name = "Gloves - Greater Agility", spell = 20012, src = "Mobalytics", web = { ["Agility"] = 7 } },
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
      { name = "Boots - Speed", item = 289559, spell = 1328948, src = "Mobalytics" },
    },
    main = {
      { name = "2H Weapon - Agility", src = "Timesaver", spell = 27837, web = { ["Agility"] = 25 } },
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "Weapon - Agility", spell = 23800, src = "Wowhead", web = { ["Agility"] = 25 } },
    },
  },
}
