-- FatchysFishing.lua : the Fishing tab, shared by every class.
-- It shows only for a character that has Fishing: where the trainers are, the quests, the poles, lures and camp items, and gear and perks.
-- Sources: Warcraft Wiki (Forever fishing techniques) and Wowhead Forever (Fishing overview).
local S = {}
FatchysFish = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

-- ===== does this character have Fishing, and how far along =====
local TIER_SPELLS = { 7620, 7731, 7732, 18248 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if not id then return false end
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Fishing
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Fishing" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
  end
  if tier == 0 and rank then
    tier = 1
    for i = #TIER_CAP, 1, -1 do if maxRank and maxRank >= TIER_CAP[i] then tier = i; break end end
  end
  return tier, rank, maxRank
end

function S.has()
  local tier = S.info()
  return tier > 0
end

-- ===== trainers =====
-- a trainer with no coordinates shows "(coordinates not confirmed)"
local JUNIOR = {

}
local FULL = {
  { "Armand Cromwell", "Undercity", "Magic Quarter", 80.8, 31.2 },
  { "Clyde Kellen", "Tirisfal Glades", "Brightwater Lake", 67.2, 51.0 },
  { "Kah Mistrunner", "Thunder Bluff", "Middle Tier", 56.0, 46.8 },
  { "Katoom the Angler", "The Hinterlands", "Revantusk Village", 80.2, 81.4 },
  { "Kil'Hiwana", "Ashenvale", "South of Blackfathom Deeps", 10.8, 33.6 },
  { "Lau'Tiki", "Durotar", "South of Sen'jin Village", 53.2, 81.6 },
  { "Lui'Mala", "Desolace", "Shadowprey Village", 22.6, 72.6 },
  { "Lumak", "Orgrimmar", "Valley of Honor", 69.8, 29.6 },
  { "Uthan Stillwater", "Mulgore", "Bloodhoof Village", 44.6, 60.6 },
  { "Myizz Luckycatch", "Stranglethorn Vale", "Booty Bay (both factions)", 27.6, 77.0 },
  { "Fenn Fairweather", "Zephras Isle", "Shen'dar Village (both factions)", 45.0, 48.4 },
  { "Baelann Swiftcurrent", "Zephras Isle", "Valanaar (both factions)", 63.2, 75.6 },
  { "Krix", "Riverglades", "Powderfuse Port (both factions)", 79.2, 54.6 },
}
local function join(a, b)
  local t = {}
  for _, v in ipairs(a) do t[#t + 1] = v end
  for _, v in ipairs(b) do t[#t + 1] = v end
  return t
end
local TIERS = {
  { key = "app", title = "Apprentice  (skill 1 to 75)", need = { 0, 0 }, info = "All of these trainers teach Apprentice and Journeyman (1 to 150). Fishing is a secondary profession.", list = FULL },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 10 }, info = "Taught by the same trainers. Needs skill 50 and level 10 (Wowhead rank table).", list = FULL },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 150, 0 }, info = "A book, not a trainer: Expert Fishing - The Bass and You (item 16083). It is tradable, so it may be on the Auction House. The wiki says you need skill 150 (level 20).",
    list = { { "Old Man Heming", "Stranglethorn Vale", "Booty Bay. Sells the Expert Fishing book", 27.4, 77.0 } } },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 225, 35 }, info = "A quest, not a trainer: Nat Pagle, Angler Extreme. Needs level 35 and Fishing 225.",
    list = { { "Nat Pagle", "Dustwallow Marsh", "Gives the Artisan Fishing quest", 58.6, 60.0 } } },
}

-- ===== quests (Horde can do these) =====
local QUESTS = {
  { title = "Fishing quests  (Forever)", note = "Green is done, red is not.", list = {
    { ids = { 6607 }, n = "Nat Pagle, Angler Extreme", lvltext = "level 35, needs Fishing 225", who = "Nat Pagle", zone = "Dustwallow Marsh", x = 58.6, y = 60.0, todo = "Catch 4 quest-only fish: Feralas Ahi (Feralas, southeast of Dire Maul, about 63.5, 53.6), Misty Reed Mahi Mahi (east coast of Swamp of Sorrows), Sar'theris Striker (west coast of Desolace, south of Shadowprey Village) and Savage Coast Blue Sailfin (west coast of Stranglethorn Vale). It can take several tries.", reward = "Artisan Fishing (225 to 300)" },
    { ids = { 8193 }, n = "Master Angler", lvltext = "weekly, Sundays 2 to 4 PM", who = "Stranglethorn Fishing Extravaganza", zone = "Stranglethorn Vale", noway = true, todo = "The first 250 players to hand in 40 Speckled Tastyfish win (Wowhead's Fishing guide and quest page say the first 250 players). The prize is an Arcanite Fishing Pole and an Extravagant Extravaganza Coin.", reward = "Arcanite Fishing Pole" },
  } },
}

local POLES = {
  { n = "Fishing Pole  (+0)", bar = "Fishing Pole", skill = 1, nocheck = true, src = "Fishing vendors", mats = "The basic pole" },
  { n = "Blump Family Fishing Pole  (+3)", bar = "Blump", skill = 1, nocheck = true, src = "Alliance quest in Darkshore. Horde cannot get it", mats = "Wowhead lists it at +3 for everyone" },
  { n = "Strong Fishing Pole  (+5)", bar = "Strong", skill = 10, nocheck = true, src = "Trade supplies and fishing vendors", mats = "" },
  { n = "Ravaged Fishing Pole  (+15)", bar = "Ravaged", skill = 50, nocheck = true, src = "Drop: Lord Angler, Dustwallow Marsh (new in Forever)", mats = "" },
  { n = "Big Iron Fishing Pole  (+20)", bar = "Big Iron", skill = 100, nocheck = true, src = "Shellfish Traps in Desolace. Tradable", mats = "" },
  { n = "Nat Pagle's Extreme Angler FC-5000  (+25)", bar = "Extreme Angler", skill = 100, nocheck = true, src = "Horde quest in the Hinterlands", mats = "Horde only" },
  { n = "Arcanite Fishing Pole  (+35)", bar = "Arcanite", skill = 300, nocheck = true, src = "Master Angler reward (Stranglethorn Fishing Extravaganza)", mats = "" },
}
local LURES = {
  { n = "Shiny Bauble  (+25)", bar = "Shiny Bauble", skill = 1, nocheck = true, src = "Fishing vendors. Use it below skill 25 in starter zones", mats = "" },
  { n = "Nightcrawlers  (+50)", bar = "Nightcrawlers", skill = 50, nocheck = true, src = "Tradeskill and fishing vendors", mats = "" },
  { n = "Aquadynamic Fish Lens  (+50)", bar = "Fish Lens", skill = 50, nocheck = true, src = "Tradeskill and fishing vendors", mats = "" },
  { n = "Camper's Lure  (+60)", bar = "Camper", skill = 50, nocheck = true, src = "Source not listed on Wowhead", mats = "" },
  { n = "Bright Baubles  (+75)", bar = "Bright Baubles", skill = 100, nocheck = true, src = "Tradeskill and fishing vendors", mats = "" },
  { n = "Flesh Eating Worm  (+75)", bar = "Flesh Eating Worm", skill = 100, nocheck = true, src = "Tradeskill and fishing vendors", mats = "" },
  { n = "Aquadynamic Fish Attractor  (+100)", bar = "Fish Attractor", skill = 100, nocheck = true, src = "Tradeskill and fishing vendors, or made by Engineering (150)", mats = "" },
}

local CAMP = {
  { n = "Fish Bowl", bar = "Fish Bowl", skill = 20, nocheck = true, src = "Fishing trainer", mats = "Camp item: +8% stats for everyone sitting nearby. Does not stack with Blessing of Kings" },
  { n = "Fishing Rack", bar = "Fishing Rack", skill = 140, nocheck = true, src = "Blueprint from Gelihast, Blackfathom Deeps (Forever)", mats = "Camp item: uncommon fish for an hour" },
  { n = "Fishing Hut", bar = "Fishing Hut", skill = 300, nocheck = true, src = "Blueprint from Jammal'an the Prophet, Sunken Temple (Forever)", mats = "Camp item: rare fish for an hour" },
}


local GEAR = {
  { n = "Cooked fish that add Fishing skill", v = "Loch Frenzy Delight +3, Fillet of Frenzy +5, Bristle Whisker Catfish +8, Rockscale Cod +12, Filet of Redgill +18, Spinefin Halibut +18. All come from Cooking." },
  { n = "Lucky Fishing Hat  (+5)", v = "Stranglethorn Extravaganza quest: Keefer's Angelfish." },
  { n = "Nat Pagle's Extreme Anglin' Boots  (+5)", v = "Stranglethorn Extravaganza quest: Brownell's Blue Striped Racer." },
  { n = "High Test Eternium Fishing Line  (+5)", v = "Stranglethorn Extravaganza quest: Dezian Queenfish." },
  { n = "Enchant Gloves - Fishing  (+2)", v = "Enchanting formula. Drops from murlocs in Hillsbrad Foothills." },
  { n = "Legacy talents", v = "Working Overtime, Dedicated Study and Luremaster (25 to 50% chance of an extra fish when you use a lure)." },
  { n = "Hunters", v = "Raw fish counts as meat for Feed Pet." },
  { n = "Fishing pools", v = "If the bobber misses a pool, recast quickly." },
}

-- ===== game state =====
local function completed(id)
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then return try(C_QuestLog.IsQuestFlaggedCompleted, id) and true or false end
  return try(IsQuestFlaggedCompleted, id) and true or false
end
local function inLog(id)
  if C_QuestLog and C_QuestLog.IsOnQuest then return try(C_QuestLog.IsOnQuest, id) and true or false end
  local i = try(GetQuestLogIndexByID, id)
  return (i and i > 0) and true or false
end
local function anyOf(ids, fn)
  for _, id in ipairs(ids) do if fn(id) then return true end end
  return false
end

local function charKey() return tostring(try(UnitName, "player")) .. "-" .. tostring(try(GetRealmName)) end
local function sub(name)
  if type(FatchysClassHelperDB) ~= "table" then return {} end
  FatchysClassHelperDB[name] = FatchysClassHelperDB[name] or {}
  local k = charKey()
  FatchysClassHelperDB[name][k] = FatchysClassHelperDB[name][k] or {}
  return FatchysClassHelperDB[name][k]
end

-- recipes you know: read from the open Fishing window and remembered for next time
local seen = {}
local function scan()
  local line = try(GetTradeSkillLine)
  if line and line ~= "Fishing" then return end
  local names = {}
  local n = tonumber(try(GetNumTradeSkills)) or 0
  for i = 1, n do
    local ok, name, kind = pcall(GetTradeSkillInfo, i)
    if ok and name and kind ~= "header" then names[name] = true end
  end
  if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeInfo then
    local ids = try(C_TradeSkillUI.GetAllRecipeIDs)
    if type(ids) == "table" then
      for _, id in ipairs(ids) do
        local info = try(C_TradeSkillUI.GetRecipeInfo, id)
        if type(info) == "table" and info.learned and info.name then names[info.name] = true end
      end
    end
  end
  local st = sub("fishKnown")
  for name in pairs(names) do seen[name] = true; st[name] = true end
end

-- quests with no id: remember them by name the moment you hand them in
local function noteTurnIn(questId)
  local title
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = try(C_QuestLog.GetTitleForQuestID, questId) end
  if type(title) ~= "string" then return end
  for _, g in ipairs(QUESTS) do
    for _, q in ipairs(g.list) do
      if q.n == title then sub("fishQuests")[title] = true end
    end
  end
end
do
  local ef = CreateFrame("Frame")
  for _, ev in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "QUEST_TURNED_IN" }) do pcall(ef.RegisterEvent, ef, ev) end
  ef:SetScript("OnEvent", function(_, ev, a) if ev == "QUEST_TURNED_IN" then pcall(noteTurnIn, a) else pcall(scan) end end)
end

function S.recipeKnown(r)
  if r.always and S.has() then return true end
  if seen[r.bar] or seen[r.n] or sub("fishKnown")[r.bar] or sub("fishKnown")[r.n] then return true end
  if spellKnown(r.spell) then return true end
  return false
end

-- true, false, or nil when the addon cannot tell
local function questDone(q)
  if #q.ids > 0 and anyOf(q.ids, completed) then return true end
  if q.recipes then for _, rn in ipairs(q.recipes) do if S.recipeKnown({ n = rn, bar = rn }) then return true end end end
  if sub("fishQuests")[q.n] then return true end
  if #q.ids > 0 then return false end
  return nil
end

-- ===== drawing =====
local root, rows, nRows = nil, {}, 0
local lastParent
local GOLD, MUTED, GREEN, RED, BLUE = "|cffffd100", "|cff8b93a7", "|cff7fe08a", "|cffe05050", "|cff66ccff"

local function insertLink(l)
  if not l then return end
  if ChatFrameUtil and ChatFrameUtil.InsertLink and pcall(ChatFrameUtil.InsertLink, l) then return end
  if ChatEdit_InsertLink then pcall(ChatEdit_InsertLink, l) end
end

local function waypoint(zone, x, y, who)
  local text = string.format("%s %.1f %.1f %s", zone, x, y, who or "")
  local tomtom = SlashCmdList and (SlashCmdList["TOMTOM_WAY"] or SlashCmdList["WAY"])
  if tomtom and pcall(tomtom, text) then
    print("|cff00ff00Fatchy's Gear & Class Helper:|r waypoint set: " .. text)
  else
    print("|cff00ff00Fatchy's Gear & Class Helper:|r go to " .. (who or "") .. " in " .. zone .. " at " .. x .. ", " .. y .. " (install TomTom to get an arrow).")
  end
end

local function row()
  nRows = nRows + 1
  local b = rows[nRows]
  if not b then
    b = CreateFrame("Button", nil, root)
    b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    b.fs:SetJustifyH("LEFT")
    b.fs:SetJustifyV("TOP")
    b.fs:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    b.hl = b:CreateTexture(nil, "BACKGROUND")
    b.hl:SetAllPoints()
    if b.hl.SetColorTexture then b.hl:SetColorTexture(1, 1, 1, 0.07) else b.hl:SetTexture(1, 1, 1, 0.07) end
    b.hl:Hide()
    local function tex(layer, r, g, bl, a)
      local t = b:CreateTexture(nil, layer)
      if t.SetColorTexture then t:SetColorTexture(r, g, bl, a) else t:SetTexture(r, g, bl, a) end
      t:Hide()
      return t
    end
    b.csh = tex("BACKGROUND", 0, 0, 0, 0.45)
    b.cedge = tex("BACKGROUND", 0, 0, 0, 0.92)
    b.cbg = tex("BACKGROUND", 0.058, 0.070, 0.102, 1)
    b.csheen = tex("BACKGROUND", 1, 1, 1, 0.08)
    b.chi = tex("BORDER", 1, 1, 1, 0.22)
    b.clo = tex("BORDER", 0, 0, 0, 0.45)
    b.cacc = tex("BORDER", 0.90, 0.72, 0.25, 1)
    b.cstripe = tex("ARTWORK", 0.90, 0.72, 0.25, 1)
    b.fs2 = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.fs2:SetJustifyH("RIGHT")
    b.fs2:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, -1)
    b:SetScript("OnEnter", function(self)
      if self.act or self.tipfn then self.hl:Show() end
      if self.tipfn then pcall(self.tipfn, self) end
    end)
    b:SetScript("OnLeave", function(self) self.hl:Hide(); if self.tipfn and GameTooltip then pcall(GameTooltip.Hide, GameTooltip) end end)
    b:SetScript("OnClick", function(self)
      if self.act then self.act() end
    end)
    rows[nRows] = b
  end
  b.act = nil
  b.tipfn = nil
  if b.fs2 then b.fs2:SetText("") end
  b.hl:Hide()
  for _, k in ipairs({ "csh", "cedge", "cbg", "csheen", "chi", "clo", "cacc", "cstripe" }) do if b[k] then b[k]:Hide() end end
  return b
end

-- one text line, wrapped to the width; returns the new y
local function put(y, width, text, opts)
  opts = opts or {}
  local indent = opts.indent or 0
  local b = row()
  local w = math.max(60, width - indent - 12)
  b:ClearAllPoints()
  b:SetPoint("TOPLEFT", root, "TOPLEFT", 10 + indent, -y)
  b.fs:SetWidth(opts.right and math.floor(w * 0.56) or w)
  if b.fs.SetWordWrap then b.fs:SetWordWrap(not opts.right) end
  if opts.right then
    b.fs2:SetWidth(math.floor(w * 0.43))
    if b.fs2.SetWordWrap then b.fs2:SetWordWrap(false) end
    b.fs2:SetText(opts.right)
  end
  if opts.small and _G.GameFontHighlightSmall then b.fs:SetFontObject(_G.GameFontHighlightSmall)
  elseif opts.big and _G.GameFontNormalLarge then b.fs:SetFontObject(_G.GameFontNormalLarge)
  elseif _G.GameFontHighlight then b.fs:SetFontObject(_G.GameFontHighlight) end
  b.fs:SetText(text)
  local h = tonumber(try(function() return b.fs:GetStringHeight() end)) or 16
  if h < 14 then h = 14 end
  if opts.right then h = 16 end
  b.fs:ClearAllPoints()
  b.fs:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
  if opts.card and b.cbg then
    h = h + 8
    b.fs:SetPoint("TOPLEFT", b, "TOPLEFT", 6, -4)
    b.fs:SetWidth(w - 12)
    local ac = opts.accent or { 0.90, 0.72, 0.25 }
    local function box(t, l, tp, r, bt)
      t:ClearAllPoints(); t:SetPoint("TOPLEFT", b, "TOPLEFT", l, tp); t:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", r, bt); t:Show()
    end
    box(b.csh, -5, -3, 7, -5)
    box(b.cedge, -6, 2, 6, -2)
    box(b.cbg, -5, 1, 5, -1)
    if b.cbg.SetColorTexture then
      if opts.isOpen then b.cbg:SetColorTexture(0.058, 0.070, 0.102, 1) else b.cbg:SetColorTexture(0.030, 0.036, 0.054, 1) end
    end
    box(b.csheen, -5, 1, 5, -math.floor(h / 2))
    b.chi:ClearAllPoints(); b.chi:SetPoint("TOPLEFT", b, "TOPLEFT", -5, 1); b.chi:SetPoint("TOPRIGHT", b, "TOPRIGHT", 5, 1); b.chi:SetHeight(1); b.chi:Show()
    b.clo:ClearAllPoints(); b.clo:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", -5, -1); b.clo:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 5, -1); b.clo:SetHeight(2); b.clo:Show()
    b.cacc:ClearAllPoints(); b.cacc:SetPoint("TOPLEFT", b, "TOPLEFT", -5, 1); b.cacc:SetPoint("TOPRIGHT", b, "TOPRIGHT", 5, 1); b.cacc:SetHeight(3)
    if b.cacc.SetColorTexture then b.cacc:SetColorTexture(0.90, 0.72, 0.25, 1) end
    if opts.isOpen then b.cacc:Show() else b.cacc:Hide() end
    b.cstripe:ClearAllPoints(); b.cstripe:SetPoint("TOPLEFT", b, "TOPLEFT", -5, 0); b.cstripe:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", -5, 0); b.cstripe:SetWidth(3)
    if b.cstripe.SetColorTexture then b.cstripe:SetColorTexture(ac[1], ac[2], ac[3], 1) end
    b.cstripe:Show()
  end
  b:SetSize(w, h)
  if opts.act then b.act = opts.act end
  if opts.tip then b.tipfn = opts.tip end
  b:Show()
  return y + h + (opts.gap or 2)
end

function S.hide()
  if root then root:Hide() end
end

local function coordText(x, y) return string.format("%.1f, %.1f", x, y) end

local function trainerRows(y, width, list, mark)
  for _, t in ipairs(list) do
    local name, zone, subz, x, yy = t[1], t[2], t[3], t[4], t[5]
    local where = x and ("  (" .. coordText(x, yy) .. ")") or "  (coordinates not confirmed)"
    local line = (mark and (GREEN .. "> |r") or "") .. "|cffffffff" .. name .. "|r  " .. MUTED .. zone .. ", " .. subz .. where .. "|r"
    y = put(y, width, line, { indent = 14, act = x and function() waypoint(zone, x, yy, name) end or nil })
  end
  return y
end

-- the next tier this character can go to, as a line of text
local function nextLine(tier, rank)
  if tier >= 4 then return GREEN .. "You have Artisan Fishing, the top tier.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill = nt.need[1]
  local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
  if rank and rank < needSkill then
    return "|cffe6b840Next tier (" .. NAMES[nt.key] .. ") needs Fishing " .. needSkill .. " (you have " .. rank .. ").|r", nt.key
  end
  return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(key)
  if openSess[key] ~= nil then return openSess[key] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.fishOpen
  return (type(db) == "table" and db[key]) and true or false
end
local function setTierOpen(key, v)
  openSess[key] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.fishOpen = FatchysClassHelperDB.fishOpen or {}
    FatchysClassHelperDB.fishOpen[key] = v
  end
end

-- a clickable [+]/[-] header; returns the new y and whether it is open
local function fold(y, width, key, label, note, opts)
  local isOpen = tierOpen(key)
  opts = opts or {}
  opts.card = true
  opts.isOpen = isOpen
  opts.act = function() setTierOpen(key, not tierOpen(key)); if lastArgs then S.render(lastArgs[1], lastArgs[2], lastArgs[3]) end end
  y = put(y, width, (isOpen and "|cffffffff[-]|r " or "|cffffffff[+]|r ") .. label .. (note and ("  " .. MUTED .. note .. "|r") or ""), opts)
  return y, isOpen
end

local function smeltTip(self, r, have)
  if not GameTooltip then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(r.n, 1, 0.83, 0.37)
  if r.nocheck then elseif have then GameTooltip:AddLine("You know this", 0.5, 0.88, 0.54) else GameTooltip:AddLine("You do not know this yet", 0.88, 0.31, 0.31) end
  if r.skill then GameTooltip:AddLine("Needs Fishing skill " .. r.skill, 0.6, 0.65, 0.7) end
  if r.col then GameTooltip:AddLine("Skill-up colors (orange / yellow / green / grey): " .. r.col, 0.6, 0.65, 0.7, true) end
  if r.mats then GameTooltip:AddLine("Uses: " .. r.mats, 0.85, 0.85, 0.9, true) end
  GameTooltip:AddLine("Where: " .. r.src, 0.6, 0.65, 0.7, true)
  GameTooltip:Show()
end

local function veinTip(self, v, canMine)
  if not GameTooltip then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(v.n, 1, 0.83, 0.37)
  if canMine == true then GameTooltip:AddLine("Your skill can mine this", 0.5, 0.88, 0.54) elseif canMine == false then GameTooltip:AddLine("Your skill is too low to mine this yet", 0.88, 0.31, 0.31) end
  GameTooltip:AddLine("Needs Fishing skill " .. v.min, 0.6, 0.65, 0.7)
  GameTooltip:AddLine("Skill-up colors (orange / yellow / green / grey): " .. v.col, 0.6, 0.65, 0.7, true)
  GameTooltip:AddLine("Gives: " .. v.gives, 0.85, 0.85, 0.9, true)
  GameTooltip:AddLine("Where: " .. v.where, 0.6, 0.65, 0.7, true)
  GameTooltip:Show()
end

function S.render(parent, width, setHeight)
  width = tonumber(width) or 800
  lastArgs = { parent, width, setHeight }
  if not root or lastParent ~= parent then
    if root then root:Hide() end
    root = CreateFrame("Frame", nil, parent)
    root:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    root:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    rows, nRows = {}, 0
    lastParent = parent
  end
  root:SetHeight(10)
  root:Show()
  for _, r in ipairs(rows) do r:Hide() end
  nRows = 0

  local tier, rank, maxRank = S.info()
  local y = 8
  y = put(y, width, GOLD .. "FISHING|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Fishing on this character.|r")
  else
    local tname = ({ "Apprentice", "Journeyman", "Expert", "Artisan" })[tier]
    local sk = rank and (rank .. " / " .. (maxRank or TIER_CAP[tier])) or ("up to " .. TIER_CAP[tier])
    y = put(y, width, "Your skill: |cffffffff" .. sk .. "|r   " .. MUTED .. "(" .. tname .. ")|r", { gap = 2 })
    local txt, nextKey = nextLine(tier, rank)
    y = put(y, width, txt, { gap = 6 })
    y = put(y, width, MUTED .. "Click any line with a place on it to set a waypoint (needs the TomTom addon, otherwise it prints where to go).|r", { small = true, gap = 8 })

    local open1
    y, open1 = fold(y + 4, width, "sec:trainers", GOLD .. "TRAINERS|r", nil, { big = true, gap = 8 })
    if open1 then
      y = put(y, width, MUTED .. "Learn each tier in turn. The green > marks where your next tier is taught. Fishing is a secondary profession, so it does not use a profession slot.|r", { small = true, gap = 6 })
      for _, t in ipairs(TIERS) do
        local isNext = (t.key == nextKey)
        local o
        y, o = fold(y + 2, width, "tr:" .. t.title, (isNext and (GREEN .. "> ") or "|cffe6b840") .. t.title .. "|r", nil, { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
        if o then
          y = put(y, width, MUTED .. t.info .. "|r", { indent = 14, small = true, gap = 2 })
          y = trainerRows(y, width, t.list, isNext)
        end
      end
    end

    local open2
    y, open2 = fold(y + 12, width, "sec:quests", GOLD .. "QUESTS|r", nil, { big = true, gap = 8 })
    if open2 then
      y = put(y, width, MUTED .. "Quests a Horde can do. |r" .. GREEN .. "Green|r" .. MUTED .. " is done, |r" .. RED .. "red|r" .. MUTED .. " is not done. Grey means the addon cannot tell if you did it before; it notes it the moment you hand it in from now on.|r", { small = true, gap = 6 })
      for _, g in ipairs(QUESTS) do
        local gDone, gKnown = 0, 0
        for _, q in ipairs(g.list) do
          local d = questDone(q)
          if d ~= nil then gKnown = gKnown + 1 end
          if d then gDone = gDone + 1 end
        end
        local o
        y, o = fold(y + 4, width, "qg:" .. g.title, "|cffe6b840" .. g.title .. "|r", gDone .. " of " .. #g.list .. " done", { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
        if o and g.note then y = put(y, width, MUTED .. g.note .. "|r", { indent = 14, small = true, gap = 4 }) end
        for _, q in ipairs(o and g.list or {}) do
          local done = questDone(q)
          local tag = ""
          if not done and #q.ids > 0 and anyOf(q.ids, inLog) then tag = BLUE .. "[in log]  |r" end
          local col = (done == true and GREEN) or (done == false and RED) or "|cff9aa1b3"
          local when = q.lvltext or ("level " .. q.lvl)
          local where = "Start: " .. q.who .. ", " .. q.zone .. (q.x and (" (" .. coordText(q.x, q.y) .. ")") or "")
          local head = tag .. col .. q.n .. "|r  " .. MUTED .. when .. "|r"
          local act = (q.x and not q.noway) and function() waypoint(q.zone, q.x, q.y, q.who) end or nil
          y = put(y, width, head, { indent = 14, act = act, gap = 0 })
          y = put(y, width, MUTED .. where .. "|r", { indent = 28, small = true, act = act, gap = 0 })
          y = put(y, width, MUTED .. q.todo .. (q.reward and ("  Reward: " .. q.reward .. ".") or "") .. "|r", { indent = 28, small = true, gap = 4 })
        end
      end
    end

    local open3
    y, open3 = fold(y + 12, width, "sec:smelt", GOLD .. "POLES, LURES AND CAMP ITEMS|r", nil, { big = true, gap = 8 })
    if open3 then
      local anyScan = next(seen) ~= nil or next(sub("fishKnown")) ~= nil
      local OK_ICON, NO_ICON = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t", "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"
      y = put(y, width, OK_ICON .. MUTED .. " you know it   |r" .. NO_ICON .. MUTED .. " you do not.  The number is the Fishing skill it needs and the right side says where you get it. There is no check mark because Fishing has no recipe window; the number in brackets is the skill bonus." .. (anyScan and "" or "  ") .. "|r", { small = true, gap = 6 })
      for gi, grp in ipairs({ { "Fishing poles", POLES }, { "Lures (temporary)", LURES }, { "Camp items (new in Forever)", CAMP } }) do
        local known = 0
        for _, r in ipairs(grp[2]) do if S.recipeKnown(r) then known = known + 1 end end
        local o
        y, o = fold(y + 6, width, "sm:" .. grp[1], "|cffe6b840" .. grp[1] .. "|r", known .. " of " .. #grp[2] .. " known", { indent = 4, gap = 5 })
        for _, r in ipairs(o and grp[2] or {}) do
          local have = S.recipeKnown(r)
          local srcCol = r.src:find("^Source not") and "|cff6b7080" or MUTED
          y = put(y, width, (r.nocheck and "" or ((have and OK_ICON or NO_ICON) .. " ")) .. "|cffffd45e" .. r.n .. "|r  " .. MUTED .. r.skill .. "|r", {
            indent = 14, gap = 0, right = srcCol .. r.src .. "|r",
            tip = function(self) smeltTip(self, r, have) end })
        end
      end
    end

    local open5
    y, open5 = fold(y + 12, width, "sec:gear", GOLD .. "FISHING GEAR AND PERKS|r", nil, { big = true, gap = 8 })
    if open5 then
      for _, g in ipairs(GEAR) do
        y = put(y, width, "|cffffd45e" .. g.n .. "|r  " .. MUTED .. g.v .. "|r", { indent = 14, small = true, gap = 3 })
      end
    end
    y = put(y + 6, width, MUTED .. "Sources: Warcraft Wiki (Forever fishing techniques) and Wowhead Forever (Fishing overview). Camper's Lure (+60 fishing, needs skill 50) has no source listed on Wowhead.|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
