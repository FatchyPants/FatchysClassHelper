if select(2, UnitClass("player")) ~= "PALADIN" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- GearExportQuestData.lua : quest chains that reward items in the BiS dropdowns.
-- A chain only shows if one of its reward items is in GearExportData.lua.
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

GearExportQuests = {
  {
    turnin = { INVTYPE_HEAD = "Lightforge Helm::Scholomance - Darkmaster Gandling", INVTYPE_SHOULDER = "Lightforge Spaulders::Upper Blackrock Spire - The Beast", INVTYPE_CHEST = "Lightforge Breastplate::Upper Blackrock Spire - General Drakkisath", INVTYPE_ROBE = "Lightforge Breastplate::Upper Blackrock Spire - General Drakkisath", INVTYPE_WRIST = "Lightforge Bracers::Scholomance - trash (BoE, can be on the AH)", INVTYPE_HAND = "Lightforge Gauntlets::Stratholme - Main Gate (Live side) - Timmy the Cruel (BoE)", INVTYPE_WAIST = "Lightforge Belt::Stratholme - trash (either entrance)", INVTYPE_LEGS = "Lightforge Legplates::Stratholme - Service Entrance (Undead side) - Baron Rivendare", INVTYPE_FEET = "Lightforge Boots::Stratholme - Main Gate (Live side) - Balnazzar" }, key = "soulforge", title = "Soulforge Armor (Tier 0.5)", level = 58,
    note = "Gold for the whole chain: about 220g (20g + 40g + 40g Fel Elemental Rod + 120g Hallowed Brazier), not counting materials you buy. Ret = take the \"Radiant\" reward boxes. Prot = take the \"Divine Will\" boxes. Holy = take the Holy version (Bindings, Cord, Fists, Treads, Leggings, Epaulets, Crown, Embrace). After you finish the chain the quest giver also sells the other versions.",
    again = { buy = true, text = "Deliana in Ironforge (Alliance) or Mokvar in Orgrimmar (Horde) sells the Soulforge pieces for gold once you finish the whole chain." },
    againItem = { [22150] = { text = "No other way found: Falrin's Vendetta is a one-time quest." }, [22149] = { text = "No other way found: Falrin's Vendetta is a one-time quest." } },
    steps = {
      { n = "An Earnest Proposition", a = ids({ 8905, 8912 }), h = ids({ 8913, 8920 }, 97411), pick = QG,
        todo = { Alliance = "Bring your Lightforge Bracers, 15 Winterspring blood samples and 20g.", Horde = "Bring your Lightforge Bracers, 15 Silithus venom samples and 20g." },
        gives = { 226970, 226985, 226977 } },
      { n = "A Supernatural Device", a = { 8922 }, h = { 8923 }, pick = QG, todo = "Take the sealed container to Mux Manascrambler in Tanaris." },
      { n = "The Ectoplasmic Distiller", ids = { 8921 }, pick = MUX, todo = "1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash, plus 40g." },
      { n = "Hunting for Ectoplasm", ids = { 8924 }, pick = MUX, todo = "12 Scorched (Silithus), 12 Frozen (Winterspring), 12 Stable (Eastern Plaguelands) ectoplasm." },
      { n = "A Portable Power Source", ids = { 8925 }, pick = MUX, todo = "Kill Magma Lord Bokk in Burning Steppes and loot the Magma Core." },
      { n = "A Shifty Merchant", ids = { 8928 }, pick = MUX, todo = "Buy the Fel Elemental Rod from Vi'el in Winterspring (58.9, 78.4), 40g." },
      { n = "Return to the quest giver", a = { 8977 }, h = { 8978 }, pick = MUX, todo = "Bring the Extra-Dimensional Ghost Revealer back to Deliana / Mokvar." },
      { n = "Just Compensation", a = ids({ 8926, 8926 }, { 8931, 8937 }, { 84163, 84170 }, 97448), h = ids(8927, { 8938, 8944 }, { 84171, 84178 }, 97412), pick = QG,
        todo = "Bring your Lightforge Belt and Lightforge Gauntlets.", gives = { 226971, 226975, 226986, 226990, 226978, 226982 } },
      { n = "In Search of Anthion", a = { 8929 }, h = { 8930 }, pick = QG, todo = "Use the Ghost Revealer at the Stratholme main gate and talk to Anthion." },
      { n = "Dead Man's Plea", ids = { 8945 }, pick = ANTHION, todo = "Stratholme: reach Baron Rivendare within 45 minutes and talk to Ysida Harmon." },
      { n = "Proof of Life", ids = { 8946 }, pick = { text = "Ysida Harmon inside Stratholme" }, todo = "Take Ysida's Locket to Anthion Harmon." },
      { n = "Anthion's Strange Request", ids = { 8947 }, pick = ANTHION, todo = "3 Dark Iron Bar, 20 Enchanted Leather, 3 Mooncloth, 4 Cured Rugged Hide." },
      { n = "Anthion's Old Friend", ids = { 8948 }, pick = ANTHION, todo = "Take the incomplete banner to Falrin Treeshaper in Dire Maul." },
      { n = "Falrin's Vendetta", ids = { 8949 }, pick = FALRIN, todo = "Collect 25 Ogre Warbeads (Dire Maul or Blackrock Spire). You get ONE reward: Beads of Ogre Might (Ret list) or Beads of Ogre Mojo (Prot list).", gives = { 22150, 22149 } },
      { n = "The Instigator's Enchantment", ids = { 8950 }, pick = FALRIN, todo = "Jeering Spectre's Essence (Dire Maul), 4 Dark Rune (Scholomance), 8 Large Brilliant Shard." },
      { n = "The Challenge", ids = { 9015 }, pick = ANTHION, todo = "Blackrock Depths: use the Banner of Provocation in the Ring of Law and beat Theldren." },
      { n = "Anthion's Parting Words", ids = ids({ 8951, 8959 }, { 9016, 9022 }, { 84179, 84194 }, 97413, 97449), pick = ANTHION,
        todo = "Bring Lightforge Boots, Legplates and Spaulders to Deliana / Mokvar.", gives = { 226969, 226972, 226974, 226987, 226988, 226991, 226983, 226980, 226979 } },
      { n = "Bodley's Unfortunate Fate", ids = { 8960, 9032 }, pick = QG, todo = "Find Bodley in Burning Steppes with the Ghost Revealer." },
      { n = "Three Kings of Flame", ids = { 8961 }, pick = BODLEY, todo = "Incendicite of Incendius (Lord Incendius, BRD), Ember of Emberseer (Pyroguard Emberseer, UBRS), Ash of Asharell (summon Executor Asharell at the Forgotten Brazier, southeast Burning Steppes about 74, 66), plus a Hallowed Brazier (about 120g, needs Honored with the Argent Dawn: Miranda Breechlock in Eastern Plaguelands, Hasana in Tirisfal Glades for Horde)." },
      { n = "Components of Importance", ids = ids({ 8962, 8965 }), pick = BODLEY, todo = "Bring ONE component to Bodley. For a Paladin the guides list: Soul Ashes of the Banished (ghosts on Purgation Isle, Hillsbrad) summons Kormok in Scholomance; Druidical Remains (Hive'Regal, Silithus) summons Mor Grayhoof in Lower Blackrock Spire. Guides disagree on whether this is fixed per class or random, so read Bodley's quest text; you may get a different relic. Items: Druidical Remains, Starbreeze Village Relic, Brilliant Sword of Zealotry, Soul Ashes of the Banished." },
      { n = "Left Piece of Lord Valthalak's Amulet", ids = ids({ 8966, 8969 }), pick = BODLEY, todo = "Use the Brazier of Beckoning with the component from the last step to summon its boss, kill it and loot the Left Piece of Lord Valthalak's Amulet (first kill = left piece)." },
      { n = "I See Alcaz Island In Your Future...", ids = { 8970 }, pick = BODLEY, todo = "Collect 20 Bloodkelp on Alcaz Island, Dustwallow Marsh (pick the Bloodkelp Elixir of your choice)." },
      { n = "More Components of Importance", ids = ids({ 8985, 8988 }), pick = BODLEY, todo = "Bring the second component (see Components of Importance above for your class's pair) and pick the Bloodkelp Elixir reward." },
      { n = "Right Piece of Lord Valthalak's Amulet", ids = ids({ 8989, 8992 }), pick = BODLEY, todo = "Use the Brazier of Beckoning with the second component to summon its boss (see above for your class) and loot the Right Piece (second kill = right piece)." },
      { n = "Final Preparations", ids = { 8994 }, pick = BODLEY, todo = "40 Blackrock Bracers (quest drops from orcs in LBRS/UBRS) and 1 Flask of Supreme Power. Reward: the Brazier of Beckoning used for Lord Valthalak." },
      { n = "Mea Culpa, Lord Valthalak", ids = { 8995 }, pick = BODLEY, todo = "Upper Blackrock Spire: summon and defeat Lord Valthalak." },
      { n = "Return to Bodley", ids = { 8996 }, pick = { text = "Lord Valthalak's encounter in Upper Blackrock Spire" }, todo = "Go back to Bodley in Burning Steppes; he gives the Brazier of Invocation (22057)." },
      { n = "Back to the Beginning", a = { 8997 }, h = { 8998 }, pick = BODLEY, todo = "Return to Deliana / Mokvar." },
      { n = "Saving the Best for Last", ids = ids({ 8999, 9014 }, { 84195, 84210 }, 97414, 97450), pick = QG,
        todo = "Bring your Lightforge Helm and Lightforge Breastplate.", gives = { 226973, 226976, 226989, 226992, 226981, 226984 } },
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
      { n = "Work Well Done", ids = { 93848 }, pick = hy("Tiala Whitemane", 68.8, 50.6), todo = "Hand in to Ketharas and choose Horn of Ve'han.", gives = { 275736 } },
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
      { n = "In Dreams", ids = { 5944 }, pick = { text = "Myranda in Western Plaguelands" }, todo = "See Highlord Taelan Fordring in Hearthglen, escort him, then turn in to Tirion.", gives = { 15411, 16058 } },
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
      { n = "Warlord's Command", ids = { 4903 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "LBRS: kill Omokk, Voone and Wyrmthalak and get the Important Blackrock Documents." },
      { n = "Eitrigg's Wisdom", ids = { 4941 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "Speak with Eitrigg in Orgrimmar." },
      { n = "For The Horde!", ids = { 4974 }, pick = { text = "Thrall in Orgrimmar (31.7, 37.8)", zone = "Orgrimmar", x = 31.7, y = 37.8, npc = "Thrall" }, todo = "UBRS: kill Warchief Rend Blackhand, take his head to Thrall, choose Blackhand's Breadth.", gives = { 13965 } },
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
    note = "Library books are handed in one at a time. The last quest gives a choice of 1 of 3 rewards: pick Museum Keeper's Chain.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Friend of the Library", ids = { 78150 }, pick = { text = "Owen Thadd in Undercity (74.0, 33.0)", zone = "Undercity", x = 74.0, y = 33.0, npc = "Owen Thadd" }, todo = "Hand in library books found around the world (10 books)." },
      { n = "Greater Friend of the Library (20 books)", ids = { 79536 }, pick = { text = "Owen Thadd in Undercity (74.0, 33.0)", zone = "Undercity", x = 74.0, y = 33.0, npc = "Owen Thadd" }, todo = "Keep handing in library books (20 books, level 20)." },
      { n = "Greater Friend of the Library (25 books)", ids = { 82208 }, pick = { text = "Owen Thadd in Undercity (74.0, 33.0)", zone = "Undercity", x = 74.0, y = 33.0, npc = "Owen Thadd" }, todo = "Keep handing in library books (25 books, level 35)." },
      { n = "Greater Friend of the Library (35 books)", ids = { 84394 }, pick = { text = "Oran Snakewrithe in Undercity (73.4, 32.6)", zone = "Undercity", x = 73.4, y = 32.6, npc = "Oran Snakewrithe" }, todo = "Hand in library books (35 books, level 50) and choose Museum Keeper's Chain.", gives = { 281636 } },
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
    note = "The last quest gives Spectral Essence plus a choice: Mirah's Song (Prot weapon) or Penelope's Rose (Holy off hand). Keep the Essence, the Ras Frostwhisper chain needs it.",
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
    key = "guardcaptain", title = "Job Opening: Guard Captain of Revantusk Village", faction = "Horde",
    note = "Pick ONE reward: Rune of the Guard Captain (melee and tank lists) or Jewel of the Guard Captain (Holy list).",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Job Opening: Guard Captain of Revantusk Village", ids = { 7862 }, pick = { text = "Revantusk Village, The Hinterlands (Horde)" }, todo = "Complete the quest at Revantusk Village and choose your reward.", gives = { 19120, 270225 } },
    },
  },
  {
    key = "deadliest", title = "Deadliest Catch (Bad Hat)",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Deadliest Catch", ids = { 89015, 91611 }, pick = { text = "Azshara" }, todo = "Do the Deadliest Catch quest in Azshara and choose Bad Hat.", gives = { 260212 } },
    },
  },
  {
    key = "aurius", title = "Aurius' Reckoning (Blood of the Martyr)", level = 55,
    note = "Both factions. You need The Medallion of Faith from Malor the Zealous's chest in Stratholme (Live side) before Aurius in the Undead side will give the quest. Choose Blood of the Martyr (the other reward is Will of the Martyr).",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Medallion of Faith", ids = { 5122 }, pick = { text = "Aurius, Stratholme (Undead side). Get the Medallion of Faith from Malor the Zealous's chest in the Live side first" }, todo = "Bring the Medallion of Faith to Aurius." },
      { n = "Aurius' Reckoning", ids = { 5125 }, pick = { text = "Aurius, Stratholme (Undead side)" }, todo = "Fight Baron Rivendare with Aurius' help, then turn the quest in and choose Blood of the Martyr.", gives = { 17045 } },
    },
  },
  {
    key = "eldrethalas", title = "The Light and How To Swing It (Royal Seal of Eldre'Thalas)", level = 60,
    note = "Both factions, requires level 54. You turn it in to Lorekeeper Mykos in Dire Maul. The reward is the Royal Seal of Eldre'Thalas (Holy trinket).",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Light and How To Swing It", ids = { 7501 }, pick = { text = "The book The Light and How to Swing It drops from every Dire Maul boss and from Dusty Tomes inside Dire Maul (or buy it on the Auction House). Using the book starts the quest (level 54)" }, todo = "Take the book to Lorekeeper Mykos in the Athenaeum, the library in Dire Maul West, and hand it in for the Royal Seal of Eldre'Thalas.", gives = { 18472 } },
    },
  },
  {
    key = "dyingancients", title = "The Dying Ancients (Sunderbark Vigil)", level = 56,
    note = "Both factions, an elite quest in Mount Hyjal (requires level 55). The reward is Sunderbark Vigil (Holy off hand).",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Dying Ancients", ids = { 92959 }, pick = { text = "Fraxinus in Mount Hyjal" }, todo = "Bring a group: it is an elite quest. Hand it in to get Sunderbark Vigil.", gives = { 276754 } },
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
