if select(2, UnitClass("player")) ~= "PRIEST" and not FCH_PREVIEW then return end -- other classes skip this file (faster login, less memory)
-- PriestHelperQuestData.lua : quest chains that reward items in the BiS dropdowns.
-- A chain only shows if one of its reward items is in PriestHelperData.lua.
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

PriestHelperQuests = {
  {
    turnin = { INVTYPE_HEAD = "Devout Crown::Scholomance - Darkmaster Gandling", INVTYPE_SHOULDER = "Devout Mantle::Upper Blackrock Spire - Solakar Flamewreath", INVTYPE_CHEST = "Devout Robe::Upper Blackrock Spire - General Drakkisath", INVTYPE_ROBE = "Devout Robe::Upper Blackrock Spire - General Drakkisath", INVTYPE_WRIST = "Devout Bracers::Stratholme - trash (BoE, can be on the AH)", INVTYPE_HAND = "Devout Gloves::Stratholme - Main Gate (Live side) - Archivist Galford (BoE)", INVTYPE_WAIST = "Devout Belt::Blackrock Spire - caster trash (BoE)", INVTYPE_LEGS = "Devout Skirt::Stratholme - Service Entrance (Undead side) - Baron Rivendare", INVTYPE_FEET = "Devout Sandals::Stratholme - Service Entrance (Undead side) - Maleki the Pallid" },
    key = "virtuous", title = "Vestments of the Virtuous (Tier 0.5)", level = 58,
    note = "Gold for the whole chain: about 220g (20g + 40g + 40g Fel Elemental Rod + 120g Hallowed Brazier), not counting materials you buy. At every hand-in you choose a version: Holy/Discipline (Crown, Robe, Skirt...) or Shadow (Cowl, Gown, Leggings...). Once you finish the chain the quest giver also sells the pieces for gold.",
    again = { buy = true, text = "Deliana in Ironforge (Alliance) or Mokvar in Orgrimmar (Horde) sells the Virtuous pieces for gold once you finish the whole chain." },
    againItem = { [22149] = { text = "No other way found: Falrin's Vendetta is a one-time quest." } },
    steps = {
      { n = "An Earnest Proposition", a = ids({ 8905, 8912 }), h = ids({ 8913, 8920 }, 97411, 84147), pick = QG,
        todo = { Alliance = "Bring your Devout Bracers, 15 Winterspring blood samples and 20g.", Horde = "Bring your Devout Bracers, 15 Silithus venom samples and 20g." },
        gives = { 226949, 226953 } },
      { n = "A Supernatural Device", a = { 8922 }, h = { 8923 }, pick = QG, todo = "Take the sealed container to Mux Manascrambler in Tanaris." },
      { n = "The Ectoplasmic Distiller", ids = { 8921 }, pick = MUX, todo = "1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash, plus 40g." },
      { n = "Hunting for Ectoplasm", ids = { 8924 }, pick = MUX, todo = "12 Scorched (Silithus), 12 Frozen (Winterspring), 12 Stable (Eastern Plaguelands) ectoplasm." },
      { n = "A Portable Power Source", ids = { 8925 }, pick = MUX, todo = "Kill Magma Lord Bokk in Burning Steppes and loot the Magma Core." },
      { n = "A Shifty Merchant", ids = { 8928 }, pick = MUX, todo = "Buy the Fel Elemental Rod from Vi'el in Winterspring (58.9, 78.4), 40g." },
      { n = "Return to the quest giver", a = { 8977 }, h = { 8978 }, pick = MUX, todo = "Bring the Extra-Dimensional Ghost Revealer back to Deliana / Mokvar." },
      { n = "Just Compensation", a = ids({ 8926, 8926 }, { 8931, 8937 }, { 84163, 84170 }, 97448), h = ids(8927, { 8938, 8944 }, { 84171, 84178 }, 97412), pick = QG,
        todo = "Bring your Devout Belt and Devout Gloves.", gives = { 226950, 226958, 226948, 226954 } },
      { n = "In Search of Anthion", a = { 8929 }, h = { 8930 }, pick = QG, todo = "Use the Ghost Revealer at the Stratholme main gate and talk to Anthion." },
      { n = "Dead Man's Plea", ids = { 8945 }, pick = ANTHION, todo = "Stratholme: reach Baron Rivendare within 45 minutes and talk to Ysida Harmon." },
      { n = "Proof of Life", ids = { 8946 }, pick = { text = "Ysida Harmon inside Stratholme" }, todo = "Take Ysida's Locket to Anthion Harmon." },
      { n = "Anthion's Strange Request", ids = { 8947 }, pick = ANTHION, todo = "3 Dark Iron Bar, 20 Enchanted Leather, 3 Mooncloth, 4 Cured Rugged Hide." },
      { n = "Anthion's Old Friend", ids = { 8948 }, pick = ANTHION, todo = "Take the incomplete banner to Falrin Treeshaper in Dire Maul." },
      { n = "Falrin's Vendetta", ids = { 8949 }, pick = FALRIN, todo = "Collect 25 Ogre Warbeads (Dire Maul or Blackrock Spire). Take Beads of Ogre Mojo (the caster reward).", gives = { 22149 } },
      { n = "The Instigator's Enchantment", ids = { 8950 }, pick = FALRIN, todo = "Jeering Spectre's Essence (Dire Maul), 4 Dark Rune (Scholomance), 8 Large Brilliant Shard." },
      { n = "The Challenge", ids = { 9015 }, pick = ANTHION, todo = "Blackrock Depths: use the Banner of Provocation in the Ring of Law and beat Theldren." },
      { n = "Anthion's Parting Words", ids = ids({ 8951, 8959 }, { 9016, 9022 }, { 84179, 84194 }, 97413, 97449), pick = ANTHION,
        todo = "Bring Devout Sandals, Devout Skirt and Devout Mantle to Deliana / Mokvar.", gives = { 226952, 226946, 226951, 226959, 226956, 226955 } },
      { n = "Bodley's Unfortunate Fate", ids = { 8960, 9032 }, pick = QG, todo = "Find Bodley in Burning Steppes with the Ghost Revealer." },
      { n = "Three Kings of Flame", ids = { 8961 }, pick = BODLEY, todo = "Incendicite of Incendius (Lord Incendius, BRD), Ember of Emberseer (Pyroguard Emberseer, UBRS), Ash of Asharell (summon Executor Asharell at the Forgotten Brazier, southeast Burning Steppes about 74, 66), plus a Hallowed Brazier (about 120g, needs Honored with the Argent Dawn: Miranda Breechlock in Eastern Plaguelands, Hasana in Tirisfal Glades for Horde)." },
      { n = "Components of Importance", ids = ids({ 8962, 8965 }), pick = BODLEY, todo = "Bring ONE component to Bodley. For a Priest the guides list: Soul Ashes of the Banished (ghosts on Purgation Isle, Hillsbrad) summons Kormok in Scholomance; Brilliant Sword of Zealotry (Scarlet Praetorians at Tyr's Hand) summons Jarien and Sothos in Stratholme (Live side). Guides disagree on whether this is fixed per class or random, so read Bodley's quest text; you may get a different relic. Items: Druidical Remains, Starbreeze Village Relic, Brilliant Sword of Zealotry, Soul Ashes of the Banished." },
      { n = "Left Piece of Lord Valthalak's Amulet", ids = ids({ 8966, 8969 }), pick = BODLEY, todo = "Use the Brazier of Beckoning with the component from the last step to summon its boss, kill it and loot the Left Piece of Lord Valthalak's Amulet (first kill = left piece)." },
      { n = "I See Alcaz Island In Your Future...", ids = { 8970 }, pick = BODLEY, todo = "Collect 20 Bloodkelp on Alcaz Island, Dustwallow Marsh (pick the Bloodkelp Elixir of your choice)." },
      { n = "More Components of Importance", ids = ids({ 8985, 8988 }), pick = BODLEY, todo = "Bring the second component (see Components of Importance above for your class's pair) and pick the Bloodkelp Elixir reward." },
      { n = "Right Piece of Lord Valthalak's Amulet", ids = ids({ 8989, 8992 }), pick = BODLEY, todo = "Use the Brazier of Beckoning with the second component to summon its boss (see above for your class) and loot the Right Piece (second kill = right piece)." },
      { n = "Final Preparations", ids = { 8994 }, pick = BODLEY, todo = "40 Blackrock Bracers (quest drops from orcs in LBRS/UBRS) and 1 Flask of Supreme Power. Reward: the Brazier of Beckoning used for Lord Valthalak." },
      { n = "Mea Culpa, Lord Valthalak", ids = { 8995 }, pick = BODLEY, todo = "Upper Blackrock Spire: summon and defeat Lord Valthalak." },
      { n = "Return to Bodley", ids = { 8996 }, pick = { text = "Lord Valthalak's encounter in Upper Blackrock Spire" }, todo = "Go back to Bodley in Burning Steppes; he gives the Brazier of Invocation (22057)." },
      { n = "Back to the Beginning", a = { 8997 }, h = { 8998 }, pick = BODLEY, todo = "Return to Deliana / Mokvar." },
      { n = "Saving the Best for Last", ids = ids({ 8999, 9014 }, { 84195, 84210 }, 97414, 97450), pick = QG,
        todo = "Bring your Devout Crown and Devout Robe.", gives = { 226947, 226945, 226957, 226960 } },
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
    key = "fordring", title = "In Dreams (Fordring's Seal)", level = 52,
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
      { n = "In Dreams", ids = { 5944 }, pick = { text = "Myranda in Western Plaguelands" }, todo = "See Highlord Taelan Fordring in Hearthglen, escort him, then turn in to Tirion.", gives = { 16058 } },
    },
  },

  {
    key = "breadth_h", title = "Eye of the Beast (For The Horde!)", faction = "Horde", level = 55,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Warlord's Command", ids = { 4903 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "LBRS: kill Omokk, Voone and Wyrmthalak and get the Important Blackrock Documents. Choose Wyrmthalak's Shackles.", gives = { 13958 } },
      { n = "Eitrigg's Wisdom", ids = { 4941 }, pick = { text = "Warlord Goretooth in Kargath, Badlands (5.8, 47.5)", zone = "Badlands", x = 5.8, y = 47.5, npc = "Warlord Goretooth" }, todo = "Speak with Eitrigg in Orgrimmar." },
      { n = "For The Horde!", ids = { 4974 }, pick = { text = "Thrall in Orgrimmar (31.7, 37.8)", zone = "Orgrimmar", x = 31.7, y = 37.8, npc = "Thrall" }, todo = "UBRS: kill Warchief Rend Blackhand, take his head to Thrall, choose Eye of the Beast.", gives = { 13968 } },
    },
  },
  {
    key = "kirtonos", title = "Kirtonos the Herald (Penelope's Rose)", level = 55,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Doctor Theolen Krastinov, the Butcher", ids = { 5382 }, pick = { text = "Eva Sarkhoff in Caer Darrow, Western Plaguelands (70.2, 73.8)", zone = "Western Plaguelands", x = 70.2, y = 73.8, npc = "Eva Sarkhoff" }, todo = "Scholomance: kill Doctor Theolen Krastinov, then lay the Sarkhoffs' remains to rest." },
      { n = "Krastinov's Bag of Horrors", ids = { 5515 }, pick = { text = "Eva Sarkhoff in Caer Darrow, Western Plaguelands (70.2, 73.8)", zone = "Western Plaguelands", x = 70.2, y = 73.8, npc = "Eva Sarkhoff" }, todo = "Scholomance: defeat Jandice Barov, bring Krastinov's Bag of Horrors back to Eva." },
      { n = "Kirtonos the Herald", ids = { 5384 }, pick = { text = "Eva Sarkhoff in Caer Darrow, Western Plaguelands (70.2, 73.8)", zone = "Western Plaguelands", x = 70.2, y = 73.8, npc = "Eva Sarkhoff" }, todo = "Scholomance: use the Blood of Innocents on the porch brazier, kill Kirtonos, return to Eva. Choose Penelope's Rose.", gives = { 15805 } },
    },
  },
  {
    key = "bologna", title = "Holy Bologna (Royal Seal of Eldre'Thalas)", level = 54,
    note = "Priest class book quest.",
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Holy Bologna: What the Light Won't Tell You", ids = { 7504 }, pick = { text = "The book drops from bosses in Dire Maul" }, todo = "Hand the book to Lorekeeper Javon in the Dire Maul library.", gives = { 18469 } },
    },
  },
  {
    key = "deadliest", title = "Deadliest Catch (Bad Hat)", faction = "Horde", level = 50,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Winter Frontier Fishery", ids = { 91610 }, pick = { text = "Kurll at Valormok in Azshara" }, todo = "Do the first fishery quest." },
      { n = "Deadliest Catch", ids = { 91611 }, pick = { text = "Kurll at Valormok in Azshara" }, todo = "Bring a Mammoth Shark Steak (group recommended). Choose Bad Hat.", gives = { 260212 } },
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
    key = "morphaz", title = "Blood of Morphaz (priest class quest)", level = 50,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Ichor of Undeath", ids = { 8256 }, pick = { text = "Priest class quest line, Azshara" }, todo = "Do the earlier priest quest parts first." },
      { n = "Blood of Morphaz", ids = { 8257 }, pick = { text = "Ogtinc in Azshara" }, todo = "Sunken Temple: kill Morphaz, take the blood to Greta Mosshoof in Felwood. Pick ONE reward.", gives = { 19990, 20082 } },
    },
  },
  {
    key = "argent_hold", title = "The Argent Hold (Argent Crusader)", level = 55,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "The Argent Hold", ids = { 5265 }, pick = { text = "Lord Maxwell Tyrosus, Eastern Plaguelands" }, todo = "Open the Argent Hold and choose Argent Crusader.", gives = { 13249 } },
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
    key = "lethtendris_h", title = "Lethtendris's Web (Lorespinner)", faction = "Horde", level = 54,
    again = { text = "No other way found: the quest is a one-time reward." },
    steps = {
      { n = "Lethtendris's Web", ids = { 7489 }, pick = { text = "Talo Thornhoof at Camp Mojache, Feralas" }, todo = "Dire Maul East: take Lethtendris's Web back to Talo.", gives = { 18491 } },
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
    key = "taldramir", title = "Taldramir, the Whispering Wood (legendary staff)", level = 60,
    note = "Legendary two-handed healing staff (Hyjal Summit chain). The first step needs the Twisted Bough of the World Tree, a chance drop from Nythus the Dreambound in Hyjal Summit. The last parts of the chain (ritual, Archimonde's Fall, The Fall of the Wild King) are not documented yet by Method.gg, so their quest ids are missing and the final step cannot be tracked yet.",
    again = { text = "No other way found: the legendary is a one-time reward." },
    steps = {
      { n = "Saturated Power", ids = { 94859 }, pick = { text = "Noruu (offered after you equip the Twisted Bough of the World Tree from Nythus the Dreambound, Hyjal Summit)" }, todo = "Recover the Seed of the World Tree from the bottom of the lake under Nordrassil. Bring water breathing." },
      { n = "Whispers of Power", ids = { 94862 }, pick = { text = "Noruu, Mount Hyjal" }, todo = "Turn it in to Elaren Stargrove in Moonglade." },
      { n = "Communing with Dreamers", ids = { 94874 }, pick = { text = "Elaren Stargrove, Moonglade" }, todo = "Commune with five Slumbering Druids in the Barrow Den, then turn in to Zavirax." },
      { n = "The Cloud of Darkness", ids = { 95073 }, pick = { text = "Zavirax" }, todo = "Do Zavirax's quest." },
      { n = "Sharing Knowledge", ids = { 94916 }, pick = { text = "Zavirax" }, todo = "Return to Elaren Stargrove." },
      { n = "The Bookworm", ids = { 94922 }, pick = { text = "Elaren Stargrove" }, todo = "Find Umber in Nighthaven." },
      { n = "The Book Thief", ids = { 95013 }, pick = { text = "Umber, Nighthaven" }, todo = "Catch the imp, dispel the spores it runs over and take the book. Return to Elaren." },
      { n = "Undying Leaves", ids = { 94915 }, pick = { text = "Zavirax" }, todo = "Collect 25 Undying Leaf from Hyjal Summit bosses (a chance drop, not guaranteed)." },
      { n = "Make a Deal", ids = { 95249 }, pick = { text = "Elaren Stargrove" }, todo = "Horde: this sends you to Durotar Supply and Logistics." },
      { n = "Prove Your Work (Alchemy)", ids = { 95256 }, par = "prove", pick = { text = "Durotar Supply and Logistics" }, todo = "One Prove Your Work quest per profession; each gives a Letter of Recommendation." },
      { n = "Prove Your Work (Blacksmithing)", ids = { 95257 }, par = "prove", pick = { text = "Durotar Supply and Logistics" }, todo = "Letter of Recommendation for Blacksmithing." },
      { n = "Prove Your Work (Enchanting)", ids = { 95258 }, par = "prove", pick = { text = "Durotar Supply and Logistics" }, todo = "Letter of Recommendation for Enchanting." },
      { n = "Prove Your Work (Engineering)", ids = { 95310 }, par = "prove", pick = { text = "Durotar Supply and Logistics" }, todo = "Letter of Recommendation for Engineering." },
      { n = "Prove Your Work (Leatherworking)", ids = { 95311 }, par = "prove", pick = { text = "Durotar Supply and Logistics" }, todo = "Letter of Recommendation for Leatherworking." },
      { n = "Prove Your Work (Tailoring)", ids = { 95323 }, par = "prove", pick = { text = "Durotar Supply and Logistics" }, todo = "Letter of Recommendation for Tailoring." },
      { n = "Ritual crafting and the final fights", ids = {}, pick = { text = "Elaren Stargrove" }, todo = "Use the Letters to get other players to craft six ritual recipes (rare reagents from dungeons), hand the six ritual items to Elaren, then Archimonde's Fall and The Fall of the Wild King. Not documented yet.", gives = { 266153 } },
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
