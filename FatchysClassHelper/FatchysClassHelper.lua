-- Fatchy's Class Helper (Forever): shared launcher.
-- One addon holds every class module (Paladin, Mage, Priest, Warrior, Rogue, Warlock, Shaman). Each module only runs on its own class,
-- so this file just gives one command (/fatchy) and a small class strip above the window that shows the
-- other classes grayed out.
local _, class = UnitClass("player")
local CLASSES = {
  { "PALADIN", "Paladin" }, { "MAGE", "Mage" }, { "PRIEST", "Priest" },
  { "ROGUE", "Rogue" }, { "WARLOCK", "Warlock" }, { "WARRIOR", "Warrior" }, { "SHAMAN", "Shaman" },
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
}
local mod = MODULES[class]
FatchysClassHelper = { class = class, modules = MODULES }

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
local function attachStrip(frame)
  if not frame or frame.fchStrip then return end
  local s = CreateFrame("Frame", nil, frame)
  s:SetHeight(18)
  s:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 2)
  s:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", 0, 2)
  local bg = s:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.06, 0.07, 0.10, 0.92)
  local fs = s:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  fs:SetPoint("CENTER")
  fs:SetText(stripText())
  s:EnableMouse(true)
  s:SetScript("OnEnter", function(self)
    if GameTooltip then
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      GameTooltip:SetText("Fatchy's Class Helper (Forever)")
      GameTooltip:AddLine("One addon for every class. The other classes' tools switch on when you log in on that class.", 1, 1, 1, true)
      GameTooltip:Show()
    end
  end)
  s:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  frame.fchStrip = s
end

if mod then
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
