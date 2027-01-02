-- Fatchy's Gear & Class Helper (Forever): shared launcher.
-- One addon holds every class module (Paladin, Mage, Priest, Warrior, Rogue, Warlock, Shaman, Druid, Hunter). Each module only runs on its own class,
-- so this file just gives one command (/fatchy) and a small class strip above the window that shows the
-- other classes grayed out.
local _, class = UnitClass("player")
local CLASSES = {
  { "PALADIN", "Paladin" }, { "MAGE", "Mage" }, { "PRIEST", "Priest" },
  { "ROGUE", "Rogue" }, { "WARLOCK", "Warlock" }, { "WARRIOR", "Warrior" }, { "SHAMAN", "Shaman" },
  { "DRUID", "Druid" }, { "HUNTER", "Hunter" },
}
-- class -> { global table of the module, slash command key that opens its window }
local MODULES = {
  PALADIN = { "GearExportGX", "GEAREXPORT", "/pal" },
  MAGE = { "MageHelperGX", "MAGEHELPER", "/mage" },
  PRIEST = { "PriestHelperGX", "PRIESTHELPER", "/priest" },
  WARRIOR = { "WarriorHelperGX", "WARRIORHELPER", "/warrior" },
  ROGUE = { "RogueHelperGX", "ROGUEHELPER", "/rogue" },
  WARLOCK = { "WarlockHelperGX", "WARLOCKHELPER", "/warlock" },
  SHAMAN = { "ShamanHelperGX", "SHAMANHELPER", "/shaman" },
  DRUID = { "DruidHelperGX", "DRUIDHELPER", "/druid" },
  HUNTER = { "HunterHelperGX", "HUNTERHELPER", "/hunter" },
}
local mod = MODULES[class]
FatchysClassHelper = { class = class, modules = MODULES }
-- shared "app changes" shown at the top of every class's List changes view (newest 5 update days are kept)
FatchysClassHelper.appChanges = {
  "2027-01-02: Confirmed more on Wowhead for the Alchemy, Tailoring, Engineering, Cooking, First Aid, Herbalism and Fishing tabs. About 80 recipes now name the mob or vendor that gives them (for example the First Aid manuals, the SAF-T engineering bombs, the Cooking drop recipes and the Alchemy Superior potions). Training levels for every tier are now confirmed (Journeyman skill 50 / level 10, Expert 125 / 20, Artisan 200 / 35). Added coordinates for Victor Ward, Rhiannon Davis, Josef Gregorian and Tepa. Cooking quests Restocking the Larders, Crab Season, A Taste of the Sea and Now We're Cooking, and the Sacred Cloth quest (Mooncloth Boots), now track green or red. Recipes that are only in Season of Discovery, or that Wowhead says are not available, now say so instead of Source not confirmed.",
  "2027-01-02: NEW Alchemy, Tailoring, Engineering, Cooking, First Aid, Herbalism and Fishing tabs (each shows only if you have that profession, so all 12 profession tabs are now done). Each has Trainers with coordinates where known, Quests that turn green when done, and every recipe, herb or item with where to get it. Alchemy, Tailoring, Engineering, Cooking and First Aid show a green check for recipes you know once you open the profession window. Engineering lists the Goblin and Gnomish specializations. Herbalism lists all herbs with the skill to pick them; Fishing lists poles, lures and Nat Pagle. Still unconfirmed: some recipe sources that Wowhead gives no mob or NPC for, Tailoring trainer coordinates for Vhan, Victor Ward and Josef Gregorian, and the exact skill needed for a few training levels.",
  "2027-01-02: NEW Enchanting tab (shown only if you have Enchanting), the fifth profession tab. It has Trainers (city trainers, Hgarth in Stonetalon, Annora in Uldaman, and the formula vendors Alynsia and Molkar), the Dust to Dust quest and the Gelkis formula quest, and every Enchanting recipe (240) with a green check if you know it. Each recipe says where to get it: trainer, the mob that drops the formula, or the vendor and its price. Sources checked against Wowhead. About 5 formulas have no known source yet and say so.",
  "2027-01-02: Blacksmithing, Mining, Leatherworking and Skinning checked against Wowhead. About 55 Blacksmithing plans now say which mob drops them (chain shirts, leggings and helms, Shining Mithril, Blessed Plate, Justicar/Officer/Prefect/Sentinel/Warder gear, Druid of the Claw plans and more). Quests now track green or red: This Is Spinal Axe, Big No MASSIVE Iron Axes (giver Grolkar), A Humble Task, and the Tribal, Dragonscale and Elemental specialization quests. Leather for Inclement Weather now names Zet'gan in Mount Hyjal. Added coordinates for the three Junior Skinning trainers. Smelt Elementium now says where it is learned. Still unconfirmed: a few plans Wowhead gives no mob for, and the Season of Discovery Leatherworking patterns.",
  "2027-01-02: Checked against Wowhead: Unwelcome Guests (Skinning, from Walton in the Barrens) and Harvesting Windstones (Mining) now track green or red. Leatherworking now shows where the level 300 drop patterns come from (Outlaw's Collar, Eternity Pauldrons, Wild Leather Armor Kit and others) and that Winter Boots is a Winter Veil vendor pattern.",
  "2027-01-02: Mining, Leatherworking and Skinning tabs re-checked. Leatherworking now shows where about 90 more recipes come from (mob drops, the Silithus Cenarion vendor, specialization trainers, Sewing Machine from Vectus). Alliance-only patterns such as Moonglow Vest were removed.",
  "2027-01-02: Leather Technique now tracks green or red (quest 92817, Talra in Gelkis Village, Desolace, needs Friendly with the Gelkis and a Barbaric Harness). Added coordinates for the three specialization trainers, Emerii Tallgust, the Mining trainers in Tanaris and Zephras Isle, and the Skinning trainers in Undercity, Bloodhoof, Camp Taurajo and Tirisfal. Unwelcome Guests is marked Horde only and shown after Trouble in the Valley.",
  "2027-01-01: NEW Leatherworking tab (shown only if you have Leatherworking). It is the third tab on the outside edge, under Mining. Sections: Trainers, Quests and All Leatherworking Recipes, all collapsible.",
  "2027-01-01: Leatherworking Trainers: every tier (Apprentice to Artisan) for Horde, with where they are and what skill and level each tier needs, plus the Dragonscale, Elemental and Tribal specialization trainers. A green > marks where your next tier is taught.",
  "2027-01-01: Leatherworking Quests: the Camp Tent, Light Leather Reagent Bag and Kodo Hide Bag pattern quests, the whole Wild Leather chain from Jangdor Swiftstrider in Camp Mojache, the three specialization quests, and Leather Technique and Leather for Inclement Weather. Green means done, red means not done, grey means the addon cannot tell if you did it before and notes it when you hand it in from now on.",
  "2027-01-01: Leatherworking Recipes: about 540 recipes (skill 1 to 300) in four collapsible skill groups. A green check means you know it, a red X means you do not. The right side says where you get it (trainer, vendor, drop, quest). Open your Leatherworking window once so the addon can read which ones you know. Where the wiki has no source it says Source not confirmed.",
  "2027-01-01: NEW Skinning tab (shown only if you have Skinning), the fourth profession tab. It has Trainers (three Junior trainers plus every full trainer), the Unwelcome Guests quest that gives the Keen Skinning Knife, a What Your Skill Can Skin table (green for creature levels you can skin now, red for ones that need more skill), Camp Items, and Skinning Gear and Perks.",
  "2027-01-01: NEW Mining tab (shown only if you have Mining). It sits right under the Blacksmith tab on the outside edge of the window. It has five collapsible sections: Trainers, Quests, Smelting and Camp Recipes, Ore Veins, and Mining Gear and Perks.",
  "2027-01-01: Mining Trainers: the three Junior trainers in the Horde starting zones (Apprentice only, no smelting) and every full trainer for all four tiers, with where they are. A green > marks where your next tier is taught. Click a line with a place on it to set a waypoint (TomTom).",
  "2027-01-01: Mining Quests: the starting-zone Mining quests and The Spectral Chalice (how you learn Smelt Dark Iron). Green means done, red means not done. Grey means the addon cannot tell if you did it in the past; it notes it the moment you hand it in from now on.",
  "2027-01-01: Mining Smelting and Camp Recipes: every smelting recipe (Copper up to Heavy Thorium) and the new Forever camp items (Lodestone, Rock Garden, Molten Foundry). A green check means you know it, a red X means you do not. Each one shows the skill it needs and where you get it. Open your Mining window once so the addon can read which ones you know. A couple of sources are marked not confirmed.",
  "2027-01-01: Mining Ore Veins: every vein from Poor Copper to Heavy Thorium with the skill needed to mine it. Green means your skill can mine it now, red means you need more. Hover one for its skill-up colors and what it gives. Mining Gear and Perks lists the pick, the cape, the helmet, the gloves enchants and the rest.",
  "2027-01-01: Rogue lists updated: new head and shoulder picks, a trinket move and a main hand change, plus a new Assassination talent build. Log on a Rogue and open List changes to see the full list.",
  "2027-01-01: NEW Blacksmith tab (shown only if you have Blacksmithing). It hangs off the outside right edge of the window. It has three collapsible sections: Trainers, Quests and All Blacksmithing Recipes.",
  "2027-01-01: Blacksmith Trainers: every tier (Apprentice to Artisan) plus the Weaponsmith, Armorsmith, Axesmith, Hammersmith and Swordsmith specialization trainers, with where they are. A green > marks where your next tier is taught. Click a line with a place on it to set a TomTom waypoint.",
  "2027-01-01: Blacksmith Quests: every quest a Horde Blacksmith can do, grouped, with level, start place and reward. Green means you finished it, red means you have not, [in log] means it is in your quest log. Each group shows X of Y done.",
  "2027-01-01: Blacksmith Recipes: a list of every Horde Blacksmithing recipe (skill 1 to 300), in four skill groups. A green check means you know it, a red X means you do not. The name is yellow, or purple for an epic. The right side says where you get it: trainer, vendor (with the reputation needed), quest, or world drop. Alliance-only recipes are left out. 71 recipes still say \"Source not confirmed\" because no Forever source listed them.",
  "2027-01-01: Hover any recipe to see its item, Shift-click to link it in chat. About 50 recipes show the plan item straight away; the addon also scans the game's item list once, quietly, to find more. Open your Blacksmithing window once so it can read which recipes you know and show the finished item's tooltip. Recipes with no item data yet show a small tooltip with where to get them.",
  "2027-01-01: More professions are coming to this addon next, in the same style as the Blacksmith, Mining, Leatherworking and Skinning tabs.",
  "2027-01-01: Collapsible headers everywhere: Blacksmith sections and groups, each Talents spec box, Level by level and each talent tree, each quest chain and its steps on the Quests tab, and the Dungeons and Raids rows. They all share one raised look: dark and closed, lighter with a gold bar on top when open, with a colored stripe on the left. Open and closed choices are remembered. Blacksmith and Talents groups start closed, except the spec you are in.",
  "2027-01-01: New look across the whole window: much darker background and panels, real folder-style tabs (the open one rises, lights up and joins the panel), raised buttons that press in, a shine over the top half of buttons, tabs and headers, a sunken list area and a soft shadow behind the window. The Blacksmith tab is a normal horizontal tab with the word Blacksmith.",
  "2027-01-01: Raids tab: Onyxia's Lair now shows your attunement. Red \"Quest chain not complete, you cannot enter Onyxia's Lair\" until you finish the Drakefire Amulet chain (ends with Blood of the Black Dragon Champion), then green \"Quest chain is complete, you may enter the lair\", with a reminder to bring the Drakefire Amulet if it is not in your bags.",
  "2027-01-01: Raids and Dungeons: items that are one of your saved gear targets (and you are not already wearing) now show a green \"Your Target\" tag and a faint green row, next to the purple BiS tag.",
  "2027-01-01: Fixed the Talents tab drawing over itself when you opened and closed a spec, and a click on a Raids row redrawing Talents on top of it.",
  "2026-12-31: Raids tab: each of Hyjal Summit, Barrow Deeps and Onyxia's Lair now shows whether you can walk in: You can enter, Needs level 60, or (Onyxia only) Needs the Drakefire Amulet.",
  "2026-12-31: Stats tab: melee hit and spell hit now also count hit that comes from gear as a rating, like the 1.3% on the Horn of Ve'han, which the game's own hit number leaves out.",
  "2026-12-31: Items with no drop chance now say where they come from when it is known: Reputation (including Alterac Valley and Arathi Basin rewards) or Tribute chest. Hammer of the Grand Crusader shows its Classic 20% chance.",
  "2026-12-31: Enchants: Off-Hand Wisdom, Gloves - Arcane Power, Bracer - Superior Agility, Gloves - Superior Agility and Chest - Major Intellect now have their item and spell numbers and stat values filled in.",
  "2026-12-31: Paladin quests: The Light and How To Swing It now says where the book comes from (every Dire Maul boss and Dusty Tomes) and where to hand it in (Lorekeeper Mykos in the Athenaeum, Dire Maul West).",
  "2026-12-29: Gear tab: the gains and losses line (like -3% Dodge, +18 Spell Power) now shows only after you press Compare, not before.",
  "2026-12-29: Fixed the Talents tab stopping part way for Hunter, Druid and Priest when a spec has three recommended builds (Marksmanship, Survival, Balance, Shadow). It now shows all three builds side by side, and the Hunter Pets section below them shows up.",
  "2026-12-29: Drop chances: 20 more dungeon and world drops now show a chance, in a duller color with (Classic) next to it, because it is the original Classic rate and Forever may have changed it. Items that do not drop now say what they are where a drop chance would be: Crafted, Quest, Vendor, Reputation, PvP, Darkmoon Faire, Tier token or World drop. Raid items of Hyjal Summit, Barrow Deeps and Onyxia still have no published chance, so the Raids tab now says \"not known yet\" instead of \"no data\".",
  "2026-12-29: Hunter: new PETS section at the bottom of the Talents tab. Best 5 pets for each spec, all 18 families ranked by tier with their unique ability and damage modifier, and rare pets worth taming with level and location. Ranks come from five guides, so close ranks are a tie.",
  "2026-12-28: Gear tab: a slot with its target enchant or armor kit says \"Target enchant on item\" or \"Target armor kit on item\" with what it does, in green. A missing one says \"Needs your target...\" in red. Armor kits that give Defense and Stamina are now recognized as kits.",
  "2026-12-28: Hunter: new Quiver slot with best-in-slot quivers for all three specs (Harpy Hide Quiver, Ancient Sinew Wrapped Lamina, Ribbly's Quiver, Quickdraw Quiver). The quiver speed bonus counts in Compare.",
  "2026-12-28: Character sheet: the BiS labels sit a little lower so they no longer cover enchant text. Fixed an error that could fire in combat from the boss pop-up check.",
  "2026-12-28: Drop chances: the Dungeons and Raids tabs show a drop % to the right of every item (\"no data\" when no number is published), the Gear tab shows it under your target pieces, and the Top BiS menu shows it on each option. Numbers come from published WoW Forever loot tables.",
  "2026-12-28: Gear tab: every slot has a status chip (Wearing your target or TARGET NOT WORN). Slots that need work say \"Needs your target enchant\" or \"Needs your target armor kit\" with the name and what it does, \"none selected\" when you have not picked one, or \"No kit or enchant available for item\". Hover the Enchantments button to see what your chosen enchant does.",
  "2026-12-28: Gear tab: removed the \"BiS #\" chip, since the rank number was confusing. Slots now show only Wearing your target or TARGET NOT WORN.",
  "2026-12-28: Gear tab: no more \"Upgrade\" labels (your target is your goal, so the addon no longer judges it). Every slot with a target has a Compare button that shows exactly what you would gain and lose. The Ranged/Libram row no longer gets stuck on \"Loading item data...\".",
  "2026-12-28: Stats tab: new look with taller rows, colored edges, MET and SHORT chips and progress bars. The current-gear section (worn gear plus its enchants) and the target-gear section (targets plus your selected enchants) now match and open the same way.",
  "2026-12-28: Stats tab: tank checks are titled \"Can you tank raids with this gear?\" with plain-words notes on what each line means. The Still Needed list shows the enchant you chose for each piece. An enchant you picked counts on a worn piece with no enchant, and never twice.",
  "2026-12-28: Enchantments list: triggered effects (Crusader, Fiery, Revelation, Thorium Shield Spike) say what they do, and many enchants and kits that showed no stats now have them (marked \"web value\" when the game gives no number).",
  "2026-12-28: Overhaul of the look on every tab: Gear summary cards, Quests opens with a DO THIS NEXT box, Talents opens with a card for each spec, and Dungeons and Raids list the places that drop your target items first.",
  "2026-12-28: Scholomance: the Deathbone Girdle is listed only on the six bosses it is known to drop from. Paladin gear, enchant and quest lists refreshed.",
  "2026-12-27: Shaman gear, enchant and quest lists refreshed, and raid loot updated for Barrow Deeps and Hyjal for every class.",
  "2026-12-26: Rogue and Warlock gear, enchant and quest lists refreshed from this week's full update.",
  "2026-12-23: Undermine Reals (and the \"Real gathered today\" marks on the Dungeons tab) now reset every day at 15:00 UTC, which is 8:00 AM in Arizona.",
  "2026-12-23: Quests tab: new HELPFUL QUESTS section at the very bottom with the Onyxia Attunement Quest (Horde, Drakefire Amulet) and the Upper Blackrock Spire Key Quest (Seal of Ascension). Each is collapsible and ticks off as you finish each step.",
  "2026-12-23: Fixed an error when you press Copy report and the game hides a stat number (it shows n/a for that line instead).",
  "2026-12-23: Paladin gear, enchants and quest lists fully refreshed.",
  "2026-12-23: Protection feet: Soulforge Sabatons now rank #4 (the Warboots are the Retribution boots).",
  "2026-12-22: The X button on the window now closes it in combat too (it used to need Esc).",
  "2026-12-22: Druid gear, enchants and talent builds refreshed.",
  "2026-12-22: Hunter gear, enchants and talent builds refreshed.",
  "2026-12-21: List changes now keeps only the 5 newest updates. A check with nothing new shows as one line with the check date and no longer pushes older updates off the list.",
  "2026-12-21: Talents tab: talents you have that are not in the recommended build now say \"not in build\" instead of looking blank.",
  "2026-12-21: Mage gear, enchants and quest lists fully refreshed.",
  "2026-12-21: Priest gear, enchants and quest lists fully refreshed.",
  "2026-12-21: Druid gear, enchants and quest lists fully refreshed.",
  "2026-12-21: Hunter gear, enchants and quest lists fully refreshed.",
  "2026-12-21: Warlock gear, enchants and quest lists fully refreshed.",
  "2026-12-21: Warrior gear, enchants and quest lists fully refreshed.",
  "2026-12-20: Shaman gear, enchants and quest lists fully refreshed; raid loot tables updated for all classes.",
  "2026-12-20: Removed the welcome line in chat at login (it still named the old /gearexport command).",
  "2026-12-19: Removed the chat messages at login that listed gear and talents changed since last session. Changes are still kept in the report.",
  "2026-12-19: Fixed the counts line at the top of the Gear tab (on your BiS list, upgrades waiting, need enchants, need armor kits) wrapping onto the next line and overlapping it.",
  "2026-12-19: Fixed the Settings panel so it sits above the gear list and its buttons can be clicked. The sound lines now describe when each one plays. \"Boss drops gear you need\" has two sounds to pick from and \"Boss drops nothing you need\" has three. \"BiS item picked up\" has four.",
  "2026-12-19: The minimap button now shows your class picture (the dabbing paladin for Paladin) instead of a gear.",
  "2026-12-19: Settings now has a SOUNDS section: pick the game's sound, your own file or off for each alert, with a Test button. Your own files go in the new Sounds folder.",
  "2026-12-19: Each class now loads only its own data, so logging in is faster and uses less memory.",
  "2026-12-19: After an update, one chat line tells you to open List changes.",
  "2026-12-19: Dungeon and raid kill tracking is lighter on big pulls.",
  "2026-12-19: Added the Druid and Hunter helpers. All nine classes now have one.",
  "2026-12-19: The class bar above the window now lists all nine classes.",
  "2026-12-19: The highlighted spec tab text is now sharp instead of blurry.",
  "2026-12-19: Fixed the window header so the update date no longer overlaps the stat bars.",
  "2026-12-19: List changes now keeps the last 4 update days: app changes first, then only your class's gear list changes.",
}

local function hex(r, g, b) return string.format("|cff%02x%02x%02x", (r or 1) * 255, (g or 1) * 255, (b or 1) * 255) end
local function classHex(key)
  local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[key]
  if c then return hex(c.r, c.g, c.b) end
  return "|cffffffff"
end

local function stripText()
  local parts = {}
  for _, c in ipairs(CLASSES) do
    if c[1] == class then parts[#parts + 1] = classHex(c[1]) .. string.upper(c[2]) .. "|r"
    else parts[#parts + 1] = "|cff55596b" .. string.upper(c[2]) .. "|r" end
  end
  return table.concat(parts, "   |cff3a3d4d|||r   ")
end
FatchysClassHelper.stripText = stripText

-- a thin bar above the module's window: your class lit, the others gray
local function attachStrip(frame, owner)
  if not frame or frame.fchStrip then return end
  owner = owner or class
  local s = CreateFrame("Frame", nil, frame)
  s:SetHeight(18)
  s:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 2)
  s:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, 2)
  local bg = s:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.06, 0.07, 0.10, 0.92)
  s:EnableMouse(true)
  if FCH_PREVIEW then
    -- local preview: every class name is a button that opens that class's window
    local n = #CLASSES
    for i, c in ipairs(CLASSES) do
      local b = CreateFrame("Button", nil, s)
      b:SetHeight(18)
      b:SetWidth(1)
      local t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      t:SetPoint("CENTER")
      local lit = (c[1] == owner)
      t:SetText((lit and classHex(c[1]) or "|cff9aa0b8") .. string.upper(c[2]) .. "|r")
      b:SetFontString(t)
      b.fchLabel, b.fchKey = t, c[1]
      b:SetScript("OnClick", function()
        local m = MODULES[c[1]]
        local fn = m and SlashCmdList and SlashCmdList[m[2]]
        if c[1] == owner then return end
        -- remember where this window sits and how big it is, so the next class opens in the same place and size
        local pt, rel, rp, px, py, pw, ph
        pcall(function()
          pt, rel, rp, px, py = frame:GetPoint()
          pw, ph = frame:GetWidth(), frame:GetHeight()
        end)
        if frame and frame.Hide then frame:Hide() end
        if fn then fn("") else print("|cffff6060Fatchy's Gear & Class Helper:|r the " .. c[2] .. " module did not load.") end
        pcall(function()
          local tg = m and _G[m[1]]
          local tf = tg and tg.frame
          if tf and pt and tf ~= frame then
            tf:ClearAllPoints()
            tf:SetPoint(pt, rel or UIParent, rp or pt, px or 0, py or 0)
            if pw and ph then tf:SetSize(pw, ph) end
          end
        end)
      end)
      b:SetScript("OnEnter", function() t:SetText(classHex(c[1]) .. string.upper(c[2]) .. "|r") end)
      b:SetScript("OnLeave", function() t:SetText(((c[1] == owner) and classHex(c[1]) or "|cff9aa0b8") .. string.upper(c[2]) .. "|r") end)
      s.fchButtons = s.fchButtons or {}
      s.fchButtons[i] = b
    end
    -- spread the buttons evenly across the bar
    local function layout()
      local w = s:GetWidth() or 0
      if w < 50 then w = 600 end
      local each = w / n
      for i, b in ipairs(s.fchButtons) do
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", s, "TOPLEFT", (i - 1) * each, 0)
        b:SetPoint("BOTTOMLEFT", s, "BOTTOMLEFT", (i - 1) * each, 0)
        b:SetWidth(each)
      end
    end
    layout()
    s:SetScript("OnSizeChanged", layout)
    s:SetScript("OnShow", layout)
    frame.fchStrip = s
    return
  end
  local fs = s:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  fs:SetPoint("CENTER")
  fs:SetText(stripText())
  s:SetScript("OnEnter", function(self)
    if GameTooltip then
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      GameTooltip:SetText("Fatchy's Gear & Class Helper (Forever, Horde)")
      GameTooltip:AddLine("One addon for every class. The other classes' tools switch on when you log in on that class.", 1, 1, 1, true)
      GameTooltip:Show()
    end
  end)
  s:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  frame.fchStrip = s
end

if FCH_PREVIEW then
  -- local preview: every loaded class module gets the clickable class bar
  for key, m in pairs(MODULES) do
    local G = _G[m[1]]
    if G then
      G.onFrame = G.onFrame or {}
      G.onFrame[#G.onFrame + 1] = function(f) attachStrip(f, key) end
    end
  end
elseif mod then
  local G = _G[mod[1]]
  if G then
    G.onFrame = G.onFrame or {}
    G.onFrame[#G.onFrame + 1] = attachStrip
  end
end

local function openHelper(msg)
  if not mod then
    print("|cffffd100Fatchy's Gear & Class Helper:|r there is no helper for your class yet. " .. stripText())
    return
  end
  local fn = SlashCmdList and SlashCmdList[mod[2]]
  if fn then fn(msg or "") else print("|cffff6060Fatchy's Gear & Class Helper:|r the " .. class .. " module did not load.") end
end
SLASH_FATCHYCLASSHELPER1 = "/fatchy"
SLASH_FATCHYCLASSHELPER2 = "/fch"
SlashCmdList["FATCHYCLASSHELPER"] = openHelper
FatchysClassHelper.open = openHelper


-- ===== sounds: one shared settings block for every class =====
-- Each alert has its own slot. Pick one of the sounds that come with the addon, your own file, or off. Saved for the whole account.
local SOUND_SLOTS = {
  { "upgrade", "BiS item picked up" },
  { "yay", "Boss drops gear you need" },
  { "boo", "Boss drops nothing you need" },
}
local SOUND_CHOICES = {
  { "Default", "default" }, { "Off", "off" },
  { "Your own file", "file" },
}
local SOUND_DIR = "Interface\\AddOns\\FatchysClassHelper\\Sounds\\"
local BUNDLED_DIR = "Interface\\AddOns\\FatchysClassHelper\\"
-- sounds that come with the addon, per line. They sit right after "Default" in the list; the first one is the default.
local SLOT_BUNDLED = {
  upgrade = { { "Uhhhh Yeah", "fatch_upgrade.mp3", "loud" }, { "Fat LEWTZ", "FatLEWTZ.mp3", "loud" }, { "I'll Take DAT", "IllTakeDAT.mp3", "loud" }, { "Brit Bitch", "BritBitch.mp3", "loud" } },
  yay = { { "Got What I Need", "GotWhatINeed.mp3", "loud" }, { "Some Of That", "SomeOfThat.mp3", "loud" } },
  boo = { { "Giirrrlllll", "Giirrrlllll.mp3", "loud" }, { "Take UR Butt", "TakeURButt.mp3", "loud" }, { "You Suck", "YouSuck.mp3", "loud" } },
}
-- "Default" is the first bundled sound, so it is not listed a second time; clicking goes on to the next sound
local function choiceCount(slot) return #SOUND_CHOICES + math.max((SLOT_BUNDLED[slot] and #SLOT_BUNDLED[slot] or 0) - 1, 0) end
-- returns the name, kind and value of choice number i for a line
local function choiceAt(slot, i)
  local bl = SLOT_BUNDLED[slot] or {}
  local n = #bl
  if i == 1 then return SOUND_CHOICES[1][1], "default" end
  if i <= n then local b = bl[i]; return b[1], "bundled", b[2], b[3] end
  local ch = SOUND_CHOICES[i - math.max(n - 1, 0)]
  return ch[1], ch[2], ch[3]
end
local function soundDB()
  if type(FatchysClassHelperDB) ~= "table" then FatchysClassHelperDB = {} end
  FatchysClassHelperDB.sounds = FatchysClassHelperDB.sounds or {}
  return FatchysClassHelperDB.sounds
end
local function slotChoice(slot)
  local d = soundDB()
  d[slot] = d[slot] or {}
  local c = d[slot]
  c.pick = tonumber(c.pick) or 1
  if c.pick < 1 or c.pick > choiceCount(slot) then c.pick = 1 end
  return c
end
local function safeFile(name)
  name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("[\\/]", "")
  if name == "" or name:find("..", 1, true) then return nil end
  local ext = name:lower():match("%.(%w+)$")
  if ext ~= "mp3" and ext ~= "ogg" and ext ~= "wav" then return nil end
  return name
end
local warned = {}
-- plays the player's choice for a slot; returns true when it handled the sound (including "off")
local function playSlot(slot, force)
  local c = slotChoice(slot)
  local _, kind, val, loud = choiceAt(slot, c.pick)
  if kind == "default" then
    local bl = SLOT_BUNDLED[slot]
    if bl and bl[1] then kind, val, loud = "bundled", bl[1][2], bl[1][3] else return true end -- no bundled sound: silent until picked 
  end
  if kind == "off" then return true end
  if kind == "kit" then pcall(PlaySound, val, "Master") return true end
  if kind == "bundled" then
    local ok, will = pcall(PlaySoundFile, BUNDLED_DIR .. val, "Master")
    if not ok or will == false then
      if not warned[slot] or force then
        warned[slot] = true
        print("|cffff6060Fatchy's Gear & Class Helper:|r the game would not play " .. val .. ". Restart WoW fully so it finds new sound files.")
      end
      return false
    end
    pcall(PlaySoundFile, BUNDLED_DIR .. val, "Dialog")
    if loud then -- the quiet original: stack extra copies so it plays about three times as loud
      pcall(PlaySoundFile, BUNDLED_DIR .. val, "Master")
      for _, chn in ipairs({ "SFX", "Ambience", "Music" }) do pcall(PlaySoundFile, BUNDLED_DIR .. val, chn) end
    end
    return true
  end
  if kind == "file" then
    local f = safeFile(c.file)
    if not f then
      if not warned[slot] or force then
        warned[slot] = true
        print("|cffffd100Fatchy's Gear & Class Helper:|r type a file name ending in .mp3, .ogg or .wav under 'Your own file' in Settings. The file goes in the addon's Sounds folder, then restart WoW once.")
      end
      return false
    end
    local ok, will = pcall(PlaySoundFile, SOUND_DIR .. f, "Master")
    if not ok or will == false then
      if not warned[slot] or force then
        warned[slot] = true
        print("|cffff6060Fatchy's Gear & Class Helper:|r the game would not play Sounds\\" .. f .. ". Check the file is in the addon's Sounds folder, then restart WoW fully.")
      end
      return false
    end
    pcall(PlaySoundFile, SOUND_DIR .. f, "Dialog")
    return true
  end
  return false
end
local function slotOf(a)
  local snd = a and a.sound
  if type(snd) == "string" then
    if snd:find("yay.mp3", 1, true) then return "yay" end
    if snd:find("boo.mp3", 1, true) then return "boo" end
  end
  if a and not a.silent then return "upgrade" end
end
-- called by every class's alert banner; true = handled here, false = play the built-in sound as before
function FatchysClassHelper.playAlertSound(a, muted)
  local slot = slotOf(a)
  if not slot then return false end
  if muted then return true end
  return playSlot(slot) and true or false
end
local function testSlot(slot)
  if playSlot(slot, true) then return end
  if slot == "upgrade" then pcall(PlaySoundFile, "Interface\\AddOns\\FatchysClassHelper\\fatch_upgrade.mp3", "Master") end
end
FatchysClassHelper.testSlot = testSlot

-- adds the SOUNDS block to a class's settings panel; returns the new y position
function FatchysClassHelper.buildSoundRows(panel, y, G, opts)
  opts = opts or {}
  local X, W = opts.x or 12, opts.w or 276
  if not opts.noHeading then
    local fsHead = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fsHead:SetPoint("TOPLEFT", X, y - 2)
    fsHead:SetText("|cff8b93a7SOUNDS|r")
    local ln = panel:CreateTexture(nil, "ARTWORK")
    ln:SetPoint("LEFT", fsHead, "RIGHT", 8, 0)
    ln:SetPoint("RIGHT", panel, "RIGHT", -12, 0)
    ln:SetHeight(1)
    G.setColor(ln, 0.15, 0.18, 0.25, 1)
    y = y - 20
  end
  local note = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  note:SetPoint("TOPLEFT", X, y)
  note:SetWidth(W)
  note:SetJustifyH("LEFT")
  local nt = opts.note or "Click a sound to change it. For 'Your own file', put an .mp3, .ogg or .wav in the addon's Sounds folder, type its name in the box, and restart WoW once."
  note:SetText("|cff8b93a7" .. nt .. "|r")
  y = y - (opts.noteH or 40)
  local HELP = {
    upgrade = "Picked up a piece of loot on your BiS",
    yay = "When you target or start a fight with a boss that could drop a piece of gear on your BiS list",
    boo = "For when the boss you're fighting has nothing you want",
  }
  local perLine = math.floor(W / 6)
  local btns = {}
  for _, sl in ipairs(SOUND_SLOTS) do
    local slot = sl[1]
    local text = HELP[slot] or sl[2]
    local lab = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lab:SetPoint("TOPLEFT", X, y)
    lab:SetWidth(W)
    lab:SetJustifyH("LEFT")
    lab:SetText("|cffe8eaf0" .. text .. "|r")
    y = y - (#text > perLine and 28 or 16)
    local b = G.flatButton(panel, W - 72, 24, "", true)
    b:SetPoint("TOPLEFT", X, y)
    local function paint()
      local nm = choiceAt(slot, slotChoice(slot).pick)
      if slotChoice(slot).pick == 1 then
        local bl = SLOT_BUNDLED[slot]
        nm = "Default: " .. (bl and bl[1] and bl[1][1] or "silent")
      end
      b:SetText("|cffffd100" .. nm .. "|r")
    end
    b:SetScript("OnClick", function()
      local c = slotChoice(slot)
      c.pick = c.pick % choiceCount(slot) + 1
      paint()
    end)
    paint()
    btns[#btns + 1] = paint
    local t = G.flatButton(panel, 60, 24, "Test", true)
    t:SetPoint("LEFT", b, "RIGHT", 6, 0)
    t:SetScript("OnClick", function() testSlot(slot) end)
    y = y - 28
    local ok, eb = pcall(CreateFrame, "EditBox", nil, panel, "InputBoxTemplate")
    if ok and eb then
      eb:SetSize(W - 20, 20)
      eb:SetPoint("TOPLEFT", X + 6, y)
      eb:SetAutoFocus(false)
      eb:SetMaxLetters(60)
      eb:SetText(slotChoice(slot).file or "")
      local function save(self) slotChoice(slot).file = self:GetText() end
      eb:SetScript("OnEnterPressed", function(self) save(self); self:ClearFocus() end)
      eb:SetScript("OnEditFocusLost", save)
      eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    end
    y = y - 30
  end
  return y - 4, function() for _, pt in ipairs(btns) do pt() end end
end

-- ===== the Settings window: one shared build for every class =====
-- Four tabs (Display, Alerts, Sounds, Window), each setting has a plain-words explanation under it.
function FatchysClassHelper.buildSettingsPanel(G, prefix, DB, applyScale)
  local f = G.frame
  if not f or not G.flatButton then return nil end
  local PW, PH = 500, 540
  local CW = PW - 32
  local panel = CreateFrame("Frame", nil, f)
  panel:SetSize(PW, PH)
  panel:SetFrameStrata("FULLSCREEN_DIALOG")
  panel:SetFrameLevel((tonumber(f:GetFrameLevel()) or 1) + 100)
  panel:EnableMouse(true)
  panel:SetClampedToScreen(true)
  panel.bg = panel:CreateTexture(nil, "BACKGROUND")
  panel.bg:SetAllPoints()
  G.setColor(panel.bg, 0.040, 0.048, 0.072, 0.99)
  panel.edge = panel:CreateTexture(nil, "BORDER")
  panel.edge:SetPoint("TOPLEFT"); panel.edge:SetPoint("TOPRIGHT"); panel.edge:SetHeight(2)
  G.setColor(panel.edge, 0.90, 0.72, 0.25, 1)
  local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOPLEFT", 14, -12)
  title:SetText("Settings")
  local sub = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  sub:SetPoint("LEFT", title, "RIGHT", 10, 0)
  sub:SetText("|cff8b93a7Changes save by themselves.|r")
  local close = G.flatButton(panel, 60, 22, "Close", true)
  close:SetPoint("TOPRIGHT", -12, -9)
  close:SetScript("OnClick", function() panel:Hide() end)

  local function callSlash(cmd, arg) if SlashCmdList and SlashCmdList[cmd] then pcall(SlashCmdList[cmd], arg) end end
  local names = { "Display", "Alerts", "Sounds", "Window" }
  local pages, tabs, toggles = {}, {}, {}
  local repaintSounds, scaleText
  local function showPage(n)
    for i, pg in ipairs(pages) do
      if i == n then pg:Show() else pg:Hide() end
      local t = tabs[i]
      if i == n then t.base = { 0.45, 0.33, 0.02, 1 }; t.hover = { 0.62, 0.46, 0.04, 1 }
      else t.base = { 0.15, 0.16, 0.21, 1 }; t.hover = { 0.23, 0.25, 0.32, 1 } end
      t.paint(false)
    end
  end
  for i, nm in ipairs(names) do
    local t = G.flatButton(panel, 114, 26, "|cffffffff" .. nm .. "|r", true)
    t:SetPoint("TOPLEFT", 14 + (i - 1) * 118, -42)
    t:SetScript("OnClick", function() showPage(i) end)
    tabs[i] = t
    local pg = CreateFrame("Frame", nil, panel)
    pg:SetPoint("TOPLEFT", 14, -80)
    pg:SetSize(CW, PH - 92)
    pages[i] = pg
  end

  -- small page-building helpers; cur.y walks down the page
  local function para(pg, cur, s, color, gap)
    local fs = pg:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("TOPLEFT", 2, cur.y)
    fs:SetWidth(CW - 4)
    fs:SetJustifyH("LEFT")
    fs:SetText((color or "|cff8b93a7") .. s .. "|r")
    cur.y = cur.y - math.max(1, math.ceil(#s / 74)) * 12 - (gap or 8)
  end
  local function toggleRow(pg, cur, label, desc, isOn, setter)
    local b = G.flatButton(pg, CW, 26, "", true)
    b:SetPoint("TOPLEFT", 0, cur.y)
    b.sync = function()
      b.base = { 0.058, 0.070, 0.102, 1 }
      b.hover = { 0.100, 0.120, 0.170, 1 }
      b:SetText("|cffe8eaf0" .. label .. "|r      " .. (isOn() and "|cff7fe08aON|r" or "|cff6b7080OFF|r"))
      b.paint(false)
    end
    b:SetScript("OnClick", function() setter(not isOn()); for _, t in ipairs(toggles) do t.sync() end; G.refresh() end)
    toggles[#toggles + 1] = b
    cur.y = cur.y - 30
    para(pg, cur, desc, "|cff8b93a7", 10)
  end

  -- DISPLAY
  local c = { y = 0 }
  para(pages[1], c, "What shows on your screen besides this window. Click a line to turn it on or off.", "|cffc8cde0", 10)
  toggleRow(pages[1], c, "BiS line on item tooltips", "Adds a line to item tooltips that says if the item is best-in-slot for your spec and where it ranks on your list.",
    function() return not DB().tipOff end, function(on) callSlash(prefix .. "TIP", on and "on" or "off") end)
  toggleRow(pages[1], c, "Mini bar", "A small bar you can leave on your screen with a quick view of your gear progress. Drag it anywhere you like.",
    function() return DB().miniShown and true or false end, function(on)
      local m = G.createMini()
      if on then m:Show() else m:Hide() end
      DB().miniShown = on
    end)
  toggleRow(pages[1], c, "Count dungeon runs", "Keeps count of how many times you clear each dungeon. You can see the totals on the Runs tab.",
    function() return not DB().runsOff end, function(on) DB().runsOff = not on end)

  -- ALERTS
  c = { y = 0 }
  para(pages[2], c, "Alerts tell you when something happens that matters for your BiS list. The first switch turns all of them off at once.", "|cffc8cde0", 10)
  toggleRow(pages[2], c, "BiS alerts (master switch)", "Off means no alerts at all, whatever the lines below say.",
    function() return not DB().alertOff end, function(on) callSlash(prefix .. "ALERT", on and "on" or "off") end)
  toggleRow(pages[2], c, "Banner", "Shows the banner on screen when an alert happens.",
    function() return not DB().alertNoBanner end, function(on) DB().alertNoBanner = not on end)
  toggleRow(pages[2], c, "Sound", "Plays a sound with each alert. You choose the sounds on the Sounds tab.",
    function() return not DB().alertNoSound end, function(on) DB().alertNoSound = not on end)
  toggleRow(pages[2], c, "Loot roll warning", "Warns you when a BiS item shows up in the loot window or comes up for a roll.",
    function() return not DB().alertNoRoll end, function(on) DB().alertNoRoll = not on end)
  toggleRow(pages[2], c, "Quest reward warning", "Marks BiS items among the rewards when you pick a quest reward.",
    function() return not DB().alertNoQuest end, function(on) DB().alertNoQuest = not on end)
  toggleRow(pages[2], c, "Quest pop-up", "Pops up when a quest you take is part of a chain that leads to BiS gear.",
    function() return not DB().chainPopupOff end, function(on) DB().chainPopupOff = not on end)
  local tb = G.flatButton(pages[2], 226, 26, "Test alert", true)
  tb:SetPoint("TOPLEFT", 0, c.y)
  tb:SetScript("OnClick", function() callSlash(prefix .. "ALERT", "test") end)
  local mb = G.flatButton(pages[2], 226, 26, "Move banner", true)
  mb:SetPoint("TOPRIGHT", 0, c.y)
  mb:SetScript("OnClick", function() callSlash(prefix .. "ALERT", "move") end)
  c.y = c.y - 30
  para(pages[2], c, "Test alert shows a sample banner. Move banner lets you drag the banner to where you want it; it remembers the spot.", "|cff8b93a7", 4)

  -- SOUNDS
  c = { y = 0 }
  if FatchysClassHelper.buildSoundRows then
    local okS, ny, rp = pcall(FatchysClassHelper.buildSoundRows, pages[3], c.y, G,
      { x = 2, w = CW - 4, noHeading = true, noteH = 44,
        note = "Pick a sound for each alert and press Test to hear it. Sounds come with the addon. For 'Your own file', put an .mp3, .ogg or .wav in the addon's Sounds folder, type its name in the box under that sound, and restart WoW once so the game finds it." })
    if okS then repaintSounds = rp end
  end

  -- WINDOW
  c = { y = 0 }
  para(pages[4], c, "How big the window is and where it sits.", "|cffc8cde0", 10)
  local sc = G.flatButton(pages[4], CW, 26, "", true)
  sc:SetPoint("TOPLEFT", 0, c.y)
  scaleText = function() sc:SetText("|cffe8eaf0Window size|r      |cffffd100" .. math.floor(((tonumber(DB().scale) or 1) * 100) + 0.5) .. "%|r   (click to change)") end
  sc:SetScript("OnClick", function()
    local cur = tonumber(DB().scale) or 1
    local nxt = cur + 0.1
    if nxt > 1.31 then nxt = 0.8 end
    DB().scale = math.floor(nxt * 100 + 0.5) / 100
    applyScale()
    scaleText()
  end)
  c.y = c.y - 30
  para(pages[4], c, "Each click makes the window a little bigger, from 80% up to 130%, then starts over at 80%.", "|cff8b93a7", 10)
  local rs = G.flatButton(pages[4], CW, 26, "Reset window position and size", true)
  rs:SetPoint("TOPLEFT", 0, c.y)
  rs:SetScript("OnClick", function()
    DB().scale = 1
    applyScale()
    scaleText()
    local rb = G.ui and G.ui.resetBtn
    local fn = rb and rb:GetScript("OnClick")
    if fn then pcall(fn, rb) end
  end)
  c.y = c.y - 30
  para(pages[4], c, "Use this if the window gets lost off-screen or ends up too small or too big. It goes back to the middle at normal size.", "|cff8b93a7", 4)

  panel.sync = function()
    for _, t in ipairs(toggles) do t.sync() end
    if scaleText then scaleText() end
    if repaintSounds then repaintSounds() end
  end
  showPage(1)
  panel:Hide()
  return panel
end

-- ===== what's new: one chat line after an update =====
local function newestStamp()
  local best = ""
  local function scan(list)
    for _, line in ipairs(list or {}) do
      local d = type(line) == "string" and line:match("^(%d%d%d%d%-%d%d%-%d%d)")
      if d and d > best then best = d end
    end
  end
  scan(FatchysClassHelper.appChanges)
  for _, n in ipairs({ "GearExportData", "MageHelperData", "PriestHelperData", "WarriorHelperData", "RogueHelperData",
    "WarlockHelperData", "ShamanHelperData", "DruidHelperData", "HunterHelperData" }) do
    local t = _G[n]
    if type(t) == "table" then scan(t.changes) end
  end
  return best ~= "" and best or nil
end
local nf = CreateFrame("Frame")
nf:RegisterEvent("PLAYER_LOGIN")
nf:SetScript("OnEvent", function(self)
  self:UnregisterAllEvents()
  local function say()
    local stamp = newestStamp()
    if type(FatchysClassHelperDB) ~= "table" then FatchysClassHelperDB = {} end
    local db = FatchysClassHelperDB
    if stamp and db.seenStamp ~= stamp then
      if db.seenStamp then
        print("|cffffd100Fatchy's Gear & Class Helper (Horde):|r updated (" .. stamp .. "). Type /fatchy and click List changes to see what is new.")
      end
      db.seenStamp = stamp
    end
  end
  if C_Timer and C_Timer.After then C_Timer.After(4, function() pcall(say) end) else pcall(say) end
end)
