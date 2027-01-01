if select(2, UnitClass("player")) ~= "ROGUE" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- RogueHelperEnchants.lua : enchant / armor kit suggestions per slot for Fatchy's Class Helper. Up to 4 are shown per slot.
-- Stats are read from the game first: "item" = item ID, "spell" = enchant spell ID (used only if its name matches).
-- "web" = backup values from WoW Forever pages. The addon uses them only when the game gives no number, and labels them "web value". "proc" = triggered effect, never counted as stats.
-- 2026-12-25: rebuilt for Rogue from Mobalytics, Conquest Capped, MMONerds, HC Helper and Timesaver (the old lists were Paladin copies).
RogueHelperEnchants = {
  updated = "2026-12-25",
  assn = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Conquest Capped, HC Helper", web = { ["Haste %"] = 1 } },
      { name = "Lesser Arcanum of Voracity", item = 11647, src = "Mobalytics, MMONerds", web = { ["Agility"] = 8 } },
    },
    neck = {
      { name = "Necklace - Agility", src = "Mobalytics, Conquest Capped, MMONerds", spell = 1249059, web = { ["Agility"] = 5 } },
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Mobalytics, Conquest Capped, MMONerds", spell = 1219587, web = { ["Agility"] = 5 } },
      { name = "Cloak - Lesser Agility", src = "Conquest Capped", spell = 13882, web = { ["Agility"] = 3 } },
    },
    chest = {
      { name = "Chest - Greater Stats", src = "Mobalytics, Conquest Capped, MMONerds, HC Helper", spell = 20025, web = { ["All Stats"] = 4 } },
      { name = "Forceful Rugged Armor Kit", item = 252488, src = "MMONerds" },
    },
    wrist = {
      { name = "Bracer - Superior Agility", item = 273620, spell = 1248599, src = "Mobalytics, Conquest Capped, MMONerds, Timesaver", web = { ["Agility"] = 9 } },
      { name = "Bracer - Greater Agility", src = "Conquest Capped", spell = 1248500, web = { ["Agility"] = 7 } },
    },
    hands = {
      { name = "Gloves - Greater Agility", src = "Mobalytics, Conquest Capped, MMONerds", spell = 20012, web = { ["Agility"] = 10 } },
      { name = "Gloves - Superior Agility", item = 273583, spell = 25080, src = "Timesaver, HC Helper (+15 Agility)", web = { ["Agility"] = 15 } },
    },
    legs = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Conquest Capped, HC Helper", web = { ["Haste %"] = 1 } },
      { name = "Lesser Arcanum of Voracity", item = 11647, src = "Mobalytics, MMONerds", web = { ["Agility"] = 8 } },
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Mobalytics, Conquest Capped, MMONerds", spell = 20023, web = { ["Agility"] = 7 } },
      { name = "Boots - Speed", src = "MMONerds, Mobalytics (Subtlety)", spell = 1328948 },
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Mobalytics, Conquest Capped, MMONerds", spell = 20034, proc = true },
      { name = "Weapon - Agility", src = "Mobalytics (Subtlety), Conquest Capped, MMONerds", spell = 23800, web = { ["Agility"] = 15 } },
      { name = "Weapon - Superior Striking", src = "Conquest Capped, HC Helper, Timesaver", spell = 20031, web = { ["Weapon Damage"] = 5 } },
    },
    off = {
      { name = "Weapon - Crusader", item = 273566, src = "Mobalytics, Conquest Capped, MMONerds", spell = 20034, proc = true },
      { name = "Weapon - Agility", src = "Mobalytics (Subtlety), Conquest Capped, MMONerds", spell = 23800, web = { ["Agility"] = 15 } },
      { name = "Weapon - Superior Striking", src = "Conquest Capped, HC Helper, Timesaver", spell = 20031, web = { ["Weapon Damage"] = 5 } },
    },
  },
  combat = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Conquest Capped, HC Helper", web = { ["Haste %"] = 1 } },
      { name = "Lesser Arcanum of Voracity", item = 11647, src = "Mobalytics, MMONerds", web = { ["Agility"] = 8 } },
    },
    neck = {
      { name = "Necklace - Agility", src = "Mobalytics, Conquest Capped, MMONerds", spell = 1249059, web = { ["Agility"] = 5 } },
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Mobalytics, Conquest Capped, MMONerds", spell = 1219587, web = { ["Agility"] = 5 } },
      { name = "Cloak - Lesser Agility", src = "Conquest Capped", spell = 13882, web = { ["Agility"] = 3 } },
    },
    chest = {
      { name = "Chest - Greater Stats", src = "Mobalytics, Conquest Capped, MMONerds, HC Helper", spell = 20025, web = { ["All Stats"] = 4 } },
      { name = "Forceful Rugged Armor Kit", item = 252488, src = "MMONerds" },
    },
    wrist = {
      { name = "Bracer - Superior Agility", item = 273620, spell = 1248599, src = "Mobalytics, Conquest Capped, MMONerds, Timesaver", web = { ["Agility"] = 9 } },
      { name = "Bracer - Greater Agility", src = "Conquest Capped", spell = 1248500, web = { ["Agility"] = 7 } },
    },
    hands = {
      { name = "Gloves - Greater Agility", src = "Mobalytics, Conquest Capped, MMONerds", spell = 20012, web = { ["Agility"] = 10 } },
      { name = "Gloves - Superior Agility", item = 273583, spell = 25080, src = "Timesaver, HC Helper (+15 Agility)", web = { ["Agility"] = 15 } },
    },
    legs = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Conquest Capped, HC Helper", web = { ["Haste %"] = 1 } },
      { name = "Lesser Arcanum of Voracity", item = 11647, src = "Mobalytics, MMONerds", web = { ["Agility"] = 8 } },
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Mobalytics, Conquest Capped, MMONerds", spell = 20023, web = { ["Agility"] = 7 } },
      { name = "Boots - Speed", src = "MMONerds, Mobalytics (Subtlety)", spell = 1328948 },
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Mobalytics, Conquest Capped, MMONerds", spell = 20034, proc = true },
      { name = "Weapon - Superior Striking", src = "Conquest Capped, HC Helper, Timesaver", spell = 20031, web = { ["Weapon Damage"] = 5 } },
      { name = "Weapon - Agility", src = "Mobalytics (Subtlety), Conquest Capped, MMONerds", spell = 23800, web = { ["Agility"] = 15 } },
    },
    off = {
      { name = "Weapon - Superior Striking", src = "Conquest Capped, HC Helper, Timesaver", spell = 20031, web = { ["Weapon Damage"] = 5 } },
      { name = "Weapon - Crusader", item = 273566, src = "Mobalytics, Conquest Capped, MMONerds", spell = 20034, proc = true },
      { name = "Weapon - Agility", src = "Mobalytics (Subtlety), Conquest Capped, MMONerds", spell = 23800, web = { ["Agility"] = 15 } },
    },
  },
  sub = {
    head = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Conquest Capped, HC Helper", web = { ["Haste %"] = 1 } },
      { name = "Lesser Arcanum of Voracity", item = 11647, src = "Mobalytics, MMONerds", web = { ["Agility"] = 8 } },
    },
    neck = {
      { name = "Necklace - Agility", src = "Mobalytics, Conquest Capped, MMONerds", spell = 1249059, web = { ["Agility"] = 5 } },
    },
    back = {
      { name = "Cloak - Agility", item = 273604, src = "Mobalytics, Conquest Capped, MMONerds", spell = 1219587, web = { ["Agility"] = 5 } },
      { name = "Cloak - Lesser Agility", src = "Conquest Capped", spell = 13882, web = { ["Agility"] = 3 } },
    },
    chest = {
      { name = "Chest - Greater Stats", src = "Mobalytics, Conquest Capped, MMONerds, HC Helper", spell = 20025, web = { ["All Stats"] = 4 } },
      { name = "Forceful Rugged Armor Kit", item = 252488, src = "MMONerds" },
    },
    wrist = {
      { name = "Bracer - Superior Agility", item = 273620, spell = 1248599, src = "Mobalytics, Conquest Capped, MMONerds, Timesaver", web = { ["Agility"] = 9 } },
      { name = "Bracer - Greater Agility", src = "Conquest Capped", spell = 1248500, web = { ["Agility"] = 7 } },
    },
    hands = {
      { name = "Gloves - Greater Agility", src = "Mobalytics, Conquest Capped, MMONerds", spell = 20012, web = { ["Agility"] = 10 } },
      { name = "Gloves - Superior Agility", item = 273583, spell = 25080, src = "Timesaver, HC Helper (+15 Agility)", web = { ["Agility"] = 15 } },
    },
    legs = {
      { name = "Arcanum of Rapidity", item = 18329, src = "Conquest Capped, HC Helper", web = { ["Haste %"] = 1 } },
      { name = "Lesser Arcanum of Voracity", item = 11647, src = "Mobalytics, MMONerds", web = { ["Agility"] = 8 } },
    },
    feet = {
      { name = "Boots - Greater Agility", src = "Mobalytics, Conquest Capped, MMONerds", spell = 20023, web = { ["Agility"] = 7 } },
      { name = "Boots - Speed", src = "MMONerds, Mobalytics (Subtlety)", spell = 1328948 },
    },
    main = {
      { name = "Weapon - Crusader", item = 273566, src = "Mobalytics, Conquest Capped, MMONerds", spell = 20034, proc = true },
      { name = "Weapon - Agility", src = "Mobalytics (Subtlety), Conquest Capped, MMONerds", spell = 23800, web = { ["Agility"] = 15 } },
      { name = "Weapon - Superior Striking", src = "Conquest Capped, HC Helper, Timesaver", spell = 20031, web = { ["Weapon Damage"] = 5 } },
    },
    off = {
      { name = "Weapon - Agility", src = "Mobalytics (Subtlety), Conquest Capped, MMONerds", spell = 23800, web = { ["Agility"] = 15 } },
      { name = "Weapon - Crusader", item = 273566, src = "Mobalytics, Conquest Capped, MMONerds", spell = 20034, proc = true },
      { name = "Weapon - Superior Striking", src = "Conquest Capped, HC Helper, Timesaver", spell = 20031, web = { ["Weapon Damage"] = 5 } },
    },
  },
}
