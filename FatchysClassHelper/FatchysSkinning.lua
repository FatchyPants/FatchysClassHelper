-- FatchysSkinning.lua : the Skinning tab, shared by every class.
-- It shows only for a character that has Skinning. Sources: Warcraft Wiki (Forever pages), Warcraft Tavern, RankedBoost,
-- wow-professions.com, Icy Veins, MetaBot and Method.gg. Anything a source did not say is marked "not confirmed".

local S = {}
FatchysSkin = S

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

local TIER_SPELLS = { 8613, 8617, 8618, 10768 } -- Apprentice, Journeyman, Expert, Artisan
local TIER_CAP = { 75, 150, 225, 300 }

local function spellKnown(id)
  if not id then return false end
  if IsPlayerSpell and try(IsPlayerSpell, id) then return true end
  if IsSpellKnown and try(IsSpellKnown, id) then return true end
  return false
end

-- returns tier (0 to 4), rank, maxRank; tier 0 with nothing else means no Skinning
function S.info()
  local tier = 0
  for i, id in ipairs(TIER_SPELLS) do if spellKnown(id) then tier = i end end
  local rank, maxRank
  local n = try(GetNumSkillLines) or 0
  for i = 1, n do
    local ok, name, isHeader, _, r, _, _, m = pcall(GetSkillLineInfo, i)
    if ok and name == "Skinning" and not isHeader then rank, maxRank = tonumber(r), tonumber(m); break end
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

local function join(a, b)
  local t = {}
  for _, v in ipairs(a) do t[#t + 1] = v end
  for _, v in ipairs(b) do t[#t + 1] = v end
  return t
end

-- ===== trainers =====
-- Skinning needs no level in Forever. A trainer with no coordinates shows "(coordinates not confirmed)".
local JUNIOR = {
  { "Kagil", "Durotar", "The Den, Valley of Trials", 40.8, 67.8 },
  { "Nawka Wildsong", "Mulgore", "Camp Narache", 44.6, 76.8 },
  { "Margaret Weaver", "Tirisfal Glades", "Deathknell, upstairs in the back room", 32.6, 65.6 },
}
local FULL = {
  { "Thuwd", "Orgrimmar", "The Drag, Kodohide Leatherworkers", 63.2, 45.2 },
  { "Mooranta", "Thunder Bluff", "Middle Rise", 44.6, 43.0 },
  { "Killian Hagey", "Undercity", "Rogues' Quarter", 70.8, 58.8 },
  { "Yonn Deepcut", "Mulgore", "Bloodhoof Village", 45.6, 57.8 },
  { "Dranh", "The Barrens", "Camp Taurajo", 45.0, 59.0 },
  { "Rand Rhobart", "Tirisfal Glades", "Southeast of Brill, near Death's Watch Waystation", 65.5, 60.1 },
  { "Malux", "Desolace", "Shadowprey Village", 23.2, 69.8 },
  { "Kulleg Stonehorn", "Feralas", "Camp Mojache, main building across from the inn", 74.5, 43.0 },
  { "Ishlee Breezewhisper", "Zephras Isle", "Valanaar (both factions)", 59.5, 76.0 },
  { "Mendalass Tattermend", "Zephras Isle", "Shen'dar Village, inside the inn (both factions)", 43.2, 43.4 },
}
local TIERS = {
  { key = "app", title = "Apprentice  (skill 1 to 75)", need = { 0, 0 }, info = "Costs about 10 copper. No level needed. The three Junior trainers only teach this tier.", list = join(JUNIOR, FULL) },
  { key = "jour", title = "Journeyman  (skill 75 to 150)", need = { 50, 0 }, info = "Needs Skinning 50. About 5 silver. Only the full trainers teach it.", list = FULL },
  { key = "exp", title = "Expert  (skill 150 to 225)", need = { 125, 0 }, info = "Needs Skinning 125. About 50 silver. Only the full trainers teach it.", list = FULL },
  { key = "art", title = "Artisan  (skill 225 to 300)", need = { 200, 0 }, info = "Needs Skinning 200. About 5 gold. Only the full trainers teach it.", list = FULL },
}

-- ===== quests =====
local QUESTS = {
  { title = "Skinning quests  (Forever)", list = {
    { ids = { 95508 }, n = "Unwelcome Guests", lvl = 18, who = "Walton", zone = "The Barrens, north", x = 42.0, y = 11.4,
      todo = "Horde only, needs level 14. Comes after Trouble in the Valley. You pick one reward: the Keen Skinning Knife, Wildgore Greatsword or Walton's Second-Favorite Gun. The knife gives you the Keen Skinning Knife. At 77 Skinning it puts a level 18 raptor within reach; you do not have to equip it to skin, only to get its +3.", reward = "Keen Skinning Knife (+3 Skinning)" },
  } },
}

-- ===== what your skill can skin =====
-- a creature's level sets the skill you need: level 1 to 10 needs 1, level 11 to 20 needs (level - 10) x 10, level 21 and up needs level x 5
local function need(lv)
  if lv <= 10 then return 1 end
  if lv <= 20 then return (lv - 10) * 10 end
  return lv * 5
end
local function maxLevel(skill)
  local lv = 10
  for i = 1, 70 do if need(i) <= skill then lv = i end end
  return lv
end
local LEVELS = { 10, 12, 15, 18, 20, 25, 30, 35, 40, 45, 50, 55, 60 }

-- ===== camp items =====
local CAMP = {
  { n = "Camp Chair", skill = 20, v = "Gives nearby players +2% critical strike (does not stack with Moonkin Aura). Taught by the Skinning trainers. Needs 3 Light Leather and 2 Simple Wood." },
  { n = "Field Guide", skill = 140, v = "Gives you Track Beasts. Drops from Lady Anacondra in Wailing Caverns." },
  { n = "Trapper's Workbench", skill = 300, v = "Holds one trap." },
}

-- ===== gear and perks =====
local GEAR = {
  { n = "Skinning Knife", v = "Keep one in your bags to skin. You do not have to equip it. Sold by trade goods and leatherworking vendors." },
  { n = "Keen Skinning Knife  (+3 Skinning)", v = "Reward of the quest Unwelcome Guests in The Barrens (Horde). Equip it for the +3." },
  { n = "Enchant Gloves - Skinning  (+5)", v = "Enchanting recipe (skill 200)." },
  { n = "Enchant Gloves - Advanced Skinning  (+10)", v = "Enchanting recipe (skill 250)." },
  { n = "New materials", v = "Fel Leather and Fel Hide, and the scarce Pristine Leather, Pristine Hide and Pristine Scale." },
  { n = "Bountiful Harvest", v = "Legacy talent: 20 to 100% more scarce materials from beasts." },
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

local function noteTurnIn(questId)
  local title
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then title = try(C_QuestLog.GetTitleForQuestID, questId) end
  if type(title) ~= "string" then return end
  for _, g in ipairs(QUESTS) do
    for _, q in ipairs(g.list) do
      if q.n == title then sub("skinQuests")[title] = true end
    end
  end
end
do
  local ef = CreateFrame("Frame")
  pcall(ef.RegisterEvent, ef, "QUEST_TURNED_IN")
  ef:SetScript("OnEvent", function(_, ev, a) pcall(noteTurnIn, a) end)
end

-- true, false, or nil when the addon cannot tell
local function questDone(q)
  if #q.ids > 0 and anyOf(q.ids, completed) then return true end
  if sub("skinQuests")[q.n] then return true end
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
  if tier >= 4 then return GREEN .. "You have Artisan Skinning, the top tier.|r", nil end
  local nt = TIERS[tier + 1]
  local needSkill = nt.need[1]
  local NAMES = { app = "Apprentice", jour = "Journeyman", exp = "Expert", art = "Artisan" }
  if rank and rank < needSkill then
    return "|cffe6b840Next tier (" .. NAMES[nt.key] .. ") needs Skinning " .. needSkill .. " (you have " .. rank .. ").|r", nt.key
  end
  return GREEN .. "Next: you can train " .. NAMES[nt.key] .. " now.|r", nt.key
end

local lastArgs
local openSess = {}
local function tierOpen(key)
  if openSess[key] ~= nil then return openSess[key] end
  local db = type(FatchysClassHelperDB) == "table" and FatchysClassHelperDB.skinOpen
  return (type(db) == "table" and db[key]) and true or false
end
local function setTierOpen(key, v)
  openSess[key] = v
  if type(FatchysClassHelperDB) == "table" then
    FatchysClassHelperDB.skinOpen = FatchysClassHelperDB.skinOpen or {}
    FatchysClassHelperDB.skinOpen[key] = v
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
  y = put(y, width, GOLD .. "SKINNING|r", { big = true, gap = 4 })
  if tier == 0 then
    y = put(y, width, MUTED .. "You do not have Skinning on this character.|r")
  else
    local tname = ({ "Apprentice", "Journeyman", "Expert", "Artisan" })[tier]
    local sk = rank and (rank .. " / " .. (maxRank or TIER_CAP[tier])) or ("up to " .. TIER_CAP[tier])
    y = put(y, width, "Your skill: |cffffffff" .. sk .. "|r   " .. MUTED .. "(" .. tname .. ")|r", { gap = 2 })
    if rank then
      y = put(y, width, "You can skin creatures up to level |cffffffff" .. maxLevel(rank) .. "|r with your skill.", { gap = 2 })
    end
    local txt, nextKey = nextLine(tier, rank)
    y = put(y, width, txt, { gap = 6 })
    y = put(y, width, MUTED .. "Click any line with a place on it to set a waypoint (needs the TomTom addon, otherwise it prints where to go).|r", { small = true, gap = 8 })

    local open1
    y, open1 = fold(y + 4, width, "sec:trainers", GOLD .. "TRAINERS|r", nil, { big = true, gap = 8 })
    if open1 then
      y = put(y, width, MUTED .. "Learn each tier in turn. The green > marks where your next tier is taught. Skinning needs no level in Forever.|r", { small = true, gap = 6 })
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
      y = put(y, width, MUTED .. "|r" .. GREEN .. "Green|r" .. MUTED .. " is done, |r" .. RED .. "red|r" .. MUTED .. " is not done. Grey means the addon cannot tell if you did it before; it notes it the moment you hand it in from now on.|r", { small = true, gap = 6 })
      for _, g in ipairs(QUESTS) do
        local o
        y, o = fold(y + 4, width, "qg:" .. g.title, "|cffe6b840" .. g.title .. "|r", nil, { indent = 4, gap = 4, accent = { 0.35, 0.55, 0.85 } })
        for _, q in ipairs(o and g.list or {}) do
          local done = questDone(q)
          local col = (done == true and GREEN) or (done == false and RED) or "|cff9aa1b3"
          local head = col .. q.n .. "|r  " .. MUTED .. "level " .. q.lvl .. "|r"
          y = put(y, width, head, { indent = 14, gap = 0 })
          y = put(y, width, MUTED .. "Start: " .. q.who .. ", " .. q.zone .. "|r", { indent = 28, small = true, gap = 0 })
          y = put(y, width, MUTED .. q.todo .. (q.reward and ("  Reward: " .. q.reward .. ".") or "") .. "|r", { indent = 28, small = true, gap = 4 })
        end
      end
    end

    local open3
    y, open3 = fold(y + 12, width, "sec:levels", GOLD .. "WHAT YOUR SKILL CAN SKIN|r", nil, { big = true, gap = 8 })
    if open3 then
      y = put(y, width, GREEN .. "Green|r" .. MUTED .. " is a creature level your skill can skin now, |r" .. RED .. "red|r" .. MUTED .. " needs more skill. Level 1 to 10 needs 1 skill, level 11 to 20 needs (level - 10) x 10, and level 21 and up needs level x 5. Skinning only works on beasts.|r", { small = true, gap = 6 })
      for _, lv in ipairs(LEVELS) do
        local nd = need(lv)
        local can = rank and (rank >= nd) or nil
        local col = (can == true and GREEN) or (can == false and RED) or "|cffffd45e"
        y = put(y, width, col .. "Creature level " .. lv .. "|r", { indent = 14, gap = 0, right = MUTED .. "needs Skinning " .. nd .. "|r" })
      end
    end

    local open4
    y, open4 = fold(y + 12, width, "sec:camp", GOLD .. "CAMP ITEMS|r", nil, { big = true, gap = 8 })
    if open4 then
      y = put(y, width, MUTED .. "|r" .. GREEN .. "Green|r" .. MUTED .. " means your skill has reached what it needs.|r", { small = true, gap = 6 })
      for _, c in ipairs(CAMP) do
        local ok = rank and (rank >= c.skill) or nil
        local col = (ok == true and GREEN) or (ok == false and RED) or "|cffffd45e"
        y = put(y, width, col .. c.n .. "|r  " .. MUTED .. "skill " .. c.skill .. "|r", { indent = 14, gap = 0 })
        y = put(y, width, MUTED .. c.v .. "|r", { indent = 28, small = true, gap = 4 })
      end
    end

    local open5
    y, open5 = fold(y + 12, width, "sec:gear", GOLD .. "SKINNING GEAR AND PERKS|r", nil, { big = true, gap = 8 })
    if open5 then
      for _, g in ipairs(GEAR) do
        y = put(y, width, "|cffffd45e" .. g.n .. "|r  " .. MUTED .. g.v .. "|r", { indent = 14, small = true, gap = 3 })
      end
    end
    y = put(y + 6, width, MUTED .. "Sources: Warcraft Wiki (Forever skinning techniques), wow-professions.com, Method.gg, Warcraft Tavern and dving.net. Quest givers and coordinates not confirmed are marked.|r", { small = true })
  end
  y = y + 20
  root:SetHeight(y)
  if setHeight then pcall(setHeight, y) end
  return y
end
