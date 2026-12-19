-- WarriorHelperQuestData.lua : quest chains that reward items in the BiS dropdowns.
-- A chain only shows if one of its reward items is in WarriorHelperData.lua.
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

WarriorHelperQuests = {
  {
    turnin = { INVTYPE_HEAD = "Helm of Valor::Scholomance - Darkmaster Gandling", INVTYPE_SHOULDER = "Spaulders of Valor::Upper Blackrock Spire - Warchief Rend Blackhand", INVTYPE_CHEST = "Breastplate of Valor::Upper Blackrock Spire - General Drakkisath", INVTYPE_ROBE = "Breastplate of Valor::Upper Blackrock Spire - General Drakkisath", INVTYPE_WRIST = "Bracers of Valor::Lower Blackrock Spire - trash (BoE)", INVTYPE_HAND = "Gauntlets of Valor::Stratholme - Service Entrance (Undead side) - Ramstein the Gorger (BoE)", INVTYPE_WAIST = "Belt of Valor::Blackrock Spire / Stratholme trash (BoE)", INVTYPE_LEGS = "Legplates of Valor::Stratholme - Service Entrance (Undead side) - Baron Rivendare", INVTYPE_FEET = "Boots of Valor::Scholomance - Kirtonos the Herald" },
    key = "heroism", title = "Battlegear of Heroism (Tier 0.5)", level = 58,
    note = "Gold for the whole chain: about 220g (20g + 40g + 40g Fel Elemental Rod + 120g Hallowed Brazier), not counting materials you buy. At every hand-in you choose a version: Arms/Fury (Bracers, Belt, Battleboots... of Heroism) or Protection (Wristguards, Waistguard, Sabatons... of Heroism). Once you finish the chain the quest giver also sells the pieces for gold.",
    again = { buy = true, text = "Deliana in Ironforge (Alliance) or Mokvar in Orgrimmar (Horde) sells the Heroism pieces for gold once you finish the whole chain." },
    againItem = { [22150] = { text = "No other way found: Falrin's Vendetta is a one-time quest." } },
    steps = {
      { n = "An Earnest Proposition", a = ids({ 8905, 8912 }), h = ids({ 8913, 8920 }, 97411), pick = QG,
        todo = { Alliance = "Bring your Bracers of Valor, 15 Winterspring blood samples and 20g.", Horde = "Bring your Bracers of Valor, 15 Silithus venom samples and 20g." },
        gives = { 226863, 226865 } },
      { n = "A Supernatural Device", a = { 8922 }, h = { 8923 }, pick = QG, todo = "Take the sealed container to Mux Manascrambler in Tanaris." },
      { n = "The Ectoplasmic Distiller", ids = { 8921 }, pick = MUX, todo = "1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash, plus 40g." },
      { n = "Hunting for Ectoplasm", ids = { 8924 }, pick = MUX, todo = "12 Scorched (Silithus), 12 Frozen (Winterspring), 12 Stable (Eastern Plaguelands) ectoplasm." },
      { n = "A Portable Power Source", ids = { 8925 }, pick = MUX, todo = "Kill Magma Lord Bokk in Burning Steppes and loot the Magma Core." },
      { n = "A Shifty Merchant", ids = { 8928 }, pick = MUX, todo = "Buy the Fel Elemental Rod from Vi'el in Winterspring (58.9, 78.4), 40g." },
      { n = "Return to the quest giver", a = { 8977 }, h = { 8978 }, pick = MUX, todo = "Bring the Extra-Dimensional Ghost Revealer back to Deliana / Mokvar." },
      { n = "Just Compensation", a = ids({ 8926, 8926 }, { 8931, 8937 }, { 84163, 84170 }, 97448), h = ids(8927, { 8938, 8944 }, { 84171, 84178 }, 97412), pick = QG,
        todo = "Bring your Belt of Valor and Gauntlets of Valor.", gives = { 226864, 226861, 226866, 226870 } },
      { n = "In Search of Anthion", a = { 8929 }, h = { 8930 }, pick = QG, todo = "Use the Ghost Revealer at the Stratholme main gate and talk to Anthion." },
      { n = "Dead Man's Plea", ids = { 8945 }, pick = ANTHION, todo = "Stratholme: reach Baron Rivendare within 45 minutes and talk to Ysida Harmon." },
      { n = "Proof of Life", ids = { 8946 }, pick = { text = "Ysida Harmon inside Stratholme" }, todo = "Take Ysida's Locket to Anthion Harmon." },
      { n = "Anthion's Strange Request", ids = { 8947 }, pick = ANTHION, todo = "3 Dark Iron Bar, 20 Enchanted Leather, 3 Mooncloth, 4 Cured Rugged Hide." },
      { n = "Anthion's Old Friend", ids = { 8948 }, pick = ANTHION, todo = "Take the incomplete banner to Falrin Treeshaper in Dire Maul." },
      { n = "Falrin's Vendetta", ids = { 8949 }, pick = FALRIN, todo = "Collect 25 Ogre Warbeads (Dire Maul or Blackrock Spire). Take Beads of Ogre Might (the melee reward).", gives = { 22150 } },
      { n = "The Instigator's Enchantment", ids = { 8950 }, pick = FALRIN, todo = "Jeering Spectre's Essence (Dire Maul), 4 Dark Rune (Scholomance), 8 Large Brilliant Shard." },
      { n = "The Challenge", ids = { 9015 }, pick = ANTHION, todo = "Blackrock Depths: use the Banner of Provocation in the Ring of Law and beat Theldren." },
      { n = "Anthion's Parting Words", ids = ids({ 8951, 8959 }, { 9016, 9022 }, { 84179, 84194 }, 97413, 97449), pick = ANTHION,
        todo = "Bring Boots of Valor, Legplates of Valor and Spaulders of Valor to Deliana / Mokvar.", gives = { 226857, 226859, 226858, 226871, 226868, 226867 } },
      { n = "Bodley's Unfortunate Fate", ids = { 8960, 9032 }, pick = QG, todo = "Find Bodley in Burning Steppes with the Ghost Revealer." },
      { n = "Three Kings of Flame", ids = { 8961 }, pick = BODLEY, todo = "Embers from Incendius (BRD), Pyroguard Emberseer and the third flame, plus a Hallowed Brazier (120g from an Argent Dawn quartermaster, needs Honored)." },
      { n = "Components of Importance", ids = ids({ 8962, 8965 }), pick = BODLEY, todo = "Get Soul Ashes of the Banished from the ghosts on Purgation Isle (Hillsbrad)." },
      { n = "Left Piece of Lord Valthalak's Amulet", ids = ids({ 8966, 8969 }), pick = BODLEY, todo = "Scholomance: summon Kormok with the Brazier of Beckoning and loot the Left Piece." },
      { n = "I See Alcaz Island In Your Future...", ids = { 8970 }, pick = BODLEY, todo = "Follow the quest log to Alcaz Island business." },
      { n = "More Components of Importance", ids = ids({ 8985, 8988 }), pick = BODLEY, todo = "Gather the next set of components in the quest log." },
      { n = "Right Piece of Lord Valthalak's Amulet", ids = ids({ 8989, 8992 }), pick = BODLEY, todo = "Lower Blackrock Spire: summon Mor Grayhoof and loot the Right Piece." },
      { n = "Final Preparations", ids = { 8994 }, pick = BODLEY, todo = "40 Blackrock Bracers and a Flask of Supreme Power." },
      { n = "Mea Culpa, Lord Valthalak", ids = { 8995 }, pick = BODLEY, todo = "Upper Blackrock Spire: summon and defeat Lord Valthalak." },
      { n = "Return to Bodley", ids = { 8996 }, pick = { text = "Lord Valthalak's encounter in Upper Blackrock Spire" }, todo = "Go back to Bodley in Burning Steppes." },
      { n = "Back to the Beginning", a = { 8997 }, h = { 8998 }, pick = BODLEY, todo = "Return to Deliana / Mokvar." },
      { n = "Saving the Best for Last", ids = ids({ 8999, 9014 }, { 84195, 84210 }, 97414, 97450), pick = QG,
        todo = "Bring your Helm of Valor and Breastplate of Valor.", gives = { 226860, 226862, 226869, 226872 } },
    },
  },
}
