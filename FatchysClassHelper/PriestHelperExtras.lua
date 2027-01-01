if select(2, UnitClass("player")) ~= "PRIEST" and not FCH_PREVIEW then return end
-- PriestHelperExtras.lua : Settings panel, caps bars, Talents and Progress tabs, change badge.
-- Lives in its own file because PriestHelper.lua is at Lua's limit of 200 top-level locals.
local G = PriestHelperGX
G.MARKS = {
  shadow = { "Shadow Focus", "Shadow Weaving", "Dark Inspiration", "Darkness", "Shadowform", "Devouring Contagion", "Improved Mind Flay",
    "Vampiric Embrace", "Shadow Reach", "Silence", "Mind Flay", "Spirit Tap", "Improved Shadow Word: Pain" },
  holy = { "Spiritual Guidance", "Spiritual Healing", "Litany of Light", "Improved Healing", "Holy Nova", "Improved Renew",
    "Spirit of Redemption", "Prayer of Mending", "Searing Light", "Inspiration", "Twilight Focus" },
  disc = { "Power in Light", "Renewed Hope", "Divine Aegis", "Power Infusion", "Improved Power Word: Shield", "Soul Warding",
    "Penance", "Mental Agility", "Holy Precision" },
}
G.SPECNAME = { holy = "Holy", disc = "Discipline", shadow = "Shadow" }
if not G then return end
G.onFrame = G.onFrame or {}
G.afterRefresh = G.afterRefresh or {}

local function DB() return G.DB() end
local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c = pcall(fn, ...)
  if ok then return a, b, c end
  return nil
end
local GOLD, MUTED, TXT = "|cffffd100", "|cff8b90a0", "|cffe8eaf0"
local GREEN, RED, ORANGE = "|cff4ade80", "|cffff7b7b", "|cffffa500"

-- ===== "new changes" badge on the List changes button =====
local function changeLines()
  local out = {}
  for _, c in ipairs((PriestHelperData and PriestHelperData.changes) or {}) do out[#out + 1] = tostring(c) end
  for _, c in ipairs((FatchysClassHelper and FatchysClassHelper.appChanges) or {}) do out[#out + 1] = tostring(c) end
  return out
end
local function newChangeCount()
  local db = DB()
  if db.chgSeen == nil then return 0 end
  local n = 0
  for _, c in ipairs(changeLines()) do if not db.chgSeen[c] then n = n + 1 end end
  return n
end
function G.markChangesSeen()
  local seen = {}
  for _, c in ipairs(changeLines()) do seen[c] = true end
  DB().chgSeen = seen
  G.updateBadge()
end
function G.updateBadge()
  local b = G.ui and G.ui.chgBtn
  if not b then return end
  local n = newChangeCount()
  if n > 0 then
    b.base = { 0.45, 0.33, 0.02, 1 }
    b.hover = { 0.62, 0.46, 0.04, 1 }
    b:SetText("|cffffffffList changes (" .. n .. " new)|r")
  else
    b.base = { 0.15, 0.16, 0.21, 1 }
    b.hover = { 0.23, 0.25, 0.32, 1 }
    b:SetText("List changes")
  end
  b.paint(false)
end

-- ===== Settings panel =====
local panel
local function paintToggle(b, label, on)
  b.base = { 0.058, 0.070, 0.102, 1 }
  b.hover = { 0.100, 0.120, 0.170, 1 }
  b:SetText("|cffe8eaf0" .. label .. "|r   " .. (on and "|cff7fe08aOn|r" or "|cff6b7080Off|r"))
  b.paint(false)
end
local function callSlash(cmd, arg) if SlashCmdList and SlashCmdList[cmd] then pcall(SlashCmdList[cmd], arg) end end

local function applyScale()
  local f = G.frame
  if not f then return end
  local sc = tonumber(DB().scale) or 1
  f:SetScale(sc)
end

local function buildPanel()
  if panel then return panel end
  if FatchysClassHelper and FatchysClassHelper.buildSettingsPanel then -- the shared Settings window (launcher); the older panel below is the fallback
    local okP, p = pcall(FatchysClassHelper.buildSettingsPanel, G, "PRIEST", DB, applyScale)
    if okP and p then panel = p; return panel end
    if not okP then print("|cffff6060Fatchy's Gear & Class Helper:|r the new Settings window had a problem, showing the old one. Please report this: " .. tostring(p)) end
  end
  local f = G.frame
  panel = CreateFrame("Frame", "PriestHelperSettings", f)
  panel:SetSize(300, 392)
  panel:SetFrameStrata("FULLSCREEN_DIALOG"); panel:SetFrameLevel((tonumber(G.frame and G.frame:GetFrameLevel()) or 1) + 100); panel:EnableMouse(true) -- above the gear rows, and blocks clicks from reaching them
  panel.bg = panel:CreateTexture(nil, "BACKGROUND")
  panel.bg:SetAllPoints()
  G.setColor(panel.bg, 0.040, 0.048, 0.072, 0.99)
  panel.edge = panel:CreateTexture(nil, "BORDER")
  panel.edge:SetPoint("TOPLEFT"); panel.edge:SetPoint("TOPRIGHT"); panel.edge:SetHeight(2)
  G.setColor(panel.edge, 0.90, 0.72, 0.25, 1)
  panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  panel.title:SetPoint("TOPLEFT", 12, -12)
  panel.title:SetText("Settings")
  panel.items = {}
  local y = -34
  local function add(h)
    local b = G.flatButton(panel, 276, h or 24, "", true)
    b:SetPoint("TOPLEFT", 12, y)
    y = y - (h or 24) - 4
    panel.items[#panel.items + 1] = b
    return b
  end
  local function heading(t)
    local fs = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("TOPLEFT", 12, y - 2)
    fs:SetText("|cff8b93a7" .. t .. "|r")
    local ln = panel:CreateTexture(nil, "ARTWORK")
    ln:SetPoint("LEFT", fs, "RIGHT", 8, 0)
    ln:SetPoint("RIGHT", panel, "RIGHT", -12, 0)
    ln:SetHeight(1)
    G.setColor(ln, 0.15, 0.18, 0.25, 1)
    y = y - 18
  end
  local toggles = {}
  local function toggle(label, isOn, setter)
    local b = add()
    b:SetScript("OnClick", function() setter(not isOn()); for _, t in ipairs(toggles) do t.sync() end; G.refresh() end)
    b.sync = function() paintToggle(b, label, isOn()) end
    toggles[#toggles + 1] = b
    return b
  end
  heading("DISPLAY")
  toggle("BiS line on item tooltips", function() return not DB().tipOff end, function(on) callSlash("PRIESTTIP", on and "on" or "off") end)
  toggle("Mini bar", function() return DB().miniShown and true or false end, function(on)
    local m = G.createMini()
    if on then m:Show() else m:Hide() end
    DB().miniShown = on
  end)
  heading("ALERTS")
  toggle("BiS alerts (master switch)", function() return not DB().alertOff end, function(on) callSlash("PRIESTALERT", on and "on" or "off") end)
  toggle("Banner", function() return not DB().alertNoBanner end, function(on) DB().alertNoBanner = not on end)
  toggle("Sound", function() return not DB().alertNoSound end, function(on) DB().alertNoSound = not on end)
  toggle("Loot roll warning", function() return not DB().alertNoRoll end, function(on) DB().alertNoRoll = not on end)
  toggle("Quest reward warning", function() return not DB().alertNoQuest end, function(on) DB().alertNoQuest = not on end)
  toggle("Count dungeon runs (Runs tab)", function() return not DB().runsOff end, function(on) DB().runsOff = not on end)
  toggle("Quest pop-up (quest leads to BiS gear)", function() return not DB().chainPopupOff end, function(on) DB().chainPopupOff = not on end)
  local row = CreateFrame("Frame", nil, panel)
  row:SetSize(276, 24)
  row:SetPoint("TOPLEFT", 12, y)
  y = y - 28
  local tb = G.flatButton(row, 136, 24, "Test alert", true)
  tb:SetPoint("LEFT", 0, 0)
  tb:SetScript("OnClick", function() callSlash("PRIESTALERT", "test") end)
  local mb = G.flatButton(row, 136, 24, "Move banner", true)
  mb:SetPoint("RIGHT", 0, 0)
  mb:SetScript("OnClick", function() callSlash("PRIESTALERT", "move") end)
  if FatchysClassHelper and FatchysClassHelper.buildSoundRows then
    local okS, ny = pcall(FatchysClassHelper.buildSoundRows, panel, y, G)
    if okS and tonumber(ny) then y = ny end
  end
  heading("WINDOW")
  local sc = add()
  local function scaleText() sc:SetText("Window size: " .. math.floor(((tonumber(DB().scale) or 1) * 100) + 0.5) .. "%   (click to change)") end
  sc:SetScript("OnClick", function()
    local cur = tonumber(DB().scale) or 1
    local nxt = cur + 0.1
    if nxt > 1.31 then nxt = 0.8 end
    DB().scale = math.floor(nxt * 100 + 0.5) / 100
    applyScale()
    scaleText()
  end)
  scaleText()
  local rs = add()
  rs:SetText("Reset window position and size")
  rs:SetScript("OnClick", function()
    DB().scale = 1
    applyScale()
    scaleText()
    local rb = G.ui and G.ui.resetBtn
    local fn = rb and rb:GetScript("OnClick")
    if fn then pcall(fn, rb) end
  end)
  panel.sync = function() for _, t in ipairs(toggles) do t.sync() end; scaleText() end
  panel:SetHeight(-y + 10)
  panel:Hide()
  return panel
end

-- ===== caps bars in the header =====
local bars
local function makeBars(f)
  bars = {}
  for i = 1, 2 do
    local b = {}
    b.label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.back = f:CreateTexture(nil, "ARTWORK")
    b.back:SetSize(96, 7)
    b.fill = f:CreateTexture(nil, "OVERLAY")
    b.fill:SetHeight(7)
    b.fill:SetPoint("TOPLEFT", b.back, "TOPLEFT", 0, 0)
    G.setColor(b.back, 0.15, 0.16, 0.21, 1)
    local right = -(410 + (2 - i) * 106)
    b.back:SetPoint("TOPRIGHT", f, "TOPRIGHT", right, -40)
    b.label:SetPoint("BOTTOMLEFT", b.back, "TOPLEFT", 0, 3)
    bars[i] = b
  end
end
local function setBar(b, name, cur, cap, fmt)
  if not cur then b.label:SetText(MUTED .. name .. " ?|r"); b.fill:SetWidth(1); return end
  local frac = math.max(0.02, math.min(1, cur / cap))
  b.fill:SetWidth(96 * frac)
  if cur >= cap then G.setColor(b.fill, 0.2, 0.85, 0.3, 1) else G.setColor(b.fill, 1, 0.6, 0.1, 1) end
  b.label:SetText(TXT .. name .. " |r" .. (cur >= cap and GREEN or ORANGE) .. string.format(fmt, cur) .. "|r" .. MUTED .. " / " .. string.format(fmt, cap) .. "|r")
end
local function updateBars()
  if not bars or not G.frame then return end
  local wide = (tonumber(G.frame:GetWidth()) or 0) >= 840
  for _, b in ipairs(bars) do
    if wide then b.label:Show(); b.back:Show(); b.fill:Show() else b.label:Hide(); b.back:Hide(); b.fill:Hide() end
  end
  if not wide then return end
  local spec = G.getSpec()
  local hit = tonumber(try(GetHitModifier)) or 0
  if (G.getSpec and G.getSpec()) == "shadow" then
    setBar(bars[1], "Spell hit", tonumber(try(GetSpellHitModifier)) or 0, 17, "%.1f%%")
  elseif bars[1] then bars[1].label:Hide(); bars[1].back:Hide(); bars[1].fill:Hide() end
  if bars[2] then bars[2].label:Hide(); bars[2].back:Hide(); bars[2].fill:Hide() end
end

-- ===== frame hook: Settings button, bars, badge, scale =====
G.onFrame[#G.onFrame + 1] = function(f)
  local ui = G.ui
  for _, k in ipairs({ "resetBtn", "alertBtn", "tipBtn", "miniBtn" }) do
    if ui[k] then ui[k]:Hide() end
  end
  local sb = G.flatButton(f, 96, 22, "Settings", true)
  sb:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -32, 10)
  sb:SetScript("OnClick", function()
    local p = buildPanel()
    if p:IsShown() then p:Hide() else
      p:ClearAllPoints()
      p:SetPoint("BOTTOMRIGHT", sb, "TOPRIGHT", 0, 6)
      p.sync()
      p:Show()
    end
  end)
  ui.settingsBtn = sb
  f:HookScript("OnHide", function() if panel then panel:Hide() end end)
  makeBars(f)
  applyScale()
  if DB().chgSeen == nil then G.markChangesSeen() end
  G.updateBadge()
  updateBars()
end
G.afterRefresh[#G.afterRefresh + 1] = function()
  updateBars()
  G.updateBadge()
end

-- ===== Progress history =====
-- the Progress tab is gone: stop recording and drop the old history so the saved file stays small
function G.recordProgress()
  local db = DB()
  if db.progress then db.progress = nil end
end

-- ===== Talents and Progress tabs =====
local pool, used, host = {}, 0, nil
local function fs(parent)
  if host ~= parent then host = parent; pool = {}; used = 0 end
  used = used + 1
  local f = pool[used]
  if not f then
    f = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    pool[used] = f
  end
  -- pooled text is shared between tabs: put every reuse back to the plain look
  if f.SetFontObject and _G.GameFontHighlight then f:SetFontObject(_G.GameFontHighlight) end
  f:SetJustifyH("LEFT")
  if f.SetWordWrap then f:SetWordWrap(true) end
  f:SetWidth(0)
  f:Show()
  return f
end
function G.hideExtra() for _, f in ipairs(pool) do f:Hide() end end
local function put(parent, x, y, text, width)
  local f = fs(parent)
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  if width then f:SetWidth(width) end
  f:SetText(text)
  return f
end

-- Recommended builds (two per spec). want = ranks the guides give (nil = taken, rank not published).
-- Sources: Conquest Capped, Timesaver, Wowhead, Method. The guides publish only part of each point list.
local DEFAULT_BUILDS = {
  holy = {
    { title = "Holy healer 14/32/5", src = "Icy Veins leveling order via timesaver.gg, checked 18 Dec for game build 1.60.1",
      note = "Wand and Spirit Tap carry you to 16, then healing talents. Holy Nova at 38, Prayer of Mending at 58, Inner Focus last.",
      talents = {
        { "Wand Specialization", 2 }, { "Spirit Tap", 5 }, { "Twilight Focus", 3 }, { "Improved Renew", 3 }, { "Twin Disciplines", 3 }, { "Mental Strength", 5 }, { "Meditation", 3 }, { "Divine Fury", 5 }, { "Holy Nova", 1 }, { "Inspiration", 1 }, { "Holy Specialization", 2 }, { "Searing Light", 2 }, { "Improved Healing", 3 }, { "Spirit of Redemption", 1 }, { "Litany of Light", 2 }, { "Spiritual Guidance", 5 }, { "Spiritual Healing", 3 }, { "Prayer of Mending", 1 }, { "Inner Focus", 1 } },
      order = {
        { "10", "Wand Specialization", 1, 2 },
        { "11", "Wand Specialization", 2, 2 },
        { "12", "Spirit Tap", 1, 5 },
        { "13", "Spirit Tap", 2, 5 },
        { "14", "Spirit Tap", 3, 5 },
        { "15", "Spirit Tap", 4, 5 },
        { "16", "Spirit Tap", 5, 5 },
        { "17", "Twilight Focus", 1, 3 },
        { "18", "Twilight Focus", 2, 3 },
        { "19", "Twilight Focus", 3, 3 },
        { "20", "Improved Renew", 1, 3 },
        { "21", "Improved Renew", 2, 3 },
        { "22", "Improved Renew", 3, 3 },
        { "23", "Twin Disciplines", 1, 3 },
        { "24", "Twin Disciplines", 2, 3 },
        { "25", "Twin Disciplines", 3, 3 },
        { "26", "Mental Strength", 1, 5 },
        { "27", "Mental Strength", 2, 5 },
        { "28", "Mental Strength", 3, 5 },
        { "29", "Mental Strength", 4, 5 },
        { "30", "Mental Strength", 5, 5 },
        { "31", "Meditation", 1, 3 },
        { "32", "Meditation", 2, 3 },
        { "33", "Meditation", 3, 3 },
        { "34", "Divine Fury", 1, 5 },
        { "35", "Divine Fury", 2, 5 },
        { "36", "Divine Fury", 3, 5 },
        { "37", "Divine Fury", 4, 5 },
        { "38", "Holy Nova", 1, 1 },
        { "39", "Inspiration", 1, 1 },
        { "40", "Divine Fury", 5, 5 },
        { "41", "Holy Specialization", 1, 2 },
        { "42", "Holy Specialization", 2, 2 },
        { "43", "Searing Light", 1, 2 },
        { "44", "Searing Light", 2, 2 },
        { "45", "Improved Healing", 1, 3 },
        { "46", "Improved Healing", 2, 3 },
        { "47", "Improved Healing", 3, 3 },
        { "48", "Spirit of Redemption", 1, 1 },
        { "49", "Litany of Light", 1, 2 },
        { "50", "Litany of Light", 2, 2 },
        { "51", "Spiritual Guidance", 1, 5 },
        { "52", "Spiritual Guidance", 2, 5 },
        { "53", "Spiritual Healing", 1, 3 },
        { "54", "Spiritual Healing", 2, 3 },
        { "55", "Spiritual Healing", 3, 3 },
        { "56", "Spiritual Guidance", 3, 5 },
        { "57", "Spiritual Guidance", 4, 5 },
        { "58", "Prayer of Mending", 1, 1 },
        { "59", "Spiritual Guidance", 5, 5 },
        { "60", "Inner Focus", 1, 1 },
      } },
  },
  disc = {
    { title = "Discipline healer 36/15/0", src = "Maxroll leveling order via timesaver.gg, checked 18 Dec for game build 1.60.1",
      note = "Twin Disciplines, Meditation and Power Infusion first, then Holy Specialization and Divine Fury, ending in Power in Light.",
      talents = {
        { "Wand Specialization", 2 }, { "Twin Disciplines", 5 }, { "Holy Precision", 1 }, { "Mental Strength", 2 }, { "Inner Focus", 1 }, { "Meditation", 3 }, { "Improved Power Word: Shield", 3 }, { "Soul Warding", 1 }, { "Mental Agility", 3 }, { "Penance", 1 }, { "Renewed Hope", 5 }, { "Divine Aegis", 3 }, { "Power Infusion", 1 }, { "Holy Specialization", 5 }, { "Divine Fury", 5 }, { "Twilight Focus", 3 }, { "Power in Light", 5 }, { "Improved Renew", 2 } },
      order = {
        { "10", "Wand Specialization", 1, 2 },
        { "11", "Wand Specialization", 2, 2 },
        { "12", "Twin Disciplines", 1, 5 },
        { "13", "Twin Disciplines", 2, 5 },
        { "14", "Twin Disciplines", 3, 5 },
        { "15", "Holy Precision", 1, 1 },
        { "16", "Twin Disciplines", 4, 5 },
        { "17", "Twin Disciplines", 5, 5 },
        { "18", "Mental Strength", 1, 2 },
        { "19", "Mental Strength", 2, 2 },
        { "20", "Inner Focus", 1, 1 },
        { "21", "Meditation", 1, 3 },
        { "22", "Meditation", 2, 3 },
        { "23", "Meditation", 3, 3 },
        { "24", "Improved Power Word: Shield", 1, 3 },
        { "25", "Improved Power Word: Shield", 2, 3 },
        { "26", "Improved Power Word: Shield", 3, 3 },
        { "27", "Soul Warding", 1, 1 },
        { "28", "Mental Agility", 1, 3 },
        { "29", "Mental Agility", 2, 3 },
        { "30", "Penance", 1, 1 },
        { "31", "Renewed Hope", 1, 5 },
        { "32", "Renewed Hope", 2, 5 },
        { "33", "Renewed Hope", 3, 5 },
        { "34", "Renewed Hope", 4, 5 },
        { "35", "Renewed Hope", 5, 5 },
        { "36", "Divine Aegis", 1, 3 },
        { "37", "Divine Aegis", 2, 3 },
        { "38", "Divine Aegis", 3, 3 },
        { "39", "Mental Agility", 3, 3 },
        { "40", "Power Infusion", 1, 1 },
        { "41", "Holy Specialization", 1, 5 },
        { "42", "Holy Specialization", 2, 5 },
        { "43", "Holy Specialization", 3, 5 },
        { "44", "Holy Specialization", 4, 5 },
        { "45", "Holy Specialization", 5, 5 },
        { "46", "Divine Fury", 1, 5 },
        { "47", "Divine Fury", 2, 5 },
        { "48", "Divine Fury", 3, 5 },
        { "49", "Divine Fury", 4, 5 },
        { "50", "Divine Fury", 5, 5 },
        { "51", "Twilight Focus", 1, 3 },
        { "52", "Twilight Focus", 2, 3 },
        { "53", "Twilight Focus", 3, 3 },
        { "54", "Power in Light", 1, 5 },
        { "55", "Power in Light", 2, 5 },
        { "56", "Power in Light", 3, 5 },
        { "57", "Power in Light", 4, 5 },
        { "58", "Power in Light", 5, 5 },
        { "59", "Improved Renew", 1, 2 },
        { "60", "Improved Renew", 2, 2 },
      } },
  },
  shadow = {
    { title = "Shadow 17/0/34", src = "Maxroll leveling order via timesaver.gg, checked 18 Dec for game build 1.60.1",
      note = "Take it with a talent reset at level 40: Shadowform is your 31st point, then Discipline mana talents.",
      talents = {
        { "Shadow Focus", 4 }, { "Spirit Tap", 5 }, { "Improved Shadow Word: Pain", 2 }, { "Mind Flay", 1 }, { "Improved Mind Flay", 2 }, { "Shadow Reach", 2 }, { "Vampiric Embrace", 1 }, { "Shadow Weaving", 3 }, { "Dark Inspiration", 5 }, { "Devouring Contagion", 2 }, { "Silence", 1 }, { "Darkness", 5 }, { "Shadowform", 1 }, { "Wand Specialization", 2 }, { "Twin Disciplines", 5 }, { "Mental Strength", 3 }, { "Inner Focus", 1 }, { "Meditation", 3 }, { "Mental Agility", 3 } },
      order = {
        { "10", "Shadow Focus", 1, 4 },
        { "11", "Shadow Focus", 2, 4 },
        { "12", "Shadow Focus", 3, 4 },
        { "13", "Spirit Tap", 1, 5 },
        { "14", "Spirit Tap", 2, 5 },
        { "15", "Spirit Tap", 3, 5 },
        { "16", "Spirit Tap", 4, 5 },
        { "17", "Spirit Tap", 5, 5 },
        { "18", "Improved Shadow Word: Pain", 1, 2 },
        { "19", "Improved Shadow Word: Pain", 2, 2 },
        { "20", "Mind Flay", 1, 1 },
        { "21", "Improved Mind Flay", 1, 2 },
        { "22", "Improved Mind Flay", 2, 2 },
        { "23", "Shadow Reach", 1, 2 },
        { "24", "Shadow Reach", 2, 2 },
        { "25", "Vampiric Embrace", 1, 1 },
        { "26", "Shadow Weaving", 1, 3 },
        { "27", "Shadow Weaving", 2, 3 },
        { "28", "Shadow Weaving", 3, 3 },
        { "29", "Dark Inspiration", 1, 5 },
        { "30", "Dark Inspiration", 2, 5 },
        { "31", "Devouring Contagion", 1, 2 },
        { "32", "Devouring Contagion", 2, 2 },
        { "33", "Dark Inspiration", 3, 5 },
        { "34", "Silence", 1, 1 },
        { "35", "Darkness", 1, 5 },
        { "36", "Darkness", 2, 5 },
        { "37", "Darkness", 3, 5 },
        { "38", "Darkness", 4, 5 },
        { "39", "Darkness", 5, 5 },
        { "40", "Shadowform", 1, 1 },
        { "41", "Wand Specialization", 1, 2 },
        { "42", "Wand Specialization", 2, 2 },
        { "43", "Twin Disciplines", 1, 5 },
        { "44", "Twin Disciplines", 2, 5 },
        { "45", "Twin Disciplines", 3, 5 },
        { "46", "Twin Disciplines", 4, 5 },
        { "47", "Twin Disciplines", 5, 5 },
        { "48", "Mental Strength", 1, 3 },
        { "49", "Mental Strength", 2, 3 },
        { "50", "Mental Strength", 3, 3 },
        { "51", "Inner Focus", 1, 1 },
        { "52", "Meditation", 1, 3 },
        { "53", "Meditation", 2, 3 },
        { "54", "Meditation", 3, 3 },
        { "55", "Mental Agility", 1, 3 },
        { "56", "Mental Agility", 2, 3 },
        { "57", "Mental Agility", 3, 3 },
        { "58", "Dark Inspiration", 4, 5 },
        { "59", "Dark Inspiration", 5, 5 },
        { "60", "Shadow Focus", 4, 4 },
      } },
  },
}
local function builds()
  local tb = PriestHelperData and PriestHelperData.talentBuilds
  local out = {}
  for _, sk in ipairs({ "holy", "disc", "shadow" }) do
    out[sk] = (type(tb) == "table" and type(tb[sk]) == "table" and #tb[sk] > 0) and tb[sk] or DEFAULT_BUILDS[sk]
  end
  return out
end

-- which spec do these talents look like?  "holy", "disc", "shadow" or nil
local function classify(t)
  local best, bestN, second = nil, 0, 0
  for sk, list in pairs(G.MARKS) do
    local n = 0
    for _, nm in ipairs(list) do if t[nm] then n = n + 1 end end
    if n > bestN then second = bestN; best, bestN = sk, n elseif n > second then second = n end
  end
  if best and bestN >= 2 and bestN > second then return best end
  return nil
end

-- save the talents the game shows now under the spec they look like, so both dual-spec trees can be shown
local function saveSpecSnap()
  local db = DB()
  local t = db.talents
  if type(t) ~= "table" then return end
  local k = classify(t)
  if not k then return end
  local copy, n = {}, 0
  for name, rm in pairs(t) do copy[name] = rm; n = n + 1 end
  if n == 0 then return end
  db.talentsBySpec = db.talentsBySpec or {}
  db.talentsBySpec[k] = { t = copy, d = date and date("%Y-%m-%d") or "?" }
  db.talentsActive = k
end
G.saveSpecSnap = saveSpecSnap

local function ranksOf(t)
  local out, total = {}, 0
  if type(t) == "table" then
    for name, rm in pairs(t) do
      local r, m = tostring(rm):match("^(%d+)/(%d+)$")
      r = tonumber(r) or 0
      if r > 0 then out[#out + 1] = { name = name, rank = r, max = tonumber(m) or r }; total = total + r end
    end
  end
  table.sort(out, function(a, b) return a.name < b.name end)
  return out, total
end

-- ===== tree positions: so talents can be listed top to bottom like the in-game tree =====
local TREE_ORDER = { Discipline = 1, Holy = 2, Shadow = 3 }
local function spellName(id)
  if not id then return nil end
  if C_Spell and C_Spell.GetSpellInfo then
    local info = try(C_Spell.GetSpellInfo, id)
    if type(info) == "table" then return info.name end
    if type(info) == "string" then return info end
  end
  if GetSpellInfo then return (try(GetSpellInfo, id)) end
  return nil
end
-- reads every node of the talent trees (taken or not) and remembers where each talent sits
local lastTreeNote = ""
local function buildTalentPos()
  local db = DB()
  if not (C_ClassTalents and C_Traits) then return db.talentPos end
  local configID = try(C_ClassTalents.GetActiveConfigID)
  if not configID then return db.talentPos end
  local cfg = try(C_Traits.GetConfigInfo, configID)
  if type(cfg) ~= "table" or type(cfg.treeIDs) ~= "table" then return db.talentPos end
  local entries = {}
  for ti, treeID in ipairs(cfg.treeIDs) do
    for _, nodeID in ipairs(try(C_Traits.GetTreeNodes, treeID) or {}) do
      local node = try(C_Traits.GetNodeInfo, configID, nodeID)
      if type(node) == "table" and node.posX and node.posY then
        for _, entryID in ipairs(node.entryIDs or {}) do
          local ei = try(C_Traits.GetEntryInfo, configID, entryID)
          if type(ei) == "table" and ei.definitionID then
            local di = try(C_Traits.GetDefinitionInfo, ei.definitionID)
            if type(di) == "table" then
              local nm = di.overrideName or spellName(di.spellID)
              if nm then entries[#entries + 1] = { name = nm, ti = ti, x = node.posX, y = node.posY, max = node.maxRanks } end
            end
          end
        end
      end
    end
  end
  if #entries == 0 then return db.talentPos end
  -- group the talents into columns: one group per tree when the game gives three trees, otherwise by horizontal position
  local ntrees = #cfg.treeIDs
  local group = {}
  local groups = 0
  if ntrees >= 3 then
    for _, e in ipairs(entries) do group[e] = e.ti end
    groups = ntrees
  else
    local xs, seen = {}, {}
    for _, e in ipairs(entries) do if not seen[e.x] then seen[e.x] = true; xs[#xs + 1] = e.x end end
    table.sort(xs)
    local gaps = {}
    for i = 2, #xs do gaps[#gaps + 1] = { gap = xs[i] - xs[i - 1], at = xs[i] } end
    table.sort(gaps, function(a, b) return a.gap > b.gap end)
    local cuts = {}
    for i = 1, math.min(2, #gaps) do cuts[#cuts + 1] = gaps[i].at end
    table.sort(cuts)
    for _, e in ipairs(entries) do
      local g = 1
      for _, c in ipairs(cuts) do if e.x >= c then g = g + 1 end end
      group[e] = g
    end
    groups = #cuts + 1
  end
  -- name each group by the talents it holds
  local cnt = {}
  local setOf = {}
  for sk, list in pairs(G.MARKS) do setOf[sk] = {}; for _, n in ipairs(list) do setOf[sk][n] = true end end
  for _, e in ipairs(entries) do
    local g = group[e]
    cnt[g] = cnt[g] or { holy = 0, disc = 0, shadow = 0 }
    for sk, s in pairs(setOf) do if s[e.name] then cnt[g][sk] = cnt[g][sk] + 1 end end
  end
  local labels, used = {}, {}
  for g, c in pairs(cnt) do
    local best, bn = nil, 0
    for sk, n in pairs(c) do if n > bn and not used[sk] then best, bn = sk, n end end
    if best and bn >= 2 then labels[g] = G.SPECNAME[best]; used[best] = true end
  end
  for g = 1, groups do
    if cnt[g] and not labels[g] then labels[g] = "Tree " .. g end
  end
  -- which way is "down"? the Protection capstone should sit below its first-row talent
  local pos = {}
  for _, e in ipairs(entries) do pos[e.name] = e end
  local dir = 1
  if pos["Shieldsworn"] and pos["Redoubt"] and pos["Shieldsworn"].y < pos["Redoubt"].y then dir = -1 end
  local map = { _dir = dir }
  local per = {}
  for _, e in ipairs(entries) do
    local lb = labels[group[e]] or "Other"
    map[e.name] = { tree = lb, x = e.x, y = e.y * dir, max = e.max }
    per[lb] = (per[lb] or 0) + 1
  end
  local parts = {}
  for lb, n in pairs(per) do parts[#parts + 1] = lb .. "=" .. n end
  table.sort(parts)
  lastTreeNote = "trees from game: " .. ntrees .. ", groups: " .. groups .. ", talents per group: " .. table.concat(parts, ", ") .. ", direction: " .. dir
  db.talentPos = map
  return map
end

-- add the tree grouping to the Debug report
do
  local orig = G.talentDump
  G.talentDump = function(out)
    if orig then pcall(orig, out) end
    pcall(buildTalentPos)
    out[#out + 1] = "Talents tab tree map: " .. lastTreeNote
  end
end

-- sort rows { name=, ... }: one tree at a time, the tree with the most picks first (ties: the spec's own tree),
-- top to bottom inside each tree; talents not found in the tree data go last.
local function orderRows(rows, map, firstTree, weightOf)
  local weight = {}
  for _, r in ipairs(rows) do
    local p = map and map[r.name]
    r.tree = p and p.tree or "Other"
    r.ty, r.tx = p and p.y or 0, p and p.x or 0
    weight[r.tree] = (weight[r.tree] or 0) + (weightOf and weightOf(r) or 1)
  end
  local function treeKey(t)
    if t == "Other" then return -1, 99 end
    if t == firstTree then return math.huge, 0 end
    return weight[t] or 0, TREE_ORDER[t] or 9
  end
  table.sort(rows, function(a, b)
    if a.tree ~= b.tree then
      local wa, oa = treeKey(a.tree)
      local wb, ob = treeKey(b.tree)
      if wa ~= wb then return wa > wb end
      return oa < ob
    end
    if a.ty ~= b.ty then return a.ty < b.ty end
    if a.tx ~= b.tx then return a.tx < b.tx end
    return a.name < b.name
  end)
  return rows
end

-- background rectangles for the Talents tab (pooled like the text)
local tpool, tused, thost = {}, 0, nil
local function rect(parent, x, y, w, h, r, g, b, a)
  if thost ~= parent then thost = parent; tpool = {}; tused = 0 end
  tused = tused + 1
  local t = tpool[tused]
  if not t then t = parent:CreateTexture(nil, "BACKGROUND"); tpool[tused] = t end
  t:ClearAllPoints()
  t:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  t:SetSize(w, h)
  G.setColor(t, r, g, b, a)
  t:Show()
  return t
end
local function hideRects() tused = 0; for _, t in ipairs(tpool) do t:Hide() end end
do
  local orig = G.hideExtra
  G.hideExtra = function() if orig then orig() end; hideRects() end
end

local function statusText(mine, name, want)
  if not mine then return MUTED .. "?|r" end
  local got = tonumber((tostring(mine[name] or ""):match("^(%d+)/")))
  if got and got > 0 and (not want or got >= want) then return GREEN .. "OK|r" end
  if got and got > 0 then return ORANGE .. "low (" .. got .. ")|r" end
  return RED .. "missing|r"
end

-- one raised header, the same look as the dungeon rows
local function cardRect(parent, x, y, w, h, isOpen, sr, sg, sb)
  rect(parent, x + 1, y + h + 1, w - 2, 2, 0, 0, 0, 0.30)
  rect(parent, x, y, w, h + 1, 0, 0, 0, 0.92)
  if isOpen then
    rect(parent, x + 1, y + 1, w - 2, h - 1, 0.058, 0.070, 0.102, 1)
    rect(parent, x + 1, y + 1, w - 2, 3, 0.90, 0.72, 0.25, 1)
    rect(parent, x + 1, y + 4, w - 2, 1, 1, 1, 1, 0.10)
    rect(parent, x + 1, y + 5, w - 2, math.floor(h / 2) - 3, 1, 1, 1, 0.05)
  else
    rect(parent, x + 1, y + 1, w - 2, h - 1, 0.030, 0.036, 0.054, 1)
    rect(parent, x + 1, y + 1, w - 2, 1, 1, 1, 1, 0.22)
    rect(parent, x + 1, y + 2, w - 2, math.floor(h / 2) - 1, 1, 1, 1, 0.075)
  end
  rect(parent, x + 1, y + h - 2, w - 2, 2, 0, 0, 0, 0.45)
  rect(parent, x + 1, y + 1, 1, h - 1, 1, 1, 1, 0.06)
  rect(parent, x + w - 2, y + 1, 1, h - 1, 0, 0, 0, 0.35)
  rect(parent, x + 1, y + 1, 3, h - 1, sr or 0.25, sg or 0.28, sb or 0.34, 1)
end

-- click areas for the collapsible talent boxes
local cpool, cused, chost = {}, 0, nil
local function hideClicks() cused = 0; for _, b in ipairs(cpool) do b:Hide() end end
do
  local orig = G.hideExtra
  G.hideExtra = function() if orig then orig() end; hideClicks() end
end
local function tclick(parent, x, y, w, h, fn)
  if chost ~= parent then chost = parent; cpool = {}; cused = 0 end
  cused = cused + 1
  local b = cpool[cused]
  if not b then
    b = CreateFrame("Button", nil, parent)
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints(b)
    b.hl:SetColorTexture(1, 1, 1, 0.07)
    cpool[cused] = b
  end
  b:ClearAllPoints()
  b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  b:SetSize(w, h)
  b:SetScript("OnClick", fn)
  b:Show()
  return b
end
local function foldOpen(key, default)
  local t = DB().talentFold
  if type(t) == "table" and t[key] ~= nil then return t[key] and true or false end
  return default
end
local function foldToggle(parent, key, default, redo)
  local d = DB()
  d.talentFold = d.talentFold or {}
  d.talentFold[key] = not foldOpen(key, default)
  redo()
end

local renderTalents
function renderTalents(parent, width)
  hideRects()
  hideClicks()
  local redo = function() if not G.talentsShown then return end local ok, h = pcall(G.renderExtra, "talents", parent, width); if ok and parent.SetHeight and tonumber(h) then parent:SetHeight(h) end end
  pcall(function() if G.snapshotTalents then G.snapshotTalents(false) end end)
  pcall(saveSpecSnap)
  local okMap, map = pcall(buildTalentPos)
  if not okMap or type(map) ~= "table" then map = DB().talentPos end
  local db = DB()
  local snaps = db.talentsBySpec or {}
  local W = width - 24
  local X0 = 10
  local cName, cYou = 14, math.floor(W * 0.30)
  local cB = { math.floor(W * 0.42), math.floor(W * 0.70) }
  local ROW = 18
  local y = 6
  put(parent, X0, y, MUTED .. "Your talents next to the recommended builds, one box per spec. OK = you have it, low = fewer ranks than the build, missing = not taken yet.|r", W); y = y + 22
  do
    local cw = math.floor((W - 16) / 3)
    local nm = { prot = "PROTECTION", ret = "RETRIBUTION", holy = "HOLY" }
    for i, sk in ipairs({ "holy", "disc", "shadow" }) do
      local bl0 = builds()[sk] or {}
      local sn = snaps[sk]
      local pts = 0
      if sn and sn.t then for _, rm in pairs(sn.t) do pts = pts + (tonumber(tostring(rm):match("^(%d+)/")) or 0) end end
      local act = db.talentsActive == sk
      local cx = X0 + (i - 1) * (cw + 8)
      rect(parent, cx, y, cw, 58, 0.064, 0.076, 0.110, 1)
      rect(parent, cx, y, cw, 3, act and 0.94 or 0.30, act and 0.75 or 0.32, act and 0.25 or 0.38, 1)
      put(parent, cx + 10, y + 9, (act and GOLD or MUTED) .. (nm[sk] or string.upper((G.SPECNAME and G.SPECNAME[sk]) or sk)) .. (act and "   (active now)" or "") .. "|r", cw - 20)
      put(parent, cx + 10, y + 25, TXT .. (sn and (pts .. " points placed") or "not seen yet") .. "|r", cw - 20)
      put(parent, cx + 10, y + 41, MUTED .. "Build: " .. (bl0[1] and bl0[1].title or "none") .. "|r", cw - 20)
    end
    y = y + 68
  end
  if not map then
    put(parent, X0, y, ORANGE .. "Tree positions could not be read yet, so talents are listed in plain order. Reopen the window after the game finishes loading.|r", W); y = y + 20
  end

  for _, sk in ipairs({ "holy", "disc", "shadow" }) do
    local firstTree = G.SPECNAME[sk]
    local specName = string.upper(firstTree)
    local bl = builds()[sk] or {}
    local cB = (#bl >= 3) and { math.floor(W * 0.40), math.floor(W * 0.58), math.floor(W * 0.76) } or cB
    local snap = snaps[sk]
    local mine = snap and snap.t or nil
    local boxTop = y
    -- gather rows: every talent in either build or in your own tree
    local rowsByName, rows = {}, {}
    local function row(name)
      local r = rowsByName[name]
      if not r then r = { name = name, want = {}, inb = {} }; rowsByName[name] = r; rows[#rows + 1] = r end
      return r
    end
    for bi, b in ipairs(bl) do
      for _, tl in ipairs(b.talents) do
        local r = row(tl[1]); r.inb[bi] = true; r.want[bi] = tl[2]
      end
    end
    local myTotal = 0
    if mine then
      for name, rm in pairs(mine) do
        local rk, mx = tostring(rm):match("^(%d+)/(%d+)$")
        rk = tonumber(rk) or 0
        if rk > 0 then local r = row(name); r.rank, r.max = rk, tonumber(mx) or rk; myTotal = myTotal + rk end
      end
    end
    for _, r in ipairs(rows) do
      r.w = (r.rank or 0) + math.max(r.want[1] or 1, r.want[2] or 1) * ((r.inb[1] or r.inb[2]) and 1 or 0)
    end
    orderRows(rows, map, firstTree, function(r) return r.w end)

    -- header bar
    y = boxTop
    rect(parent, X0, y + 28, W, 3, 0, 0, 0, 0.35)
    local so = foldOpen("spec:" .. sk, db.talentsActive == sk)
    cardRect(parent, X0, y, W, 34, so, act and 0.94 or 0.30, act and 0.75 or 0.32, act and 0.25 or 0.38)
    local active = (db.talentsActive == sk) and ("   " .. GREEN .. "active now|r") or ""
    local seen = snap and (MUTED .. "your talents: " .. myTotal .. " points, last seen " .. tostring(snap.d) .. "|r") or (ORANGE .. "your talents not seen yet: switch to this spec once with the addon loaded|r")
    local specOpen = foldOpen("spec:" .. sk, db.talentsActive == sk)
    put(parent, X0 + 12, y + 10, "|cffffffff" .. (specOpen and "[-]" or "[+]") .. "|r " .. GOLD .. specName .. "|r" .. active .. "     " .. seen, W - 16)
    tclick(parent, X0, y, W, 34, function() foldToggle(parent, "spec:" .. sk, db.talentsActive == sk, redo) end)
    y = y + 42
    if specOpen then
    -- build notes
    if #bl == 0 then
      local f0 = put(parent, X0 + 8, y, MUTED .. "No recommended build is saved for this spec yet. The nightly update adds one once a guide gives the exact points. Your own talents are listed below.|r", W - 16)
      y = y + (tonumber(f0:GetStringHeight()) or 16) + 3
    end
    for bi, b in ipairs(bl) do
      local f = put(parent, X0 + 8, y, TXT .. b.title .. "|r  " .. MUTED .. b.note .. "  (" .. b.src .. ")|r", W - 16)
      y = y + (tonumber(f:GetStringHeight()) or 16) + 3
    end
    y = y + 4
    -- level by level: what to pick next, and the whole order (only for builds that carry one)
    local ord = bl[1] and bl[1].order
    if type(ord) == "table" and #ord > 0 then
      local function have(name) return mine and tonumber((tostring(mine[name] or ""):match("^(%d+)/"))) or 0 end
      local nextIdx
      for i, st in ipairs(ord) do
        if have(st[2]) < st[3] then nextIdx = i break end
      end
      rect(parent, X0, y, W, 22, 0.074, 0.088, 0.126, 1)
      local head
      if not mine then head = MUTED .. "Switch to this spec once so the addon can see your talents and show your next point.|r"
      elseif nextIdx then
        local st = ord[nextIdx]
        head = GOLD .. "YOUR NEXT POINT|r   " .. TXT .. st[2] .. " " .. st[3] .. "/" .. st[4] .. "|r   " .. MUTED .. "(level " .. st[1] .. ")|r"
      else head = GREEN .. "Every point of this build is spent.|r" end
      put(parent, X0 + 8, y + 4, head, W - 16)
      y = y + 24
      local lvlOpen = foldOpen("lvl:" .. sk, true)
      cardRect(parent, X0, y, W, 26, lvlOpen, 0.35, 0.55, 0.85)
      put(parent, X0 + 12, y + 6, "|cffffffff" .. (lvlOpen and "[-]" or "[+]") .. "|r |cffe8eaf0LEVEL BY LEVEL|r", W - 16)
      tclick(parent, X0, y, W, 26, function() foldToggle(parent, "lvl:" .. sk, true, redo) end)
      y = y + 32
      for i, st in ipairs(lvlOpen and ord or {}) do
        local got = have(st[2])
        local done = mine and got >= st[3]
        if i == nextIdx then rect(parent, X0, y, W, ROW, 0.90, 0.72, 0.25, 0.16)
        elseif i % 2 == 0 then rect(parent, X0, y, W, ROW, 1, 1, 1, 0.04) end
        local col = done and MUTED or TXT
        put(parent, X0 + cName, y + 1, col .. "Level " .. st[1] .. "|r", 90)
        put(parent, X0 + cName + 100, y + 1, col .. st[2] .. "|r", 280)
        put(parent, X0 + cYou + 120, y + 1, col .. st[3] .. "/" .. st[4] .. "|r", 60)
        local tag = (i == nextIdx) and (GOLD .. "<-- take this next|r") or (done and (GREEN .. "done|r") or "")
        if tag ~= "" then put(parent, X0 + cB[1], y + 1, tag, 200) end
        y = y + ROW
      end
      y = y + 8
    end
    -- column headings
    rect(parent, X0, y, W, 20, 0.058, 0.070, 0.102, 1)
    put(parent, X0 + cName, y + 3, "|cff8b93a7TALENT|r")
    put(parent, X0 + cYou, y + 3, "|cff8b93a7YOU HAVE|r")
    for bi, b in ipairs(bl) do
      local short = b.title:gsub("%s*%b()", "")
      local f = put(parent, X0 + cB[bi], y + 3, "|cff8b93a7" .. string.upper(short) .. "|r", math.floor(W * (#bl >= 3 and 0.17 or 0.27)))
      pcall(f.SetWordWrap, f, false)
    end
    y = y + 22
    -- rows, one tree at a time
    local lastTree, zebra, treeOpen = nil, 0, true
    local sumYou, sumB = {}, {}
    for _, r in ipairs(rows) do
      sumYou[r.tree] = (sumYou[r.tree] or 0) + (r.rank or 0)
      for bi = 1, 2 do if r.inb[bi] then sumB[r.tree] = sumB[r.tree] or {}; sumB[r.tree][bi] = (sumB[r.tree][bi] or 0) + (r.want[bi] or 0) end end
    end
    for _, r in ipairs(rows) do
      if r.tree ~= lastTree then
        lastTree = r.tree; zebra = 0
        treeOpen = true
        if map or r.tree ~= "Other" then
          local tkey = "tree:" .. sk .. ":" .. tostring(r.tree)
          treeOpen = foldOpen(tkey, true)
          cardRect(parent, X0, y, W, 26, treeOpen, 0.35, 0.55, 0.85)
          local info = (treeOpen and "|cffffffff[-]|r " or "|cffffffff[+]|r ") .. string.upper(r.tree) .. "   " .. MUTED .. "you: " .. (sumYou[r.tree] or 0) .. " points|r"
          put(parent, X0 + 12, y + 6, TXT .. info .. "|r", W)
          tclick(parent, X0, y, W, 26, function() foldToggle(parent, tkey, true, redo) end)
          for bi, b in ipairs(bl) do
            local sb = sumB[r.tree] and sumB[r.tree][bi]
            if sb then put(parent, X0 + cB[bi], y + 6, MUTED .. "build: " .. sb .. " points|r") end
          end
          y = y + 32
        end
      end
      if treeOpen then
      zebra = zebra + 1
      if zebra % 2 == 0 then rect(parent, X0, y, W, ROW, 1, 1, 1, 0.04) end
      local inAny = r.inb[1] or r.inb[2]
      put(parent, X0 + cName + 8, y + 1, (inAny and TXT or MUTED) .. r.name .. "|r")
      put(parent, X0 + cYou, y + 1, r.rank and (TXT .. r.rank .. "/" .. r.max .. "|r") or (MUTED .. "-|r"))
      for bi = 1, #bl do
        if r.inb[bi] then
          put(parent, X0 + cB[bi], y + 1, TXT .. (r.want[bi] and (r.want[bi] .. (r.want[bi] == 1 and " rank" or " ranks")) or ((map and map[r.name] and map[r.name].max) and ("take (max " .. map[r.name].max .. ")") or "take")) .. "|r")
          put(parent, X0 + cB[bi] + math.floor(W * 0.11), y + 1, statusText(mine, r.name, r.want[bi]))
        else
          put(parent, X0 + cB[bi], y + 1, MUTED .. "-|r")
          if r.rank then put(parent, X0 + cB[bi] + math.floor(W * 0.11), y + 1, MUTED .. "not in build|r") end
        end
      end
      y = y + ROW
      end
    end
    end
    -- frame around the box
    -- gold outline for the spec you are in now, quiet grey for the other
    local fr = (db.talentsActive == sk) and { 0.90, 0.72, 0.25, 1 } or { 0.15, 0.18, 0.25, 1 }
    rect(parent, X0, boxTop, 2, y - boxTop, fr[1], fr[2], fr[3], fr[4])
    rect(parent, X0 + W - 2, boxTop, 2, y - boxTop, fr[1], fr[2], fr[3], fr[4])
    rect(parent, X0, y, W, 2, fr[1], fr[2], fr[3], fr[4])
    y = y + 22
  end
  local other = db.talents and not classify(db.talents)
  if other then
    put(parent, X0, y, MUTED .. "Your active talents do not match a spec yet, so they are not filed under a spec.|r", W); y = y + 24
  end
  return y + 10
end

local function delta(cur, prev, fmt, goodUp)
  if not cur then return MUTED .. "-|r" end
  local s = string.format(fmt, cur)
  if prev and cur ~= prev then
    local d = cur - prev
    local col = (d > 0) == (goodUp ~= false) and GREEN or RED
    s = s .. " " .. col .. (d > 0 and "+" or "") .. string.format(fmt, d) .. "|r"
  end
  return TXT .. s .. "|r"
end

local function renderProgress(parent, width)
  local y = 8
  put(parent, 10, y, GOLD .. "PROGRESS OVER TIME|r"); y = y + 22
  local f = put(parent, 10, y, MUTED .. "A line is saved whenever your Defense, armor, stamina, health or hit changes. Newest first. Green or red shows the change from the line below it.|r", width - 40)
  y = y + (tonumber(f:GetStringHeight()) or 16) + 12
  local cols = { 10, 110, 170, 330, 470, 600, 730 }
  local heads = { "DATE", "LVL", "DEFENSE", "ARMOR", "STAMINA", "HEALTH", "HIT" }
  for i, h in ipairs(heads) do put(parent, cols[i], y, GOLD .. h .. "|r") end
  y = y + 20
  local list = DB().progress or {}
  if #list == 0 then
    put(parent, 10, y, MUTED .. "Nothing recorded yet. It starts saving as you play and swap gear.|r"); return y + 30
  end
  for i = #list, math.max(1, #list - 24), -1 do
    local e, prev = list[i], list[i - 1]
    put(parent, cols[1], y, TXT .. tostring(e.d) .. "|r")
    put(parent, cols[2], y, TXT .. tostring(e.lvl) .. "|r")
    put(parent, cols[3], y, delta(e.def, prev and prev.def, "%d"))
    put(parent, cols[4], y, delta(e.armor, prev and prev.armor, "%d"))
    put(parent, cols[5], y, delta(e.stam, prev and prev.stam, "%d"))
    put(parent, cols[6], y, delta(e.hp, prev and prev.hp, "%d"))
    put(parent, cols[7], y, delta(e.hit, prev and prev.hit, "%.1f"))
    y = y + 19
  end
  return y + 20
end

-- ===== Runs tab: how many times you entered each dungeon and raid =====
-- m = lowercase pieces of the instance name the game reports. Anything not listed is added by itself the first time you enter it.
G.RUN_DUNGEONS = {
  { key = "scholo", name = "Scholomance", m = { "scholomance" } },
  { key = "stratl", name = "Stratholme: Live side" },
  { key = "stratu", name = "Stratholme: Undead side" },
  { key = "strat", name = "Stratholme: side not recognised", hideZero = true },
  { key = "ubrs", name = "Upper Blackrock Spire" },
  { key = "lbrs", name = "Lower Blackrock Spire" },
  { key = "dm", name = "Dire Maul", m = { "dire maul" } },
  { key = "brd", name = "Blackrock Depths", m = { "blackrock depths" } },
  { key = "st", name = "Sunken Temple", m = { "sunken temple", "atal'hakkar" } },
  { key = "mara", name = "Maraudon", m = { "maraudon" } },
  { key = "zf", name = "Zul'Farrak", m = { "zul'farrak", "zulfarrak" } },
  { key = "ulda", name = "Uldaman", m = { "uldaman" } },
  { key = "rfd", name = "Razorfen Downs", m = { "razorfen downs" } },
  { key = "sm", name = "Scarlet Monastery", m = { "scarlet" } },
  { key = "rfk", name = "Razorfen Kraul", m = { "razorfen kraul" } },
  { key = "gnomer", name = "Gnomeregan", m = { "gnomeregan" } },
  { key = "bfd", name = "Blackfathom Deeps", m = { "blackfathom" } },
  { key = "stock", name = "The Stockade", m = { "stockade" } },
  { key = "sfk", name = "Shadowfang Keep", m = { "shadowfang" } },
  { key = "wc", name = "Wailing Caverns", m = { "wailing" } },
  { key = "vc", name = "The Deadmines", m = { "deadmines" } },
  { key = "rfc", name = "Ragefire Chasm", m = { "ragefire" } },
}
G.RUN_RAIDS = {
  { key = "naxx", name = "Naxxramas", m = { "naxxramas" } },
  { key = "aq40", name = "Temple of Ahn'Qiraj", m = { "temple of ahn" } },
  { key = "bwl", name = "Blackwing Lair", m = { "blackwing lair" } },
  { key = "mc", name = "Molten Core", m = { "molten core" } },
  { key = "ony", name = "Onyxia's Lair", m = { "onyxia" } },
  { key = "aq20", name = "Ruins of Ahn'Qiraj", m = { "ruins of ahn" } },
  { key = "zg", name = "Zul'Gurub", m = { "zul'gurub", "zulgurub" } },
  { key = "hyjal", name = "Hyjal Summit", m = { "hyjal summit" } },
  { key = "barrow", name = "Barrow Deeps", m = { "barrow deeps" } },
}
local function runsDB()
  PriestHelperCharDB = PriestHelperCharDB or {}
  PriestHelperCharDB.runs = PriestHelperCharDB.runs or { counts = {}, last = {} }
  local r = PriestHelperCharDB.runs
  r.counts = r.counts or {}
  r.last = r.last or {}
  r.extra = r.extra or {}
  return r
end
G.runsDB = runsDB

-- level range of each dungeon and group size of each raid (shown to the right of the name)
local RUN_INFO = {
  scholo = "58-60", stratl = "58-60", stratu = "58-60", strat = "58-60", ubrs = "58-60", dm = "55-60", lbrs = "55-60",
  brd = "52-60", st = "50-60", mara = "46-55", zf = "44-54", ulda = "41-51", rfd = "37-46", sm = "34-45",
  rfk = "29-38", gnomer = "29-38", bfd = "24-32", stock = "24-31", sfk = "22-30", wc = "17-24", vc = "17-26", rfc = "13-18",
  naxx = "40-man", aq40 = "40-man", bwl = "40-man", mc = "40-man", ony = "40-man",
  aq20 = "20-man", zg = "20-man", hyjal = "20-man", barrow = "10-man",
}
-- where each dungeon or raid is found (shown after the level range)
local ZONE_INFO = {
  scholo = "Western Plaguelands", stratl = "Eastern Plaguelands", stratu = "Eastern Plaguelands", strat = "Eastern Plaguelands",
  ubrs = "Blackrock Mountain", lbrs = "Blackrock Mountain", brd = "Blackrock Mountain", dm = "Feralas",
  st = "Swamp of Sorrows", mara = "Desolace", zf = "Tanaris", ulda = "Badlands", rfd = "The Barrens", sm = "Tirisfal Glades",
  rfk = "The Barrens", gnomer = "Dun Morogh", bfd = "Ashenvale", stock = "Stormwind City", sfk = "Silverpine Forest",
  wc = "The Barrens", vc = "Westfall", rfc = "Orgrimmar",
  naxx = "Eastern Plaguelands", aq40 = "Silithus", aq20 = "Silithus", bwl = "Blackrock Mountain", mc = "Blackrock Mountain",
  ony = "Dustwallow Marsh", zg = "Stranglethorn Vale", hyjal = "Caverns of Time, Tanaris",
}
G.ZONE_INFO = ZONE_INFO
local function runColumn(parent, x, y, w, title, list, r, col)
  local ROW = 30
  -- only rows that are shown
  local rows, total, most = {}, 0, 1
  for _, d in ipairs(list) do
    local n = tonumber(r.counts[d.key]) or 0
    total = total + n
    if n > most then most = n end
    if not (d.hideZero and n == 0) then rows[#rows + 1] = { d = d, n = n } end
  end
  rect(parent, x, y, w, 30, col[1] * 0.35, col[2] * 0.35, col[3] * 0.35, 1)
  rect(parent, x, y + 30, w, 2, col[1], col[2], col[3], 1)
  local h = put(parent, x + 12, y + 6, "|cffffffff" .. title .. "|r")
  if _G.GameFontNormalLarge then h:SetFontObject(_G.GameFontNormalLarge) end
  local tt = put(parent, x + w - 150, y + 8, MUTED .. "total  |r|cffffd100" .. total .. "|r", 138)
  tt:SetJustifyH("RIGHT")
  y = y + 36
  for i, row in ipairs(rows) do
    local d, n = row.d, row.n
    if i % 2 == 1 then rect(parent, x, y, w, ROW, 0.11, 0.12, 0.18, 0.95) else rect(parent, x, y, w, ROW, 0.14, 0.15, 0.22, 0.95) end
    if n > 0 then
      rect(parent, x, y, 3, ROW, 0.2, 0.85, 0.3, 1)
      rect(parent, x + 3, y + ROW - 3, math.max(2, (w - 3) * n / most), 3, col[1], col[2], col[3], 0.9)
    else
      rect(parent, x, y, 3, ROW, 0.25, 0.27, 0.35, 1)
    end
    local nm = put(parent, x + 12, y + 8, (n > 0 and TXT or MUTED) .. d.name .. "|r" .. (RUN_INFO[d.key] and ("  |cff6f8fbf(" .. RUN_INFO[d.key] .. ")|r") or ""), w - 12 - 140)
    if nm.SetWordWrap then nm:SetWordWrap(false) end
    local lr = put(parent, x + w - 135, y + 9, MUTED .. (r.last[d.key] or "") .. "|r", 72)
    lr:SetJustifyH("RIGHT")
    local c = put(parent, x + w - 58, y + 5, (n > 0 and "|cffffd100" or MUTED) .. n .. "|r", 50)
    if _G.GameFontNormalLarge then c:SetFontObject(_G.GameFontNormalLarge) end
    c:SetJustifyH("RIGHT")
    y = y + ROW
  end
  return y
end

-- ===== clickable pooled buttons (raid rows and item rows) =====
local bpool, bused, bhost = {}, 0, nil
local function hideBtns() bused = 0; for _, b in ipairs(bpool) do b:Hide() end end
do
  local orig = G.hideExtra
  G.hideExtra = function() if orig then orig() end; hideBtns() end
end
local function rbtn(parent, x, y, w, h)
  if bhost ~= parent then bhost = parent; bpool = {}; bused = 0 end
  bused = bused + 1
  local b = bpool[bused]
  if not b then
    b = CreateFrame("Button", nil, parent)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(20, 20)
    b.icon:SetPoint("LEFT", b, "LEFT", 4, 0)
    b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.fs:SetJustifyH("LEFT")
    b.fs:SetWordWrap(false)
    b.pct = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.pct:SetJustifyH("RIGHT")
    b.pct:SetWordWrap(false)
    b.pct:SetPoint("RIGHT", b, "RIGHT", -8, 0)
    b.pct:SetWidth(56)
    bpool[bused] = b
  end
  b.itemID, b.action = nil, nil
  if b.wantBg then b.wantBg:Hide() end
  b:SetScript("OnEnter", nil); b:SetScript("OnLeave", nil); b:SetScript("OnClick", nil)
  b.icon:Hide()
  b.fs:SetText(""); b.fs:Hide()
  if b.pct then b.pct:SetText(""); b.pct:Hide() end
  b:ClearAllPoints()
  b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  b:SetSize(w, h)
  b:Show()
  return b
end

local iiCache = {}
G.lootPending = G.lootPending or {}
local function itemInfoOf(id)
  local c = iiCache[id]
  if c then return c[1], c[2], c[3], c[4] end
  local name, link, quality, icon
  pcall(function()
    local gi = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    local n, l, q = gi(id)
    name, link, quality = n, l, q
  end)
  pcall(function()
    local inst = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    icon = select(5, inst(id))
  end)
  if name then
    iiCache[id] = { name, link, quality, icon }
    G.lootPending[id] = nil
  else
    if not G.lootPending[id] and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
    G.lootPending[id] = true
  end
  return name, link, quality, icon
end

local function itemRow(parent, x, y, w, id, fallbackName, listed, zoneName, wanted)
  local b = rbtn(parent, x, y, w, 24)
  if not b.wantBg then
    b.wantBg = b:CreateTexture(nil, "BACKGROUND")
    b.wantBg:SetAllPoints(b)
    b.wantBg:SetColorTexture(0.37, 0.82, 0.41, 0.10)
  end
  if wanted then b.wantBg:Show() else b.wantBg:Hide() end
  local name, link, quality, icon = itemInfoOf(id)
  b.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
  b.icon:Show()
  local col = "|cffe8eaf0"
  if quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality] and ITEM_QUALITY_COLORS[quality].hex then col = ITEM_QUALITY_COLORS[quality].hex end
  b.fs:ClearAllPoints()
  b.fs:SetPoint("LEFT", b, "LEFT", 30, 0)
  b.fs:SetWidth(w - 94)
  b.fs:SetText(col .. (name or fallbackName or ("item " .. id)) .. "|r" .. (listed and "  |cffa335eeBiS|r" or "") .. (wanted and "  |cff5fd068Your Target|r" or ""))
  b.fs:Show()
  if b.pct then
    local D = _G.FatchysDrops
    local p, boss, cl
    if D and zoneName then
      p, boss, cl = D.pct2(zoneName, name)
      if not p then p, boss, cl = D.pct2(zoneName, fallbackName) end
    end
    if p then b.pct:SetText(D.col(cl) .. D.fmt(p) .. D.tag(cl) .. "|r") else b.pct:SetText("|cff6b7080not known yet|r") end
    b.pct:Show()
  end
  b.itemID, b.itemName = id, name or fallbackName
  b:SetScript("OnEnter", function(self)
    if GameTooltip then
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. self.itemID)
      GameTooltip:Show()
    end
  end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  b:SetScript("OnClick", function(self)
    local _, l = itemInfoOf(self.itemID)
    l = l or ("|cffffffff|Hitem:" .. self.itemID .. "::::::::::::::|h[" .. tostring(self.itemName or self.itemID) .. "]|h|r")
    if G.shiftDown and G.shiftDown() and G.insertLink then G.insertLink(l)
    elseif SetItemRef then pcall(SetItemRef, "item:" .. self.itemID, l, "LeftButton") end
  end)
  return b
end

-- raid bosses and drops: classic tables from the loot file, plus the raids that only exist in Forever (from your BiS lists)
local function raidBosses(def)
  local loot = _G.PriestHelperRaidLoot or {}
  for _, rl in ipairs(loot) do
    if rl.key == def.key then return rl.bosses, false end
  end
  local out, byName = {}, {}
  local lists = (G.DATA and G.DATA.lists) or _G.PriestHelperData and _G.PriestHelperData.lists or {}
  for _, slots in pairs(lists) do
    for _, opts in pairs(slots) do
      for _, o in ipairs(opts) do
        if o.raid and o.raidName == def.name then
          local bn = o.boss or "Boss"
          local e = byName[bn]
          if not e then e = { n = bn, items = {}, seen = {} }; byName[bn] = e; out[#out + 1] = e end
          if not e.seen[o.id] then e.seen[o.id] = true; e.items[#e.items + 1] = { o.id, o.name } end
        end
      end
    end
  end
  return out, true
end

-- ===== Undermine Reals: every boss gives one a day; the game's own daily reset clears the list =====
local REAL_SKIP = { ["trash"] = 1, ["stratholme courier"] = 1, ["darkstone tablet"] = 1, ["blood steward of kirtonos"] = 1,
  ["kormok"] = 1, ["lord valthalak"] = 1, ["death knight darkreaver"] = 1, ["lord blackwood"] = 1, ["malor the zealous"] = 1 }
function G.realBosses(key)
  G.realBossCache = G.realBossCache or {}
  if G.realBossCache[key] then return G.realBossCache[key] end
  local out = {}
  if RUN_INFO[key] ~= "58-60" then return out end -- only the level 58-60 dungeons are tracked
  for _, rl in ipairs(_G.PriestHelperRaidLoot or {}) do
    if rl.key == key then
      for _, bo in ipairs(rl.bosses or {}) do
        local n = tostring(bo.n)
        local l = n:lower()
        if not REAL_SKIP[l] and not l:find("heirloom", 1, true) then out[#out + 1] = n end
      end
    end
  end
  G.realBossCache[key] = out
  return out
end
-- next daily reset for the Americas: every day at 15:00 UTC (8:00 AM in Arizona, 7:00 AM Pacific in winter).
-- time() counts seconds since 1970 UTC, so this does not depend on the computer's time zone or daylight saving.
local function nextRealReset(now)
  local day = now - (now % 86400)          -- 00:00 UTC today
  local r = day + 15 * 3600
  if r <= now then r = r + 86400 end
  return r
end
function G.realsToday()
  local r = runsDB()
  local now = time()
  local rs = r.reals
  if not rs or not rs.resetAt or now >= rs.resetAt then
    rs = { resetAt = nextRealReset(now), got = {}, rule = "15utc" }
    r.reals = rs
  elseif rs.rule ~= "15utc" then
    -- list saved under the old rule: keep what you already gathered, just move the reset to 15:00 UTC
    rs.resetAt = nextRealReset(now)
    rs.rule = "15utc"
  end
  return rs
end

local function renderLoot(parent, width, cfg)
  local y = 8
  local r = runsDB()
  PriestHelperCharDB.raidOpen = PriestHelperCharDB.raidOpen or {}
  local open = PriestHelperCharDB.raidOpen
  local rl = {}
  for _, d in ipairs(cfg.raid and G.RUN_RAIDS or G.RUN_DUNGEONS) do rl[#rl + 1] = d end
  local names = {}
  for k, e in pairs(r.extra) do if (e.raid and true or false) == cfg.raid then names[#names + 1] = k end end
  table.sort(names)
  for _, k in ipairs(names) do rl[#rl + 1] = { key = k, name = r.extra[k].name or k } end
  local wantedSet = {}
  pcall(function()
    local sp = G.getSpec and G.getSpec()
    local tg = (DB().specTargets and DB().specTargets[sp]) or {}
    local worn = {}
    for slot = 1, 19 do
      local wid = GetInventoryItemID and GetInventoryItemID("player", slot)
      if wid then worn[wid] = true end
    end
    for _, tid in pairs(tg) do if type(tid) == "number" and not worn[tid] then wantedSet[tid] = true end end
  end)
  local wantedBy, wantTotal, wantPlaces = {}, 0, 0
  for _, d in ipairs(rl) do
    local wl = { n = 0, list = {} }
    local okB, bl = pcall(raidBosses, d)
    if okB and type(bl) == "table" then
      for _, bo in ipairs(bl) do
        for _, it in ipairs(bo.items or {}) do
          if wantedSet[it[1]] then wl.n = wl.n + 1; wl.list[#wl.list + 1] = { it[1], it[2], bo.n } end
        end
      end
    end
    wantedBy[d.key] = wl
    wantTotal = wantTotal + wl.n
    if wl.n > 0 then wantPlaces = wantPlaces + 1 end
  end
  local total, most = 0, 1
  for _, d in ipairs(rl) do
    local n = tonumber(r.counts[d.key]) or 0
    total = total + n
    if n > most then most = n end
  end
  local big = put(parent, 10, y, "|cffffffff" .. (cfg.heading or cfg.title) .. "|r")
  if _G.GameFontNormalHuge or _G.GameFontNormalLarge then big:SetFontObject(_G.GameFontNormalHuge or _G.GameFontNormalLarge) end
  if not cfg.raid then
    local rs = G.realsToday()
    local secs = math.max(0, (rs.resetAt or 0) - time())
    local hh, mm = math.floor(secs / 3600), math.floor((secs % 3600) / 60)
    local rt = put(parent, width - 290, y + 8, "|cff8b93a7Undermine Reals reset in|r |cffe6b840" .. hh .. "h " .. mm .. "m|r", 250)
    rt:SetJustifyH("RIGHT")
  end
  y = y + 30
  local f = put(parent, 10, y, MUTED .. cfg.intro .. "|r", width - 40)
  y = y + (tonumber(f:GetStringHeight()) or 16) + 4
  local fn = put(parent, 10, y, "|cff6b7080Drop % comes from published WoW Forever loot tables. \"no data\" means no number is published for that item yet.|r", width - 40)
  y = y + (tonumber(fn:GetStringHeight()) or 14) + 10
  -- summary cards
  local bestName, bestN, lastRun = "none yet", 0, nil
  for _, d in ipairs(rl) do
    local n = tonumber(r.counts[d.key]) or 0
    if n > bestN then bestN, bestName = n, d.name end
    local lr0 = r.last[d.key]
    if lr0 and lr0 ~= "" and (not lastRun or tostring(lr0) > tostring(lastRun)) then lastRun = lr0 end
  end
  do
    local gap = 12
    local cw = math.floor((width - 40 - gap * 2) / 3)
    local wantTxt = wantTotal > 0 and ("|cff5fd068" .. wantTotal .. (wantTotal == 1 and " item" or " items") .. "|r |cffb8bccbin " .. wantPlaces .. (cfg.raid and (wantPlaces == 1 and " raid" or " raids") or (wantPlaces == 1 and " dungeon" or " dungeons")) .. "|r") or (MUTED .. "none of your targets drop here|r")
    local cards
    if cfg.raid then
      cards = {
        { "ITEMS YOU WANT HERE", wantTxt },
        { "MOST RUN", (bestN > 0 and "|cffe5b94a" or MUTED) .. bestName .. "|r" },
        { "TOTAL RAID RUNS", "|cffffffff" .. total .. "|r" },
      }
    else
      local realTot, realGot = 0, 0
      pcall(function()
        local gotAll = G.realsToday().got
        for _, d in ipairs(rl) do
          local lst = G.realBosses(d.key)
          realTot = realTot + #lst
          local gm = gotAll[d.key] or {}
          for _, bn in ipairs(lst) do if gm[bn] then realGot = realGot + 1 end end
        end
      end)
      local secs = math.max(0, (G.realsToday().resetAt or 0) - time())
      local rtxt = "|cffffffff" .. realGot .. " gathered|r |cff8b93a7(resets in " .. math.floor(secs / 3600) .. "h " .. math.floor((secs % 3600) / 60) .. "m)|r"
      cards = {
        { "UNDERMINE REALS TODAY", rtxt },
        { "ITEMS YOU WANT HERE", wantTxt },
        { "TOTAL DUNGEON RUNS", "|cffffffff" .. total .. "|r" },
      }
    end
    for i, c in ipairs(cards) do
      local cx = 10 + (i - 1) * (cw + gap)
      rect(parent, cx, y, cw, 58, 0.15, 0.18, 0.25, 1)
      rect(parent, cx + 1, y + 1, cw - 2, 56, 0.040, 0.048, 0.072, 1)
      local lab = put(parent, cx + 14, y + 10, "|cff8b93a7" .. c[1] .. "|r", cw - 28)
      local val = put(parent, cx + 14, y + 28, c[2], cw - 28)
      if _G.GameFontNormalLarge then val:SetFontObject(_G.GameFontNormalLarge) end
      if val.SetWordWrap then val:SetWordWrap(false) end
    end
    y = y + 58 + 14
  end
  local listed = {}
  -- rows that are hidden until used
  local shownList = {}
  for _, d in ipairs(rl) do
    if not (d.hideZero and (tonumber(r.counts[d.key]) or 0) == 0) then shownList[#shownList + 1] = d end
  end
  rl = shownList
  for i, d in ipairs(rl) do d._i = i end
  table.sort(rl, function(a, b)
    local wa, wb = (wantedBy[a.key] and wantedBy[a.key].n) or 0, (wantedBy[b.key] and wantedBy[b.key].n) or 0
    if wa ~= wb then return wa > wb end
    return a._i < b._i
  end)
  pcall(function() if PriestHelperQuestUI and PriestHelperQuestUI.listedItems then listed = PriestHelperQuestUI.listedItems() end end)
  local w = width - 40
  local colW = math.floor((w - 24) / 2)
  put(parent, 24, y, "|cff8b93a7" .. (cfg.raid and "RAID" or "DUNGEON") .. "|r")
  put(parent, 10 + w - 160, y, "|cff8b93a7LAST RUN|r", 90):SetJustifyH("RIGHT")
  put(parent, 10 + w - 62, y, "|cff8b93a7RUNS|r", 52):SetJustifyH("RIGHT")
  y = y + 18
  for _, d in ipairs(rl) do
    local n = tonumber(r.counts[d.key]) or 0
    local isOpen = open[d.key]
    local col = cfg.color
    -- exactly the tab look: black outline, body, bright top edge, dark 2px bottom edge, shine over the upper half
    rect(parent, 11, y + 37, w - 2, 2, 0, 0, 0, 0.30)
    rect(parent, 10, y, w, 35, 0, 0, 0, 0.92)
    if isOpen then
      rect(parent, 11, y + 1, w - 2, 33, 0.058, 0.070, 0.102, 1)
      rect(parent, 11, y + 1, w - 2, 3, 0.90, 0.72, 0.25, 1)
      rect(parent, 11, y + 4, w - 2, 1, 1, 1, 1, 0.10)
      rect(parent, 11, y + 5, w - 2, 15, 1, 1, 1, 0.05)
    else
      rect(parent, 11, y + 1, w - 2, 33, 0.030, 0.036, 0.054, 1)
      rect(parent, 11, y + 1, w - 2, 1, 1, 1, 1, 0.22)
      rect(parent, 11, y + 2, w - 2, 16, 1, 1, 1, 0.075)
    end
    rect(parent, 11, y + 32, w - 2, 2, 0, 0, 0, 0.45)
    rect(parent, 11, y + 1, 1, 33, 1, 1, 1, 0.06)
    rect(parent, 10 + w - 2, y + 1, 1, 33, 0, 0, 0, 0.35)
    rect(parent, 11, y + 1, 3, 33, n > 0 and col[1] or 0.25, n > 0 and col[2] or 0.28, n > 0 and col[3] or 0.34, 1)

    rect(parent, 11, y + 1, 3, 32, n > 0 and col[1] or 0.25, n > 0 and col[2] or 0.28, n > 0 and col[3] or 0.34, 1)
    rect(parent, 14, y + 30, w - 5, 3, 0.13, 0.15, 0.21, 1)
    if n > 0 then rect(parent, 14, y + 30, math.max(2, (w - 5) * n / most), 3, 0.90, 0.72, 0.25, 1) end
    local info = RUN_INFO[d.key]
    local nm = put(parent, 24, y + 8, (isOpen and "|cff66ccff[-]|r " or "|cff66ccff[+]|r ") .. (n > 0 and "|cffffffff" or "|cffb8bccb") .. d.name .. "|r" .. (info and ("  |cff6f8fbf(" .. info .. ")|r") or "") .. (ZONE_INFO[d.key] and ("  |cff8b93a7" .. ZONE_INFO[d.key] .. "|r") or ""), w - (cfg.raid and 220 or 400))
    if nm.SetWordWrap then nm:SetWordWrap(false) end
    if _G.GameFontNormal then nm:SetFontObject(_G.GameFontNormal) end
    local lr = put(parent, 10 + w - 160, y + 11, MUTED .. (r.last[d.key] or "") .. "|r", 90)
    lr:SetJustifyH("RIGHT")
    if cfg.raid then
      local okE, ent = pcall(G.raidEntry, d.key)
      if okE and ent then
        local ec = put(parent, 10 + w - 650, y + 11, ent, 480)
        ec:SetJustifyH("RIGHT")
      end
    end
    if not cfg.raid then
      local list = G.realBosses(d.key)
      if #list > 0 then
        local got = G.realsToday().got[d.key] or {}
        local have = 0
        for _, bn in ipairs(list) do if got[bn] then have = have + 1 end end
        local left = #list - have
        local rtxt = left == 0 and "|cff7fe08aAll Reals gathered|r" or ("|cffe6b840Reals left " .. left .. " / " .. #list .. "|r")
        local rc = put(parent, 10 + w - 360, y + 11, rtxt, 190)
        rc:SetJustifyH("RIGHT")
      end
    end
    local c = put(parent, 10 + w - 62, y + 5, (n > 0 and "|cffe5b94a" or MUTED) .. n .. "|r", 52)
    if _G.GameFontNormalLarge then c:SetFontObject(_G.GameFontNormalLarge) end
    c:SetJustifyH("RIGHT")
    local hb = rbtn(parent, 10, y, w, 34)
    if not hb.hov then
      hb.hov = hb:CreateTexture(nil, "HIGHLIGHT")
      hb.hov:SetAllPoints(hb)
      hb.hov:SetColorTexture(1, 1, 1, 0.07)
    end
    local key = d.key
    hb:SetScript("OnClick", function() open[key] = not open[key] or nil; if G.refresh then pcall(G.refresh) end end)
    y = y + 38
    do
      local wl = wantedBy[d.key]
      if wl and wl.n > 0 then
        local names = {}
        for i, it in ipairs(wl.list) do
          if i > 3 then break end
          local nmI = itemInfoOf(it[1]) or it[2] or ("item " .. it[1])
          names[#names + 1] = nmI .. " |cff8b93a7(" .. tostring(it[3]) .. ")|r"
        end
        local more = wl.n > 3 and ("  |cff8b93a7+" .. (wl.n - 3) .. " more|r") or ""
        put(parent, 30, y, "|cff5fd068" .. wl.n .. (wl.n == 1 and " item" or " items") .. " you want:|r  " .. table.concat(names, ", ") .. more, w - 50)
        y = y + 22
      end
    end
    if isOpen then
      local bosses, fromLists = raidBosses(d)
      if #bosses == 0 then
        put(parent, 30, y, MUTED .. "No drops known for this raid yet.|r"); y = y + 24
      end
      -- dungeons: bosses you still need a Real from come first
      local gotMap, eligible = {}, {}
      if not cfg.raid then
        gotMap = G.realsToday().got[d.key] or {}
        for _, bn in ipairs(G.realBosses(d.key)) do eligible[bn] = true end
        local pend, done, other = {}, {}, {}
        for _, bo in ipairs(bosses) do
          if eligible[bo.n] then
            if gotMap[bo.n] then done[#done + 1] = bo else pend[#pend + 1] = bo end
          else other[#other + 1] = bo end
        end
        bosses = {}
        for _, t in ipairs({ pend, done, other }) do for _, bo in ipairs(t) do bosses[#bosses + 1] = bo end end
      end
      for _, bo in ipairs(bosses) do
        rect(parent, 20, y, w - 20, 22, 0.030, 0.036, 0.054, 1)
        local realTag = ""
        if eligible[bo.n] then realTag = gotMap[bo.n] and "   |cff7fe08aReal gathered today|r" or "   |cffe6b840Real not yet|r" end
        put(parent, 30, y + 4, GOLD .. bo.n .. "|r  |cff8b90a0(" .. #bo.items .. " item" .. (#bo.items == 1 and "" or "s") .. ")|r" .. realTag, w - 60)
        y = y + 26
        local rows = math.ceil(#bo.items / 2)
        for i, it in ipairs(bo.items) do
          local cx = 24 + ((i - 1) % 2) * (colW + 8)
          local cy = y + math.floor((i - 1) / 2) * 24
          itemRow(parent, cx, cy, colW, it[1], it[2], listed[it[1]] and true or false, d.name, wantedSet[it[1]] and true or false)
        end
        y = y + rows * 24 + 8
      end
      y = y + 6
    end
  end
  if cfg.reset then
    y = y + 6
    if not G.runsBtn then G.runsBtn = G.flatButton(parent, 150, 24, "Reset run counts", true) end
    local rb = G.runsBtn
    rb:SetParent(parent); rb:ClearAllPoints(); rb:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, -y); rb:Show()
    rb:SetScript("OnClick", function()
      local rr = runsDB(); rr.counts = {}; rr.last = {}; rr.extra = {}; rr.cur = nil
      if G.refresh then pcall(G.refresh) end
    end)
    y = y + 34
  end
  return y + 20
end

-- can you walk into this raid right now? (level 60 for all three; Onyxia also needs the Drakefire Amulet in your bags)
function G.raidEntry(key)
  if key ~= "hyjal" and key ~= "barrow" and key ~= "ony" then return nil end
  local lvl = 0
  pcall(function() lvl = tonumber(UnitLevel("player")) or 0 end)
  if lvl < 60 then return "|cffe05050Needs level 60|r" end
  if key == "ony" then
    -- attunement: done if the last quest of the chain (Blood of the Black Dragon Champion) is finished, or you hold the amulet
    local n, done = 0, false
    pcall(function() n = (GetItemCount and GetItemCount("Drakefire Amulet")) or 0 end)
    pcall(function()
      if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then done = C_QuestLog.IsQuestFlaggedCompleted(6602) and true or false
      elseif GetQuestsCompleted then local q = GetQuestsCompleted(); done = q and q[6602] and true or false end
    end)
    if done or (n and n > 0) then
      if n and n > 0 then return "|cff7fe08aQuest chain is complete, you may enter the lair|r" end
      return "|cff7fe08aQuest chain is complete, you may enter the lair|r  |cffe6b840(Don't forget the Drakefire Amulet)|r"
    end
    return "|cffe05050Quest chain not complete, you cannot enter Onyxia's Lair|r"
  end
  return "|cff7fe08aYou can enter|r"
end

local function renderRuns(parent, width)
  return renderLoot(parent, width, { raid = false, title = "DUNGEON COUNTER", heading = "Dungeons", totalLabel = "all dungeon runs", color = { 0.25, 0.55, 1 }, reset = true,
    intro = "Click a dungeon to see its bosses and drops. Dungeons that drop items from your targets come first, with those items listed under the name. Drops are the original Classic loot tables, and Forever may have changed some. A run counts each time you walk in; walking back in within 30 minutes is the same run." })
end
local function renderRaids(parent, width)
  return renderLoot(parent, width, { raid = true, title = "RAID COUNTER", heading = "Raids", totalLabel = "all raid runs", color = { 1, 0.5, 0.1 },
    intro = "Click a raid to see its bosses and drops. Raids that drop items from your targets come first, with those items listed under the name. Classic raids use the original loot tables, and Forever may have changed some. Hyjal Summit and Barrow Deeps use the items from your gear lists." })
end

function G.renderExtra(view, parent, width)
  hideRects()
  hideClicks()
  G.talentsShown = (view == "talents")
  host = nil -- reset the pool for this parent
  host = parent; pool = pool; used = 0
  for _, f in ipairs(pool) do f:Hide() end
  width = tonumber(width) or 800
  if G.runsBtn then G.runsBtn:Hide() end
  if view == "talents" then return renderTalents(parent, width) end
  hideBtns()
  if view == "runs" then return renderRuns(parent, width) end
  if view == "raids" then return renderRaids(parent, width) end
  return renderProgress(parent, width)
end

-- ===== search box next to the tabs: finds gear this addon lists (BiS lists, raid and dungeon loot) =====
G.onFrame[#G.onFrame + 1] = function(f)
  local MAXR = 12
  local function cap(t) t = tostring(t); return t:sub(1, 1):upper() .. t:sub(2) end
  local eb = CreateFrame("EditBox", nil, f)
  eb:SetAutoFocus(false)
  eb:SetFontObject("GameFontHighlightSmall")
  eb:SetMaxLetters(40)
  eb:SetTextInsets(8, 8, 0, 0)
  eb:SetHeight(22)
  eb:SetPoint("TOPLEFT", f, "TOPLEFT", 722, -72)
  local bg = eb:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  if bg.SetColorTexture then bg:SetColorTexture(0.06, 0.07, 0.10, 1) end
  local ph = eb:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  ph:SetPoint("LEFT", eb, "LEFT", 8, 0)
  ph:SetText("Search gear...")

  local rp = CreateFrame("Frame", nil, f)
  rp:SetFrameStrata("FULLSCREEN_DIALOG")
  rp:SetPoint("TOPLEFT", eb, "BOTTOMLEFT", 0, -2)
  rp:SetSize(470, 10)
  local rbg = rp:CreateTexture(nil, "BACKGROUND")
  rbg:SetAllPoints()
  if rbg.SetColorTexture then rbg:SetColorTexture(0.05, 0.06, 0.09, 0.98) end
  rp:Hide()
  eb:SetFrameStrata("FULLSCREEN_DIALOG")
  -- clicking anywhere else closes the list; the click still goes through to what you clicked.
  -- GLOBAL_MOUSE_DOWN does that; if this client has no such event, an invisible click catcher does it instead.
  local gm = CreateFrame("Frame", nil, f)
  local okGM = pcall(gm.RegisterEvent, gm, "GLOBAL_MOUSE_DOWN")
  if okGM then
    gm:SetScript("OnEvent", function()
      if rp:IsShown() and not (rp:IsMouseOver() or eb:IsMouseOver()) then rp:Hide(); eb:ClearFocus() end
    end)
  else
    local catcher = CreateFrame("Button", nil, UIParent)
    catcher:SetFrameStrata("FULLSCREEN")
    catcher:SetAllPoints(UIParent)
    catcher:EnableMouse(true)
    catcher:Hide()
    catcher:SetScript("OnClick", function() rp:Hide(); eb:ClearFocus() end)
    rp:SetScript("OnShow", function() catcher:Show() end)
    rp:SetScript("OnHide", function() catcher:Hide() end)
  end
  local rows = {}
  local openRow
  local more = rp:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  more:SetJustifyH("LEFT")

  local function row(i)
    local b = rows[i]
    if b then return b end
    b = CreateFrame("Button", nil, rp)
    b:SetHeight(22)
    b:SetPoint("TOPLEFT", rp, "TOPLEFT", 4, -4 - (i - 1) * 23)
    b:SetPoint("TOPRIGHT", rp, "TOPRIGHT", -4, -4 - (i - 1) * 23)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(18, 18)
    b.icon:SetPoint("LEFT", b, "LEFT", 2, 0)
    b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b.fs:SetPoint("LEFT", b, "LEFT", 26, 0)
    b.fs:SetPoint("RIGHT", b, "RIGHT", -2, 0)
    b.fs:SetJustifyH("LEFT")
    b.fs:SetWordWrap(false)
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    if b.hl.SetColorTexture then b.hl:SetColorTexture(1, 1, 1, 0.08) end
    b.sel = b:CreateTexture(nil, "BACKGROUND")
    b.sel:SetAllPoints()
    if b.sel.SetColorTexture then b.sel:SetColorTexture(0.90, 0.72, 0.25, 0.18) end
    b.sel:Hide()
    b:SetScript("OnEnter", function(self)
      if GameTooltip and self.itemID then
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. self.itemID)
        GameTooltip:Show()
      end
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    b:SetScript("OnClick", function(self) openRow(self) end)
    rows[i] = b
    return b
  end

  -- the lowercase search index is built once (lists never change during a session)
  local idx
  local function buildIdx()
    idx = {}
    local lists = (G.DATA and G.DATA.lists) or (_G.PriestHelperData and _G.PriestHelperData.lists) or {}
    for spec, slots in pairs(lists) do
      for slot, opts in pairs(slots) do
        for i, o in ipairs(opts) do
          if o.id and o.name then
            idx[#idx + 1] = { id = o.id, name = o.name, l = tostring(o.name):lower(), bis = cap(spec) .. " " .. cap(slot) .. " #" .. i }
          end
        end
      end
    end
    for _, rl in ipairs(_G.PriestHelperRaidLoot or {}) do
      for _, bs in ipairs(rl.bosses or {}) do
        for _, it in ipairs(bs.items or {}) do
          if it[1] and it[2] then
            idx[#idx + 1] = { id = it[1], name = it[2], l = tostring(it[2]):lower(), loot = tostring(rl.name) .. " - " .. tostring(bs.n) }
          end
        end
      end
    end
  end

  local function collect(q)
    if not idx then buildIdx() end
    local byId, order = {}, {}
    for _, x in ipairs(idx) do
      if x.l:find(q, 1, true) then
        local e = byId[x.id]
        if not e then e = { id = x.id, name = x.name, l = x.l, bis = {}, loot = {} }; byId[x.id] = e; order[#order + 1] = e end
        if x.bis then e.bis[#e.bis + 1] = x.bis else e.loot[#e.loot + 1] = x.loot end
      end
    end
    for _, e in ipairs(order) do table.sort(e.bis); table.sort(e.loot) end
    table.sort(order, function(a, b)
      local pa = a.l:find(q, 1, true) == 1 and 0 or 1
      local pb = b.l:find(q, 1, true) == 1 and 0 or 1
      if pa ~= pb then return pa < pb end
      return tostring(a.name) < tostring(b.name)
    end)
    return order
  end

  local sel = 0 -- keyboard-selected result (0 = none)
  local function paintSel()
    for i, b in ipairs(rows) do
      if b.sel then b.sel:SetShown(i == sel and b:IsShown() and b.itemID ~= nil) end
    end
  end
  function openRow(b)
    if not b or not b.itemID then return end
    local _, l = itemInfoOf(b.itemID)
    l = l or ("|cffffffff|Hitem:" .. b.itemID .. "::::::::::::::|h[" .. tostring(b.itemName or b.itemID) .. "]|h|r")
    if G.shiftDown and G.shiftDown() and G.insertLink then G.insertLink(l)
    elseif SetItemRef then pcall(SetItemRef, "item:" .. b.itemID, l, "LeftButton") end
  end

  local function update()
    local txt = eb:GetText() or ""
    if txt == "" then ph:Show() else ph:Hide() end
    local q = txt:lower():gsub("^%s+", ""):gsub("%s+$", "")
    for _, b in ipairs(rows) do b:Hide() end
    more:Hide()
    sel = 0
    if #q < 2 then rp:Hide() return end
    local res = collect(q)
    local n = math.min(#res, MAXR)
    if #res == 0 then
      row(1)
      local b = rows[1]
      b.itemID = nil
      b.icon:Hide()
      b.fs:SetText("|cff8b90a0Nothing in this addon's lists matches \"" .. q .. "\"|r")
      b:Show()
      rp:SetHeight(32)
      rp:Show()
      return
    end
    for i = 1, n do
      local e = res[i]
      local b = row(i)
      local name, _, quality, icon = itemInfoOf(e.id)
      local col = "|cffe8eaf0"
      if quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality] and ITEM_QUALITY_COLORS[quality].hex then col = ITEM_QUALITY_COLORS[quality].hex end
      local ctx = {}
      if #e.bis > 0 then ctx[#ctx + 1] = e.bis[1] .. (#e.bis > 1 and (" +" .. (#e.bis - 1)) or "") end
      if #e.loot > 0 then ctx[#ctx + 1] = e.loot[1] .. (#e.loot > 1 and (" +" .. (#e.loot - 1)) or "") end
      b.itemID, b.itemName = e.id, name or e.name
      b.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
      b.icon:Show()
      b.fs:SetText(col .. (name or e.name) .. "|r" .. (#e.bis > 0 and "  |cffa335eeBiS|r" or "") .. "  |cff8b90a0" .. table.concat(ctx, "  |  ") .. "|r")
      b:Show()
    end
    local h = 8 + n * 23
    if #res > n then
      more:ClearAllPoints()
      more:SetPoint("TOPLEFT", rp, "TOPLEFT", 10, -h)
      more:SetText((#res - n) .. " more, type more letters to narrow it down")
      more:Show()
      h = h + 18
    end
    rp:SetHeight(h)
    rp:SetWidth(math.max(200, math.min(470, (tonumber(f:GetWidth()) or 860) - 722 - 8)))
    rp:Show()
    paintSel()
  end
  -- typing waits for a short pause before searching, so fast typing never stalls
  local token = 0
  local function later()
    token = token + 1
    local my = token
    local txt = eb:GetText() or ""
    if txt == "" then ph:Show() else ph:Hide() end
    if C_Timer and C_Timer.After then
      C_Timer.After(0.15, function() if my == token then pcall(update) end end)
    else
      update()
    end
  end
  local clear = CreateFrame("Button", nil, eb)
  clear:SetSize(18, 18)
  clear:SetPoint("RIGHT", eb, "RIGHT", -3, 0)
  clear.t = clear:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  clear.t:SetPoint("CENTER")
  clear.t:SetText("x")
  clear:Hide()
  clear:SetScript("OnClick", function() token = token + 1; eb:SetText(""); update() end)
  eb:SetScript("OnTextChanged", function(self) clear:SetShown((self:GetText() or "") ~= ""); later() end)
  eb:SetScript("OnArrowPressed", function(_, key)
    if not rp:IsShown() then return end
    local n = 0
    for _, b in ipairs(rows) do if b:IsShown() and b.itemID then n = n + 1 end end
    if n == 0 then return end
    if key == "DOWN" then sel = sel % n + 1 elseif key == "UP" then sel = (sel - 2) % n + 1 else return end
    paintSel()
  end)
  eb:SetScript("OnEscapePressed", function(self) token = token + 1; self:SetText(""); self:ClearFocus(); update() end)
  eb:SetScript("OnEnterPressed", function(self)
    token = token + 1
    update() -- make sure the list matches what was typed
    if sel > 0 and rows[sel] then openRow(rows[sel]) end
    if sel == 0 then self:ClearFocus() end
  end)
  eb:SetScript("OnEditFocusGained", function() ph:Hide() end)
  eb:SetScript("OnEditFocusLost", function(self) if (self:GetText() or "") == "" then ph:Show() end end)

  -- width follows the window; hidden when the window is too narrow (the Raid gear and Sets buttons sit at the right)
  local function place()
    local w = (f:GetWidth() or 860) - 722 - 232
    if w < 90 then eb:Hide(); rp:Hide() return end
    eb:SetWidth(math.min(210, w))
    eb:Show()
    token = token + 1
    update()
  end
  if f.HookScript then pcall(f.HookScript, f, "OnSizeChanged", place) end
  G.searchBox = eb
  place()
end

-- ===== login: baseline for the change badge, chat note when there is something new =====
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(self, event, isLogin, isReload)
  if C_Timer and C_Timer.After then
    C_Timer.After(6, function()
      pcall(function()
        local db = DB()
        if db.chgSeen == nil then G.markChangesSeen() return end
        local n = newChangeCount()
        if n > 0 and isLogin and select(2, UnitClass("player")) == "PRIEST" then -- only your own class (the preview build loads all nine)
          print("|cffffd100Fatchy's Gear & Class Helper:|r " .. n .. " new change" .. (n == 1 and "" or "s") .. " to your gear lists. Open the window and click List changes.")
        end
        if G.recordProgress then G.recordProgress() end
        pcall(saveSpecSnap)
      end)
    end)
  end
end)


-- ===== quest reward warning: banner + "BiS" marker when a quest offers a BiS item =====
local questSeen = {}
local dialogOpen = false -- true while an NPC quest dialog is open (QUEST_DETAIL / PROGRESS / COMPLETE until QUEST_FINISHED)
local function frameShown(fr) return fr and fr.IsVisible and fr:IsVisible() and true or false end
-- the quest LOG calls are only trusted while the map / quest log window is open and no NPC dialog is
local function logWindowOpen()
  return not dialogOpen and (frameShown(_G.WorldMapFrame) or frameShown(_G.QuestLogFrame) or frameShown(_G.QuestMapFrame))
end
local function questItems()
  local out, seen = {}, {}
  local function add(kind, i, link)
    local id = link and tonumber(link:match("item:(%d+)"))
    if id and not seen[kind .. i] then
      seen[kind .. i] = true
      out[#out + 1] = { kind = kind, index = i, link = link, id = id }
    end
  end
  -- quest dialog (talking to the NPC) and quest log (the map / quest log detail page) use different calls
  local qid = C_QuestLog and C_QuestLog.GetSelectedQuest and try(C_QuestLog.GetSelectedQuest)
  local sources = {
    { GetNumQuestChoices, GetNumQuestRewards, GetQuestItemLink, nil },
    { GetNumQuestLogChoices, GetNumQuestLogRewards, GetQuestLogItemLink, qid },
  }
  for si, src in ipairs(sources) do
    local nChoices, nRewards, linkFn, id = src[1], src[2], src[3], src[4]
    -- while a quest dialog is open only the dialog calls count; the quest log still points at whatever quest was selected before
    if nChoices and linkFn and (si == 1 or logWindowOpen()) then
      local nc = tonumber(try(nChoices, id)) or tonumber(try(nChoices)) or 0
      for i = 1, nc do add("choice", i, try(linkFn, "choice", i, id) or try(linkFn, "choice", i)) end
      local nr = nRewards and (tonumber(try(nRewards, id)) or tonumber(try(nRewards))) or 0
      for i = 1, nr do add("reward", i, try(linkFn, "reward", i, id) or try(linkFn, "reward", i)) end
    end
  end
  -- last resort: read the links straight off the visible reward buttons
  if #out == 0 and logWindowOpen() then
    for i = 1, 12 do
      local b = _G["QuestInfoRewardsFrameQuestInfoItem" .. i]
      if b and b.IsShown and b:IsShown() and b.type and b.GetID then
        local id = b:GetID()
        local link = try(GetQuestLogItemLink, b.type, id) or try(GetQuestItemLink, b.type, id)
        if link then add(b.type == "choice" and "choice" or "reward", id, link) end
      end
    end
  end
  return out
end
local function bisIds()
  local set = {}
  local function add(id, sk, rank)
    local k = ({ holy = "H", disc = "D", shadow = "S" })[sk] or "S"
    set[id] = set[id] or {}
    local cur = set[id][k]
    if not cur or (rank and (cur == true or rank < cur)) then set[id][k] = rank or true end
  end
  for sk, lists in pairs((PriestHelperData and PriestHelperData.lists) or {}) do
    for _, opts in pairs(lists) do
      for i, o in ipairs(opts) do add(o.id, sk, i) end
    end
  end
  local t = DB().specTargets
  if t then for sk, slots in pairs(t) do for _, id in pairs(slots) do if type(id) == "number" then add(id, sk, nil) end end end end
  return set
end
local function specTag(e)
  local parts = {}
  for _, k in ipairs({ "H", "D", "S" }) do
    local r = e and e[k]
    if r then parts[#parts + 1] = type(r) == "number" and (k .. "#" .. r) or k end
  end
  if #parts == 0 then return "BiS" end
  return "BiS " .. table.concat(parts, " ")
end
-- find the visible reward buttons of whatever quest window is open (dialog, quest log, map page)
local function scanRewardButtons()
  local byId, byKey, marked = {}, {}, {}
  if not EnumerateFrames then return byId, byKey, marked end
  local f = EnumerateFrames()
  local n = 0
  while f and n < 60000 do
    n = n + 1
    local ok = pcall(function()
      if rawget(f, "gxBis") then marked[#marked + 1] = f end
      if f.IsShown and f:IsShown() and f.CreateFontString then
        local tid = f.itemID or f.itemId
        if not tid and type(f.itemLink) == "string" then tid = tonumber(f.itemLink:match("item:(%d+)")) end
        if not tid and type(f.link) == "string" then tid = tonumber(f.link:match("item:(%d+)")) end
        if tonumber(tid) and (f.objectType == "item" or f.type == "choice" or f.type == "reward" or f.rewardType) then byId[tonumber(tid)] = f end
        if (f.type == "choice" or f.type == "reward") and f.GetID and f.objectType ~= "currency" then
          byKey[f.type .. f:GetID()] = f
        end
      end
    end)
    f = EnumerateFrames(f)
  end
  return byId, byKey, marked
end
local function markButtons(items, set)
  local byId, byKey, oldMarks = scanRewardButtons()
  -- the game reuses reward buttons from quest to quest: wipe every old marker first
  for _, fr in ipairs(oldMarks) do if fr.gxBis and fr.gxBis.Hide then fr.gxBis:Hide() end end
  for i = 1, 12 do
    local nb = _G["QuestInfoRewardsFrameQuestInfoItem" .. i]
    if nb and rawget(nb, "gxBis") and nb.gxBis.Hide then nb.gxBis:Hide() end
  end
  local marked = 0
  local visible = {}
  for _, it in ipairs(items) do
    local b = byId[it.id or 0] or byKey[it.kind .. it.index]
    if not b then
      b = _G["QuestInfoRewardsFrameQuestInfoItem" .. it.index]
      if it.kind == "reward" then
        local nc = tonumber(try(GetNumQuestChoices)) or tonumber(try(GetNumQuestLogChoices)) or 0
        b = _G["QuestInfoRewardsFrameQuestInfoItem" .. (nc + it.index)]
      end
    end
    if b and b.IsVisible and b:IsVisible() and it.id then visible[it.id] = true end
    if b and b.CreateFontString then
      if not b.gxBis then
        b.gxBis = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        -- sits on the icon itself (bottom-left), so it never covers the item name
        b.gxBis:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 3, 3)
        b.gxBis:SetJustifyH("LEFT")
        pcall(function()
          local path = b.gxBis:GetFont()
          b.gxBis:SetFont(path or STANDARD_TEXT_FONT, 10, "OUTLINE")
        end)
        pcall(b.gxBis.SetShadowOffset, b.gxBis, 1, -1)
        pcall(b.gxBis.SetShadowColor, b.gxBis, 0, 0, 0, 1)
      end
      if set[it.id or 0] then
        local tag = specTag(set[it.id])
        local rest = tag:match("^BiS[%s%-](.+)$")
        b.gxBis:SetText("|cffff2020BiS" .. (rest and ("\n" .. rest) or "") .. "|r")
        b.gxBis:Show(); marked = marked + 1
      else b.gxBis:Hide() end
    end
  end
  return marked, visible
end
local function checkQuest(tries)
  if DB().alertOff or DB().alertNoQuest then return end
  local items = questItems()
  local nc = (tonumber(try(GetNumQuestChoices)) or (logWindowOpen() and tonumber(try(GetNumQuestLogChoices))) or 0)
    + (tonumber(try(GetNumQuestRewards)) or (logWindowOpen() and tonumber(try(GetNumQuestLogRewards))) or 0)
  if #items < nc and (tries or 0) < 3 then
    if C_Timer and C_Timer.After then C_Timer.After(0.5, function() pcall(checkQuest, (tries or 0) + 1) end) end
    return
  end
  local set = bisIds()
  local okm, marked, visibleIds = pcall(markButtons, items, set)
  if not okm then visibleIds = nil end
  local anyBis = false
  for _, it in ipairs(items) do if it.id and set[it.id] then anyBis = true end end
  if anyBis and (dialogOpen or frameShown(_G.QuestInfoRewardsFrame)) and (not okm or (marked or 0) == 0) and not G.questMarkWarned then
    G.questMarkWarned = true
    print("|cffffd100Fatchy's Gear & Class Helper:|r could not find the reward buttons in this quest window to mark them. Type /priestquest and tell Claude what it prints.")
  end
  local title = try(GetTitleText) or (C_QuestLog and C_QuestLog.GetSelectedQuest and tostring(try(C_QuestLog.GetSelectedQuest))) or "quest"
  if title == "" or title == "nil" then title = "quest" end
  for _, it in ipairs(items) do
    -- only warn about a reward that is really on screen (or while an NPC dialog is open); a stale quest log must not trigger it
    if it.id and set[it.id] and (dialogOpen or (visibleIds and visibleIds[it.id])) then
      local key = title .. ":" .. it.id
      if not questSeen[key] and G.ui and G.ui.warn then
        questSeen[key] = true
        G.ui.warn(it.id, it.link, "|cff4ade80BiS item as a quest reward!|r", "BiS item as a quest reward")
      end
    end
  end
end
G.checkQuest = checkQuest
local qev = CreateFrame("Frame")
qev:RegisterEvent("QUEST_DETAIL")
qev:RegisterEvent("QUEST_COMPLETE")
qev:RegisterEvent("QUEST_PROGRESS")
qev:RegisterEvent("QUEST_FINISHED")
for _, ev in ipairs({ "QUEST_GREETING", "GOSSIP_SHOW", "GOSSIP_CLOSED" }) do pcall(qev.RegisterEvent, qev, ev) end
qev:SetScript("OnEvent", function(_, event)
  if event == "QUEST_FINISHED" or event == "GOSSIP_CLOSED" then dialogOpen = false return end
  dialogOpen = true
  if event == "QUEST_GREETING" or event == "GOSSIP_SHOW" then return end -- a list of quests: no rewards to check yet
  pcall(checkQuest, 0)
end)
-- the quest log / map detail page fires no dialog event, so also look while reward buttons are showing
do
  local acc, lastSig = 0, nil
  qev:SetScript("OnUpdate", function(_, el)
    acc = acc + el
    if acc < 0.7 then return end
    acc = 0
    -- opening the map / quest log means we are no longer in an NPC dialog (in case QUEST_FINISHED never came)
    if frameShown(_G.WorldMapFrame) or frameShown(_G.QuestLogFrame) then dialogOpen = false end
    if not (frameShown(_G.QuestInfoRewardsFrame) or frameShown(_G.WorldMapFrame) or frameShown(_G.QuestLogFrame) or frameShown(_G.QuestFrame)) then
      lastSig = nil
      return
    end
    local ids = {}
    for _, it in ipairs(questItems()) do ids[#ids + 1] = tostring(it.id) end
    local sig = table.concat(ids, ",")
    if sig ~= lastSig then
      lastSig = sig
      pcall(checkQuest, 0)
    end
  end)
end


-- keep both dual-spec trees up to date: re-read after any talent change
local tev = CreateFrame("Frame")
for _, e in ipairs({ "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "CHARACTER_POINTS_CHANGED" }) do
  pcall(tev.RegisterEvent, tev, e)
end
tev:SetScript("OnEvent", function()
  if C_Timer and C_Timer.After then
    C_Timer.After(2, function()
      pcall(function() if G.snapshotTalents then G.snapshotTalents(false) end end)
      pcall(saveSpecSnap)
    end)
  end
end)


-- /priestquest : list what the addon sees in the open quest window (for debugging the reward marker)
SLASH_PRIESTQUEST1 = "/priestquest"
SlashCmdList["PRIESTQUEST"] = function()
  local items = questItems()
  print("|cffffd100gxquest:|r rewards the addon reads: " .. #items)
  for _, it in ipairs(items) do print("  " .. it.kind .. " " .. it.index .. " id=" .. tostring(it.id) .. " " .. tostring(it.link)) end
  if not EnumerateFrames then print("  EnumerateFrames is not available") return end
  local f, n, shown = EnumerateFrames(), 0, 0
  while f and n < 60000 do
    n = n + 1
    pcall(function()
      if f.IsShown and f:IsShown() then
        local nm = f.GetName and f:GetName()
        local interesting = (nm and (nm:find("Reward") or nm:find("QuestInfo") or nm:find("QuestMap") or nm:find("QuestLog")))
          or f.objectType or f.rewardType or f.type == "choice" or f.type == "reward"
        if interesting and shown < 40 then
          shown = shown + 1
          print("  frame " .. tostring(nm) .. " objectType=" .. tostring(f.objectType) .. " type=" .. tostring(f.type)
            .. " id=" .. tostring(f.GetID and f:GetID()) .. " itemID=" .. tostring(f.itemID))
        end
      end
    end)
    f = EnumerateFrames(f)
  end
  print("  (scanned " .. n .. " frames)")
end


-- ===== BiS rank next to each equipped piece on the character sheet =====
-- "BiS #3" on the inside of the slot (right of the left column, left of the right column), blank when the item is not on your list
;(function()
  local SLOTS = {
    { "CharacterHeadSlot", 1, "head" }, { "CharacterNeckSlot", 2, "neck" }, { "CharacterShoulderSlot", 3, "shoulder" },
    { "CharacterBackSlot", 15, "back" }, { "CharacterChestSlot", 5, "chest" }, { "CharacterWristSlot", 9, "wrist" },
    { "CharacterHandsSlot", 10, "hands" }, { "CharacterWaistSlot", 6, "waist" }, { "CharacterLegsSlot", 7, "legs" },
    { "CharacterFeetSlot", 8, "feet" }, { "CharacterFinger0Slot", 11, "ring" }, { "CharacterFinger1Slot", 12, "ring" },
    { "CharacterTrinket0Slot", 13, "trinket" }, { "CharacterTrinket1Slot", 14, "trinket" },
    { "CharacterMainHandSlot", 16, "main" }, { "CharacterSecondaryHandSlot", 17, "off" }, { "CharacterRangedSlot", 18, "ranged" },
  }
  local TARGET_LABEL = { head = "Head", neck = "Neck", shoulder = "Shoulder", back = "Back", chest = "Chest", wrist = "Wrist",
    hands = "Hands", waist = "Waist", legs = "Legs", feet = "Feet", main = "Main Hand", off = "Off Hand", ranged = "Wand" }
  local function rankFor(spec, key, id)
    local list = PriestHelperData and PriestHelperData.lists and PriestHelperData.lists[spec] and PriestHelperData.lists[spec][key]
    for i, o in ipairs(list or {}) do
      if o.id == id and i <= 10 then return i end
    end
  end
  local function label(btn, slotId, key)
    if not btn.gxRank then
      local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
      pcall(function()
        local path = fs:GetFont()
        fs:SetFont(path or STANDARD_TEXT_FONT, 11, "OUTLINE")
      end)
      btn.gxRank = fs
    end
    local fs = btn.gxRank
    fs:ClearAllPoints()
    if slotId >= 16 then
      fs:SetPoint("BOTTOM", btn, "TOP", 0, 2)               -- weapon row: above the icon, inside the model area
    else
      local bx = btn.GetCenter and btn:GetCenter()
      local cf = _G.CharacterFrame
      local cx = cf and cf.GetCenter and cf:GetCenter()
      local left
      if bx and cx then left = bx < cx else left = (slotId == 1 or slotId == 2 or slotId == 3 or slotId == 15 or slotId == 5 or slotId == 9) end
      if left then fs:SetPoint("LEFT", btn, "RIGHT", 5, -13) else fs:SetPoint("RIGHT", btn, "LEFT", -5, -13) end
    end
    return fs
  end
  local function activeSpec()
    local okT, byTalents = pcall(function()
      local cid = C_ClassTalents.GetActiveConfigID()
      local cfg = cid and C_Traits.GetConfigInfo(cid)
      local score = { holy = 0, disc = 0, shadow = 0 }
      local setOf = {}
      local skipNm = { ["spirit tap"] = true, ["improved shadow word: pain"] = true }
      for sk, list in pairs(G.MARKS) do setOf[sk] = {}; for _, n in ipairs(list) do if not skipNm[n:lower()] then setOf[sk][n:lower()] = true end end end
      for _, tid in ipairs(cfg and cfg.treeIDs or {}) do
        for _, nid in ipairs(C_Traits.GetTreeNodes(tid) or {}) do
          local nd = C_Traits.GetNodeInfo(cid, nid)
          if nd and (nd.currentRank or 0) > 0 then
            local eid = (nd.activeEntry and nd.activeEntry.entryID) or (nd.entryIDs and nd.entryIDs[1])
            local ei = eid and C_Traits.GetEntryInfo(cid, eid)
            local di = ei and ei.definitionID and C_Traits.GetDefinitionInfo(ei.definitionID)
            local nm = di and (di.overrideName or (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(di.spellID))
              or (GetSpellInfo and GetSpellInfo(di.spellID)))
            if nm then
              nm = nm:lower()
              for sk, s in pairs(setOf) do if s[nm] then score[sk] = score[sk] + nd.currentRank end end
            end
          end
        end
      end
      local best, bn, second = nil, 0, 0
      for sk, n in pairs(score) do
        if n > bn then second = bn; best, bn = sk, n elseif n > second then second = n end
      end
      if best and bn > second then return best end
    end)
    if okT and byTalents then return byTalents end
    -- could not tell from talents: the sheet follows the spec tab chosen in the window
    return nil
  end
  G.activeSpec = activeSpec
  local function update()
    local sheet = _G.CharacterFrame
    if not (sheet and sheet.IsVisible and sheet:IsVisible()) then return end
    local spec = activeSpec() or (G.getSpec and G.getSpec()) or "shadow"
    local targets = DB().specTargets and DB().specTargets[spec]
    for _, sl in ipairs(SLOTS) do
      local btn = _G[sl[1]]
      if btn and btn.CreateFontString then
        local fs = label(btn, sl[2], sl[3])
        local id = try(GetInventoryItemID, "player", sl[2])
        local text = ""
        if id then
          local r = rankFor(spec, sl[3], id)
          if r then text = "|cffa335eeBiS #" .. r .. "|r"
          elseif targets and TARGET_LABEL[sl[3]] and targets[TARGET_LABEL[sl[3]]] == id then text = "|cffa335eeBiS target|r" end
        end
        fs:SetText(text)
        if text == "" then fs:Hide() else fs:Show() end
      end
    end
  end
  G.updateSheetRanks = update
  local f = CreateFrame("Frame")
  for _, ev in ipairs({ "PLAYER_EQUIPMENT_CHANGED", "PLAYER_ENTERING_WORLD", "UNIT_INVENTORY_CHANGED" }) do pcall(f.RegisterEvent, f, ev) end
  f:SetScript("OnEvent", function() pcall(update) end)
  local acc = 0
  f:SetScript("OnUpdate", function(_, el)
    acc = acc + el
    if acc < 1 then return end
    acc = 0
    pcall(update)
  end)
end)()


-- ===== Undermine Real pop-up: shows how many you just looted and your new total (/priestreal on|off) =====
;(function()
  local f = CreateFrame("Frame")
  for _, ev in ipairs({ "CHAT_MSG_LOOT", "CHAT_MSG_CURRENCY" }) do pcall(f.RegisterEvent, f, ev) end
  f:SetScript("OnEvent", function(_, _, msg, ...)
    local rest = { ... }
    pcall(function()
      if DB().realPopupOff then return end
      if issecretvalue and issecretvalue(msg) then return end
      if type(msg) ~= "string" or not msg:find("Undermine Real") then return end
      local guid = rest[10]
      local mine = (guid and UnitGUID and guid == UnitGUID("player")) or msg:find("^You")
      if not mine then return end
      local qty = tonumber(msg:match("|rx(%d+)")) or tonumber(msg:match("[xX]%s*(%d+)%.?%s*$")) or 1
      local link = msg:match("(|c%x+|Hitem:.-|h%[.-%]|h|r)")
      local icon = "Interface\\Icons\\INV_Misc_Coin_01"
      pcall(function()
        local id = link and tonumber(link:match("item:(%d+)"))
        local tex = id and ((C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)) or (GetItemIcon and GetItemIcon(id)))
        if tex then icon = tex end
      end)
      local function show()
        local total = G.ui and G.ui.realCount and G.ui.realCount()
        if G.pushAlert then
          G.pushAlert({ title = "|cffffd100+" .. qty .. " Undermine Real|r",
            name = total and ("|cffffffffYou now have " .. total .. "|r") or "|cffffffffLooted|r",
            detail = "", icon = icon, hold = 3, silent = true })
        end
      end
      if C_Timer and C_Timer.After then C_Timer.After(0.6, show) else show() end
    end)
  end)
  SLASH_PRIESTREAL1 = "/priestreal"
  SlashCmdList["PRIESTREAL"] = function(arg)
    arg = (arg or ""):lower()
    if arg == "off" then DB().realPopupOff = true
    elseif arg == "on" then DB().realPopupOff = nil
    elseif arg == "test" then
      if G.pushAlert then G.pushAlert({ title = "|cffffd100+3 Undermine Real|r", name = "|cffffffffYou now have 3|r", detail = "",
        icon = "Interface\\Icons\\INV_Misc_Coin_01", hold = 3, silent = true }) end
      return
    end
    print("|cffffd100Fatchy's Gear & Class Helper:|r Undermine Real pop-up is " .. (DB().realPopupOff and "OFF" or "ON") .. "  (/priestreal on | off | test)")
  end
end)()

-- ===== Quest chain pop-up: a quest is offered or started that leads to an item on your BiS lists (/priestchain on|off|test) =====
;(function()
  local shown = {}
  local function itemCount(id)
    local fn = (C_Item and C_Item.GetItemCount) or GetItemCount
    local ok, c = pcall(fn, id, true)
    return (ok and tonumber(c)) or 0
  end
  local function find(qid, title)
    local Q = PriestHelperQuestUI
    if not (Q and Q.listedItems and PriestHelperQuests and (qid or title)) then return nil end
    title = type(title) == "string" and title:lower() or nil
    local faction = (UnitFactionGroup and UnitFactionGroup("player")) or "Horde"
    local listed = Q.listedItems()
    for _, chain in ipairs(PriestHelperQuests) do
      if not chain.faction or chain.faction == faction then
        for i, s in ipairs(chain.steps) do
          local list = s.ids or (faction == "Horde" and s.h) or s.a or {}
          local hit = false
          if qid then for _, id in ipairs(list) do if id == qid then hit = true break end end end
          if not hit and title and type(s.n) == "string" and s.n:lower() == title then hit = true end
          if hit then
            local items, seen = {}, {}
            for _, st in ipairs(chain.steps) do
              for _, gid in ipairs(st.gives or {}) do
                if listed[gid] and not seen[gid] and itemCount(gid) == 0 then
                  seen[gid] = true
                  items[#items + 1] = { id = gid, name = listed[gid].name, spec = listed[gid].spec }
                end
              end
            end
            if #items > 0 then return chain, i, s, items end
          end
        end
      end
    end
  end
  local function popup(qid, accepted, force, title)
    if DB().chainPopupOff and not force then return false end
    local chain, i, s, items = find(qid, title)
    if not chain then return false end
    local now = GetTime and GetTime() or 0
    -- a quest you already took or finished is not news (the quest tracker lists those)
    if not force and not accepted then
      local list = s.ids or (((UnitFactionGroup and UnitFactionGroup("player")) or "Horde") == "Horde" and s.h) or s.a or {}
      for _, id in ipairs(list) do
        local done = C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted and C_QuestLog.IsQuestFlaggedCompleted(id)
        local on = C_QuestLog and C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(id)
        if done or on then return false end
      end
    end
    local key = qid or title
    if not force and shown[key] and now - shown[key] < 120 then return false end
    shown[key] = now
    local SLOT_LABEL = { head = "Head", neck = "Neck", shoulder = "Shoulder", back = "Back", chest = "Chest", wrist = "Wrist",
      hands = "Hands", waist = "Waist", legs = "Legs", feet = "Feet", ring = "Ring", trinket = "Trinket",
      main = "Main Hand", off = "Off Hand", ranged = "Wand" }
    local function slotsOf(id)
      local out, seen = {}, {}
      for _, lists in pairs((PriestHelperData and PriestHelperData.lists) or {}) do
        for key, opts in pairs(lists) do
          for _, o in ipairs(opts) do
            if o.id == id and SLOT_LABEL[key] and not seen[key] then seen[key] = true; out[#out + 1] = SLOT_LABEL[key] end
          end
        end
      end
      return table.concat(out, " / ")
    end
    local rows, links = { "|cffffd100Quest:|r |cffffffff" .. tostring(s.n) .. "|r |cffbbbbbb(step " .. i .. " of " .. #chain.steps .. ")|r" }, {}
    for n, it in ipairs(items) do
      if n <= 5 then
        local link
        pcall(function() link = select(2, (C_Item and C_Item.GetItemInfo or GetItemInfo)(it.id)) end)
        if type(link) ~= "string" then link = "|cffffffff|Hitem:" .. it.id .. "::::::::60:::::|h[" .. tostring(it.name) .. "]|h|r" end
        rows[#rows + 1] = link .. " |cffbbbbbb- " .. slotsOf(it.id) .. " slot (" .. tostring(it.spec) .. ")|r"
        links[#rows] = link
      end
    end
    local icon = "Interface\\Icons\\INV_Misc_Note_01"
    pcall(function()
      local id = items[1].id
      local tex = (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)) or (GetItemIcon and GetItemIcon(id))
      if tex then icon = tex end
    end)
    if G.pushAlert then
      G.pushAlert({ title = "|cffa335eeThis quest chain will lead you to a BiS item!|r", name = "", silent = true, edge = { 0.64, 0.21, 0.93 },
        rows = rows, links = links, detail = "|cffbbbbbbHover an item to see it, shift-click to link it in chat. The Quests tab shows the whole chain.|r",
        icon = icon, hold = 12 })
    end
    return true
  end
  local f = CreateFrame("Frame")
  for _, ev in ipairs({ "QUEST_DETAIL", "QUEST_ACCEPTED", "GOSSIP_SHOW", "QUEST_GREETING", "QUEST_PROGRESS" }) do pcall(f.RegisterEvent, f, ev) end
  f:SetScript("OnEvent", function(_, event, a1, a2)
    pcall(function()
      if event == "GOSSIP_SHOW" or event == "QUEST_GREETING" then
        local function scan()
          local dbgN = 0
          local done = false
          -- 1) the quest list the game hands over
          local list = C_GossipInfo and C_GossipInfo.GetAvailableQuests and C_GossipInfo.GetAvailableQuests()
          if type(list) == "table" then
            for _, q in ipairs(list) do dbgN = dbgN + 1; if not done and popup(tonumber(q.questID), false, false, q.title) then done = true end end
          end
          if GetGossipAvailableQuests then
            local info = { GetGossipAvailableQuests() }
            for k = 1, #info, 7 do if type(info[k]) == "string" then dbgN = dbgN + 1; if not done and popup(nil, false, false, info[k]) then done = true end end end
          end
          for k = 1, (GetNumAvailableQuests and GetNumAvailableQuests() or 0) do
            local title = GetAvailableTitle and GetAvailableTitle(k)
            if title then dbgN = dbgN + 1; if not done and popup(nil, false, false, title) then done = true end end
          end
          -- 2) whatever quest names are written on the open NPC window
          local seenText = 0
          if not done and EnumerateFrames then
            local fr, n = EnumerateFrames(), 0
            while fr and n < 60000 and not done do
              n = n + 1
              pcall(function()
                local skip = false
                local par, depth = fr, 0
                while par and depth < 14 do
                  local nm = par.GetName and par:GetName()
                  if type(nm) == "string" and (nm:find("Tracker") or nm:find("QuestLog") or nm:find("WorldMap") or nm:find("Minimap")
                    or nm:find("Tooltip") or nm:find("PriestHelper") or nm:find("Chat") or nm:find("Map")) then skip = true break end
                  par = par.GetParent and par:GetParent()
                  depth = depth + 1
                end
                if not skip and fr.GetText and fr.IsVisible and fr:IsVisible() then
                  local tx = fr:GetText()
                  if type(tx) == "string" and not (issecretvalue and issecretvalue(tx)) and #tx > 3 and #tx < 80 then
                    tx = tx:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("^%s+", ""):gsub("%s+$", "")
                    seenText = seenText + 1
                    if popup(nil, false, false, tx) then done = true end
                  end
                end
              end)
              fr = EnumerateFrames(fr)
            end
          end
          if DB().chainDebug then
            print("|cffffd100Quest pop-up debug:|r NPC window opened; quests from the game: " .. dbgN .. ", texts read from the window: " .. seenText .. ", pop-up shown: " .. tostring(done))
          end
        end
        if C_Timer and C_Timer.After then C_Timer.After(0.4, function() pcall(scan) end) else scan() end
        return
      elseif event == "QUEST_PROGRESS" then
        return
      end
      local qid
      if event == "QUEST_DETAIL" then qid = GetQuestID and GetQuestID()
      else qid = (type(a2) == "number" and a2) or (type(a1) == "number" and a1) end
      local title = (event == "QUEST_DETAIL" and GetTitleText and GetTitleText()) or nil
      if (qid and qid > 0) or title then popup(qid and qid > 0 and qid or nil, event == "QUEST_ACCEPTED", false, title) end
    end)
  end)
  SLASH_PRIESTCHAIN1 = "/priestchain"
  SlashCmdList["PRIESTCHAIN"] = function(arg)
    arg = (arg or ""):lower()
    if arg == "off" then DB().chainPopupOff = true
    elseif arg == "on" then DB().chainPopupOff = nil
    elseif arg == "debug" then
      DB().chainDebug = not DB().chainDebug
      print("|cffffd100Fatchy's Gear & Class Helper:|r quest pop-up debug " .. (DB().chainDebug and "ON: talk to a quest NPC and read the line it prints" or "OFF"))
      return
    elseif arg == "test" then
      for _, chain in ipairs(PriestHelperQuests or {}) do
        for _, s in ipairs(chain.steps) do
          for _, id in ipairs(s.ids or s.h or s.a or {}) do
            if popup(id, false, true) then return end
          end
        end
      end
      print("|cffffd100Fatchy's Gear & Class Helper:|r no quest chain with an item you still need was found to test with.")
      return
    end
    print("|cffffd100Fatchy's Gear & Class Helper:|r quest pop-up is " .. (DB().chainPopupOff and "OFF" or "ON") .. "  (/priestchain on | off | test | debug)")
  end
end)()


-- ===== dungeon and raid run counter =====
;(function()
  local COOLDOWN = 1800 -- same instance again within 30 minutes = same run
  local function which()
    local ok, inInst, itype = pcall(IsInInstance)
    if not ok or not inInst or (itype ~= "party" and itype ~= "raid") then return nil end
    local ok2, name, _, _, _, maxPlayers = pcall(GetInstanceInfo)
    if not ok2 or type(name) ~= "string" or name == "" then return nil end
    if issecretvalue and issecretvalue(name) then return nil end
    local n = name:lower()
    if n:find("stratholme", 1, true) then return "strat" end
    if n:find("blackrock spire", 1, true) then
      if n:find("upper", 1, true) then return "ubrs" end
      if n:find("lower", 1, true) then return "lbrs" end
      return (tonumber(maxPlayers) or 5) >= 10 and "ubrs" or "lbrs"
    end
    for _, list in ipairs({ G.RUN_DUNGEONS, G.RUN_RAIDS }) do
      for _, d in ipairs(list) do
        for _, piece in ipairs(d.m or {}) do
          if n:find(piece, 1, true) then return d.key end
        end
      end
    end
    return "x:" .. name, itype, name
  end
  local function check()
    if DB().runsOff then return end
    local key, itype, name = which()
    G.inStrat = (key == "strat")
    if not key then return end
    local r = runsDB()
    local now = time()
    if not (r.cur and r.cur.key == key and now - (r.cur.last or 0) < COOLDOWN) then
      local ck = key
      if key == "strat" then
        -- two entrances: the side is read from where you appear when you walk in
        local zs = ""
        pcall(function() zs = ((GetSubZoneText and GetSubZoneText() or "") .. " " .. (GetMinimapZoneText and GetMinimapZoneText() or "")):lower() end)
        if zs:find("service", 1, true) then ck = "stratu"
        elseif zs:find("main gate", 1, true) or zs:find("crusader", 1, true) or zs:find("festival", 1, true) then ck = "stratl" end
        G.lastStratZone = zs
      end
      if name then r.extra[key] = { name = name, raid = itype == "raid" } end
      r.counts[ck] = (tonumber(r.counts[ck]) or 0) + 1
      r.last[ck] = date("%Y-%m-%d")
      local known = key == "strat" and ck ~= "strat"
      r.cur = { key = key, last = now, sides = known and { [ck] = true } or nil, unassigned = (key == "strat" and not known) or false }
    else
      r.cur = { key = key, last = now, sides = r.cur and r.cur.sides, side = r.cur and r.cur.side, unassigned = r.cur and r.cur.unassigned }
    end
  end
  -- Stratholme: the entrance is not told by the game, so the side is also worked out from what you meet inside
  local LIVE_NAMES = { ["skul"] = 1, ["the unforgiven"] = 1, ["timmy the cruel"] = 1, ["cannon master willey"] = 1, ["archivist galford"] = 1,
    ["hearthsinger forresten"] = 1, ["balnazzar"] = 1, ["grand crusader dathrohan"] = 1, ["crimson hammersmith"] = 1, ["postmaster malown"] = 1 }
  local UNDEAD_NAMES = { ["nerub'enkan"] = 1, ["baroness anastari"] = 1, ["maleki the pallid"] = 1, ["magistrate barthilas"] = 1,
    ["ramstein the gorger"] = 1, ["baron rivendare"] = 1, ["stonespine"] = 1, ["black guard swordsmith"] = 1 }
  local function sideOfName(nm)
    nm = (nm or ""):lower()
    if LIVE_NAMES[nm] then return "stratl" end
    if UNDEAD_NAMES[nm] then return "stratu" end
  end
  -- a Stratholme boss kill counts the run for that boss's side. Killing a boss from the other side too (you crossed over) adds a run there.
  local function assignSide(sk)
    local r = runsDB()
    if not (r.cur and r.cur.key == "strat") then return false end
    r.cur.sides = r.cur.sides or {}
    if r.cur.sides[sk] then return false end
    if not next(r.cur.sides) and r.cur.unassigned ~= false and (tonumber(r.counts.strat) or 0) > 0 then
      r.counts.strat = (tonumber(r.counts.strat) or 0) - 1 -- the run was filed as "side not recognised": move it
    end
    r.cur.unassigned = false
    r.counts[sk] = (tonumber(r.counts[sk]) or 0) + 1
    r.last[sk] = date("%Y-%m-%d")
    r.cur.sides[sk] = true
    r.cur.side = sk
    return true
  end
  G.runsAssignSide = assignSide
  local function onKill(nm)
    if DB().runsOff or not G.inStrat then return end
    if type(nm) ~= "string" then return end
    if issecretvalue and issecretvalue(nm) then return end
    local sk = sideOfName(nm)
    if sk then assignSide(sk) end
  end

  -- ===== Undermine Real tracking: a boss dies, then your Real count goes up =====
  local function realCountX()
    local n
    pcall(function()
      if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyListSize then
        for i = 1, C_CurrencyInfo.GetCurrencyListSize() do
          local inf = C_CurrencyInfo.GetCurrencyListInfo(i)
          if inf and inf.name and not inf.isHeader and inf.name:find("Undermine Real") then n = (n or 0) + (inf.quantity or 0) end
        end
      elseif GetCurrencyListSize then
        for i = 1, GetCurrencyListSize() do
          local nm, hdr, _, _, _, cnt = GetCurrencyListInfo(i)
          if nm and not hdr and nm:find("Undermine Real") then n = (n or 0) + (cnt or 0) end
        end
      end
    end)
    if not n then
      local gic = (C_Item and C_Item.GetItemCount) or GetItemCount
      if gic then
        for _, nm in ipairs({ "Tarnished Undermine Real", "Undermine Real" }) do
          local ok, c = pcall(gic, nm, true)
          if ok and c and c > 0 then n = c break end
        end
      end
    end
    return n
  end
  G.realQueue = G.realQueue or {}
  local lastReal
  local function onKillReal(nm)
    if DB().runsOff or type(nm) ~= "string" or (issecretvalue and issecretvalue(nm)) then return end
    local key = which()
    if not key then return end
    local keys = key == "strat" and { "stratl", "stratu" } or { key }
    local ln = nm:lower()
    for _, k in ipairs(keys) do
      for _, bn in ipairs(G.realBosses(k)) do
        if bn:lower() == ln then
          G.realQueue[#G.realQueue + 1] = { key = k, boss = bn, t = time() }
          while #G.realQueue > 12 do table.remove(G.realQueue, 1) end
          return
        end
      end
    end
  end
  local function checkReal()
    local n = realCountX()
    if not n then return end
    if lastReal and n > lastReal then
      local now = time()
      -- the oldest boss kill of the last 15 minutes that is not marked yet gets the Real
      while #G.realQueue > 0 do
        local q = table.remove(G.realQueue, 1)
        if now - q.t < 900 then
          local rs = G.realsToday()
          rs.got[q.key] = rs.got[q.key] or {}
          if not rs.got[q.key][q.boss] then
            rs.got[q.key][q.boss] = true
            if G.frame and G.frame:IsShown() and G.refresh then pcall(G.refresh) end
            break
          end
        end
      end
    end
    lastReal = n
  end
  local realWait = false
  local function soonCheckReal()
    if realWait then return end
    realWait = true
    if C_Timer and C_Timer.After then C_Timer.After(0.6, function() realWait = false; pcall(checkReal) end) else realWait = false; pcall(checkReal) end
  end

  -- one-time start values asked for by the player (paladin): these four dungeons begin at 5 runs
  local function seed()
    local r = runsDB()
    if r.seed5 or select(2, UnitClass("player")) ~= "PALADIN" then return end
    r.seed5 = true
    for _, k in ipairs({ "scholo", "ubrs", "stratl", "stratu" }) do
      r.counts[k] = 5
      r.last[k] = r.last[k] or date("%Y-%m-%d")
    end
  end
  pcall(seed)
  local ev2 = CreateFrame("Frame")
  ev2:RegisterEvent("PLAYER_ENTERING_WORLD")
  ev2:RegisterEvent("ZONE_CHANGED_NEW_AREA")
  -- the combat log event is blocked for addons on this client, so kills are read from the "X dies." chat line instead
  pcall(function() ev2:RegisterEvent("CHAT_MSG_COMBAT_HOSTILE_DEATH") end)
  pcall(function() ev2:RegisterEvent("CURRENCY_DISPLAY_UPDATE") end)
  pcall(function() ev2:RegisterEvent("BAG_UPDATE_DELAYED") end)
  pcall(function() ev2:RegisterEvent("BOSS_KILL") end)
  pcall(function() ev2:RegisterEvent("ENCOUNTER_END") end)
  ev2:SetScript("OnEvent", function(self, event, arg1, arg2, arg3, arg4, arg5)
    if event == "CURRENCY_DISPLAY_UPDATE" or event == "BAG_UPDATE_DELAYED" then soonCheckReal() return end
    if event == "CHAT_MSG_COMBAT_HOSTILE_DEATH" then
      if type(arg1) == "string" and not (issecretvalue and issecretvalue(arg1)) then
        local nm = arg1:match("^(.-) dies%.?$")
        if nm then
          if G.inStrat then pcall(onKill, nm) end
          pcall(onKillReal, nm)
        end
      end
      return
    end
    if event == "BOSS_KILL" then pcall(onKill, arg2); pcall(onKillReal, arg2) return end
    if event == "ENCOUNTER_END" then if arg5 == 1 then pcall(onKill, arg2); pcall(onKillReal, arg2) end return end
    pcall(seed)
    if C_Timer and C_Timer.After then C_Timer.After(2, function() pcall(check); pcall(checkReal) end) else pcall(check) end
  end)
  -- keep the "last seen" time fresh while you are inside, so a long run never counts twice
  if C_Timer and C_Timer.NewTicker then
    C_Timer.NewTicker(60, function() pcall(function()
      if DB().runsOff then return end
      local key = which()
      local r = runsDB()
      if key and r.cur and r.cur.key == key then r.cur.last = time() end
    end) end)
  end
end)()
SLASH_PRIESTRUNS1 = "/priestruns"
SlashCmdList["PRIESTRUNS"] = function(arg)
  arg = (arg or ""):lower()
  if arg == "side live" or arg == "side undead" then
    local sk = arg == "side live" and "stratl" or "stratu"
    local did = G.runsAssignSide and G.runsAssignSide(sk)
    print("|cffffd100Fatchy's Gear & Class Helper:|r " .. (did and ("this Stratholme run counted as the " .. (arg == "side live" and "Live" or "Undead") .. " side.") or "no unassigned Stratholme run right now."))
    return
  end
  local setKey, setN = arg:match("^set%s+(%S+)%s+(%d+)$")
  if setKey then
    local found
    for _, list in ipairs({ G.RUN_DUNGEONS, G.RUN_RAIDS }) do
      for _, d in ipairs(list) do
        if d.key == setKey then found = d end
      end
    end
    if found then
      runsDB().counts[setKey] = tonumber(setN)
      print("|cffffd100Fatchy's Gear & Class Helper:|r " .. found.name .. " set to " .. setN .. " runs.")
    else
      local ks = {}
      for _, list in ipairs({ G.RUN_DUNGEONS, G.RUN_RAIDS }) do for _, d in ipairs(list) do ks[#ks + 1] = d.key end end
      print("|cffffd100Fatchy's Gear & Class Helper:|r unknown name. Use one of: " .. table.concat(ks, ", "))
    end
    return
  end
  if arg == "off" then DB().runsOff = true
  elseif arg == "on" then DB().runsOff = nil end
  local z = ""
  pcall(function() z = (GetSubZoneText and GetSubZoneText() or "") .. " / " .. (GetMinimapZoneText and GetMinimapZoneText() or "") end)
  local inst = ""
  pcall(function()
    local a, b, c, d, e, f, g, iid = GetInstanceInfo()
    local px, py = UnitPosition and UnitPosition("player")
    inst = "  Instance: " .. tostring(a) .. " id " .. tostring(iid) .. "  pos " .. tostring(px and math.floor(px)) .. ", " .. tostring(py and math.floor(py))
  end)
  print("|cffffd100Fatchy's Gear & Class Helper:|r run counting is " .. (DB().runsOff and "OFF" or "ON") .. "  (/priestruns on | off | set <name> <number> | side live | side undead).  Area here: " .. z .. "  Last Stratholme entry area: " .. tostring(G.lastStratZone) .. inst)
end
