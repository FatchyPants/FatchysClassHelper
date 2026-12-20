if select(2, UnitClass("player")) ~= "ROGUE" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- RogueHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
-- These first lists start from the Paladin / Priest tables (same Forever enchants) with caster or melee-only entries removed; the nightly update replaces them with class guides.
RogueHelperEnchants = {
  updated = "2026-12-18",
  assn = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
    },
    neck = {
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    legs = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "Iron Counterweight", item = 6043, src = "Icy Veins (cheap Shockadin)", web = { ["Haste %"] = 3 } }, -- 2 sources 2026-12-13
    },
  },
  combat = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
    },
    neck = {
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    legs = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "Iron Counterweight", item = 6043, src = "Icy Veins (cheap Shockadin)", web = { ["Haste %"] = 3 } }, -- 2 sources 2026-12-13
    },
  },
  sub = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
    },
    neck = {
      { name = "Necklace - Agility", src = "Method", spell = 1249059, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-11
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Icy Veins, Timesaver", spell = 1219587, web = { ["Agility"] = 5 } }, -- 2 sources 2026-12-12
    },
    legs = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Icy Veins", web = { ["Haste %"] = 1 } }, -- 2 sources 2026-12-13
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Timesaver", spell = 20023, web = { ["Agility"] = 7 } }, -- 2 sources 2026-12-12
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Icy Veins (Unsealed Wrath)", spell = 20034, proc = true },
      { name = "Iron Counterweight", item = 6043, src = "Icy Veins (cheap Shockadin)", web = { ["Haste %"] = 3 } }, -- 2 sources 2026-12-13
    },
  },
}
