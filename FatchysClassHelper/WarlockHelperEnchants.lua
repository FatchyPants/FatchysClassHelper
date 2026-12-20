if select(2, UnitClass("player")) ~= "WARLOCK" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- WarlockHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
-- These first lists start from the Paladin / Priest tables (same Forever enchants) with caster or melee-only entries removed; the nightly update replaces them with class guides.
WarlockHelperEnchants = {
  updated = "2026-12-18",
  affl = {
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
  demo = {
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
  destro = {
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
