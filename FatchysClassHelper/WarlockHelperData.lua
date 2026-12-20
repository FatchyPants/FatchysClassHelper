if select(2, UnitClass("player")) ~= "WARLOCK" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- WarlockHelperData.lua : best-in-slot lists for Fatchy's Class Helper (Warlock)
-- Player is HORDE: only keep items Horde can use.
-- This file is rewritten automatically each night by a scheduled task. Edit by hand only if you like;
-- the addon just reads it. Order inside each slot = best first. Max 10 are shown per slot. scholo = true: a Scholomance piece.
-- guess = true: not ranked by any guide, placed by best guess from its stats ("my pick").
-- A raid item looks like: { id = 12345, name = "Item", raid = true, size = 20, boss = "Boss", raidName = "Raid" }
WarlockHelperData = {
  format = 1,
  updated = "2026-12-19",
  talentPlan = {
    affl = "Affliction: damage over time and drains. Suppression for hit (17% cap).",
    demo = "Demonology: Demonic Pact path with an active demon. Suppression 5/5 for hit.",
    destro = "Destruction: Shadow Bolt and Incinerate to Ruin. Suppression 5/5 for hit.",
  },
  raidSizes = { ["Barrow Deeps"] = 10, ["Hyjal Summit"] = 20, ["Onyxia's Lair"] = 40 },
  lists = {
    affl = {
      head = {
        { id = 279484, name = "Shawl of the Seventh Vision", raid = true, size = 20, boss = "Ancient of Decay", raidName = "Hyjal Summit" },
        { id = 280887, name = "Demonheart Skullcap", raid = true, size = 40, boss = "Onyxia (tier token, Loren Ravenlock)", raidName = "Onyxia's Lair" },
        { id = 226909, name = "Deathmist Mask", src = "Tier 0.5 quests" },
        { id = 22267, name = "Spellweaver's Turban", src = "Upper Blackrock Spire, General Drakkisath" },
      },
      neck = {
        { id = 22403, name = "Nacreous Shell Necklace", src = "Stratholme, Cannon Master Willey" },
        { id = 278453, name = "Whisperchain Amulet", raid = true, size = 20, boss = "Kathris the Haunted", raidName = "Hyjal Summit" },
        { id = 18691, name = "Dark Advisor's Pendant", src = "Scholomance, Vectus", guess = true, scholo = true },
        { id = 22149, name = "Beads of Ogre Mojo", src = "Quest: Falrin's Vendetta" },
      },
      shoulder = {
        { id = 280882, name = "Demonheart Spaulders", raid = true, size = 20, boss = "Kathris the Haunted (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 226912, name = "Deathmist Mantle", src = "Tier 0.5 quests" },
        { id = 19050, name = "Mantle of the Timbermaw", src = "Tailoring, Timbermaw Hold Revered" },
        { id = 278263, name = "Spritewing Mantle", raid = true, size = 20, boss = "Time-Lost Battalion", raidName = "Hyjal Summit" },
      },
      back = {
        { id = 278539, name = "Astral Veil", raid = true, size = 20, boss = "Time-Lost Battalion", raidName = "Hyjal Summit" },
        { id = 272411, name = "Arcanoweave Cloak", src = "75 Undermine Real" },
        { id = 17078, name = "Sapphiron Drape", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair", guess = true },
      },
      chest = {
        { id = 280883, name = "Demonheart Robes", raid = true, size = 20, boss = "The Wild King (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 14153, name = "Robe of the Void", src = "Tailoring (Warlock only, pattern from Darkmaster Gandling)" },
        { id = 280057, name = "Robes of Dark Summons", src = "Blackmaw Hold, Impaan the Imprisoner" },
        { id = 226906, name = "Deathmist Robe", src = "Tier 0.5 quests" },
      },
      wrist = {
        { id = 279047, name = "Black Court Bindings", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair" },
        { id = 278210, name = "Moonwake Bands", raid = true, size = 20, boss = "Bandalar", raidName = "Hyjal Summit" },
        { id = 226907, name = "Deathmist Bracers", src = "Tier 0.5 quests" },
        { id = 254067, name = "Netherpearl Cuffs", src = "Tailoring" },
        { id = 18497, name = "Sublime Wristguards", src = "Dire Maul North, guards" },
      },
      hands = {
        { id = 18407, name = "Felcloth Gloves", src = "Tailoring (on the AH)" },
        { id = 226911, name = "Deathmist Wraps", src = "Tier 0.5 quests" },
      },
      waist = {
        { id = 18405, name = "Belt of the Archmage", src = "Tailoring (on the AH)" },
        { id = 226905, name = "Deathmist Belt", src = "Tier 0.5 quests" },
        { id = 278659, name = "Webwoven Sash", raid = true, size = 10, boss = "Khalith the Dreadspinner", raidName = "Barrow Deeps" },
      },
      legs = {
        { id = 279495, name = "Leggings of Overwhelming Power", raid = true, size = 10, boss = "Well of Sorrow", raidName = "Barrow Deeps" },
        { id = 278389, name = "Wildweave Pants", raid = true, size = 20, boss = "Tracker Stillwind", raidName = "Hyjal Summit" },
        { id = 273940, name = "Demonheart Leggings", src = "Tailoring (crafted, on the AH)" },
        { id = 22342, name = "Leggings of Torment", src = "Upper Blackrock Spire, Lord Valthalak" },
        { id = 226910, name = "Deathmist Leggings", src = "Tier 0.5 quests" },
        { id = 13170, name = "Skyshroud Leggings", src = "Lower Blackrock Spire, Highlord Omokk" },
      },
      feet = {
        { id = 278463, name = "Shriekstep Slippers", raid = true, size = 20, boss = "Kathris the Haunted", raidName = "Hyjal Summit" },
        { id = 280889, name = "Demonheart Boots", raid = true, size = 20, boss = "Tracker Stillwind (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 11822, name = "Omnicast Boots", src = "Blackrock Depths, Golem Lord Argelmach" },
        { id = 226908, name = "Deathmist Sandals", src = "Tier 0.5 quests" },
      },
      ring = {
        { id = 22339, name = "Rune Band of Wizardry", src = "Upper Blackrock Spire, Lord Valthalak" },
        { id = 18314, name = "Ring of Demonic Guile", src = "Dire Maul East, Alzzin the Wildshaper" },
        { id = 280213, name = "Darkened Apotheosis Signet", raid = true, size = 20, boss = "The Wild King", raidName = "Hyjal Summit" },
        { id = 278921, name = "Ring of Violet Diamonds", raid = true, size = 10, boss = "Amethrax", raidName = "Barrow Deeps" },
        { id = 275982, name = "Warden's Signet of Brilliance", src = "The Watchers, Exalted" },
        { id = 272406, name = "Channeler's Ring", src = "75 Undermine Real" },
        { id = 12545, name = "Eye of Orgrimmar", src = "Quest: The Princess Saved? (Blackrock Depths)" },
        { id = 22433, name = "Don Mauricio's Band of Domination", src = "Scholomance, Darkmaster Gandling", guess = true, scholo = true },
        { id = 13001, name = "Maiden's Circle", src = "Auction House" },
      },
      trinket = {
        { id = 272438, name = "Weakness Analyzer", src = "125 Undermine Real" },
        { id = 278304, name = "Prism of Duality", raid = true, size = 20, boss = "Anara Chillwind", raidName = "Hyjal Summit" },
        { id = 13968, name = "Eye of the Beast", src = "Quest: For The Horde! (Upper Blackrock Spire)" },
        { id = 18467, name = "Royal Seal of Eldre'Thalas", src = "Quest: Harnessing Shadows (Dire Maul)" },
        { id = 249469, name = "Frozen Heart of the Mountain", src = "Enchanting", guess = true },
      },
      main = {
        { id = 22383, name = "Sageblade", src = "Blacksmithing (crafted, on the AH)" },
        { id = 18372, name = "Blade of the New Moon", src = "Dire Maul West, Immol'thar" },
        { id = 18396, name = "Mind Carver", src = "Dire Maul West, Prince Tortheldrin" },
      },
      off = {
        { id = 17067, name = "Ancient Cornerstone Grimoire", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair" },
        { id = 18316, name = "Obsidian Bauble", src = "Dire Maul East, Pusillin" },
        { id = 11904, name = "Spirit of Aquementas", src = "Quest: It's Dangerous to Go Alone (Un'Goro Crater)" },
      },
      ranged = {
        { id = 278226, name = "Wand of Forgotten Wails", raid = true, size = 20, boss = "Old Gloomlurker", raidName = "Hyjal Summit" },
        { id = 13396, name = "Skul's Ghastly Touch", src = "Stratholme, Skul" },
        { id = 13938, name = "Bonecreeper Stylus", src = "Scholomance, Darkmaster Gandling", guess = true, scholo = true },
      },
    },
    demo = {
      head = {
        { id = 279484, name = "Shawl of the Seventh Vision", raid = true, size = 20, boss = "Ancient of Decay", raidName = "Hyjal Summit" },
        { id = 280887, name = "Demonheart Skullcap", raid = true, size = 40, boss = "Onyxia (tier token, Loren Ravenlock)", raidName = "Onyxia's Lair" },
        { id = 226909, name = "Deathmist Mask", src = "Tier 0.5 quests" },
        { id = 22267, name = "Spellweaver's Turban", src = "Upper Blackrock Spire, General Drakkisath" },
      },
      neck = {
        { id = 22403, name = "Nacreous Shell Necklace", src = "Stratholme, Cannon Master Willey" },
        { id = 278453, name = "Whisperchain Amulet", raid = true, size = 20, boss = "Kathris the Haunted", raidName = "Hyjal Summit" },
        { id = 18691, name = "Dark Advisor's Pendant", src = "Scholomance, Vectus", guess = true, scholo = true },
        { id = 22149, name = "Beads of Ogre Mojo", src = "Quest: Falrin's Vendetta" },
      },
      shoulder = {
        { id = 280882, name = "Demonheart Spaulders", raid = true, size = 20, boss = "Kathris the Haunted (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 226912, name = "Deathmist Mantle", src = "Tier 0.5 quests" },
        { id = 19050, name = "Mantle of the Timbermaw", src = "Tailoring, Timbermaw Hold Revered" },
        { id = 278263, name = "Spritewing Mantle", raid = true, size = 20, boss = "Time-Lost Battalion", raidName = "Hyjal Summit" },
      },
      back = {
        { id = 278539, name = "Astral Veil", raid = true, size = 20, boss = "Time-Lost Battalion", raidName = "Hyjal Summit" },
        { id = 272411, name = "Arcanoweave Cloak", src = "75 Undermine Real" },
        { id = 17078, name = "Sapphiron Drape", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair", guess = true },
      },
      chest = {
        { id = 280883, name = "Demonheart Robes", raid = true, size = 20, boss = "The Wild King (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 14153, name = "Robe of the Void", src = "Tailoring (Warlock only, pattern from Darkmaster Gandling)" },
        { id = 280057, name = "Robes of Dark Summons", src = "Blackmaw Hold, Impaan the Imprisoner" },
        { id = 226906, name = "Deathmist Robe", src = "Tier 0.5 quests" },
      },
      wrist = {
        { id = 279047, name = "Black Court Bindings", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair" },
        { id = 278210, name = "Moonwake Bands", raid = true, size = 20, boss = "Bandalar", raidName = "Hyjal Summit" },
        { id = 226907, name = "Deathmist Bracers", src = "Tier 0.5 quests" },
        { id = 254067, name = "Netherpearl Cuffs", src = "Tailoring" },
        { id = 18497, name = "Sublime Wristguards", src = "Dire Maul North, guards" },
      },
      hands = {
        { id = 18407, name = "Felcloth Gloves", src = "Tailoring (on the AH)" },
        { id = 226911, name = "Deathmist Wraps", src = "Tier 0.5 quests" },
      },
      waist = {
        { id = 18405, name = "Belt of the Archmage", src = "Tailoring (on the AH)" },
        { id = 226905, name = "Deathmist Belt", src = "Tier 0.5 quests" },
        { id = 278659, name = "Webwoven Sash", raid = true, size = 10, boss = "Khalith the Dreadspinner", raidName = "Barrow Deeps" },
      },
      legs = {
        { id = 279495, name = "Leggings of Overwhelming Power", raid = true, size = 10, boss = "Well of Sorrow", raidName = "Barrow Deeps" },
        { id = 278389, name = "Wildweave Pants", raid = true, size = 20, boss = "Tracker Stillwind", raidName = "Hyjal Summit" },
        { id = 273940, name = "Demonheart Leggings", src = "Tailoring (crafted, on the AH)" },
        { id = 22342, name = "Leggings of Torment", src = "Upper Blackrock Spire, Lord Valthalak" },
        { id = 226910, name = "Deathmist Leggings", src = "Tier 0.5 quests" },
        { id = 13170, name = "Skyshroud Leggings", src = "Lower Blackrock Spire, Highlord Omokk" },
      },
      feet = {
        { id = 278463, name = "Shriekstep Slippers", raid = true, size = 20, boss = "Kathris the Haunted", raidName = "Hyjal Summit" },
        { id = 280889, name = "Demonheart Boots", raid = true, size = 20, boss = "Tracker Stillwind (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 11822, name = "Omnicast Boots", src = "Blackrock Depths, Golem Lord Argelmach" },
        { id = 226908, name = "Deathmist Sandals", src = "Tier 0.5 quests" },
      },
      ring = {
        { id = 22339, name = "Rune Band of Wizardry", src = "Upper Blackrock Spire, Lord Valthalak" },
        { id = 18314, name = "Ring of Demonic Guile", src = "Dire Maul East, Alzzin the Wildshaper" },
        { id = 280213, name = "Darkened Apotheosis Signet", raid = true, size = 20, boss = "The Wild King", raidName = "Hyjal Summit" },
        { id = 278921, name = "Ring of Violet Diamonds", raid = true, size = 10, boss = "Amethrax", raidName = "Barrow Deeps" },
        { id = 275982, name = "Warden's Signet of Brilliance", src = "The Watchers, Exalted" },
        { id = 272406, name = "Channeler's Ring", src = "75 Undermine Real" },
        { id = 12545, name = "Eye of Orgrimmar", src = "Quest: The Princess Saved? (Blackrock Depths)" },
        { id = 22433, name = "Don Mauricio's Band of Domination", src = "Scholomance, Darkmaster Gandling", guess = true, scholo = true },
        { id = 13001, name = "Maiden's Circle", src = "Auction House" },
      },
      trinket = {
        { id = 272438, name = "Weakness Analyzer", src = "125 Undermine Real" },
        { id = 278304, name = "Prism of Duality", raid = true, size = 20, boss = "Anara Chillwind", raidName = "Hyjal Summit" },
        { id = 13968, name = "Eye of the Beast", src = "Quest: For The Horde! (Upper Blackrock Spire)" },
        { id = 18467, name = "Royal Seal of Eldre'Thalas", src = "Quest: Harnessing Shadows (Dire Maul)" },
        { id = 249469, name = "Frozen Heart of the Mountain", src = "Enchanting", guess = true },
      },
      main = {
        { id = 22383, name = "Sageblade", src = "Blacksmithing (crafted, on the AH)" },
        { id = 18372, name = "Blade of the New Moon", src = "Dire Maul West, Immol'thar" },
        { id = 18396, name = "Mind Carver", src = "Dire Maul West, Prince Tortheldrin" },
      },
      off = {
        { id = 17067, name = "Ancient Cornerstone Grimoire", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair" },
        { id = 18316, name = "Obsidian Bauble", src = "Dire Maul East, Pusillin" },
        { id = 11904, name = "Spirit of Aquementas", src = "Quest: It's Dangerous to Go Alone (Un'Goro Crater)" },
      },
      ranged = {
        { id = 278226, name = "Wand of Forgotten Wails", raid = true, size = 20, boss = "Old Gloomlurker", raidName = "Hyjal Summit" },
        { id = 13396, name = "Skul's Ghastly Touch", src = "Stratholme, Skul" },
        { id = 13938, name = "Bonecreeper Stylus", src = "Scholomance, Darkmaster Gandling", guess = true, scholo = true },
      },
    },
    destro = {
      head = {
        { id = 279484, name = "Shawl of the Seventh Vision", raid = true, size = 20, boss = "Ancient of Decay", raidName = "Hyjal Summit" },
        { id = 280887, name = "Demonheart Skullcap", raid = true, size = 40, boss = "Onyxia (tier token, Loren Ravenlock)", raidName = "Onyxia's Lair" },
        { id = 226909, name = "Deathmist Mask", src = "Tier 0.5 quests" },
        { id = 22267, name = "Spellweaver's Turban", src = "Upper Blackrock Spire, General Drakkisath" },
      },
      neck = {
        { id = 22403, name = "Nacreous Shell Necklace", src = "Stratholme, Cannon Master Willey" },
        { id = 278453, name = "Whisperchain Amulet", raid = true, size = 20, boss = "Kathris the Haunted", raidName = "Hyjal Summit" },
        { id = 18691, name = "Dark Advisor's Pendant", src = "Scholomance, Vectus", guess = true, scholo = true },
        { id = 22149, name = "Beads of Ogre Mojo", src = "Quest: Falrin's Vendetta" },
      },
      shoulder = {
        { id = 280882, name = "Demonheart Spaulders", raid = true, size = 20, boss = "Kathris the Haunted (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 226912, name = "Deathmist Mantle", src = "Tier 0.5 quests" },
        { id = 19050, name = "Mantle of the Timbermaw", src = "Tailoring, Timbermaw Hold Revered" },
        { id = 278263, name = "Spritewing Mantle", raid = true, size = 20, boss = "Time-Lost Battalion", raidName = "Hyjal Summit" },
      },
      back = {
        { id = 278539, name = "Astral Veil", raid = true, size = 20, boss = "Time-Lost Battalion", raidName = "Hyjal Summit" },
        { id = 272411, name = "Arcanoweave Cloak", src = "75 Undermine Real" },
        { id = 17078, name = "Sapphiron Drape", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair", guess = true },
      },
      chest = {
        { id = 280883, name = "Demonheart Robes", raid = true, size = 20, boss = "The Wild King (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 14153, name = "Robe of the Void", src = "Tailoring (Warlock only, pattern from Darkmaster Gandling)" },
        { id = 280057, name = "Robes of Dark Summons", src = "Blackmaw Hold, Impaan the Imprisoner" },
        { id = 226906, name = "Deathmist Robe", src = "Tier 0.5 quests" },
      },
      wrist = {
        { id = 279047, name = "Black Court Bindings", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair" },
        { id = 278210, name = "Moonwake Bands", raid = true, size = 20, boss = "Bandalar", raidName = "Hyjal Summit" },
        { id = 226907, name = "Deathmist Bracers", src = "Tier 0.5 quests" },
        { id = 254067, name = "Netherpearl Cuffs", src = "Tailoring" },
        { id = 18497, name = "Sublime Wristguards", src = "Dire Maul North, guards" },
      },
      hands = {
        { id = 18407, name = "Felcloth Gloves", src = "Tailoring (on the AH)" },
        { id = 226911, name = "Deathmist Wraps", src = "Tier 0.5 quests" },
      },
      waist = {
        { id = 18405, name = "Belt of the Archmage", src = "Tailoring (on the AH)" },
        { id = 226905, name = "Deathmist Belt", src = "Tier 0.5 quests" },
        { id = 278659, name = "Webwoven Sash", raid = true, size = 10, boss = "Khalith the Dreadspinner", raidName = "Barrow Deeps" },
      },
      legs = {
        { id = 279495, name = "Leggings of Overwhelming Power", raid = true, size = 10, boss = "Well of Sorrow", raidName = "Barrow Deeps" },
        { id = 278389, name = "Wildweave Pants", raid = true, size = 20, boss = "Tracker Stillwind", raidName = "Hyjal Summit" },
        { id = 273940, name = "Demonheart Leggings", src = "Tailoring (crafted, on the AH)" },
        { id = 22342, name = "Leggings of Torment", src = "Upper Blackrock Spire, Lord Valthalak" },
        { id = 226910, name = "Deathmist Leggings", src = "Tier 0.5 quests" },
        { id = 13170, name = "Skyshroud Leggings", src = "Lower Blackrock Spire, Highlord Omokk" },
      },
      feet = {
        { id = 278463, name = "Shriekstep Slippers", raid = true, size = 20, boss = "Kathris the Haunted", raidName = "Hyjal Summit" },
        { id = 280889, name = "Demonheart Boots", raid = true, size = 20, boss = "Tracker Stillwind (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 11822, name = "Omnicast Boots", src = "Blackrock Depths, Golem Lord Argelmach" },
        { id = 226908, name = "Deathmist Sandals", src = "Tier 0.5 quests" },
      },
      ring = {
        { id = 22339, name = "Rune Band of Wizardry", src = "Upper Blackrock Spire, Lord Valthalak" },
        { id = 18314, name = "Ring of Demonic Guile", src = "Dire Maul East, Alzzin the Wildshaper" },
        { id = 280213, name = "Darkened Apotheosis Signet", raid = true, size = 20, boss = "The Wild King", raidName = "Hyjal Summit" },
        { id = 278921, name = "Ring of Violet Diamonds", raid = true, size = 10, boss = "Amethrax", raidName = "Barrow Deeps" },
        { id = 275982, name = "Warden's Signet of Brilliance", src = "The Watchers, Exalted" },
        { id = 272406, name = "Channeler's Ring", src = "75 Undermine Real" },
        { id = 12545, name = "Eye of Orgrimmar", src = "Quest: The Princess Saved? (Blackrock Depths)" },
        { id = 22433, name = "Don Mauricio's Band of Domination", src = "Scholomance, Darkmaster Gandling", guess = true, scholo = true },
        { id = 13001, name = "Maiden's Circle", src = "Auction House" },
      },
      trinket = {
        { id = 272438, name = "Weakness Analyzer", src = "125 Undermine Real" },
        { id = 278304, name = "Prism of Duality", raid = true, size = 20, boss = "Anara Chillwind", raidName = "Hyjal Summit" },
        { id = 13968, name = "Eye of the Beast", src = "Quest: For The Horde! (Upper Blackrock Spire)" },
        { id = 18467, name = "Royal Seal of Eldre'Thalas", src = "Quest: Harnessing Shadows (Dire Maul)" },
        { id = 249469, name = "Frozen Heart of the Mountain", src = "Enchanting", guess = true },
      },
      main = {
        { id = 22383, name = "Sageblade", src = "Blacksmithing (crafted, on the AH)" },
        { id = 18372, name = "Blade of the New Moon", src = "Dire Maul West, Immol'thar" },
        { id = 18396, name = "Mind Carver", src = "Dire Maul West, Prince Tortheldrin" },
      },
      off = {
        { id = 17067, name = "Ancient Cornerstone Grimoire", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair" },
        { id = 18316, name = "Obsidian Bauble", src = "Dire Maul East, Pusillin" },
        { id = 11904, name = "Spirit of Aquementas", src = "Quest: It's Dangerous to Go Alone (Un'Goro Crater)" },
      },
      ranged = {
        { id = 278226, name = "Wand of Forgotten Wails", raid = true, size = 20, boss = "Old Gloomlurker", raidName = "Hyjal Summit" },
        { id = 13396, name = "Skul's Ghastly Touch", src = "Stratholme, Skul" },
        { id = 13938, name = "Bonecreeper Stylus", src = "Scholomance, Darkmaster Gandling", guess = true, scholo = true },
      },
    },
  },
  talentBuilds = {
    affl = {
      { title = "Affliction 35/16/0", src = "HC Helper (hardcorehelper.com), updated 2026-11-30", note = "Suggested, untested build from the guide (trees as of the Nov 25 hotfixes); no raid logs exist yet. Ranks add up to the stated split.",
        talents = { { "Suppression", 5 }, { "Improved Corruption", 5 }, { "Improved Drains", 3 }, { "Improved Bane of Agony", 2 }, { "Pandemic", 3 }, { "Malevolence", 5 }, { "Nightfall", 2 }, { "Siphon Life", 1 }, { "Soul Siphon", 3 }, { "Shadow Mastery", 5 }, { "Wrack", 1 }, { "Demonic Embrace", 5 }, { "Unholy Power", 3 }, { "Demonic Aegis", 2 }, { "Fel Vitality", 3 }, { "Demonic Sacrifice", 1 }, { "Master Summoner", 2 } } },
    },
    demo = {
      { title = "Demonology 0/31/20", src = "HC Helper (hardcorehelper.com), updated 2026-11-30", note = "Suggested, untested build from the guide (trees as of the Nov 25 hotfixes); no raid logs exist yet. Ranks add up to the stated split.",
        talents = { { "Demonic Embrace", 5 }, { "Unholy Power", 5 }, { "Demonic Aegis", 2 }, { "Fel Vitality", 3 }, { "Demonic Sacrifice", 1 }, { "Master Summoner", 2 }, { "Decimation", 2 }, { "Fel Domination", 1 }, { "Soul Link", 1 }, { "Demonic Knowledge", 3 }, { "Master Demonologist", 5 }, { "Demonic Pact", 1 }, { "Improved Shadow Bolt", 5 }, { "Bane", 5 }, { "Molten Skin", 2 }, { "Cataclysm", 3 }, { "Ruin", 5 } } },
    },
    destro = {
      { title = "Destruction 0/13/38", src = "HC Helper (hardcorehelper.com), updated 2026-11-30", note = "Suggested, untested build from the guide (trees as of the Nov 25 hotfixes); no raid logs exist yet. Ranks add up to the stated split.",
        talents = { { "Demonic Embrace", 5 }, { "Demonic Aegis", 2 }, { "Fel Vitality", 3 }, { "Demonic Sacrifice", 1 }, { "Master Summoner", 2 }, { "Improved Shadow Bolt", 5 }, { "Bane", 5 }, { "Cataclysm", 3 }, { "Aftermath", 2 }, { "Ruin", 5 }, { "Shadowburn", 1 }, { "Intensity", 3 }, { "Agonizing Flames", 3 }, { "Conflagrate", 1 }, { "Bane of Havoc", 1 }, { "Fire and Brimstone", 3 }, { "Shadow and Flame", 5 }, { "Incinerate", 1 } } },
    },
  },
  changes = {
    "2026-12-18: Fatchy's Class Helper lists created for Warlock.",
    "2026-12-19: Affl: level 60 talent build added (Affliction 35/16/0) from HC Helper.",
    "2026-12-19: Demo: level 60 talent build added (Demonology 0/31/20) from HC Helper.",
    "2026-12-19: Destro: level 60 talent build added (Destruction 0/13/38) from HC Helper.",
  },
}
