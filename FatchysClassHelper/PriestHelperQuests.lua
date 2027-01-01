if select(2, UnitClass("player")) ~= "PRIEST" and not FCH_PREVIEW then return end
-- PriestHelperQuests.lua : the Quests tab. Shows quest chains that reward items in the BiS dropdowns.

local Q = {}
PriestHelperQuestUI = Q

local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a = pcall(fn, ...)
  if ok then return a end
  return nil
end

local function db()
  PriestHelperCharDB = PriestHelperCharDB or {}
  PriestHelperCharDB.questOpen = PriestHelperCharDB.questOpen or {}
  return PriestHelperCharDB
end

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

local function itemCount(id)
  local fn = (C_Item and C_Item.GetItemCount) or GetItemCount
  return tonumber(try(fn, id, true)) or 0
end

local function stepIDs(step, faction)
  if step.ids then return step.ids end
  return (faction == "Horde" and step.h) or step.a or {}
end

local function anyOf(list, fn)
  for _, id in ipairs(list) do
    if fn(id) then return id end
  end
  return nil
end

-- done[i], active[i] and the index of the step to work on next (nil = chain finished)
function Q.progress(chain, faction)
  local steps = chain.steps
  local flagged, active, group = {}, {}, {}
  local g, lastPar = 0, nil
  for i, s in ipairs(steps) do
    if not (s.par and s.par == lastPar) then g = g + 1 end
    lastPar = s.par
    group[i] = g
    local list = stepIDs(s, faction)
    flagged[i] = anyOf(list, completed) ~= nil
    active[i] = anyOf(list, inLog) ~= nil
  end
  local reached = 0
  for i = 1, #steps do
    if (flagged[i] or active[i]) and group[i] > reached then reached = group[i] end
  end
  local done = {}
  for i = 1, #steps do done[i] = flagged[i] or group[i] < reached end
  local current
  for i = 1, #steps do
    if active[i] and not done[i] then current = i break end
  end
  if not current then
    for i = 1, #steps do
      if not done[i] and not steps[i].opt then current = i break end
    end
  end
  return done, active, current
end

-- item id -> { name, specs = "Holy" / "Disc" / "Shadow" ... }, built from the dropdown lists
function Q.listedItems()
  local out = {}
  local lists = (PriestHelperData and PriestHelperData.lists) or {}
  for _, pair in ipairs({ { "holy", "Holy" }, { "disc", "Disc" }, { "shadow", "Shadow" } }) do
    for _, slot in pairs(lists[pair[1]] or {}) do
      for _, o in ipairs(slot) do
        local e = out[o.id]
        if not e then e = { name = o.name, specs = {} }; out[o.id] = e end
        e.specs[pair[2]] = true
      end
    end
  end
  for _, e in pairs(out) do
    local s = {}
    if e.specs.Holy then s[#s + 1] = "Holy" end
    if e.specs.Disc then s[#s + 1] = "Disc" end
    if e.specs.Shadow then s[#s + 1] = "Shadow" end
    e.spec = table.concat(s, " + ")
  end
  return out
end

-- chains to show, each with its listed reward items and progress
function Q.build(faction)
  local listed = Q.listedItems()
  local out = {}
  for order, chain in ipairs(PriestHelperQuests or {}) do
    if not chain.faction or chain.faction == faction then
      local done, active, current = Q.progress(chain, faction)
      local items = {}
      for i, s in ipairs(chain.steps) do
        for _, id in ipairs(s.gives or {}) do
          if listed[id] then
            items[#items + 1] = { id = id, name = listed[id].name, spec = listed[id].spec, step = i,
              done = done[i], owned = itemCount(id) > 0 }
          end
        end
      end
      if #items > 0 or chain.always then
        local started, nd = false, 0
        for i = 1, #chain.steps do
          if done[i] then nd = nd + 1 end
          if done[i] or active[i] then started = true end
        end
        local owned = 0
        for _, it in ipairs(items) do if it.owned then owned = owned + 1 end end
        out[#out + 1] = { chain = chain, items = items, done = done, active = active, current = current,
          started = started, finished = current == nil or (#items > 0 and owned == #items), order = order }
      end
    end
  end
  -- chains in progress first, then not started, then finished
  table.sort(out, function(x, y)
    local bx, by = x.chain.bottom and 1 or 0, y.chain.bottom and 1 or 0   -- "bottom" chains always go last, in list order
    if bx ~= by then return bx < by end
    if bx == 1 then return x.order < y.order end
    local rx = x.finished and 3 or (x.started and 1 or 2)
    local ry = y.finished and 3 or (y.started and 1 or 2)
    if rx ~= ry then return rx < ry end
    return x.order < y.order
  end)
  return out
end

-- ===== window =====
local root, lines, nLines = nil, {}, 0
local lastParent, lastWidth

local function setColor(tex, r, g, b, a)
  if tex.SetColorTexture then tex:SetColorTexture(r, g, b, a) else tex:SetTexture(r, g, b, a) end
end

local function itemLink(id)
  local fn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  if type(fn) ~= "function" then return nil end
  local ok, name, link, quality, _, _, _, _, _, _, icon = pcall(fn, id)
  if not ok then return nil end
  return name, link, quality, icon
end

local QCOL = { [0] = "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee", "ff8000", "e6cc80" }

local function onEnter(self)
  if not self.itemID then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetHyperlink("item:" .. self.itemID)
  GameTooltip:Show()
end
local function onLeave() GameTooltip:Hide() end

local function waypoint(w)
  local text = string.format("%s %.1f %.1f %s", w.zone, w.x, w.y, w.npc or "")
  local tomtom = SlashCmdList and (SlashCmdList["TOMTOM_WAY"] or SlashCmdList["WAY"])
  if tomtom and pcall(tomtom, text) then
    print("|cff00ff00Fatchy's Gear & Class Helper:|r waypoint set: " .. text)
  else
    print("|cff00ff00Fatchy's Gear & Class Helper:|r go to " .. (w.npc or "") .. " in " .. w.zone .. " at " .. w.x .. ", " .. w.y
      .. " (install TomTom to get an arrow).")
  end
end

local function line()
  nLines = nLines + 1
  local L = lines[nLines]
  if not L then
    L = CreateFrame("Button", nil, root)
    L.bg = L:CreateTexture(nil, "BACKGROUND")
    L.bg:SetAllPoints()
    L.icon = L:CreateTexture(nil, "ARTWORK")
    L.icon:SetSize(18, 18)
    L.fs = L:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    L.fs:SetJustifyH("LEFT")
    L.fs:SetJustifyV("TOP")
    L:SetScript("OnEnter", onEnter)
    L:SetScript("OnLeave", onLeave)
    L:SetScript("OnClick", function(self)
      if self.itemID then
        local _, link = itemLink(self.itemID)
        if link and PriestHelperGX and PriestHelperGX.insertLink and PriestHelperGX.shiftDown() then
          PriestHelperGX.insertLink(link)
        elseif link and SetItemRef then
          SetItemRef("item:" .. self.itemID, link, "LeftButton")
        end
      elseif self.action then
        self.action()
      end
    end)
    lines[nLines] = L
  end
  L.itemID, L.action = nil, nil
  if not L.stripe then
    L.stripe = L:CreateTexture(nil, "ARTWORK")
    L.stripe:SetPoint("TOPLEFT", 0, 0)
    L.stripe:SetPoint("BOTTOMLEFT", 0, 0)
    L.stripe:SetWidth(4)
    L.bar = L:CreateTexture(nil, "OVERLAY")
    L.bar:SetPoint("BOTTOMLEFT", 4, 0)
    L.bar:SetHeight(3)
  end
  L.stripe:Hide()
  L.bar:Hide()
  L.bg:Hide()
  if L.c then for _, t in pairs(L.c) do t:Hide() end end
  L.icon:Hide()
  L:ClearAllPoints()
  L:Show()
  return L
end

-- places one line and returns the new y
local function put(y, width, text, opt)
  opt = opt or {}
  local L = line()
  local indent = opt.indent or 8
  L:SetPoint("TOPLEFT", root, "TOPLEFT", opt.x or 0, -y)
  L.fs:ClearAllPoints()
  local textX = indent
  if opt.icon then
    L.icon:SetTexture(opt.icon)
    L.icon:ClearAllPoints()
    L.icon:SetPoint("TOPLEFT", L, "TOPLEFT", indent, -2)
    L.icon:Show()
    textX = indent + 24
  end
  L.fs:SetPoint("TOPLEFT", L, "TOPLEFT", textX, opt.icon and -5 or -3)
  L.fs:SetWidth(width - textX - (opt.right or 8))
  L.fs:SetText(text)
  local h = math.max(opt.icon and 22 or 16, (L.fs:GetStringHeight() or 12) + 6)
  if opt.bg then
    setColor(L.bg, opt.bg[1], opt.bg[2], opt.bg[3], opt.bg[4])
    L.bg:Show()
    h = math.max(h, 22)
  end
  if opt.stripe then
    setColor(L.stripe, opt.stripe[1], opt.stripe[2], opt.stripe[3], 1)
    L.stripe:Show()
    h = math.max(h, 28)
    L.fs:ClearAllPoints()
    L.fs:SetPoint("LEFT", L, "LEFT", textX + 4, 1)
  end
  if opt.card then
    -- the same raised look as the dungeon rows: outline, body, shine, bright top edge, dark bottom edge, shadow
    h = opt.cardH or 34
    local c = L.c
    if not c then
      c = {}
      L.c = c
      c.sh = L:CreateTexture(nil, "BACKGROUND", nil, -8)
      c.edge = L:CreateTexture(nil, "BACKGROUND", nil, -7)
      c.sheen = L:CreateTexture(nil, "BORDER", nil, 0)
      c.hi = L:CreateTexture(nil, "BORDER", nil, 1)
      c.lo = L:CreateTexture(nil, "BORDER", nil, 1)
      c.gold = L:CreateTexture(nil, "BORDER", nil, 2)
    end
    local open = opt.open
    local function place(t, p1, x1, y1, p2, x2, y2, r, g, b, a)
      t:ClearAllPoints(); t:SetPoint(p1, L, p1, x1, y1); t:SetPoint(p2, L, p2, x2, y2); setColor(t, r, g, b, a); t:Show()
    end
    place(c.sh, "TOPLEFT", 1, -h, "BOTTOMRIGHT", -1, -h, 0, 0, 0, 0.30); c.sh:ClearAllPoints(); c.sh:SetPoint("TOPLEFT", L, "TOPLEFT", 1, -h); c.sh:SetPoint("TOPRIGHT", L, "TOPRIGHT", -1, -h); c.sh:SetHeight(2)
    place(c.edge, "TOPLEFT", -1, 1, "BOTTOMRIGHT", 1, -1, 0, 0, 0, 0.92)
    if open then setColor(L.bg, 0.058, 0.070, 0.102, 1) else setColor(L.bg, 0.030, 0.036, 0.054, 1) end
    L.bg:Show()
    place(c.sheen, "TOPLEFT", 0, 0, "TOPRIGHT", 0, 0, 1, 1, 1, open and 0.05 or 0.075); c.sheen:SetHeight(math.floor(h / 2))
    if open then
      place(c.gold, "TOPLEFT", 0, 0, "TOPRIGHT", 0, 0, 0.90, 0.72, 0.25, 1); c.gold:SetHeight(3)
      place(c.hi, "TOPLEFT", 0, -3, "TOPRIGHT", 0, -3, 1, 1, 1, 0.10); c.hi:SetHeight(1)
    else
      c.gold:Hide()
      place(c.hi, "TOPLEFT", 0, 0, "TOPRIGHT", 0, 0, 1, 1, 1, 0.22); c.hi:SetHeight(1)
    end
    place(c.lo, "BOTTOMLEFT", 0, 0, "BOTTOMRIGHT", 0, 0, 0, 0, 0, 0.45); c.lo:SetHeight(2)
    L.fs:ClearAllPoints()
    L.fs:SetPoint("LEFT", L, "LEFT", textX + 8, 1)
  end
  if opt.progress and opt.progress > 0 then
    setColor(L.bar, opt.stripe[1], opt.stripe[2], opt.stripe[3], 1)
    L.bar:SetWidth(math.max(1, (width - 4) * opt.progress))
    L.bar:Show()
  end
  L:SetSize(width, h)
  L.itemID, L.action = opt.itemID, opt.action
  L:EnableMouse((opt.itemID or opt.action) and true or false)
  return y + h
end

local function pickFor(step, faction)
  local p = step.pick
  if p and (p.Alliance or p.Horde) then p = p[faction] or p.Alliance end
  return p
end

local function todoFor(step, faction)
  local t = step.todo
  if type(t) == "table" then t = t[faction] or t.Alliance end
  return t or ""
end

local redraw

local function drawCard(y, width, card, faction, level)
  local chain, steps = card.chain, card.chain.steps
  local state
  if card.finished then state = "|cff00ff00DONE|r"
  elseif card.started then state = "|cffffd100IN PROGRESS: step " .. card.current .. " of " .. #steps .. "|r"
  else state = "|cffaaaaaaNOT STARTED (" .. #steps .. (#steps == 1 and " step)" or " steps)") .. "|r" end
  local doneSteps = 0
  for i = 1, #steps do if card.done[i] then doneSteps = doneSteps + 1 end end
  local color = card.finished and { 0.2, 0.85, 0.3 } or card.started and { 1, 0.82, 0 } or { 0.45, 0.48, 0.6 }
  local cdb = db()
  cdb.questFold = cdb.questFold or {}
  local folded = cdb.questFold[chain.key]
  y = put(y, width, "|cff66ccff" .. (folded and "[+]" or "[-]") .. "|r |cffffffff" .. chain.title .. "|r    " .. state,
    { card = true, open = not folded, stripe = color, progress = card.finished and 1 or doneSteps / #steps,
      action = function() cdb.questFold[chain.key] = not folded or nil; redraw() end })
  if folded then return y + 6 end

  if chain.level and level > 0 and level < chain.level then
    y = put(y, width, "|cffff6060You need level " .. chain.level .. " to start this.|r", { indent = 14 })
  end
  if chain.tickets then
    y = put(y, width, "Prize tickets you have (bags + bank): |cffffd100" .. itemCount(19182) .. " / 1200|r", { indent = 14 })
  end

  if not card.finished then
    local s = steps[card.current]
    local p = pickFor(s, faction) or { text = "" }
    if card.active[card.current] then
      y = put(y, width, "|cffffd100NOW:|r " .. s.n .. "  |cff00ff00(in your quest log)|r", { indent = 14 })
      y = put(y, width, "Do: " .. todoFor(s, faction), { indent = 26 })
    else
      y = put(y, width, "|cffffd100NEXT:|r pick up \"" .. s.n .. "\"", { indent = 14 })
      y = put(y, width, "Go to: " .. p.text, { indent = 26 })
      y = put(y, width, "Then: " .. todoFor(s, faction), { indent = 26 })
    end
    if p.zone and not card.active[card.current] then
      y = put(y, width, "|cff66ccff[ Set waypoint ]|r", { indent = 26, action = function() waypoint(p) end })
    end
    if card.current > 1 then
      local first = pickFor(steps[1], faction)
      if first then y = put(y, width, "|cff999999Chain starts at: " .. first.text .. "|r", { indent = 14 }) end
    end
  end

  if #card.items > 1 then
    y = put(y + 4, width, "|cffffd100REWARDS|r", { indent = 14 })
  end
  -- two columns when a chain gives a lot of pieces
  local cols = #card.items > 3 and 2 or 1
  local colW, rowY, rowH = math.floor(width / cols), y, y
  for n, it in ipairs(card.items) do
    local name, _, quality, icon = itemLink(it.id)
    if not name and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, it.id) end
    if not icon then
      local instant = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
      icon = try(instant, it.id) or "Interface\\Icons\\INV_Misc_QuestionMark"
    end
    local st
    if it.owned then st = chain.turnin and "" or "|cff00ff00you have it|r"
    elseif it.done then st = "|cffff6060quest done, see below|r"
    elseif #steps > 1 then st = "|cffaaaaaareward at step " .. it.step .. "|r"
    else st = "" end
    -- the item you hand in to get this reward (set per chain as turnin = { INVTYPE_x = "name::where it drops" })
    if chain.turnin then
      if it.owned or it.done then
        st = st .. "   |cff00ff00Done|r"
      else
        local loc = select(5, pcall(function() return (C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant)(it.id) end))
        local tn = loc and chain.turnin[loc]
        if tn then
          local nm, where = tn:match("^(.-)::(.*)$")
          nm = nm or tn
          local have = 0
          pcall(function() have = (C_Item and C_Item.GetItemCount or GetItemCount)(nm, true) or 0 end)
          st = st .. "   |cffffd100turn in:|r " .. (have > 0 and "|cffff4040" or "|cffffffff") .. nm .. "|r"
            .. (where and ("  |cffaaaaaa(" .. where .. ")|r") or "")
        end
      end
    end
    local x = ((n - 1) % cols) * colW
    local G = PriestHelperGX
    local curTag = (G and G.getSpec and ({ holy = "Holy", disc = "Disc", shadow = "Shadow" })[G.getSpec()]) or "Shadow"
    local mine = it.spec and it.spec:find(curTag, 1, true)
    local nameCol = mine and (QCOL[quality] or "c8c8d0") or "6b7080"
    local tagCol = mine and "66ccff" or "6b7080"
    local after = put(rowY, colW, "|cff" .. nameCol .. "[" .. (name or it.name) .. "]|r  |cff" .. tagCol .. it.spec .. "|r   " .. (mine and st or ("|cff6b7080" .. (st:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) .. "|r")),
      { icon = icon, itemID = it.id, indent = 14, x = x })
    rowH = math.max(rowH, after)
    if n % cols == 0 or n == #card.items then rowY = rowH end
    y = rowH
  end

  -- binding as the game reports it: 1 = on pickup, 4 = quest item; 0, 2 and 3 can be traded
  local function bindOf(id)
    local fn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if not fn then return nil end
    local bind = select(15, pcall(fn, id))
    return bind
  end
  local function tradeable(id)
    local b = bindOf(id)
    return b == 0 or b == 2 or b == 3
  end
  -- a reward you can buy outright: say so, whatever the quest progress is
  local buyable, missing = {}, false
  for _, it in ipairs(card.items) do
    if not it.owned then
      missing = true
      if tradeable(it.id) then buyable[#buyable + 1] = itemLink(it.id) or it.name end
    end
  end
  if #buyable > 0 then
    y = put(y + 4, width, "|cff00ff00Skip the quest: " .. table.concat(buyable, ", ") .. "|r", { indent = 14 })
    y = put(y, width, "It can be traded, so check the Auction House.", { indent = 26 })
  end
  if missing and chain.shortcut then
    y = put(y + 4, width, "|cff00ff00Shortcut:|r " .. chain.shortcut, { indent = 14 })
  end

  -- finished the quest but don't have the reward any more: say whether it can still be had
  local groups, byText = {}, {}
  for _, it in ipairs(card.items) do
    if it.done and not it.owned and not tradeable(it.id) then
      local info = (chain.againItem and chain.againItem[it.id]) or chain.again
        or { text = "I haven't checked for another way to get this yet." }
      local name = itemLink(it.id)
      local head = info.buy and "|cffffd100Quest done, but you can still get: " or "|cffff6060Not available from the quest again: "
      local text = info.text
      if bindOf(it.id) == 1 then text = text .. " It binds when picked up, so it can't be bought on the Auction House." end
      local g = byText[head .. text]
      if not g then
        g = { head = head, text = text, names = {} }
        byText[head .. text] = g
        groups[#groups + 1] = g
      end
      g.names[#g.names + 1] = name or it.name
    end
  end
  for _, g in ipairs(groups) do
    y = put(y + 4, width, g.head .. table.concat(g.names, ", ") .. "|r", { indent = 14 })
    y = put(y, width, g.text, { indent = 26 })
  end

  if chain.note then y = put(y, width, "|cff999999" .. chain.note .. "|r", { indent = 14 }) end

  if #steps > 1 then
    local open = db().questOpen[chain.key]
    y = put(y, width, "|cff66ccff" .. (open and "[-] Hide steps" or "[+] Show all " .. #steps .. " steps") .. "|r",
      { indent = 14, card = true, cardH = 24, open = open, stripe = { 0.35, 0.55, 0.85 }, action = function() db().questOpen[chain.key] = not open; redraw() end })
    if open then
      for i, s in ipairs(steps) do
        local mark, col
        if card.done[i] then mark, col = "done", "55cc55"
        elseif card.active[i] then mark, col = "in log", "ffd100"
        elseif i == card.current then mark, col = "next", "ffd100"
        else mark, col = "-", "bbbbbb" end
        local p = pickFor(s, faction)
        y = put(y, width, "|cff" .. col .. i .. ". " .. s.n .. "  [" .. mark .. "]|r"
          .. (s.opt and "  |cff999999(optional)|r" or "")
          .. (p and ("\n|cff888888from " .. p.text .. "|r") or ""), { indent = 26 })
      end
    end
  end
  return y + 10
end

local onHeight

local function draw()
  if not root then return 0 end
  for i = 1, nLines do lines[i]:Hide() end
  nLines = 0
  local width = lastWidth or 730
  local faction = try(UnitFactionGroup, "player") or "Alliance"
  local level = tonumber(try(UnitLevel, "player")) or 0
  local cards = Q.build(faction)
  local y = 4
  if #cards > 0 then
    -- summary cards: finished / in progress / not started
    local nDone, nProg, nNew = 0, 0, 0
    for _, c in ipairs(cards) do
      if c.chain.section then
        -- helpful quests are not gear chains: keep them out of the totals
      elseif c.finished then nDone = nDone + 1 elseif c.started then nProg = nProg + 1 else nNew = nNew + 1 end
    end
    local gap = 8
    local cw = math.floor((width - 2 * gap) / 3)
    local function sum(i, label, n, col)
      local h = put(y, cw, "|cff8b93a7" .. label .. "|r\n|cff" .. col .. n .. "|r", { x = (i - 1) * (cw + gap), indent = 10, bg = { 0.040, 0.048, 0.072, 1 } })
      return h
    end
    local h1 = sum(1, "CHAINS FINISHED", nDone, "7fe08a")
    local h2 = sum(2, "CHAINS IN PROGRESS", nProg, "e6b840")
    local h3 = sum(3, "CHAINS NOT STARTED", nNew, "8b93a7")
    y = math.max(h1, h2, h3) + 8
  end
  do
    local nx
    for _, c in ipairs(cards) do
      if not c.chain.section and c.started and not c.finished and c.current then nx = c break end
    end
    if not nx then
      for _, c in ipairs(cards) do
        if not c.chain.section and not c.finished and c.current then nx = c break end
      end
    end
    if nx then
      local st = nx.chain.steps[nx.current]
      local pk = pickFor(st, faction) or { text = "" }
      local body
      if nx.active[nx.current] then
        body = "|cffffd100DO THIS NEXT|r   " .. tostring(st.n) .. "  |cff8b93a7(" .. nx.chain.title .. ")|r\n" .. todoFor(st, faction)
      else
        body = "|cffffd100DO THIS NEXT|r   Pick up \"" .. tostring(st.n) .. "\"  |cff8b93a7(" .. nx.chain.title .. ")|r\nGo to: " .. tostring(pk.text) .. ". " .. todoFor(st, faction)
      end
      y = put(y, width, body, { bg = { 0.15, 0.125, 0.05, 1 }, stripe = { 1, 0.82, 0 }, indent = 12 })
      y = y + 8
    end
  end
  local lastSection
  for _, c in ipairs(cards) do
    local sec = c.chain.section
    if sec and sec ~= lastSection then
      y = put(y + 8, width, "|cffffd100" .. string.upper(sec) .. "|r", { bg = { 0.13, 0.105, 0.04, 1 }, stripe = { 1, 0.82, 0 }, indent = 10 })
      y = y + 4
    end
    lastSection = sec
    y = drawCard(y, width, c, faction, level)
  end
  if #cards == 0 then y = put(y, width, "No quest rewards in your dropdown lists right now.") end
  root:SetSize(width, y)
  return y
end

redraw = function()
  local h = draw()
  if onHeight then onHeight(h) end
end

-- draws into parent and returns the height used
function Q.render(parent, width, heightChanged)
  if not root or lastParent ~= parent then
    root = CreateFrame("Frame", nil, parent)
    root:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    lastParent = parent
  end
  lastWidth = math.max(700, tonumber(width) or 730)
  onHeight = heightChanged
  root:Show()
  return draw()
end

function Q.hide()
  if root then root:Hide() end
end
