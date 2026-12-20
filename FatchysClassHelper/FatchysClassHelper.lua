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
        if frame and frame.Hide then frame:Hide() end
        if fn then fn("") else print("|cffff6060Fatchy's Class Helper:|r the " .. c[2] .. " module did not load.") end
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
