-- Fatchy's Class Helper (Forever): shared launcher.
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
-- shared "app changes" shown at the top of every class's List changes view (newest 4 days are kept)
FatchysClassHelper.appChanges = {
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
        if fn then fn("") else print("|cffff6060Fatchy's Class Helper:|r the " .. c[2] .. " module did not load.") end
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
      GameTooltip:SetText("Fatchy's Class Helper (Forever, Horde)")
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
    print("|cffffd100Fatchy's Class Helper:|r there is no helper for your class yet. " .. stripText())
    return
  end
  local fn = SlashCmdList and SlashCmdList[mod[2]]
  if fn then fn(msg or "") else print("|cffff6060Fatchy's Class Helper:|r the " .. class .. " module did not load.") end
end
SLASH_FATCHYCLASSHELPER1 = "/fatchy"
SLASH_FATCHYCLASSHELPER2 = "/fch"
SlashCmdList["FATCHYCLASSHELPER"] = openHelper
FatchysClassHelper.open = openHelper


-- ===== sounds: one shared settings block for every class =====
-- Each alert has its own slot. Pick the game's sound, your own file, or off. Saved for the whole account.
local SOUND_SLOTS = {
  { "upgrade", "BiS item picked up", "fatch_upgrade.mp3" },
  { "yay", "Boss drops gear you need", "yay.mp3" },
  { "boo", "Boss drops nothing you need", "boo.mp3" },
}
local SOUND_CHOICES = {
  { "Default", "default" }, { "Off", "off" },
  { "WoW: Raid warning", "kit", 8959 }, { "WoW: Ready check", "kit", 8960 },
  { "WoW: Level up", "kit", 888 }, { "WoW: Alarm clock", "kit", 12867 },
  { "Your own file", "file" },
}
local SOUND_DIR = "Interface\\AddOns\\FatchysClassHelper\\Sounds\\"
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
  if c.pick < 1 or c.pick > #SOUND_CHOICES then c.pick = 1 end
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
  local ch = SOUND_CHOICES[c.pick]
  local kind = ch[2]
  if kind == "default" then return false end
  if kind == "off" then return true end
  if kind == "kit" then pcall(PlaySound, ch[3], "Master") return true end
  if kind == "file" then
    local f = safeFile(c.file)
    if not f then
      if not warned[slot] or force then
        warned[slot] = true
        print("|cffffd100Fatchy's Class Helper:|r type a file name ending in .mp3, .ogg or .wav under 'Your own file' in Settings. The file goes in the addon's Sounds folder, then restart WoW once.")
      end
      return false
    end
    local ok, will = pcall(PlaySoundFile, SOUND_DIR .. f, "Master")
    if not ok or will == false then
      if not warned[slot] or force then
        warned[slot] = true
        print("|cffff6060Fatchy's Class Helper:|r the game would not play Sounds\\" .. f .. ". Check the file is in the addon's Sounds folder, then restart WoW fully.")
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
  for _, sl in ipairs(SOUND_SLOTS) do
    if sl[1] == slot then
      pcall(PlaySoundFile, "Interface\\AddOns\\FatchysClassHelper\\" .. sl[3], "Master")
    end
  end
end
FatchysClassHelper.testSlot = testSlot

-- adds the SOUNDS block to a class's settings panel; returns the new y position
function FatchysClassHelper.buildSoundRows(panel, y, G)
  local fsHead = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  fsHead:SetPoint("TOPLEFT", 12, y - 2)
  fsHead:SetText("|cff8b93a7SOUNDS|r")
  local ln = panel:CreateTexture(nil, "ARTWORK")
  ln:SetPoint("LEFT", fsHead, "RIGHT", 8, 0)
  ln:SetPoint("RIGHT", panel, "RIGHT", -12, 0)
  ln:SetHeight(1)
  G.setColor(ln, 0.15, 0.18, 0.25, 1)
  y = y - 20
  local btns = {}
  for _, sl in ipairs(SOUND_SLOTS) do
    local slot, label = sl[1], sl[2]
    local b = G.flatButton(panel, 196, 24, "", true)
    b:SetPoint("TOPLEFT", 12, y)
    local function paint() b:SetText("|cffe8eaf0" .. label .. ":|r " .. "|cffffd100" .. SOUND_CHOICES[slotChoice(slot).pick][1] .. "|r") end
    b:SetScript("OnClick", function()
      local c = slotChoice(slot)
      c.pick = c.pick % #SOUND_CHOICES + 1
      paint()
    end)
    paint()
    btns[#btns + 1] = paint
    local t = G.flatButton(panel, 72, 24, "Test", true)
    t:SetPoint("LEFT", b, "RIGHT", 8, 0)
    t:SetScript("OnClick", function() testSlot(slot) end)
    y = y - 28
  end
  local note = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  note:SetPoint("TOPLEFT", 12, y - 2)
  note:SetWidth(276)
  note:SetJustifyH("LEFT")
  note:SetText("|cff8b93a7Click a line to change it. For 'Your own file', put an .mp3, .ogg or .wav in the addon's Sounds folder, type its name below, and restart WoW once.|r")
  y = y - 44
  for _, sl in ipairs(SOUND_SLOTS) do
    local slot, label = sl[1], sl[2]
    local lab = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lab:SetPoint("TOPLEFT", 12, y - 5)
    lab:SetWidth(70)
    lab:SetJustifyH("LEFT")
    lab:SetText("|cff8b93a7" .. (slot == "upgrade" and "Pickup" or slot == "yay" and "Needed" or "Nothing") .. " file|r")
    local ok, eb = pcall(CreateFrame, "EditBox", nil, panel, "InputBoxTemplate")
    if ok and eb then
      eb:SetSize(180, 20)
      eb:SetPoint("TOPLEFT", 90, y)
      eb:SetAutoFocus(false)
      eb:SetMaxLetters(60)
      eb:SetText(slotChoice(slot).file or "")
      local function save(self) slotChoice(slot).file = self:GetText() end
      eb:SetScript("OnEnterPressed", function(self) save(self); self:ClearFocus() end)
      eb:SetScript("OnEditFocusLost", save)
      eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    end
    y = y - 26
  end
  return y - 4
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
        print("|cffffd100Fatchy's Class Helper (Horde):|r updated (" .. stamp .. "). Type /fatchy and click List changes to see what is new.")
      end
      db.seenStamp = stamp
    end
  end
  if C_Timer and C_Timer.After then C_Timer.After(4, function() pcall(say) end) else pcall(say) end
end)
