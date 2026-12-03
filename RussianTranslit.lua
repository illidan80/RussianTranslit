-- RussianTranslit
-- Author      : Aizikovich Evgeni
-- Please visit my website: www.evgeni.name
--
-- Version 2.0
--   * Translit works in every edit box that gets keyboard focus
--     (chat, auction house search, bag filter, macros, ...), not only ChatFrame1EditBox.
--   * Switching is done from chat: /rus (or /ru) turns translit ON, /ang, /анг, /en, /eng turn it OFF.
--     /translit toggles, /translit reset puts the indicator back in its default place.
--   * Slash command tokens ("/w", "/raid", "/dance", "/rus", ...) are typed as-is while
--     translit is on, so chat commands keep working. Translit resumes after the first space.
--   * The on-screen UI is a small draggable indicator (RU / EN) that only shows the state.
--   * The "Translit On/Off" key binding also works while typing in an edit box, so you can
--     switch languages in the middle of a message.

local ADDON_NAME = ...

BINDING_HEADER_RUSTRANS = "Russian Translit"
BINDING_NAME_TRANSONOFF = "Translit On/Off"

local enabled = true  -- translit is ON by default on login
local setEnabled      -- defined in the Switching section below

-- Single key -> letter mapping.
local MAP = {
	w = "щ", e = "е", r = "р", t = "т", y = "ы", u = "у", i = "и", o = "о", p = "п",
	a = "а", s = "с", d = "д", f = "ф", g = "г", h = "х", j = "й", k = "к", l = "л",
	z = "з", x = "х", c = "ц", v = "в", b = "б", n = "н", m = "м",
	W = "Щ", E = "Е", R = "Р", T = "Т", Y = "Ы", U = "У", I = "И", O = "О", P = "П",
	A = "А", S = "С", D = "Д", F = "Ф", G = "Г", H = "Х", J = "Й", K = "К", L = "Л",
	Z = "З", X = "Х", C = "Ц", V = "В", B = "Б", N = "Н", M = "М",
	["'"] = "ь", ["#"] = "ъ",
}

-- Two-key combinations: COMBO[previous letter already in the box][key just typed] = replacement.
local COMBO = {
	["ы"] = { u = "ю", o = "ё", a = "я" },
	["й"] = { u = "ю", o = "ё", a = "я", e = "э" },
	["с"] = { h = "ш" },
	["ц"] = { h = "ч" },
	["з"] = { h = "ж" },
	["Ы"] = { u = "Ю", o = "Ё", a = "Я", e = "Э" },
	["Й"] = { u = "Ю", o = "Ё", a = "Я", e = "Э" },
	["С"] = { h = "Ш" },
	["Ц"] = { h = "Ч" },
	["З"] = { h = "Ж" },
	["ъ"] = { ["#"] = "Ъ" },
	["ь"] = { ["'"] = "Ь" },
}

-- Returns the last UTF-8 character of s ("" when s is empty).
local function lastUtf8Char(s)
	local i = #s
	if i == 0 then return "" end
	while i > 1 do
		local b = strbyte(s, i)
		if b < 0x80 or b >= 0xC0 then break end -- not a continuation byte
		i = i - 1
	end
	return strsub(s, i)
end

-- True when the cursor is still inside a slash-command token: "/w", "/raid", "/rus" ...
-- Covers the start of the text and the start of any line (macro editor).
local function inSlashCommand(textBeforeCursor)
	return strfind(textBeforeCursor, "^/%S*$") or strfind(textBeforeCursor, "\n/%S*$")
end

-- OnChar handler. WoW calls this after the typed character has been inserted into the box.
local function onChar(editBox, char)
	if not enabled or not char or #char ~= 1 then return end -- only plain ASCII keystrokes
	local text = editBox:GetText()
	local pos = editBox:GetCursorPosition()       -- bytes before the cursor, includes `char`
	if pos < 1 or strsub(text, pos, pos) ~= char then return end
	local before = strsub(text, 1, pos - 1)
	local after = strsub(text, pos + 1)

	if inSlashCommand(before .. char) then return end

	local newBefore
	local prev = lastUtf8Char(before)
	local combo = COMBO[prev] and COMBO[prev][char]
	if combo then
		newBefore = strsub(before, 1, #before - #prev) .. combo
	else
		local mapped = MAP[char]
		if not mapped then return end
		newBefore = before .. mapped
	end

	editBox:SetText(newBefore .. after)
	editBox:SetCursorPosition(#newBefore)
end

-- WoW does not run key bindings while an edit box has keyboard focus, so the
-- "Translit On/Off" binding is checked here, inside the box, as well.
local function isTranslitBinding(key)
	local combo = key
	if IsShiftKeyDown() then combo = "SHIFT-" .. combo end
	if IsControlKeyDown() then combo = "CTRL-" .. combo end
	if IsAltKeyDown() then combo = "ALT-" .. combo end  -- WoW order: ALT-CTRL-SHIFT-KEY
	local key1, key2 = GetBindingKey("TRANSONOFF")
	return combo == key1 or combo == key2
end

local function onKeyDown(editBox, key)
	if key and isTranslitBinding(key) then
		setEnabled(not enabled, true) -- silent: the RU / EN label shows the state
	end
end

------------------------------------------------------------------------
-- Hook every edit box that receives keyboard focus
------------------------------------------------------------------------
local hooked = setmetatable({}, { __mode = "k" })

local function hookEditBox(box)
	if not box or hooked[box] then return end
	if box.IsForbidden and box:IsForbidden() then return end
	if box.GetObjectType and box:GetObjectType() ~= "EditBox" then return end
	hooked[box] = true
	pcall(box.HookScript, box, "OnChar", onChar)
	pcall(box.HookScript, box, "OnKeyDown", onKeyDown)
end

local watcher = CreateFrame("Frame")
watcher:SetScript("OnUpdate", function()
	local focus = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
	if focus and not hooked[focus] then
		hookEditBox(focus)
	end
end)

------------------------------------------------------------------------
-- Indicator (display only)
------------------------------------------------------------------------
RussianTranslitDB = RussianTranslitDB or {}

local badge = CreateFrame("Frame", "RussianTranslitIndicator", UIParent, "BackdropTemplate")
badge:SetSize(30, 16)
badge:SetFrameStrata("MEDIUM")
badge:SetClampedToScreen(true)
badge:SetMovable(true)
badge:EnableMouse(true)
badge:RegisterForDrag("LeftButton")
badge:SetBackdrop({
	bgFile = "Interface\\Buttons\\WHITE8x8",
	edgeFile = "Interface\\Buttons\\WHITE8x8",
	edgeSize = 1,
})
badge:SetBackdropColor(0, 0, 0, 0.6)
badge:SetBackdropBorderColor(0.35, 0.35, 0.35, 0.9)

badge.text = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
badge.text:SetPoint("CENTER", 0, 0)

local function setDefaultPosition()
	badge:ClearAllPoints()
	if ChatFrame1 then
		badge:SetPoint("BOTTOMRIGHT", ChatFrame1, "TOPRIGHT", 0, 4)
	else
		badge:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 40, 180)
	end
end

local function restorePosition()
	local p = RussianTranslitDB.pos
	if p and p.point then
		badge:ClearAllPoints()
		badge:SetPoint(p.point, UIParent, p.point, p.x, p.y)
	else
		setDefaultPosition()
	end
end

badge:SetScript("OnDragStart", badge.StartMoving)
badge:SetScript("OnDragStop", function(self)
	self:StopMovingOrSizing()
	local point, _, _, x, y = self:GetPoint(1)
	RussianTranslitDB.pos = { point = point, x = x, y = y }
end)
badge:SetScript("OnEnter", function(self)
	GameTooltip:SetOwner(self, "ANCHOR_TOP")
	GameTooltip:AddLine("Russian Translit")
	if enabled then
		GameTooltip:AddLine("|cff40ff40ON|r  -  type /ang (or /анг) in chat to turn off", 1, 1, 1)
	else
		GameTooltip:AddLine("|cffaaaaaaOFF|r -  type /rus in chat to turn on", 1, 1, 1)
	end
	GameTooltip:AddLine("Drag to move. /translit reset restores the position.", 0.7, 0.7, 0.7)
	GameTooltip:Show()
end)
badge:SetScript("OnLeave", function() GameTooltip:Hide() end)

-- Small label inside each chat edit box, so the state is visible while typing.
local chatLabels = {}
local function createChatLabels()
	for i = 1, (NUM_CHAT_WINDOWS or 10) do
		local box = _G["ChatFrame" .. i .. "EditBox"]
		if box and not chatLabels[box] then
			local fs = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
			fs:SetPoint("RIGHT", box, "RIGHT", -10, 0)
			chatLabels[box] = fs
			hookEditBox(box)
		end
	end
end

local function refreshIndicator()
	local label = enabled and "|cff40ff40RU|r" or "|cffaaaaaaEN|r"
	badge.text:SetText(label)
	if enabled then
		badge:SetBackdropBorderColor(0.25, 0.7, 0.25, 0.9)
	else
		badge:SetBackdropBorderColor(0.35, 0.35, 0.35, 0.9)
	end
	for _, fs in pairs(chatLabels) do fs:SetText(label) end
end

------------------------------------------------------------------------
-- Switching
------------------------------------------------------------------------
function setEnabled(on, silent) -- assigns the local declared at the top
	enabled = on and true or false
	refreshIndicator()
	if not silent then
		if enabled then
			print("|cffffd100Russian Translit:|r |cff40ff40ON|r (/ang to turn off)")
		else
			print("|cffffd100Russian Translit:|r |cffaaaaaaOFF|r (/rus to turn on)")
		end
	end
end

function SwitchLang() -- used by the key binding (Bindings.xml)
	setEnabled(not enabled)
end

SLASH_RUSSIANTRANSLIT_ON1 = "/rus"
SLASH_RUSSIANTRANSLIT_ON2 = "/ru"
SLASH_RUSSIANTRANSLIT_ON3 = "/рус"
SlashCmdList.RUSSIANTRANSLIT_ON = function() setEnabled(true) end

SLASH_RUSSIANTRANSLIT_OFF1 = "/ang"
SLASH_RUSSIANTRANSLIT_OFF2 = "/анг"
SLASH_RUSSIANTRANSLIT_OFF3 = "/en"
SLASH_RUSSIANTRANSLIT_OFF4 = "/eng"
SlashCmdList.RUSSIANTRANSLIT_OFF = function() setEnabled(false) end

SLASH_RUSSIANTRANSLIT1 = "/translit"
SlashCmdList.RUSSIANTRANSLIT = function(msg)
	msg = strlower(strtrim(msg or ""))
	if msg == "reset" then
		RussianTranslitDB.pos = nil
		setDefaultPosition()
		print("|cffffd100Russian Translit:|r indicator position reset")
	elseif msg == "on" then
		setEnabled(true)
	elseif msg == "off" then
		setEnabled(false)
	else
		setEnabled(not enabled)
	end
end

------------------------------------------------------------------------
-- Init
------------------------------------------------------------------------
local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self, event, name)
	if event == "ADDON_LOADED" and name == ADDON_NAME then
		RussianTranslitDB = RussianTranslitDB or {}
		restorePosition()
	elseif event == "PLAYER_LOGIN" then
		createChatLabels()
		setEnabled(true, true)
	end
end)
