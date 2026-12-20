if select(2, UnitClass("player")) ~= "SHAMAN" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- ShamanHelperData.lua : best-in-slot lists for Fatchy's Class Helper (Shaman)
-- Player is HORDE: only keep items Horde can use.
-- This file is rewritten automatically each night by a scheduled task. Edit by hand only if you like;
-- the addon just reads it. Order inside each slot = best first. Max 10 are shown per slot. scholo = true: a Scholomance piece.
-- guess = true: not ranked by any guide, placed by best guess from its stats ("my pick").
-- A raid item looks like: { id = 12345, name = "Item", raid = true, size = 20, boss = "Boss", raidName = "Raid" }
ShamanHelperData = {
  format = 1,
  updated = "2026-12-19",
  talentPlan = {
    ele = "Elemental: 35 points deep Elemental to Lightning Mastery, 11 in Restoration for Water Shield, 5 in Enhancement for Thundering Strikes. Hit and Mana per 5 seconds first.",
    enh = "Enhancement: deep Enhancement to Stormstrike with Elemental support, two-handed weapon (Forest Defender's Axe). Hit cap 8%.",
    resto = "Restoration: 41 points in Restoration to Riptide, 10 in Enhancement (Ancestral Knowledge). Healing power, then Mana per 5 seconds.",
  },
  raidSizes = { ["Barrow Deeps"] = 10, ["Hyjal Summit"] = 20, ["Onyxia's Lair"] = 40 },
  lists = {
    ele = {
      head = {
        { id = 280963, name = "Spiritcaller Headdress", raid = true, size = 40, boss = "Onyxia (tier token, Loren Ravenlock)", raidName = "Onyxia's Lair" },
        { id = 227002, name = "Coif of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 22267, name = "Spellweaver's Turban", src = "Upper Blackrock Spire, General Drakkisath" },
      },
      neck = {
        { id = 22403, name = "Nacreous Shell Necklace", src = "Willey, Stratholme" },
        { id = 278453, name = "Whisperchain Amulet", raid = true, size = 20, boss = "Kathris the Haunted", raidName = "Hyjal Summit" },
        { id = 22149, name = "Beads of Ogre Mojo", src = "Quest: Falrin's Vendetta" },
      },
      shoulder = {
        { id = 278607, name = "Auroral Epaulets", raid = true, size = 10, boss = "Chillhowl", raidName = "Barrow Deeps" },
        { id = 227003, name = "Pauldrons of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 278263, name = "Spritewing Mantle", raid = true, size = 20, boss = "Time-Lost Battalion", raidName = "Hyjal Summit" },
        { id = 280962, name = "Spiritcaller Mantle", raid = true, size = 20, boss = "Kathris the Haunted (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 276540, name = "Spiritcaller Mantle", src = "Leatherworking (crafted)" },
      },
      back = {
        { id = 278270, name = "Decayer's Drape", raid = true, size = 20, boss = "Ancient of Decay", raidName = "Hyjal Summit" },
        { id = 272411, name = "Arcanoweave Cloak", src = "Undermine Real (Pix Xizzix)" },
      },
      chest = {
        { id = 280961, name = "Spiritcaller Embrace", raid = true, size = 20, boss = "The Wild King (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 227004, name = "Vest of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 280057, name = "Robes of Dark Summons", src = "Blackmaw Hold, Impaan the Imprisoner" },
      },
      wrist = {
        { id = 279494, name = "Vambraces of Echoing Stone", raid = true, size = 10, boss = "Amethrax", raidName = "Barrow Deeps" },
        { id = 227001, name = "Bindings of The Five Thunders", src = "Tier 0.5 quests" },
      },
      hands = {
        { id = 276539, name = "Spiritcaller Gloves", src = "Leatherworking (crafted)" },
        { id = 227006, name = "Gauntlets of The Five Thunders", src = "Tier 0.5 quests" },
      },
      waist = {
        { id = 278320, name = "Waistband of Ala'ro", raid = true, size = 20, boss = "Elder Minderel", raidName = "Hyjal Summit" },
        { id = 18405, name = "Belt of the Archmage", src = "Tailoring" },
        { id = 227008, name = "Cord of The Five Thunders", src = "Tier 0.5 quests" },
      },
      legs = {
        { id = 276538, name = "Spiritcaller Kilt", src = "Leatherworking (crafted)" },
        { id = 227005, name = "Kilt of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 252486, name = "Ironfeather Leggings", src = "Leatherworking" },
      },
      feet = {
        { id = 280959, name = "Spiritcaller Boots", raid = true, size = 20, boss = "Tracker Stillwind (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 227007, name = "Slippers of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 276541, name = "Spiritcaller Boots", src = "Leatherworking (crafted)" },
      },
      ring = {
        { id = 275982, name = "Warden's Signet of Brilliance", src = "The Watchers, Exalted" },
        { id = 22339, name = "Rune Band of Wizardry", src = "Upper Blackrock Spire, Lord Valthalak" },
        { id = 272406, name = "Channeler's Ring", src = "Undermine Real (Pix Xizzix)" },
        { id = 12545, name = "Eye of Orgrimmar", src = "Quest: Blackrock Depths" },
        { id = 13001, name = "Maiden's Circle", src = "World drop, can be on the AH", guess = true },
      },
      trinket = {
        { id = 272438, name = "Weakness Analyzer", src = "Undermine Real (Pix Xizzix)" },
        { id = 278304, name = "Prism of Duality", raid = true, size = 20, boss = "Anara Chillwind", raidName = "Hyjal Summit" },
        { id = 18471, name = "Royal Seal of Eldre'Thalas", src = "Quest: Frost Shock and You (Dire Maul)" },
        { id = 278419, name = "Old Gloomlurker Eye", raid = true, size = 20, boss = "Old Gloomlurker", raidName = "Hyjal Summit" },
        { id = 13968, name = "Eye of the Beast", src = "Quest: For The Horde! (Upper Blackrock Spire)" },
        { id = 19426, name = "Orb of the Darkmoon", src = "1200 Darkmoon tickets" },
        { id = 11832, name = "Burst of Knowledge", src = "Blackrock Depths" },
      },
      main = {
        { id = 278209, name = "Bandalar's Grasp", raid = true, size = 20, boss = "Bandalar", raidName = "Hyjal Summit" },
        { id = 278668, name = "The Tangleclaw", raid = true, size = 10, boss = "Elder Tangleclaw", raidName = "Barrow Deeps", guess = true },
        { id = 13964, name = "Witchblade", src = "Scholomance, Kirtonos the Herald", guess = true, scholo = true },
        { id = 18396, name = "Mind Carver", src = "Dire Maul West, Prince Tortheldrin" },
        { id = 18048, name = "Mastersmith's Hammer", src = "Blacksmithing" },
      },
      off = {
        { id = 278658, name = "Crystalline Rampart", raid = true, size = 10, boss = "Amethrax", raidName = "Barrow Deeps" },
        { id = 22336, name = "Draconian Aegis of the Legion", src = "Upper Blackrock Spire, Lord Valthalak" },
        { id = 17067, name = "Ancient Cornerstone Grimoire", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair" },
        { id = 18316, name = "Obsidian Bauble", src = "Dire Maul East, Pusillin" },
      },
      ranged = {
        { id = 272433, name = "Burning Totem", src = "50 Undermine Real" },
        { id = 228176, name = "Totem of Thunder", src = "Enchanting 300 (formula for 240 Merchant's Favor)" },
        { id = 23199, name = "Totem of the Storm", src = "World drop (Auction House)" },
        { id = 249398, name = "Polished Driftwood Icon", src = "Enchanting 130 (formula for 45 Merchant's Favor)" },
        { id = 278963, name = "Totem of Elders", raid = true, size = 10, boss = "Elder Tangleclaw", raidName = "Barrow Deeps" },
      },
    },
    enh = {
      head = {
        { id = 280957, name = "Spiritcaller Crown", raid = true, size = 40, boss = "Onyxia (tier token, Loren Ravenlock)", raidName = "Onyxia's Lair" },
        { id = 227021, name = "Face of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 252605, name = "Black Dragonscale Helm", src = "Leatherworking" },
      },
      neck = {
        { id = 278475, name = "Gorget of Remorse", raid = true, size = 20, boss = "Nythus the Dreambound", raidName = "Hyjal Summit" },
        { id = 22403, name = "Nacreous Shell Necklace", src = "Willey, Stratholme" },
        { id = 15411, name = "Mark of Fordring", src = "Quest: In Dreams" },
        { id = 22150, name = "Beads of Ogre Might", src = "Quest: Falrin's Vendetta" },
      },
      shoulder = {
        { id = 280956, name = "Spiritcaller Spaulders", raid = true, size = 20, boss = "Kathris the Haunted (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 227019, name = "Spaulders of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 273934, name = "Spiritcaller Spaulders", src = "Leatherworking (crafted)" },
      },
      back = {
        { id = 18204, name = "Eskhandar's Pelt", raid = true, size = 10, boss = "Chillhowl", raidName = "Barrow Deeps" },
        { id = 272411, name = "Arcanoweave Cloak", src = "Undermine Real (Pix Xizzix)" },
        { id = 272414, name = "Howler's Furs", src = "Undermine Real (Pix Xizzix)" },
      },
      chest = {
        { id = 280955, name = "Spiritcaller Armor", raid = true, size = 20, boss = "The Wild King (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 227024, name = "Chain of The Five Thunders", src = "Tier 0.5 quests" },
      },
      wrist = {
        { id = 279494, name = "Vambraces of Echoing Stone", raid = true, size = 10, boss = "Amethrax", raidName = "Barrow Deeps" },
        { id = 227017, name = "Bands of The Five Thunders", src = "Tier 0.5 quests" },
      },
      hands = {
        { id = 273933, name = "Spiritcaller Grips", src = "Leatherworking (crafted)" },
        { id = 227006, name = "Gauntlets of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 227022, name = "Fists of The Five Thunders", src = "Tier 0.5 quests" },
      },
      waist = {
        { id = 278616, name = "Winterhide Cinch", raid = true, size = 10, boss = "Chillhowl", raidName = "Barrow Deeps" },
        { id = 227018, name = "Girdle of The Five Thunders", src = "Tier 0.5 quests" },
      },
      legs = {
        { id = 273932, name = "Spiritcaller Leggings", src = "Leatherworking (crafted)" },
        { id = 22673, name = "Outrider's Chain Leggings", src = "Warsong Gulch, Warsong Outriders, Exalted" },
        { id = 278414, name = "Miststalker Leggings", raid = true, size = 20, boss = "Old Gloomlurker", raidName = "Hyjal Summit" },
        { id = 252486, name = "Ironfeather Leggings", src = "Leatherworking" },
        { id = 227020, name = "Legplates of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 12963, name = "Blademaster Leggings", src = "Upper Blackrock Spire" },
        { id = 278436, name = "Leggings of Borrowed Flesh", raid = true, size = 20, boss = "Gharalis the Abyssal", raidName = "Hyjal Summit" },
        { id = 278443, name = "Leggings of Ancient Council", raid = true, size = 20, boss = "Council of Thorns", raidName = "Hyjal Summit" },
        { id = 15062, name = "Devilsaur Leggings", src = "Leatherworking" },
        { id = 14612, name = "Bloodmail Legguards", src = "Scholomance", guess = true, scholo = true },
      },
      feet = {
        { id = 278274, name = "Summitrider Footpads", raid = true, size = 20, boss = "Sylvestris Dusksong", raidName = "Hyjal Summit" },
        { id = 227023, name = "Treads of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 14616, name = "Bloodmail Boots", src = "Scholomance", guess = true, scholo = true },
        { id = 278409, name = "Ashleaf Treads", raid = true, size = 20, boss = "Council of Thorns", raidName = "Hyjal Summit" },
        { id = 22231, name = "Kayser's Boots of Precision", src = "War Master Voone, LBRS" },
        { id = 280953, name = "Spiritcaller Treads", raid = true, size = 20, boss = "Tracker Stillwind (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 13967, name = "Windreaver Greaves", src = "Scholomance", guess = true, scholo = true },
        { id = 278301, name = "Phasewalkers", raid = true, size = 20, boss = "Anara Chillwind", raidName = "Hyjal Summit" },
      },
      ring = {
        { id = 278426, name = "Gloomrunner's Ring", raid = true, size = 20, boss = "Old Gloomlurker", raidName = "Hyjal Summit" },
        { id = 19325, name = "Don Julio's Band", src = "Alterac Valley, Exalted" },
        { id = 272406, name = "Channeler's Ring", src = "Undermine Real (Pix Xizzix)" },
        { id = 275981, name = "Warden's Signet of Ferocity", src = "The Watchers, Exalted" },
        { id = 18314, name = "Ring of Demonic Guile", src = "Dire Maul East, Alzzin the Wildshaper" },
        { id = 17713, name = "Blackstone Ring", src = "Maraudon" },
        { id = 272408, name = "Cutthroat's Signet", src = "Undermine Real (Pix Xizzix)" },
        { id = 278433, name = "Loop of Lingering Echoes", raid = true, size = 20, boss = "Gharalis the Abyssal", raidName = "Hyjal Summit" },
        { id = 18403, name = "Dragonslayer's Signet", src = "Onyxia" },
        { id = 278921, name = "Ring of Violet Diamonds", raid = true, size = 10, boss = "Amethrax", raidName = "Barrow Deeps" },
      },
      trinket = {
        { id = 22321, name = "Heart of Wyrmthalak", src = "Lower Blackrock Spire, Overlord Wyrmthalak" },
        { id = 13965, name = "Blackhand's Breadth", src = "Quest: For The Horde! (Upper Blackrock Spire)" },
        { id = 278939, name = "The Hanging Thread", raid = true, size = 10, boss = "Khalith the Dreadspinner", raidName = "Barrow Deeps" },
        { id = 17064, name = "Shard of the Scale", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair" },
        { id = 18406, name = "Onyxia Blood Talisman", src = "Onyxia" },
        { id = 278208, name = "Seed of Eternity", raid = true, size = 20, boss = "Bandalar", raidName = "Hyjal Summit" },
        { id = 280065, name = "Behemoth Bones", src = "Blackmaw Hold, Blackmaw Behemoth" },
        { id = 11815, name = "Hand of Justice", src = "Emperor Thaurissan, BRD" },
        { id = 19289, name = "Darkmoon Card: Maelstrom", src = "Darkmoon Faire" },
      },
      main = {
        { id = 279260, name = "Forest Defender's Axe", src = "Blacksmithing (on the AH)" },
        { id = 19323, name = "The Unstoppable Force", src = "Alterac Valley, Exalted" },
        { id = 18538, name = "Treant's Bane", src = "Dire Maul North, tribute chest (very rare)" },
        { id = 280056, name = "Flameslash Crescent", src = "Blackmaw Hold, Impaan the Imprisoner" },
        { id = 12784, name = "Arcanite Reaper", src = "Blacksmithing (on the AH)" },
        { id = 280018, name = "Hammer of Thundering Hooves", src = "The Shaper's Terrace, Thunderhoof" },
        { id = 12969, name = "Seeping Willow", src = "Upper Blackrock Spire, The Beast" },
        { id = 278217, name = "Wyr'raendor, the Rotcleaver", raid = true, size = 20, boss = "Ancient of Decay", raidName = "Hyjal Summit" },
        { id = 278427, name = "Worldspine Maul", raid = true, size = 20, boss = "The Wild King", raidName = "Hyjal Summit" },
        { id = 18420, name = "Bonecrusher", src = "Quest: Dire Maul" },
      },
      off = {
        { id = 17068, name = "Deathbringer", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair", guess = true },
        { id = 871, name = "Flurry Axe", src = "Crafted (on the AH)", guess = true },
      },
      ranged = {
        { id = 272432, name = "Totem of the Maelstrom", src = "50 Undermine Real" },
        { id = 22395, name = "Totem of Rage", src = "Blackrock Depths, Magmus" },
        { id = 278440, name = "Totem of The Undergrove", raid = true, size = 20, boss = "Gharalis the Abyssal", raidName = "Hyjal Summit" },
        { id = 249398, name = "Polished Driftwood Icon", src = "Enchanting 130 (formula for 45 Merchant's Favor)" },
        { id = 278963, name = "Totem of Elders", raid = true, size = 10, boss = "Elder Tangleclaw", raidName = "Barrow Deeps" },
        { id = 23199, name = "Totem of the Storm", src = "World drop (Auction House)" },
      },
    },
    resto = {
      head = {
        { id = 252561, name = "Living Crown", src = "Leatherworking" },
        { id = 280951, name = "Spiritcaller Helmet", raid = true, size = 40, boss = "Onyxia (tier token, Loren Ravenlock)", raidName = "Onyxia's Lair" },
        { id = 227013, name = "Crown of The Five Thunders", src = "Tier 0.5 quests" },
      },
      neck = {
        { id = 18723, name = "Animated Chain Necklace", src = "Stratholme (Undead side), Ramstein the Gorger" },
        { id = 13141, name = "Tooth of Gnarr", src = "Upper Blackrock Spire, General Drakkisath" },
        { id = 278453, name = "Whisperchain Amulet", raid = true, size = 20, boss = "Kathris the Haunted", raidName = "Hyjal Summit" },
        { id = 22149, name = "Beads of Ogre Mojo", src = "Quest: Falrin's Vendetta" },
      },
      shoulder = {
        { id = 278263, name = "Spritewing Mantle", raid = true, size = 20, boss = "Time-Lost Battalion", raidName = "Hyjal Summit" },
        { id = 227011, name = "Mantle of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 280944, name = "Spiritcaller Epaulets", raid = true, size = 20, boss = "Kathris the Haunted (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 273938, name = "Spiritcaller Epaulets", src = "Leatherworking (crafted)" },
      },
      back = {
        { id = 18510, name = "Hide of the Wild", src = "Leatherworking" },
        { id = 272413, name = "Drape of Recovery", src = "Undermine Real (Pix Xizzix)" },
      },
      chest = {
        { id = 278422, name = "Gloomhide Chestguard", raid = true, size = 20, boss = "Old Gloomlurker", raidName = "Hyjal Summit" },
        { id = 280950, name = "Spiritcaller Breastplate", raid = true, size = 20, boss = "The Wild King (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 227016, name = "Tunic of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 15047, name = "Red Dragonscale Breastplate", src = "Leatherworking" },
      },
      wrist = {
        { id = 13969, name = "Loomguard Armbraces", src = "Scholomance, Kirtonos the Herald", guess = true, scholo = true },
        { id = 227009, name = "Bracers of The Five Thunders", src = "Tier 0.5 quests" },
      },
      hands = {
        { id = 278947, name = "Hands of the Ancestors", raid = true, size = 10, boss = "Elder Tangleclaw", raidName = "Barrow Deeps" },
        { id = 273937, name = "Spiritcaller Gauntlets", src = "Leatherworking (crafted)" },
        { id = 227014, name = "Grasp of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 18527, name = "Harmonious Gauntlets", src = "Dire Maul, King Gordok" },
      },
      waist = {
        { id = 278272, name = "Belt of Restorative Gales", raid = true, size = 20, boss = "Sylvestris Dusksong", raidName = "Hyjal Summit" },
        { id = 14553, name = "Sash of Mercy", src = "World drop, can be on the AH", guess = true },
        { id = 227010, name = "Sash of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 18327, name = "Whipvine Cord", src = "Dire Maul East, Alzzin the Wildshaper" },
      },
      legs = {
        { id = 278414, name = "Miststalker Leggings", raid = true, size = 20, boss = "Old Gloomlurker", raidName = "Hyjal Summit" },
        { id = 273936, name = "Spiritcaller Pants", src = "Leatherworking (crafted)" },
        { id = 227012, name = "Leggings of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 252486, name = "Ironfeather Leggings", src = "Leatherworking" },
      },
      feet = {
        { id = 280945, name = "Spiritcaller Greaves", raid = true, size = 20, boss = "Tracker Stillwind (tier token, Loren Ravenlock)", raidName = "Hyjal Summit" },
        { id = 227015, name = "Greaves of The Five Thunders", src = "Tier 0.5 quests" },
        { id = 273939, name = "Spiritcaller Greaves", src = "Leatherworking (crafted)" },
      },
      ring = {
        { id = 280213, name = "Darkened Apotheosis Signet", raid = true, size = 20, boss = "The Wild King", raidName = "Hyjal Summit" },
        { id = 278519, name = "Votive Ring", raid = true, size = 20, boss = "Bandalar", raidName = "Hyjal Summit" },
        { id = 16058, name = "Fordring's Seal", src = "Quest: In Dreams" },
        { id = 22334, name = "Band of Mending", src = "Stratholme (Live side), Jarien's and Sothos's Heirlooms" },
        { id = 13178, name = "Rosewine Circle", src = "Lower Blackrock Spire, Urok Doomhowl" },
      },
      trinket = {
        { id = 11832, name = "Burst of Knowledge", src = "Blackrock Depths" },
        { id = 272439, name = "Serenity Field", src = "Undermine Real (Pix Xizzix)" },
        { id = 17064, name = "Shard of the Scale", raid = true, size = 40, boss = "Onyxia", raidName = "Onyxia's Lair" },
        { id = 18471, name = "Royal Seal of Eldre'Thalas", src = "Quest: Frost Shock and You (Dire Maul)" },
        { id = 19288, name = "Darkmoon Card: Blue Dragon", src = "Darkmoon Faire" },
      },
      main = {
        { id = 278664, name = "Gallowsbough", raid = true, size = 10, boss = "Khalith the Dreadspinner", raidName = "Barrow Deeps" },
        { id = 18717, name = "Hammer of the Grand Crusader", src = "Stratholme (Live side), Balnazzar" },
        { id = 13360, name = "Gift of the Elven Magi", src = "Stratholme (Live side), Balnazzar" },
      },
      off = {
        { id = 15805, name = "Penelope's Rose", src = "Scholomance, Kirtonos the Herald (quest)" },
      },
      ranged = {
        { id = 23200, name = "Totem of Sustaining", src = "Scholomance, Lord Alexei Barov", guess = true, scholo = true },
      },
    },
  },
  talentBuilds = {
    ele = {
      { title = "Elemental 32/19/0", src = "HC Helper (hardcorehelper.com), updated 2026-11-30", note = "Suggested, untested build from the guide (trees as of the Nov 25 hotfixes); no raid logs exist yet. Ranks add up to the stated split.",
        talents = { { "Convection", 5 }, { "Concussion", 5 }, { "Reverberation", 2 }, { "Elemental Alacrity", 3 }, { "Call of Flame", 1 }, { "Elemental Focus", 1 }, { "Eye of the Storm", 3 }, { "Elemental Reach", 2 }, { "Call of Thunder", 1 }, { "Lightning Overload", 3 }, { "Elemental Fury", 5 }, { "Lightning Mastery", 1 }, { "Thundering Strikes", 5 }, { "Ancestral Knowledge", 5 }, { "Guardian Totems", 2 }, { "Elemental Weapons", 3 }, { "Shamanistic Focus", 1 }, { "Toughness", 3 } } },
    },
    enh = {
      { title = "Enhancement 0/34/17", src = "HC Helper (hardcorehelper.com), updated 2026-11-30", note = "Suggested, untested build from the guide (trees as of the Nov 25 hotfixes); no raid logs exist yet. Ranks add up to the stated split.",
        talents = { { "Thundering Strikes", 5 }, { "Ancestral Knowledge", 5 }, { "Mental Dexterity", 3 }, { "Elemental Weapons", 3 }, { "Shamanistic Focus", 1 }, { "Flurry", 5 }, { "Stormstrike", 1 }, { "Spirit Weapons", 1 }, { "Mental Quickness", 2 }, { "Improved Stormstrike", 2 }, { "Maelstrom Weapon", 5 }, { "Rage of the Farseer", 1 }, { "Tidal Focus", 5 }, { "Mindfulness", 3 }, { "Natural Grace", 1 }, { "Totemic Focus", 5 }, { "Improved Reincarnation", 2 }, { "Water Shield", 1 } } },
    },
    resto = {
      { title = "Restoration 0/14/37", src = "HC Helper (hardcorehelper.com), updated 2026-11-30", note = "Suggested, untested build from the guide (trees as of the Nov 25 hotfixes); no raid logs exist yet. Ranks add up to the stated split.",
        talents = { { "Earth's Grasp", 2 }, { "Thundering Strikes", 5 }, { "Ancestral Knowledge", 5 }, { "Guardian Totems", 2 }, { "Improved Healing Wave", 5 }, { "Tidal Focus", 5 }, { "Mindfulness", 3 }, { "Totemic Focus", 4 }, { "Ancestral Healing", 3 }, { "Water Shield", 1 }, { "Tidal Mastery", 5 }, { "Mana Tide Totem", 1 }, { "Healing Way", 3 }, { "Nature's Swiftness", 1 }, { "Purification", 5 }, { "Riptide", 1 } } },
    },
  },
  changes = {
    "2026-12-18: Fatchy's Class Helper lists created for Shaman.",
    "2026-12-19: Raid boss names confirmed on Method for 12 Shaman raid items (Bandalar, Elder Tangleclaw, Gharalis the Abyssal, Council of Thorns, Sylvestris Dusksong, Anara Chillwind, Khalith the Dreadspinner, Ancient of Decay, The Wild King).",
    "2026-12-19: Ele: level 60 talent build added (Elemental 32/19/0) from HC Helper.",
    "2026-12-19: Enh: level 60 talent build added (Enhancement 0/34/17) from HC Helper.",
    "2026-12-19: Resto: level 60 talent build added (Restoration 0/14/37) from HC Helper.",
  },
}
