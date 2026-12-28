if select(2, UnitClass("player")) ~= "MAGE" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- MageHelperQuestData.lua : quest chains that reward items in the BiS dropdowns.
-- A chain only shows if one of its reward items is in MageHelperData.lua.
-- Quest IDs and order were collected from public WoW Forever / Classic databases on 2026-12-11 and 2026-12-12 (more chains added 2026-12-21, 2026-12-28).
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
  Alliance = { text = "Deliana in Ironforge (43.5, 52.6)", zone = "Ironforge", x = 43.5, y = 52.6, npc = "Deliana" },
  Horde = { text = "Mokvar in Orgrimmar (35.0, 38.3)", zone = "Orgrimmar", x = 35.0, y = 38.3, npc = "Mokvar" },
}
local MUX = { text = "Mux Manascrambler in Gadgetzan, Tanaris (52.4, 27.2)", zone = "Tanaris", x = 52.4, y = 27.2, npc = "Mux Manascrambler" }
local ANTHION = { text = "Anthion Harmon, outside Stratholme, Eastern Plaguelands (26.1, 11.3). Use the Ghost Revealer to see him", zone = "Eastern Plaguelands", x = 26.1, y = 11.3, npc = "Anthion Harmon" }
local FALRIN = { text = "Falrin Treeshaper in the Dire Maul library" }
local BODLEY = { text = "Bodley in Burning Steppes (32.3, 25.8). Use the Ghost Revealer to see him", zone = "Burning Steppes", x = 32.3, y = 25.8, npc = "Bodley" }

local function hy(npc, x, y, extra)
  return { text = npc .. " in Mount Hyjal (" .. x .. ", " .. y .. ")" .. (extra or ""), zone = "Mount Hyjal", x = x, y = y, npc = npc }
end
local TIRION = { text = "Tirion Fordring, Eastern Plaguelands (7.5, 43.6)", zone = "Eastern Plaguelands", x = 7.5, y = 43.6, npc = "Tirion Fordring" }

MageHelperQuests = {
  {
    turnin = { INVTYPE_HEAD = "Magister's Crown::Scholomance - Darkmaster Gandling", INVTYPE_SHOULDER = "Magister's Mantle::Scholomance - Ras Frostwhisper", INVTYPE_CHEST = "Magister's Robes::Upper Blackrock Spire - General Drakkisath", INVTYPE_ROBE = "Magister's Robes::Upper Blackrock Spire - General Drakkisath", INVTYPE_WRIST = "Magister's Bindings::world drop (BoE, can be on the AH)", INVTYPE_HAND = "Magister's Gloves::Scholomance - Doctor Theolen Krastinov", INVTYPE_WAIST = "Magister's Belt::world drop (BoE, can be on the AH)", INVTYPE_LEGS = "Magister's Leggings::Stratholme - Service Entrance (Undead side) - Baron Rivendare", INVTYPE_FEET = "Magister's Boots::Stratholme - Main Gate (Live side) - Hearthsinger Forresten" }, key = "sorcerer", title = "Sorcerer's Regalia (Tier 0.5)", level = 58,
    note = "Gold for the whole chain: about 220g (20g + 40g + 40g Fel Elemental Rod + 120g Hallowed Brazier), not counting materials you buy. The mage set is the same for Fire, Frost and Arcane. Once you finish the chain the quest giver also sells the pieces for gold.",
    again = { buy = true, text = "Deliana in Ironforge (Alliance) or Mokvar in Orgrimmar (Horde) sells the Sorcerer's pieces for gold once you finish the whole chain." },
    againItem = { [22149] = { text = "No other way found: Falrin's Vendetta is a one-time quest." } },
    steps = {
      { n = "An Earnest Proposition", a = ids({ 8905, 8912 }), h = ids({ 8913, 8920 }, 97411, 84147), pick = QG,
        todo = { Alliance = "Bring your Magister's Bindings, 15 Winterspring blood samples and 20g.", Horde = "Bring your Magister's Bindings, 15 Silithus venom samples and 20g." },
        gives = { 226929 } },
      { n = "A Supernatural Device", a = { 8922 }, h = { 8923 }, pick = QG, todo = "Take the sealed container to Mux Manascrambler in Tanaris." },
      { n = "The Ectoplasmic Distiller", ids = { 8921 }, pick = MUX, todo = "1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash, plus 40g." },
      { n = "Hunting for Ectoplasm", ids = { 8924 }, pick = MUX, todo = "12 Scorched (Silithus), 12 Frozen (Winterspring), 12 Stable (Eastern Plaguelands) ectoplasm." },
      { n = "A Portable Power Source", ids = { 8925 }, pick = MUX, todo = "Kill Magma Lord Bokk in Burning Steppes and loot the Magma Core." },
      { n = "A Shifty Merchant", ids = { 8928 }, pick = MUX, todo = "Buy the Fel Elemental Rod from Vi'el in Winterspring (58.9, 78.4), 40g." },
      { n = "Return to the quest giver", a = { 8977 }, h = { 8978 }, pick = MUX, todo = "Bring the Extra-Dimensional Ghost Revealer back to Deliana / Mokvar." },
      { n = "Just Compensation", a = ids({ 8926, 8926 }, { 8931, 8937 }, { 84163, 84170 }, 97448), h = ids(8927, { 8938, 8944 }, { 84171, 84178 }, 97412), pick = QG,
        todo = "Bring your Magister's Belt and Magister's Gloves.", gives = { 226930, 226934 } },
      { n = "In Search of Anthion", a = { 8929 }, h = { 8930 }, pick = QG, todo = "Use the Ghost Revealer at the Stratholme main gate and talk to Anthion." },
      { n = "Dead Man's Plea", ids = { 8945 }, pick = ANTHION, todo = "Stratholme: reach Baron Rivendare within 45 minutes and talk to Ysida Harmon." },
      { n = "Proof of Life", ids = { 8946 }, pick = { text = "Ysida Harmon inside Stratholme" }, todo = "Take Ysida's Locket to Anthion Harmon." },
      { n = "Anthion's Strange Request", ids = { 8947 }, pick = ANTHION, todo = "3 Dark Iron Bar, 20 Enchanted Leather, 3 Mooncloth, 4 Cured Rugged Hide." },
      { n = "Anthion's Old Friend", ids = { 8948 }, pick = ANTHION, todo = "Take the incomplete banner to Falrin Treeshaper in Dire Maul." },
      { n = "Falrin's Vendetta", ids = { 8949 }, pick = FALRIN, todo = "Collect 25 Ogre Warbeads (Dire Maul or Blackrock Spire). Take Beads of Ogre Mojo (the caster reward).", gives = { 22149 } },
      { n = "The Instigator's Enchantment", ids = { 8950 }, pick = FALRIN, todo = "Jeering Spectre's Essence (Dire Maul), 4 Dark Rune (Scholomance), 8 Large Brilliant Shard." },
      { n = "The Challenge", ids = { 9015 }, pick = ANTHION, todo = "Blackrock Depths: use the Banner of Provocation in the Ring of Law and beat Theldren." },
      { n = "Anthion's Parting Words", ids = ids({ 8951, 8959 }, { 9016, 9022 }, { 84179, 84194 }, 97413, 97449), pick = ANTHION,
        todo = "Bring Magister's Boots, Leggings and Mantle to Deliana / Mokvar.", gives = { 226931, 226933, 226936 } },
      { n = "Bodley's Unfortunate Fate", ids = { 8960, 9032 }, pick = QG, todo = "Find Bodley in Burning Steppes with the Ghost Revealer." },
      { n = "Three Kings of Flame", ids = { 8961 }, pick = BODLEY, todo = "Incendicite of Incendius (Lord Incendius, BRD), Ember of Emberseer (Pyroguard Emberseer, UBRS), Ash of Asharell (summon Executor Asharell at the Forgotten Brazier, southeast Burning Steppes about 74, 66), plus a Hallowed Brazier (about 120g, needs Honored with the Argent Dawn: Miranda Breechlock in Eastern Plaguelands, Hasana in Tirisfal Glades for Horde)." },
      { n = "Components of Importance", ids = ids({ 8962, 8965 }), pick = BODLEY, todo = "Bring ONE component to Bodley. For a Mage the guides list: Druidical Remains (Hive'Regal, Silithus) summons Mor Grayhoof in Lower Blackrock Spire; Brilliant Sword of Zealotry (Scarlet Praetorians at Tyr's Hand) summons Jarien and Sothos in Stratholme (Live side). Guides disagree on whether this is fixed per class or random, so read Bodley's quest text; you may get a different relic. Items: Druidical Remains, Starbreeze Village Relic, Brilliant Sword of Zealotry, Soul Ashes of the Banished." },
      { n = "Left Piece of Lord Valthalak's Amulet", ids = ids({ 8966, 8969 }), pick = BODLEY, todo = "Use the Brazier of Beckoning with the component from the last step to summon its boss, kill it and loot the Left Piece of Lord Valthalak's Amulet (first kill = left piece)." },
      { n = "I See Alcaz Island In Your Future...", ids = { 8970 }, pick = BODLEY, todo = "Collect 20 Bloodkelp on Alcaz Island, Dustwallow Marsh (pick the Bloodkelp Elixir of your choice)." },
      { n = "More Components of Importance", ids = ids({ 8985, 8988 }), pick = BODLEY, todo = "Bring the second component (see Components of Importance above for your class's pair) and pick the Bloodkelp Elixir reward." },
      { n = "Right Piece of Lord Valthalak's Amulet", ids = ids({ 8989, 8992 }), pick = BODLEY, todo = "Use the Brazier of Beckoning with the second component to summon its boss (see above for your class) and loot the Right Piece (second kill = right piece)." },
      { n = "Final Preparations", ids = { 8994 }, pick = BODLEY, todo = "40 Blackrock Bracers (quest drops from orcs in LBRS/UBRS) and 1 Flask of Supreme Power. Reward: the Brazier of Beckoning used for Lord Valthalak." },
      { n = "Mea Culpa, Lord Valthalak", ids = { 8995 }, pick = BODLEY, todo = "Upper Blackrock Spire: summon and defeat Lord Valthalak." },
      { n = "Return to Bodley", ids = { 8996 }, pick = { text = "Lord Valthalak's encounter in Upper Blackrock Spire" }, todo = "Go back to Bodley in Burning Steppes; he gives the Brazier of Invocation (22057)." },
      { n = "Back to the Beginning", a = { 8997 }, h = { 8998 }, pick = BODLEY, todo = "Return to Deliana / Mokvar." },
      { n = "Saving the Best for Last", ids = ids({ 8999, 9014 }, { 84195, 84210 }, 97414, 97450), pick = QG,
        todo = "Bring your Magister's Crown and Magister's Robes.", gives = { 226935, 226932 } },
    },
  },
  {
    key = "kirtonos", title = "Kirtonos the Herald (Spectral Essence, Mirah's Song)", level = 55,
    note = "The last quest gives Spectral Essence plus a choice: take Mirah's Song (the caster choice). Keep the Essence, the Ras Frostwhisper chain needs it.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Doctor Theolen Krastinov, the Butcher", ids = { 5382 }, pick = { text = "Eva Sarkhoff in Caer Darrow, Western Plaguelands (70.2, 73.8)", zone = "Western Plaguelands", x = 70.2, y = 73.8, npc = "Eva Sarkhoff" }, todo = "Scholomance: kill Doctor Theolen Krastinov, then lay the Sarkhoffs' remains to rest." },
      { n = "Krastinov's Bag of Horrors", ids = { 5515 }, pick = { text = "Eva Sarkhoff in Caer Darrow, Western Plaguelands (70.2, 73.8)", zone = "Western Plaguelands", x = 70.2, y = 73.8, npc = "Eva Sarkhoff" }, todo = "Scholomance: defeat Jandice Barov, bring Krastinov's Bag of Horrors back to Eva." },
      { n = "Kirtonos the Herald", ids = { 5384 }, pick = { text = "Eva Sarkhoff in Caer Darrow, Western Plaguelands (70.2, 73.8)", zone = "Western Plaguelands", x = 70.2, y = 73.8, npc = "Eva Sarkhoff" }, todo = "Scholomance: pour the Blood of Innocents on the brazier on the porch, kill Kirtonos, return to Eva.", gives = { 13544, 15806, 15805 } },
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
    key = "lich_ras", title = "The Lich, Ras Frostwhisper (Crown of Caer Darrow)", level = 57,
    note = "Last quest of the Caer Darrow line that starts with Magistrate Marduke. Keep the Spectral Essence from the Kirtonos quest, you need it for this line. Choose Crown of Caer Darrow.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Lich, Ras Frostwhisper", ids = { 5466 }, pick = { text = "Magistrate Marduke in Caer Darrow, Western Plaguelands" }, todo = "Scholomance: use the keepsake on Ras Frostwhisper, kill him and return.", gives = { 13986 } },
    },
  },
  {
    key = "morphaz", title = "Destroy Morphaz (mage class quest)", level = 50,
    note = "Mage class quest line. It starts at a mage trainer and leads to Archmage Xylem in Azshara. You pick ONE reward.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Destroy Morphaz", ids = { 8253 }, pick = { text = "Archmage Xylem in Azshara" }, todo = "Sunken Temple: kill Morphaz, take the Arcane Shard back to Xylem.", gives = { 20037, 20036 } },
    },
  },
  {
    key = "cookbook", title = "The Arcanist's Cookbook (Royal Seal of Eldre'Thalas)", level = 54,
    note = "The book is a drop in Dire Maul. Hand it in to the librarians there.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Arcanist's Cookbook", ids = { 7500 }, pick = { text = "The Arcanist's Cookbook drops inside Dire Maul" }, todo = "Return the book to Lorekeeper Kildrath in the Dire Maul library.", gives = { 18468 } },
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
    key = "literacy", title = "A Lesson in Literacy (Personal Spellbook)", faction = "Horde", level = 45,
    note = "Guides place the Horde quest giver in the Undercity Magic Quarter.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "A Lesson in Literacy", ids = { 82084 }, pick = { text = "Owen Thadd in the Undercity Magic Quarter (74, 33)" }, todo = "Bring the Pristine Owlbeast Quill (Hinterlands), Zukk'ash Resin (Feralas) and Farraki Papyrus (Zul'Farrak).", gives = { 221344 } },
    },
  },
  {
    key = "korrak_h", title = "The Legend of Korrak (Wand of Biting Cold)", faction = "Horde", level = 51,
    note = "Alterac Valley quest; pick the Wand of Biting Cold.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Legend of Korrak", ids = { 7181 }, pick = { text = "Warmaster Laggrond in the Alterac Mountains" }, todo = "Alterac Valley: kill Korrak the Bloodrager and return.", gives = { 19108 } },
    },
  },
  {
    key = "revantusk_h", title = "Job Opening: Guard Captain of Revantusk Village (Jewel of the Guard Captain)", faction = "Horde", level = 46,
    note = "Hinterlands quest for Horde (Wowhead: Horde side, requires level 46). You pick ONE reward: Jewel of the Guard Captain (caster trinket) or the Rune of the Guard Captain. Wowhead and Mobalytics list the Jewel; MetaForge lists only the Rune.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Job Opening: Guard Captain of Revantusk Village", ids = { 7862 }, pick = { text = "Call to Arms! at Revantusk Village, The Hinterlands" }, todo = "Kill 20 Vilebranch Berserkers, 20 Shadow Hunters, 20 Blood Drinkers and 20 Soul Eaters, then turn in to Primal Torntusk at Revantusk Village. Choose the Jewel of the Guard Captain.", gives = { 270225 } },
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
