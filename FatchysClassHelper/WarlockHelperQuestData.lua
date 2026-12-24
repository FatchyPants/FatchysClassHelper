if select(2, UnitClass("player")) ~= "WARLOCK" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- WarlockHelperQuestData.lua : quest chains that reward items in the BiS dropdowns.
-- A chain only shows if one of its reward items is in WarlockHelperData.lua.
-- Quest IDs and order were collected from public WoW Forever / Classic databases on 2026-12-11 and 2026-12-12.
-- Step fields: n=name, ids (or a / h for faction-specific ids), pick=where to get it, todo=what to do,
--   zone/x/y/npc=waypoint to the pickup, gives=reward item ids, par=steps with the same par can be done in any order,
--   opt=may not be offered (never blocks progress).
--   again={text, buy} = what to say when the quest is done but you no longer have the reward (buy=true: still obtainable).
--   shortcut=text shown while you still lack the reward (a way to skip some of the work).
--   againItem={[itemID]={text, buy}} overrides it for one reward.

local function ids(...)
  local out = {}
  for i = 1, select("#", ...) do
    local v = select(i, ...)
    if type(v) == "table" then
      for n = v[1], v[2] do out[#out + 1] = n end
    else
      out[#out + 1] = v
    end
  end
  return out
end

local QG = {
  Alliance = { text = "Deliana in Ironforge (43.6, 52.7)", zone = "Ironforge", x = 43.6, y = 52.7, npc = "Deliana" },
  Horde = { text = "Mokvar in Orgrimmar (35.0, 38.3)", zone = "Orgrimmar", x = 35.0, y = 38.3, npc = "Mokvar" },
}
local MUX = { text = "Mux Manascrambler in Gadgetzan, Tanaris (52.5, 27.2)", zone = "Tanaris", x = 52.5, y = 27.2, npc = "Mux Manascrambler" }
local ANTHION = { text = "Anthion Harmon, outside Stratholme, Eastern Plaguelands (26.1, 11.3). Use the Ghost Revealer to see him", zone = "Eastern Plaguelands", x = 26.1, y = 11.3, npc = "Anthion Harmon" }
local FALRIN = { text = "Falrin Treeshaper in the Dire Maul library" }
local BODLEY = { text = "Bodley in Burning Steppes (32.3, 25.8). Use the Ghost Revealer to see him", zone = "Burning Steppes", x = 32.3, y = 25.8, npc = "Bodley" }

local function hy(npc, x, y, extra)
  return { text = npc .. " in Mount Hyjal (" .. x .. ", " .. y .. ")" .. (extra or ""), zone = "Mount Hyjal", x = x, y = y, npc = npc }
end
local TIRION = { text = "Tirion Fordring, Eastern Plaguelands (7.5, 43.6)", zone = "Eastern Plaguelands", x = 7.5, y = 43.6, npc = "Tirion Fordring" }

WarlockHelperQuests = {
  {
    turnin = { INVTYPE_HEAD = "Dreadmist Mask::Scholomance - Darkmaster Gandling", INVTYPE_SHOULDER = "Dreadmist Mantle::Scholomance - Jandice Barov", INVTYPE_CHEST = "Dreadmist Robe::Upper Blackrock Spire - General Drakkisath", INVTYPE_ROBE = "Dreadmist Robe::Upper Blackrock Spire - General Drakkisath", INVTYPE_WRIST = "Dreadmist Bracers::Blackrock Spire - trash (BoE)", INVTYPE_HAND = "Dreadmist Wraps::Scholomance - trash (BoE)", INVTYPE_WAIST = "Dreadmist Belt::Scholomance / Stratholme trash (BoE)", INVTYPE_LEGS = "Dreadmist Leggings::Stratholme - Service Entrance (Undead side) - Baron Rivendare", INVTYPE_FEET = "Dreadmist Sandals::Stratholme - Service Entrance (Undead side) - Baroness Anastari" },
    key = "deathmist", title = "Deathmist Raiment (Tier 0.5)", level = 58,
    note = "Gold for the whole chain: about 220g (20g + 40g + 40g Fel Elemental Rod + 120g Hallowed Brazier), not counting materials you buy. The warlock set is the same for every spec. Once you finish the chain the quest giver also sells the pieces for gold.",
    again = { buy = true, text = "Deliana in Ironforge (Alliance) or Mokvar in Orgrimmar (Horde) sells the Deathmist pieces for gold once you finish the whole chain." },
    againItem = { [22149] = { text = "No other way found: Falrin's Vendetta is a one-time quest." } },
    steps = {
      { n = "An Earnest Proposition", a = ids({ 8905, 8912 }), h = ids({ 8913, 8920 }, 97411), pick = QG,
        todo = { Alliance = "Bring your Dreadmist Bracers, 15 Winterspring blood samples and 20g.", Horde = "Bring your Dreadmist Bracers, 15 Silithus venom samples and 20g." },
        gives = { 226907 } },
      { n = "A Supernatural Device", a = { 8922 }, h = { 8923 }, pick = QG, todo = "Take the sealed container to Mux Manascrambler in Tanaris." },
      { n = "The Ectoplasmic Distiller", ids = { 8921 }, pick = MUX, todo = "1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash, plus 40g." },
      { n = "Hunting for Ectoplasm", ids = { 8924 }, pick = MUX, todo = "12 Scorched (Silithus), 12 Frozen (Winterspring), 12 Stable (Eastern Plaguelands) ectoplasm." },
      { n = "A Portable Power Source", ids = { 8925 }, pick = MUX, todo = "Kill Magma Lord Bokk in Burning Steppes and loot the Magma Core." },
      { n = "A Shifty Merchant", ids = { 8928 }, pick = MUX, todo = "Buy the Fel Elemental Rod from Vi'el in Winterspring (58.9, 78.4), 40g." },
      { n = "Return to the quest giver", a = { 8977 }, h = { 8978 }, pick = MUX, todo = "Bring the Extra-Dimensional Ghost Revealer back to Deliana / Mokvar." },
      { n = "Just Compensation", a = ids({ 8926, 8926 }, { 8931, 8937 }, { 84163, 84170 }, 97448), h = ids(8927, { 8938, 8944 }, { 84171, 84178 }, 97412), pick = QG,
        todo = "Bring your Dreadmist Belt and Dreadmist Wraps.", gives = { 226905, 226911 } },
      { n = "In Search of Anthion", a = { 8929 }, h = { 8930 }, pick = QG, todo = "Use the Ghost Revealer at the Stratholme main gate and talk to Anthion." },
      { n = "Dead Man's Plea", ids = { 8945 }, pick = ANTHION, todo = "Stratholme: reach Baron Rivendare within 45 minutes and talk to Ysida Harmon." },
      { n = "Proof of Life", ids = { 8946 }, pick = { text = "Ysida Harmon inside Stratholme" }, todo = "Take Ysida's Locket to Anthion Harmon." },
      { n = "Anthion's Strange Request", ids = { 8947 }, pick = ANTHION, todo = "3 Dark Iron Bar, 20 Enchanted Leather, 3 Mooncloth, 4 Cured Rugged Hide." },
      { n = "Anthion's Old Friend", ids = { 8948 }, pick = ANTHION, todo = "Take the incomplete banner to Falrin Treeshaper in Dire Maul." },
      { n = "Falrin's Vendetta", ids = { 8949 }, pick = FALRIN, todo = "Collect 25 Ogre Warbeads (Dire Maul or Blackrock Spire). Take Beads of Ogre Mojo (the caster reward).", gives = { 22149 } },
      { n = "The Instigator's Enchantment", ids = { 8950 }, pick = FALRIN, todo = "Jeering Spectre's Essence (Dire Maul), 4 Dark Rune (Scholomance), 8 Large Brilliant Shard." },
      { n = "The Challenge", ids = { 9015 }, pick = ANTHION, todo = "Blackrock Depths: use the Banner of Provocation in the Ring of Law and beat Theldren." },
      { n = "Anthion's Parting Words", ids = ids({ 8951, 8959 }, { 9016, 9022 }, { 84179, 84194 }, 97413, 97449), pick = ANTHION,
        todo = "Bring Dreadmist Sandals, Dreadmist Leggings and Dreadmist Mantle to Deliana / Mokvar.", gives = { 226908, 226910, 226912 } },
      { n = "Bodley's Unfortunate Fate", ids = { 8960, 9032 }, pick = QG, todo = "Find Bodley in Burning Steppes with the Ghost Revealer." },
      { n = "Three Kings of Flame", ids = { 8961 }, pick = BODLEY, todo = "Incendicite of Incendius (Lord Incendius, BRD), Ember of Emberseer (Pyroguard Emberseer, UBRS), Ash of Asharell (summon Executor Asharell at the Forgotten Brazier, Burning Steppes about 72.6, 68.8), plus a Hallowed Brazier (about 120g from an Argent Dawn quartermaster, needs Honored)." },
      { n = "Components of Importance", ids = ids({ 8962, 8965 }), pick = BODLEY, todo = "Warlock component: get the Starbreeze Village Relic from Frostmaul Giants or Preservers at Frostwhisper Gorge (south Winterspring)." },
      { n = "Left Piece of Lord Valthalak's Amulet", ids = ids({ 8966, 8969 }), pick = BODLEY, todo = "Dire Maul East: use the Brazier of Beckoning near Alzzin to summon Isalien and loot the Left Piece." },
      { n = "I See Alcaz Island In Your Future...", ids = { 8970 }, pick = BODLEY, todo = "Follow the quest log to Alcaz Island business." },
      { n = "More Components of Importance", ids = ids({ 8985, 8988 }), pick = BODLEY, todo = "Get Soul Ashes of the Banished from the ghosts on Purgation Isle (Hillsbrad)." },
      { n = "Right Piece of Lord Valthalak's Amulet", ids = ids({ 8989, 8992 }), pick = BODLEY, todo = "Scholomance: use the Brazier in the Ras Frostwhisper room to summon Kormok and loot the Right Piece." },
      { n = "Final Preparations", ids = { 8994 }, pick = BODLEY, todo = "40 Blackrock Bracers and a Flask of Supreme Power." },
      { n = "Mea Culpa, Lord Valthalak", ids = { 8995 }, pick = BODLEY, todo = "Upper Blackrock Spire: summon and defeat Lord Valthalak." },
      { n = "Return to Bodley", ids = { 8996 }, pick = { text = "Lord Valthalak's encounter in Upper Blackrock Spire" }, todo = "Go back to Bodley in Burning Steppes." },
      { n = "Back to the Beginning", a = { 8997 }, h = { 8998 }, pick = BODLEY, todo = "Return to Deliana / Mokvar." },
      { n = "Saving the Best for Last", ids = ids({ 8999, 9014 }, { 84195, 84210 }, 97414, 97450), pick = QG,
        todo = "Bring your Dreadmist Mask and Dreadmist Robe.", gives = { 226909, 226906 } },
    },
  },
  {
    key = "dmf_orb", title = "Darkmoon Faire: Orb", level = 55, tickets = true,
    shortcut = "you can buy the ticket turn-in items (such as Rugged Armor Kits, Thorium Widgets or Dense Grinding Stones) on the Auction House.",
    again = { buy = true, text = "The turn-in is repeatable: hand in another 1200 Prize Tickets while the Darkmoon Faire is up." },
    steps = {
      { n = "1200 Tickets - Orb of the Darkmoon", ids = { 7940 }, pick = { text = "Gelvas Grimegate at the Darkmoon Faire (Mulgore or Elwynn Forest)" }, todo = "Turn in 1200 Darkmoon Faire Prize Tickets.", gives = { 19426 } },
    },
  },
  {
    key = "fordring", title = "In Dreams (Shroud of the Exile)", level = 52,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Demon Dogs", ids = { 5542 }, par = 1, pick = TIRION, todo = "First of three quests from Tirion; do all three." },
      { n = "Blood Tinged Skies", ids = { 5543 }, par = 1, pick = TIRION, todo = "Second of Tirion's three quests." },
      { n = "Carrion Grubbage", ids = { 5544 }, par = 1, pick = TIRION, todo = "Third of Tirion's three quests." },
      { n = "Redemption", ids = { 5742 }, pick = TIRION, todo = "Listen to Tirion's story." },
      { n = "Of Forgotten Memories", ids = { 5781 }, pick = TIRION, todo = "Recover Taelan's Hammer at the Undercroft." },
      { n = "Of Lost Honor", ids = { 5845 }, pick = TIRION, todo = "Get the Symbol of Lost Honor from Northdale." },
      { n = "Of Love and Family", ids = { 5846 }, pick = TIRION, todo = "Follow the quest to Caer Darrow." },
      { n = "Of Love and Family (part 2)", ids = { 5848 }, pick = { text = "Caer Darrow (follow-up to the last step)" }, todo = "Follow the quest to Stratholme." },
      { n = "Find Myranda", ids = { 5861 }, pick = TIRION, todo = "Find Myranda near Uther's Tomb, Western Plaguelands." },
      { n = "Scarlet Subterfuge", ids = { 5862 }, pick = { text = "Myranda in Western Plaguelands" }, todo = "Do Myranda's task." },
      { n = "In Dreams", ids = { 5944 }, pick = { text = "Myranda in Western Plaguelands" }, todo = "See Highlord Taelan Fordring in Hearthglen, escort him, then turn in to Tirion.", gives = { 15421 } },
    },
  },
  {
    key = "breadth_h", title = "Eye of the Beast (For The Horde!)", faction = "Horde", level = 55,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Warlord's Command", ids = { 4903 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "LBRS: kill Omokk, Voone and Wyrmthalak and get the Important Blackrock Documents." },
      { n = "Eitrigg's Wisdom", ids = { 4941 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "Speak with Eitrigg in Orgrimmar." },
      { n = "For The Horde!", ids = { 4974 }, pick = { text = "Thrall in Orgrimmar (31.7, 37.8)", zone = "Orgrimmar", x = 31.7, y = 37.8, npc = "Thrall" }, todo = "UBRS: kill Warchief Rend Blackhand, take his head to Thrall, choose Eye of the Beast.", gives = { 13968 } },
    },
  },
  {
    key = "princess_h", title = "The Princess Saved? (Eye of Orgrimmar)", faction = "Horde", level = 48,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Royal Rescue", ids = { 4003 }, pick = { text = "Thrall in Orgrimmar" }, todo = "Blackrock Depths rescue quest line." },
      { n = "The Princess Saved?", ids = { 4004 }, pick = { text = "Princess Moira Bronzebeard in Blackrock Depths" }, todo = "Kill Emperor Thaurissan, leave Moira alive, report to Thrall. Choose Eye of Orgrimmar.", gives = { 12545 } },
    },
  },
  {
    key = "linken", title = "It's Dangerous to Go Alone (Spirit of Aquementas)", level = 47,
    note = "End of Linken's long quest line in Un'Goro Crater; do the earlier Linken quests first.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "It's Dangerous to Go Alone", ids = { 3962 }, pick = { text = "Linken in Un'Goro Crater" }, todo = "Defeat Blazerunner and return to Linken.", gives = { 11904 } },
    },
  },
  {
    key = "guard_captain", title = "Guard Captain of Revantusk (Jewel)", faction = "Horde", level = 46,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Job Opening: Guard Captain of Revantusk Village", ids = { 7862 }, pick = { text = "Call to Arms! board in The Hinterlands, turn in to Primal Torntusk" }, todo = "Kill the Vilebranch trolls listed in the quest.", gives = { 270225 } },
    },
  },
  {
    key = "onyxia_h", title = "Head of Onyxia", faction = "Horde", level = 60,
    note = "Choose ONE reward: Dragonslayer's Signet for a Warlock. You need Onyxia attunement (Drakefire Amulet) to get into the raid.",
    again = { text = "No other way found: the Head of Onyxia reward is a one-time choice." },
    steps = {
      { n = "Victory for the Horde", ids = { 7490 }, pick = { text = "Right-click the Head of Onyxia after killing her" }, todo = "Take the head to Thrall in Orgrimmar." },
      { n = "For All To See", ids = { 7491 }, pick = { text = "Thrall in Orgrimmar" }, todo = "See Overlord Runthak at the Orgrimmar gate and choose your reward.", gives = { 18403 } },
    },
  },
  {
    key = "shadows", title = "Harnessing Shadows (Royal Seal of Eldre'Thalas)", level = 54,
    note = "Warlock class book quest.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Harnessing Shadows", ids = { 7502 }, pick = { text = "The book Harnessing Shadows drops in Dire Maul" }, todo = "Hand the book to Lorekeeper Mykos in the Dire Maul library.", gives = { 18467 } },
    },
  },
  {
    key = "trolls", title = "Trolls of a Feather (Abyss Shard)", level = 50,
    note = "Warlock class quest.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Trolls of a Feather", ids = { 8422 }, pick = { text = "Impsy (warlock quest line, Felwood)" }, todo = "Do the earlier Impsy quests, then collect the troll feathers in the Sunken Temple. Pick ONE reward.", gives = { 20534 } },
    },
  },
  {
    key = "hexx", title = "Vile Priestess Hexx (Deep Woodlands Cloak)", faction = "Horde", level = 48,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "WANTED: Vile Priestess Hexx and Her Minions", ids = { 7861 }, pick = { text = "Wanted board in Revantusk Village, The Hinterlands" }, todo = "Kill Vile Priestess Hexx and the trolls listed.", gives = { 19121 } },
    },
  },
  {
    key = "onyxia_attune_h", title = "Onyxia Attunement Quest", faction = "Horde", level = 55, always = true, bottom = true, section = "Helpful quests",
    note = "Gives the Drakefire Amulet, which you need to enter Onyxia's Lair. Bring a group for Emberstrife and the skull quests; someone in your party needs the Seal of Ascension to open the Upper Blackrock Spire door for the last quest.",
    steps = {
      { n = "Warlord's Command", ids = { 4903 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "LBRS: kill Omokk, Voone and Wyrmthalak and get the Important Blackrock Documents." },
      { n = "Eitrigg's Wisdom", ids = { 4941 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "Speak with Eitrigg in Grommash Hold, Orgrimmar, then turn in to Thrall." },
      { n = "For The Horde!", ids = { 4974 }, pick = { text = "Thrall in Orgrimmar (31.7, 37.8)", zone = "Orgrimmar", x = 31.7, y = 37.8, npc = "Thrall" }, todo = "UBRS: kill Warchief Rend Blackhand and take his head to Thrall." },
      { n = "What the Wind Carries", ids = { 6566 }, pick = { text = "Thrall in Orgrimmar (31.7, 37.8)", zone = "Orgrimmar", x = 31.7, y = 37.8, npc = "Thrall" }, todo = "Listen to Thrall's story to finish it." },
      { n = "The Champion of the Horde", ids = { 6567 }, pick = { text = "Thrall in Orgrimmar (31.7, 37.8)", zone = "Orgrimmar", x = 31.7, y = 37.8, npc = "Thrall" }, todo = "Find Rexxar on the roads of Desolace (between Stonetalon Mountains and Feralas). Start from Shadowprey Village." },
      { n = "The Testament of Rexxar", ids = { 6568 }, pick = { text = "Rexxar on the roads of Desolace" }, todo = "Take Rexxar's letter to Myranda the Hag at Sorrow Hill, Western Plaguelands (south of Andorhal)." },
      { n = "Oculus Illusions", ids = { 6569 }, pick = { text = "Myranda the Hag, Sorrow Hill, Western Plaguelands" }, todo = "UBRS: collect 20 Black Dragonspawn Eyes (2 from each elite Dragonkin) and bring them to Myranda." },
      { n = "Emberstrife", ids = { 6570 }, pick = { text = "Myranda the Hag, Sorrow Hill, Western Plaguelands" }, todo = "Go to Emberstrife's Den near Wyrmbog, Dustwallow Marsh. Use the Amulet of Draconic Subversion (15 minute disguise), speak to Emberstrife and accept the three Test of Skulls quests. Bring a group." },
      { n = "The Test of Skulls, Chronalis", ids = { 6584 }, par = "skulls", pick = { text = "Emberstrife, Emberstrife's Den, Dustwallow Marsh" }, todo = "Kill Chronalis (Bronze Drake) outside the Caverns of Time, Tanaris. Loot his skull and take it to Emberstrife." },
      { n = "The Test of Skulls, Scryer", ids = { 6582 }, par = "skulls", pick = { text = "Emberstrife, Emberstrife's Den, Dustwallow Marsh" }, todo = "Kill Scryer (Blue Drake) at the Mazthoril cave, Winterspring. Loot his head and take it to Emberstrife." },
      { n = "The Test of Skulls, Somnus", ids = { 6583 }, par = "skulls", pick = { text = "Emberstrife, Emberstrife's Den, Dustwallow Marsh" }, todo = "Kill Somnus (Green Drake) east of the Sunken Temple, Swamp of Sorrows. Loot his skull and take it to Emberstrife." },
      { n = "The Test of Skulls, Axtroz", ids = { 6585 }, pick = { text = "Emberstrife (offered after the other three skulls are turned in)" }, todo = "Kill Axtroz (Red Drake) at Grim Batol, eastern Wetlands. Loot his skull and return to Emberstrife." },
      { n = "Ascension", ids = { 6601 }, pick = { text = "Rexxar on the roads of Desolace" }, todo = "Use the Dull Drakefire Amulet to finish the quest." },
      { n = "Blood of the Black Dragon Champion", ids = { 6602 }, pick = { text = "Rexxar on the roads of Desolace" }, todo = "UBRS: kill General Drakkisath (a party member needs the Seal of Ascension for the door), loot the Blood of the Black Dragon Champion and turn it in to Rexxar. This gives you the Drakefire Amulet." },
    },
  },
  {
    key = "ubrs_key", title = "Upper Blackrock Spire Key Quest", level = 57, always = true, bottom = true, section = "Helpful quests",
    note = "Gives the Seal of Ascension ring, the key to Upper Blackrock Spire. Only one person in the group needs it. It binds to the character that finishes the chain.",
    steps = {
      { n = "Seal of Ascension", ids = { 4742 }, pick = { text = "Vaelan the Scarshield Infiltrator, on a ledge near the door to Hordemar City, Lower Blackrock Spire (he only offers it while you carry an Unadorned Seal)" },
        todo = "LBRS: loot an Unadorned Seal of Ascension from trash, then get the three gemstones: Smolderthorn (War Master Voone), Spirestone (Highlord Omokk), Bloodaxe (Overlord Wyrmthalak). Take the seal and gems to Vaelan." },
      { n = "Seal of Ascension (forge the seal)", ids = { 4743 }, pick = { text = "Vaelan, Lower Blackrock Spire" },
        todo = "Vaelan gives you the Unforged Seal and the Orb of Draconic Energy. Take them to Emberstrife in the Wyrmbog, Dustwallow Marsh (about 56.6, 87.6). Bring him to about 10% health, place the Unforged Seal on the ground, use the Orb on him, press Flames of the Black Dragonflight facing the seal, and loot the Forged Seal. Hunters and Warlocks must dismiss their pet first. Take the Forged Seal back to Vaelan for the ring." },
    },
  },
}
