if select(2, UnitClass("player")) ~= "DRUID" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- DruidHelperQuestData.lua : quest chains that reward items in the BiS dropdowns.
-- A chain only shows if one of its reward items is in DruidHelperData.lua.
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

DruidHelperQuests = {
  {
    turnin = { INVTYPE_HEAD = "Wildheart Cowl::Scholomance - Darkmaster Gandling", INVTYPE_SHOULDER = "Wildheart Spaulders::Lower Blackrock Spire - Gizrul the Slavener", INVTYPE_CHEST = "Wildheart Vest::Upper Blackrock Spire - General Drakkisath", INVTYPE_ROBE = "Wildheart Vest::Upper Blackrock Spire - General Drakkisath", INVTYPE_WRIST = "Wildheart Bracers::BoE (world / dungeon drop)", INVTYPE_HAND = "Wildheart Gloves::Stratholme - Main Gate (Live side) - The Unforgiven (BoE)", INVTYPE_WAIST = "Wildheart Belt::BoE (world / dungeon drop)", INVTYPE_LEGS = "Wildheart Kilt::Stratholme - Service Entrance (Undead side) - Baron Rivendare", INVTYPE_FEET = "Wildheart Boots::Lower Blackrock Spire - Mother Smolderweb" }, key = "feralheart", title = "Feralheart Raiment (Tier 0.5)", level = 58,
    note = "Gold for the whole chain: about 220g (20g + 40g + 40g Fel Elemental Rod + 120g Hallowed Brazier), not counting materials you buy. Balance = take the Balance version (Wraps, Sash, Hands, Galoshes, Kilt, Spaulders, Cowl, Vest). Feral DPS = Bands, Girdle, Fists, Walkers, Trousers, Epaulets, Cap, Tunic. Restoration = Bindings, Cord, Gauntlets, Sandals, Pants, Mantle, Headdress, Embrace. A Feral tank version also exists (Wristguards, Waistguard, Grips, Treads, Legguards, Pauldrons, Faceguard, Armor). After you finish the chain the quest giver also sells the other versions.",
    again = { buy = true, text = "Deliana in Ironforge (Alliance) or Mokvar in Orgrimmar (Horde) sells Feralheart pieces for gold once you finish the whole chain." },
    againItem = { [22150] = { text = "No other way found: Falrin's Vendetta is a one-time quest." }, [22149] = { text = "No other way found: Falrin's Vendetta is a one-time quest." } },
    steps = {
      { n = "An Earnest Proposition", a = ids({ 8905, 8912 }), h = ids({ 8913, 8920 }, 97411), pick = QG,
        todo = { Alliance = "Bring your Wildheart Bracers, 15 Winterspring blood samples and 20g.", Horde = "Bring your Wildheart Bracers, 15 Silithus venom samples and 20g." },
        gives = { 226775, 226788, 226782 } },
      { n = "A Supernatural Device", a = { 8922 }, h = { 8923 }, pick = QG, todo = "Take the sealed container to Mux Manascrambler in Tanaris." },
      { n = "The Ectoplasmic Distiller", ids = { 8921 }, pick = MUX, todo = "1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash, plus 40g." },
      { n = "Hunting for Ectoplasm", ids = { 8924 }, pick = MUX, todo = "12 Scorched (Silithus), 12 Frozen (Winterspring), 12 Stable (Eastern Plaguelands) ectoplasm." },
      { n = "A Portable Power Source", ids = { 8925 }, pick = MUX, todo = "Kill Magma Lord Bokk in Burning Steppes and loot the Magma Core." },
      { n = "A Shifty Merchant", ids = { 8928 }, pick = MUX, todo = "Buy the Fel Elemental Rod from Vi'el in Winterspring (58.9, 78.4), 40g." },
      { n = "Return to the quest giver", a = { 8977 }, h = { 8978 }, pick = MUX, todo = "Bring the Extra-Dimensional Ghost Revealer back to Deliana / Mokvar." },
      { n = "Just Compensation", a = ids({ 8926, 8926 }, { 8931, 8937 }, { 84163, 84170 }, 97448), h = ids(8927, { 8938, 8944 }, { 84171, 84178 }, 97412), pick = QG,
        todo = "Bring your Wildheart Belt and Wildheart Gloves.", gives = { 226772, 226777, 226789, 226793, 226780, 226784 } },
      { n = "In Search of Anthion", a = { 8929 }, h = { 8930 }, pick = QG, todo = "Use the Ghost Revealer at the Stratholme main gate and talk to Anthion." },
      { n = "Dead Man's Plea", ids = { 8945 }, pick = ANTHION, todo = "Stratholme: reach Baron Rivendare within 45 minutes and talk to Ysida Harmon." },
      { n = "Proof of Life", ids = { 8946 }, pick = { text = "Ysida Harmon inside Stratholme" }, todo = "Take Ysida's Locket to Anthion Harmon." },
      { n = "Anthion's Strange Request", ids = { 8947 }, pick = ANTHION, todo = "3 Dark Iron Bar, 20 Enchanted Leather, 3 Mooncloth, 4 Cured Rugged Hide." },
      { n = "Anthion's Old Friend", ids = { 8948 }, pick = ANTHION, todo = "Take the incomplete banner to Falrin Treeshaper in Dire Maul." },
      { n = "Falrin's Vendetta", ids = { 8949 }, pick = FALRIN, todo = "Collect 25 Ogre Warbeads (Dire Maul or Blackrock Spire). You get ONE reward: Beads of Ogre Might (Feral list) or Beads of Ogre Mojo (Balance and Restoration lists).", gives = { 22150, 22149 } },
      { n = "The Instigator's Enchantment", ids = { 8950 }, pick = FALRIN, todo = "Jeering Spectre's Essence (Dire Maul), 4 Dark Rune (Scholomance), 8 Large Brilliant Shard." },
      { n = "The Challenge", ids = { 9015 }, pick = ANTHION, todo = "Blackrock Depths: use the Banner of Provocation in the Ring of Law and beat Theldren." },
      { n = "Anthion's Parting Words", ids = ids({ 8951, 8959 }, { 9016, 9022 }, { 84179, 84194 }, 97413, 97449), pick = ANTHION,
        todo = "Bring your Wildheart Boots, Kilt and Spaulders to Deliana / Mokvar.", gives = { 226774, 22111, 22112, 226778, 226779, 226794, 226791, 226790, 226781, 226787, 226785 } },
      { n = "Bodley's Unfortunate Fate", ids = { 8960, 9032 }, pick = QG, todo = "Find Bodley in Burning Steppes with the Ghost Revealer." },
      { n = "Three Kings of Flame", ids = { 8961 }, pick = BODLEY, todo = "Embers from Incendius (BRD), Pyroguard Emberseer and the third flame, plus a Hallowed Brazier (120g from an Argent Dawn quartermaster, needs Honored)." },
      { n = "Components of Importance", ids = ids({ 8962, 8965 }), pick = BODLEY, todo = "Get the Starbreeze Village Relic from the Frostmaul Giants at Frostwhisper Gorge, Winterspring." },
      { n = "Left Piece of Lord Valthalak's Amulet", ids = ids({ 8966, 8969 }), pick = BODLEY, todo = "Dire Maul East: summon Isalien in Alzzin the Wildshaper's room with the Brazier of Beckoning and loot the Left Piece." },
      { n = "I See Alcaz Island In Your Future...", ids = { 8970 }, pick = BODLEY, todo = "Follow the quest log to Alcaz Island business." },
      { n = "More Components of Importance", ids = ids({ 8985, 8988 }), pick = BODLEY, todo = "Get the Druidical Remains from the elite silithids at Hive'Regal, Silithus." },
      { n = "Right Piece of Lord Valthalak's Amulet", ids = ids({ 8989, 8992 }), pick = BODLEY, todo = "Lower Blackrock Spire: summon Mor Grayhoof in War Master Voone's room and loot the Right Piece." },
      { n = "Final Preparations", ids = { 8994 }, pick = BODLEY, todo = "40 Blackrock Bracers and a Flask of Supreme Power." },
      { n = "Mea Culpa, Lord Valthalak", ids = { 8995 }, pick = BODLEY, todo = "Upper Blackrock Spire: summon and defeat Lord Valthalak." },
      { n = "Return to Bodley", ids = { 8996 }, pick = { text = "Lord Valthalak's encounter in Upper Blackrock Spire" }, todo = "Go back to Bodley in Burning Steppes." },
      { n = "Back to the Beginning", a = { 8997 }, h = { 8998 }, pick = BODLEY, todo = "Return to Deliana / Mokvar." },
      { n = "Saving the Best for Last", ids = ids({ 8999, 9014 }, { 84195, 84210 }, 97414, 97450), pick = QG,
        todo = "Bring your Wildheart Cowl and Wildheart Vest.", gives = { 22109, 22113, 226773, 226776, 226792, 226795, 226786, 226783 } },
    },
  },
  {
    key = "horn", title = "Horn of Ve'han", level = 54,
    note = "At the end pick the Horn (it is 1 of 5 rewards). Steps in the middle of the chain can be picked up and done together.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Dying God", ids = { 96321 }, pick = hy("Velician", 36.7, 78.2), todo = "Take the staff to the Curious Crow (48.3, 85.7)." },
      { n = "An Oldstone But An Old Friend", ids = { 96131 }, pick = hy("Curious Crow", 48.3, 85.7), todo = "Go to Ketharas (73.3, 81.9)." },
      { n = "Aid from Moonglade", ids = { 92612 }, pick = hy("Ketharas", 73.3, 81.9), todo = "See Dendrite Starblaze in Moonglade (56.2, 30.6)." },
      { n = "The Ancient, Orokai", ids = { 96209 }, pick = { text = "Dendrite Starblaze in Moonglade (56.2, 30.6)", zone = "Moonglade", x = 56.2, y = 30.6, npc = "Dendrite Starblaze" }, todo = "Find Orokai (41.5, 43.6)." },
      { n = "Stolen Power", ids = { 95006 }, pick = { text = "Orokai (41.5, 43.6)" }, todo = "Do the objective and return to Dendrite Starblaze." },
      { n = "The Pact", ids = { 93773 }, pick = { text = "Dendrite Starblaze in Moonglade (56.2, 30.6)", zone = "Moonglade", x = 56.2, y = 30.6, npc = "Dendrite Starblaze" }, todo = "Return to Ketharas." },
      { n = "The Capricious Corvid", ids = { 96930 }, par = 1, pick = hy("Ketharas", 73.3, 81.9), todo = "Return to the Curious Crow. Pick up Taking to New Heights too." },
      { n = "Heading Up the Mountain", ids = { 96931 }, par = 1, pick = hy("Curious Crow", 48.3, 85.7), todo = "Touch the Crow Effigy (about 41.1, 45.2) to call Jereman." },
      { n = "A Clever Creature", ids = { 96964 }, par = 1, pick = hy("Jereman", 41.3, 45.3), todo = "Go to Renalard (60.0, 49.4)." },
      { n = "Ashes of the Legion Ascent", ids = { 92335 }, par = 1, pick = hy("Renalard", 60.0, 49.4), todo = "Collect ashes (about 49.4, 34.5) and hand in to Ketharas." },
      { n = "The Balance of Life and Death", ids = { 96939 }, par = 1, pick = hy("Jereman", 41.3, 45.3), todo = "Go to Marrosis (27.1, 50.0)." },
      { n = "Stolen Life", ids = { 92317 }, par = 1, pick = hy("Marrosis", 27.1, 50.0), todo = "Do the objective near 24.6, 53.9 and hand in to Ketharas." },
      { n = "Violent Venison", ids = { 96978 }, par = 1, opt = true, pick = hy("Jereman", 41.3, 45.3), todo = "Only needed if Prey and Predator is not offered yet." },
      { n = "Prey and Predator", ids = { 93617 }, par = 1, pick = hy("Kala'th", 28.7, 43.0), todo = "Kill 6 stags (about 35.2, 41.8)." },
      { n = "Taking to New Heights", ids = { 92171 }, par = 1, pick = hy("Ketharas", 73.3, 81.9), todo = "See Skylord Omnuron (54.3, 64.0)." },
      { n = "A Bit of the Sky", ids = { 92500 }, par = 1, pick = hy("Skylord Omnuron", 54.3, 64.0), todo = "Harpy nests (about 47.8, 59.5), then Ketharas." },
      { n = "The Staff of the Mountain", ids = { 90647 }, par = 1, pick = hy("Ketharas", 73.3, 81.9), todo = "See Tiala Whitemane (68.8, 50.6)." },
      { n = "Paying Back the Pact", ids = { 92169 }, pick = hy("Tiala Whitemane", 68.8, 50.6), todo = "Do the quest log objective for Tiala." },
      { n = "Ve'han's Fall", ids = { 92833 }, pick = hy("Tiala Whitemane", 68.8, 50.6), todo = "Kill Ve'han Talongrasp at the Nordrassil Lodge." },
      { n = "Work Well Done", ids = { 93848 }, pick = hy("Tiala Whitemane", 68.8, 50.6), todo = "Hand in to Ketharas and choose Horn of Ve'han.", gives = { 275736, 275740 } },
    },
  },
  {
    key = "fordring", title = "In Dreams (Mark of Fordring)", level = 52,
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
      { n = "In Dreams", ids = { 5944 }, pick = { text = "Myranda in Western Plaguelands" }, todo = "See Highlord Taelan Fordring in Hearthglen, escort him, then turn in to Tirion.", gives = { 15411, 16058, 15421 } },
    },
  },
  {
    key = "chromatic", title = "Breastplate of the Chromatic Flight", level = 57,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Matron Protectorate", ids = { 5160 }, pick = { text = "Awbee, inside Upper Blackrock Spire" }, todo = "Take Awbee's scale to Haleh in Winterspring (54.6, 51.2)." },
      { n = "Wrath of the Blue Flight", ids = { 5161 }, pick = { text = "Haleh in Winterspring (54.6, 51.2)", zone = "Winterspring", x = 54.6, y = 51.2, npc = "Haleh" }, todo = "Talk with Haleh." },
      { n = "Wrath of the Blue Flight (part 2)", ids = { 5162 }, pick = { text = "Haleh in Winterspring (54.6, 51.2)", zone = "Winterspring", x = 54.6, y = 51.2, npc = "Haleh" }, todo = "Speak with Jeziba in Andorhal (39.4, 66.8)." },
      { n = "Catalogue of the Wayward", ids = { 5164 }, pick = { text = "Jeziba in Andorhal, Western Plaguelands (39.4, 66.8)", zone = "Western Plaguelands", x = 39.4, y = 66.8, npc = "Jeziba" }, todo = "Read the Catalogue of the Wayward beside him." },
      { n = "Breastplate of the Chromatic Flight", ids = { 5166 }, pick = { text = "Catalogue of the Wayward, Andorhal (39.4, 66.6)", zone = "Western Plaguelands", x = 39.4, y = 66.6, npc = "Catalogue of the Wayward" },
        todo = "Bring Jeziba 1 Chromatic Carapace (Gyth, UBRS), 10 Brilliant Chromatic Scale, 10 Blood of Heroes, 10 Frayed Abomination Stitching.", gives = { 12895 } },
    },
  },
  {
    key = "onyxia_h", title = "Head of Onyxia", faction = "Horde", level = 60,
    note = "Choose ONE reward: Pendant or Signet (or the Talisman). You need Onyxia attunement (Drakefire Amulet) to get into the raid.",
    again = { text = "No other way found: the Head of Onyxia reward is a one-time choice." },
    steps = {
      { n = "Victory for the Horde", ids = { 7490 }, pick = { text = "Right-click the Head of Onyxia after killing her" }, todo = "Take the head to Thrall in Orgrimmar." },
      { n = "For All To See", ids = { 7491 }, pick = { text = "Thrall in Orgrimmar" }, todo = "See Overlord Runthak at the Orgrimmar gate and choose your reward.", gives = { 18404, 18403 } },
    },
  },
  {
    key = "onyxia_a", title = "Head of Onyxia", faction = "Alliance", level = 60,
    note = "Choose ONE reward: Pendant or Signet (or the Talisman). You need Onyxia attunement (Drakefire Amulet) to get into the raid.",
    again = { text = "No other way found: the Head of Onyxia reward is a one-time choice." },
    steps = {
      { n = "Victory for the Alliance", ids = { 7495 }, pick = { text = "Right-click the Head of Onyxia after killing her" }, todo = "Take the head to Highlord Bolvar Fordragon in Stormwind." },
      { n = "Celebrating Good Times", ids = { 7496 }, pick = { text = "Highlord Bolvar Fordragon in Stormwind Keep" }, todo = "See Major Mattingly in the Valley of Heroes and choose your reward.", gives = { 18404, 18403 } },
    },
  },
  {
    key = "breadth_h", title = "Blackhand's Breadth (For The Horde!)", faction = "Horde", level = 55,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Warlord's Command", ids = { 4903 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "LBRS: kill Omokk, Voone and Wyrmthalak and get the Important Blackrock Documents.", gives = { 13958 } },
      { n = "Eitrigg's Wisdom", ids = { 4941 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "Speak with Eitrigg in Orgrimmar." },
      { n = "For The Horde!", ids = { 4974 }, pick = { text = "Thrall in Orgrimmar (31.7, 37.8)", zone = "Orgrimmar", x = 31.7, y = 37.8, npc = "Thrall" }, todo = "UBRS: kill Warchief Rend Blackhand, take his head to Thrall, choose Blackhand's Breadth.", gives = { 13965, 13968 } },
    },
  },
  {
    key = "breadth_a", title = "Blackhand's Breadth (General Drakkisath)", faction = "Alliance", level = 55,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "General Drakkisath's Command", ids = { 5089 }, pick = { text = "Item dropped by Overlord Wyrmthalak (LBRS)" }, todo = "Take it to Marshal Maxwell in Burning Steppes." },
      { n = "General Drakkisath's Demise", ids = { 5102 }, pick = { text = "Marshal Maxwell, Burning Steppes (84.7, 69.0)", zone = "Burning Steppes", x = 84.7, y = 69.0, npc = "Marshal Maxwell" }, todo = "UBRS: kill General Drakkisath, return, and choose Blackhand's Breadth.", gives = { 13965 } },
    },
  },
  {
    key = "gordok", title = "Gordok's Gauntlets", level = 56,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Unfinished Gordok Business", ids = { 7703 }, pick = { text = "Captain Kromcrush in Dire Maul North, during a tribute run (be the Gordok king or wear the Ogre Suit)" }, todo = "Get the Gauntlet of Gordok Might from Prince Tortheldrin (Dire Maul West), bring it to Kromcrush.", gives = { 18367 } },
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
    key = "dmf_amulet", title = "Darkmoon Faire: Amulet", level = 55, tickets = true,
    shortcut = "you can buy the ticket turn-in items (such as Rugged Armor Kits, Thorium Widgets or Dense Grinding Stones) on the Auction House.",
    again = { buy = true, text = "The turn-in is repeatable: hand in another 1200 Prize Tickets while the Darkmoon Faire is up." },
    steps = {
      { n = "1200 Tickets - Amulet of the Darkmoon", ids = { 7981 }, pick = { text = "Gelvas Grimegate at the Darkmoon Faire (Mulgore or Elwynn Forest)" }, todo = "Turn in 1200 Darkmoon Faire Prize Tickets.", gives = { 19491 } },
    },
  },
  {
    key = "library", title = "Greater Friend of the Library (Museum Keeper's Chain)", faction = "Horde",
    note = "Library books are handed in one at a time. The last quest gives a choice of 1 of 3 rewards: Museum Keeper's Chain, or Artifact Seeker's Pendant (on the Feral neck list).",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Friend of the Library", ids = { 78150 }, pick = { text = "Owen Thadd in Undercity (74.0, 33.0)", zone = "Undercity", x = 74.0, y = 33.0, npc = "Owen Thadd" }, todo = "Hand in library books found around the world (10 books)." },
      { n = "Greater Friend of the Library (20 books)", ids = { 79536 }, pick = { text = "Owen Thadd in Undercity (74.0, 33.0)", zone = "Undercity", x = 74.0, y = 33.0, npc = "Owen Thadd" }, todo = "Keep handing in library books (20 books, level 20)." },
      { n = "Greater Friend of the Library (25 books)", ids = { 82208 }, pick = { text = "Owen Thadd in Undercity (74.0, 33.0)", zone = "Undercity", x = 74.0, y = 33.0, npc = "Owen Thadd" }, todo = "Keep handing in library books (25 books, level 35)." },
      { n = "Greater Friend of the Library (35 books)", ids = { 84394 }, pick = { text = "Oran Snakewrithe in Undercity (73.4, 32.6)", zone = "Undercity", x = 73.4, y = 32.6, npc = "Oran Snakewrithe" }, todo = "Hand in library books (35 books) and choose your neck reward.", gives = { 281636, 277202 } },
    },
  },
  {
    key = "pariah", title = "The Pariah's Instructions (Mark of the Chosen)", level = 39,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Pariah's Instructions", ids = { 7067 }, pick = { text = "Centaur Pariah, patrolling southern Desolace (50.4, 86.6)", zone = "Desolace", x = 50.4, y = 86.6, npc = "Centaur Pariah" },
        todo = "Maraudon: kill the Nameless Prophet for the Amulet of Spirits, get the gems from the five first Khans, combine them into the Amulet of Union and return it.", gives = { 17774 } },
    },
  },
  {
    key = "kirtonos", title = "Kirtonos the Herald (Spectral Essence, Mirah's Song)", level = 55,
    note = "The last quest gives Spectral Essence plus a choice: take Mirah's Song for Prot. Keep the Essence, the Ras Frostwhisper chain needs it.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Doctor Theolen Krastinov, the Butcher", ids = { 5382 }, pick = { text = "Eva Sarkhoff in Caer Darrow, Western Plaguelands (70.2, 73.8)", zone = "Western Plaguelands", x = 70.2, y = 73.8, npc = "Eva Sarkhoff" }, todo = "Scholomance: kill Doctor Theolen Krastinov, then lay the Sarkhoffs' remains to rest." },
      { n = "Krastinov's Bag of Horrors", ids = { 5515 }, pick = { text = "Eva Sarkhoff in Caer Darrow, Western Plaguelands (70.2, 73.8)", zone = "Western Plaguelands", x = 70.2, y = 73.8, npc = "Eva Sarkhoff" }, todo = "Scholomance: defeat Jandice Barov, bring Krastinov's Bag of Horrors back to Eva." },
      { n = "Kirtonos the Herald", ids = { 5384 }, pick = { text = "Eva Sarkhoff in Caer Darrow, Western Plaguelands (70.2, 73.8)", zone = "Western Plaguelands", x = 70.2, y = 73.8, npc = "Eva Sarkhoff" }, todo = "Scholomance: pour the Blood of Innocents on the brazier on the porch, kill Kirtonos, return to Eva.", gives = { 13544, 15806, 15805 } },
    },
  },
  {
    key = "ras", title = "The Lich, Ras Frostwhisper (Strongguard, Warblade)", level = 57,
    note = "Needs Spectral Essence (Kirtonos chain) equipped to see Magistrate Marduke. The last quest gives Darrowshire Strongguard plus a choice: take the Warblade of Caer Darrow for Ret.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Human, Ras Frostwhisper", ids = { 5461 }, pick = { text = "Magistrate Marduke in Caer Darrow, Western Plaguelands (70.4, 74.0)", zone = "Western Plaguelands", x = 70.4, y = 74.0, npc = "Magistrate Marduke" }, todo = "Find the Keepsake of Remembrance in Stromgarde, Arathi Highlands, and bring it to Marduke." },
      { n = "The Dying, Ras Frostwhisper", ids = { 5462 }, pick = { text = "Magistrate Marduke in Caer Darrow, Western Plaguelands (70.4, 74.0)", zone = "Western Plaguelands", x = 70.4, y = 74.0, npc = "Magistrate Marduke" }, todo = "Go to Leonid Barthalomew in Eastern Plaguelands." },
      { n = "Menethil's Gift", ids = { 5463 }, pick = { text = "Leonid Barthalomew the Revered, Eastern Plaguelands (81.6, 57.8)", zone = "Eastern Plaguelands", x = 81.6, y = 57.8, npc = "Leonid Barthalomew the Revered" }, todo = "Stratholme: find Menethil's Gift." },
      { n = "Menethil's Gift (place the keepsake)", ids = { 5464 }, pick = { text = "Menethil's Gift inside Stratholme" }, todo = "Place the keepsake on Menethil's Gift, then return to Leonid." },
      { n = "Soulbound Keepsake", ids = { 5465 }, pick = { text = "Leonid Barthalomew the Revered, Eastern Plaguelands (81.6, 57.8)", zone = "Eastern Plaguelands", x = 81.6, y = 57.8, npc = "Leonid Barthalomew the Revered" }, todo = "Take the Soulbound Keepsake to Magistrate Marduke." },
      { n = "The Lich, Ras Frostwhisper", ids = { 5466 }, pick = { text = "Magistrate Marduke in Caer Darrow, Western Plaguelands (70.4, 74.0)", zone = "Western Plaguelands", x = 70.4, y = 74.0, npc = "Magistrate Marduke" }, todo = "Scholomance: use the Soulbound Keepsake on Ras Frostwhisper, kill him, bring the Human Head to Marduke.", gives = { 14002, 13982 } },
    },
  },
  {
    key = "andorhal_h", title = "Alas, Andorhal (Mark of Resolution)", faction = "Horde", level = 50,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Scarlet Diversions", ids = { 5096 }, pick = { text = "High Executor Derrington at the Bulwark, Tirisfal Glades (83, 69)", zone = "Tirisfal Glades", x = 83.0, y = 69.0, npc = "High Executor Derrington" }, todo = "Destroy the Scarlet command tent between Felstone Field and Dalson's Tears (Flame in a Bottle from the box at the Bulwark), plant the Scourge Banner. If not offered, do A Call to Arms: The Plaguelands! first." },
      { n = "All Along the Watchtowers", ids = { 5098 }, pick = { text = "High Executor Derrington at the Bulwark, Tirisfal Glades (83, 69)", zone = "Tirisfal Glades", x = 83.0, y = 69.0, npc = "High Executor Derrington" }, todo = "Mark the four Andorhal towers with the Beacon Torch, then return." },
      { n = "Alas, Andorhal", ids = { 105 }, pick = { text = "High Executor Derrington at the Bulwark, Tirisfal Glades (83, 69)", zone = "Tirisfal Glades", x = 83.0, y = 69.0, npc = "High Executor Derrington" }, todo = "Kill Araj the Summoner in Andorhal and bring Araj's Phylactery Shard back.", gives = { 17759 } },
    },
  },
  {
    key = "lethtendris_h", title = "Lethtendris's Web", faction = "Horde", level = 54,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Lethtendris's Web", ids = { 7489 }, pick = { text = "Talo Thornhoof at Camp Mojache, Feralas" }, todo = "Dire Maul East: take Lethtendris's Web back to Talo.", gives = { 18491, 270124 } },
    },
  },
  {
    key = "hexx", title = "WANTED: Vile Priestess Hexx (Deep Woodlands Cloak)", faction = "Horde", level = 46,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "WANTED: Vile Priestess Hexx and Her Minions", ids = { 7861 }, pick = { text = "Call to Arms! board at Revantusk Village, The Hinterlands" }, todo = "Kill Vile Priestess Hexx and 20 Vilebranch Aman'zasi Guards atop Jintha'alor, turn in to Primal Torntusk.", gives = { 19121 } },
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
    key = "taste_flame", title = "A Taste of Flame (Wyrmhide Spaulders)", level = 52,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "A Taste of Flame", ids = { 4024 }, pick = { text = "Cyrus Therepentous in Burning Steppes (follows his earlier quests)" }, todo = "Blackrock Depths: kill Bael'Gar, use the Altered Black Dragonflight Molt on his body and return the Encased Fiery Essence.", gives = { 12082 } },
    },
  },
  {
    key = "better_ingredient", title = "A Better Ingredient (druid class quest)", level = 50,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "A Better Ingredient", ids = { 9053 }, pick = { text = "Torwa Pathfinder in Un'Goro Crater" }, todo = "Get a Putrid Vine from the guardian at the bottom of the Sunken Temple and return to Torwa.", gives = { 22274 } },
    },
  },
  {
    key = "deadliest", title = "Deadliest Catch", faction = "Horde", level = 50,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Winter Frontier Fishery", ids = { 91610 }, pick = { text = "Kurll at Valormok in Azshara" }, todo = "Do the first fishery quest." },
      { n = "Deadliest Catch", ids = { 91611 }, pick = { text = "Kurll at Valormok in Azshara" }, todo = "Bring a Mammoth Shark Steak (group recommended). Pick ONE reward: Bad Hat (Resto) or Panic Hands (Feral).", gives = { 260212, 260211 } },
    },
  },
  {
    key = "dmf_beast", title = "Darkmoon Beast Deck (Blue Dragon)", level = 55,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Darkmoon Beast Deck", ids = { 7907 }, pick = { text = "Darkmoon Faire" }, todo = "Combine the eight Beast cards into the deck and turn it in at the Faire.", gives = { 19288 } },
    },
  },
  {
    key = "dmf_elem", title = "Darkmoon Elementals Deck (Maelstrom)", level = 55,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Darkmoon Elementals Deck", ids = { 7929 }, pick = { text = "Use the completed Elementals Deck to start; turn in to Professor Thaddeus Paleo at the Darkmoon Faire" }, todo = "Combine the eight Elementals cards and turn the deck in at the Faire.", gives = { 19289 } },
    },
  },
  {
    key = "divino", title = "Divino-matic Rod (Engineer's Guild Headpiece)", level = 40,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Divino-matic Rod", ids = { 2768 }, pick = { text = "Chief Engineer Bilgewhizzle in Gadgetzan, Tanaris" }, todo = "Bring the Divino-matic Rod from Zul'Farrak.", gives = { 9534 } },
    },
  },
  {
    key = "arcana", title = "Leggings of Arcana", level = 57,
    again = { buy = true, text = "The quest is repeatable." },
    steps = {
      { n = "Leggings of Arcana", ids = { 5067 }, pick = { text = "Malyfous's Catalogue (turn in to Malyfous Darkhammer)" }, todo = "Bring 1 Pristine Hide of the Beast, 5 Frayed Abomination Stitching, 5 Arcanite Bar, 5 Frostwhisper's Embalming Fluid and 50g.", gives = { 12756 } },
    },
  },
  {
    key = "emerald_dream", title = "The Emerald Dream (Royal Seal of Eldre'Thalas)", level = 54,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Emerald Dream...", ids = { 7506 }, pick = { text = "Druid book 'The Emerald Dream' dropped in Dire Maul" }, todo = "Return the book to Lorekeeper Javon in the Dire Maul library.", gives = { 18470 } },
    },
  },
  {
    key = "dark_crystal", title = "The Dark Crystal (Beastslayer's Trident)", faction = "Horde", level = 55,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Dark Crystal", ids = { 95926 }, pick = { text = "Master Apothecary Faranell in Undercity" }, todo = "Shaper's Terrace: get a Drained Crystal Fragment by the Achromatic Crystal, return to Faranell and pick the Trident.", gives = { 279910 } },
    },
  },
  {
    key = "princess", title = "The Princess Saved? (Eye of Orgrimmar)", faction = "Horde", level = 48,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Princess Saved?", ids = { 4004 }, pick = { text = "Princess Moira Bronzebeard in Blackrock Depths" }, todo = "Free the Princess, hand in to Thrall in Orgrimmar and pick Eye of Orgrimmar.", gives = { 12545 } },
    },
  },
  {
    key = "bloodthirst", title = "Breastplate of Bloodthirst", level = 57,
    note = "Group quest (3 to 5 players is enough for the Skin of Shadow). Malyfous Darkhammer can also craft it again if you keep the materials.",
    again = { buy = true, text = "The quest is repeatable: bring the materials to Malyfous Darkhammer again." },
    steps = {
      { n = "Breastplate of Bloodthirst", ids = { 5068 }, pick = { text = "Malyfous's Catalogue (turn in to Malyfous Darkhammer, Winterspring)" }, todo = "Bring 1 Pristine Hide of the Beast, 10 Frayed Abomination Stitching, 5 Arcanite Bar and 5 Skin of Shadow.", gives = { 12757 } },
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
