if UpsiUI_Skip then return end -- load pfUI environment
setfenv(1, pfUI:GetEnvironment())
if pfUI.expansion ~= "wotlk" then return end

--[[ Conquest of AzerothCore (3.3.5a) ]]--
-- The modules were written for 1.12. This file gives them the same answers on this client: what has another name or
-- another order of return values here is put right in UpsiUI's own environment. The game's functions stay untouched.

-- [[ Which parts run here ]]--
-- What is marked "tbc" runs anyway (pfUI.RunsHere). true: vanilla-only parts that work here. false: parts that don't.
pfUI.WOTLK = {
  -- made for the Turtle / Octo server, for its raids and items, or for 1.12 client DLLs
  ["turtle-wow"] = false, superwow = false, unitxp = false, ["dll-check"] = false, whisperproxy = false, hdgraphic = false,
  ["weirdutils-bar"] = false, ["weirdutils-guard"] = false, ["weirdutils-options"] = false, ["weirdutils-tracking"] = false,
  octoloot = false, ["octoloot-options"] = false, ["octoloot-quests"] = false, octorank = false, ["octorank-options"] = false, ["octorank-timer"] = false,
  worldbuffs = false, mcrunes = false, bosstimers = false, logsnotice = false, updatenotify = false, questing = false, ["questing-options"] = false,
  ["scrm-options"] = false, transports = false, ["thirdparty-vanilla"] = false, combatlogfix = false, energytick = false,
  -- the server or the client does this itself, or no add-on may do it here (casting by code)
  itemclick = false, -- (it stands in for UseContainerItem: no item could be used from the bags any more)
  escapefix = false, -- (this client looks after its own windows; an add-on in that path would block Escape)
  autoattack = false, autoshift = false, feigndeath = false, rinse = false, ["rinse-options"] = false, macrotweak = false, screenshot = false,

  -- the fight parts (the layer at the end of this file)
  meters = true, ["meters-breakdown"] = true, ["meters-clog"] = true, ["meters-hover"] = true, ["meters-options"] = true, ["meters-window"] = true,
  ["meters-threat"] = true, ["meters-capi"] = false, sct = true, ["sct-options"] = true, ["sct-preview"] = true, cdm = true, ["cdm-options"] = true,
  dots = true, ["dots-options"] = true, ["dots-target"] = true, swing = true, ["swing-options"] = true,

  auction = true, ["auction-options"] = true, ["auction-window"] = true, ["auction-ledger"] = true, mail = true, ["mail-options"] = true, ["mail-window"] = true,

  addonskin = true, ["art-manager"] = true, ["art-options"] = true, ["buffs-options"] = true, eqcompare = true,
  keybinds = true, keymap = true, ["layouts-forever"] = true, ["layouts-pvp"] = true, ["layouts-ready"] = true,
  mouseover = true, movers = true, ["movers-options"] = true, ["octo-blizzard"] = true, ["octo-context"] = true, ["octo-layouts"] = true,
  perf = true, ["perf-window"] = true, ["screens-share"] = true,

  -- skins of windows CoA made anew (skins\coa.lua has those for the friends, the quest log and the quest giver)
  Character = false,
}

-- [[ Hooks ]]--
-- A game function an add-on puts its own in place of counts as the add-on's from then on, and what the game runs through it is
-- refused ("Interface action failed because of an AddOn"): items used from the bags, typed /cast, buttons in a fight. So in
-- 3.3.5 the modules ask "if COA" and hang themselves behind the game's function with hooksecurefunc.
COA = true

-- The menu on a right-click (target, party, friends): an entry of ours in the game's lists would block its "Set Focus". What the
-- modules add goes into lists of their own that nobody shows.
UnitPopupButtons = {}
UnitPopupMenus = setmetatable({}, { __index = function(t, which) local list = {} rawset(t, which, list) return list end })

-- Lines a chat window shall not show: drop(event, arg1 .. arg12) says true. (1.12: a wrap round ChatFrame_OnEvent)
local CHATEVENTS = { "CHAT_MSG_CHANNEL", "CHAT_MSG_CHANNEL_NOTICE", "CHAT_MSG_CHANNEL_NOTICE_USER", "CHAT_MSG_CHANNEL_JOIN", "CHAT_MSG_CHANNEL_LEAVE",
  "CHAT_MSG_SYSTEM", "CHAT_MSG_LOOT", "CHAT_MSG_MONEY", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM", "CHAT_MSG_SAY", "CHAT_MSG_YELL",
  "CHAT_MSG_EMOTE", "CHAT_MSG_TEXT_EMOTE" }
function AddChatDrop(drop)
  local function filter(self, event, ...) return drop(event, ...) and true or false end
  for _, e in ipairs(CHATEVENTS) do ChatFrame_AddMessageEventFilter(e, filter) end
end

-- [[ Constants ]]--
CASTBAR_EVENT_CAST_DELAY = "UNIT_SPELLCAST_DELAYED"
CASTBAR_EVENT_CHANNEL_DELAY = "UNIT_SPELLCAST_CHANNEL_UPDATE"
CASTBAR_EVENT_CAST_START = "UNIT_SPELLCAST_START"
CASTBAR_EVENT_CHANNEL_START = "UNIT_SPELLCAST_CHANNEL_START"

EVENTS_MINIMAP_ZONE_UPDATE = { "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS" }

MICRO_BUTTONS = {}
for _, name in ipairs({ "CharacterMicroButton", "SpellbookMicroButton", "TalentMicroButton", "AchievementMicroButton", "QuestLogMicroButton",
  "SocialsMicroButton", "PVPMicroButton", "LFDMicroButton", "PathToAscensionMicroButton", "ChallengesMicroButton", "EJMicroButton", "CollectionsMicroButton",
  "MainMenuMicroButton", "HelpMicroButton" }) do
  if _G[name] then table.insert(MICRO_BUTTONS, name) end
end

-- (CGNamePlateFrame: glow, border, cast border, cast shield, cast icon, highlight, name, level, skull, raid mark, elite)
NAMEPLATE_OBJECTORDER = { "glow", "border", "castborder", "castshield", "casticon", "highlight", "name", "level", "levelicon", "raidicon", "eliteicon" }
NAMEPLATE_FRAMETYPE = "Frame"

MINIMAP_TRACKING_FRAME = _G.MiniMapTracking
FRIENDS_NAME_LOCATION = "ButtonTextLocation"
COOLDOWN_FRAME_TYPE = "Cooldown"
LOOT_BUTTON_FRAME_TYPE = "Button"
PLAYER_BUFF_START_ID = -1

ACTIONBAR_SECURE_TEMPLATE_BAR = "SecureHandlerStateTemplate"
ACTIONBAR_SECURE_TEMPLATE_BUTTON = "SecureActionButtonTemplate"
UNITFRAME_SECURE_TEMPLATE = "SecureUnitButtonTemplate"

MAX_PARTY_MEMBERS = _G.MAX_PARTY_MEMBERS or 4
NUM_ACTIONBAR_PAGES = _G.NUM_ACTIONBAR_PAGES or 6

--[[ Auras: icon and stacks first, as in 1.12 ]]--
function UnitBuff(unit, i)
  local _, _, icon, count = _G.UnitBuff(unit, i)
  return icon, count
end
function UnitDebuff(unit, i)
  local _, _, icon, count, dtype = _G.UnitDebuff(unit, i)
  return icon, count, dtype
end

-- name, rank, icon, stacks, type, length, time left, whose: what libdebuff works out by itself in 1.12
libdebuff = {
  UnitDebuff = function(self, unit, i, filter)
    local name, rank, icon, count, dtype, duration, expires, caster = _G.UnitDebuff(unit, i, filter)
    if not name then return end
    local left = duration and duration > 0 and expires and expires > 0 and expires - GetTime() or nil
    return name, rank, icon, count, dtype, left and duration or nil, left and left > 0 and left or nil, caster
  end,
  UnitOwnDebuff = function(self, unit, i) return self:UnitDebuff(unit, i, "PLAYER") end,
}

-- the shape libclient knows (it asks for C_UnitAuras.UnitAura): the game has all of it by itself here
C_UnitAuras = {
  UnitAura = function(unit, i, filter) return pick_aura(_G.UnitAura(unit, i, filter)) end,
  GetPlayerAuraBySpellID = function(id)
    for _, filter in ipairs({ "HELPFUL", "HARMFUL" }) do
      for i = 1, 40 do
        local name, _, _, _, _, _, _, _, _, _, spell = _G.UnitAura("player", i, filter)
        if not name then break end
        if spell == id then return { name = name, spellId = id } end
      end
    end
  end,
}
function pick_aura(name, rank, icon, count, dtype, duration, expires, caster, steal, consolidate, spell)
  return name, icon, count, dtype, duration, expires, caster, steal, nil, spell
end
-- Ascension has a C_Spell and a C_Item of its own with other things in them: never those
C_Spell = {
  UnitCastingInfo = function(unit) local n, r, t, tex, s, e, trade, id, noint = _G.UnitCastingInfo(unit) return n, t, tex, s, e, trade, id, noint end,
  UnitChannelInfo = function(unit) local n, r, t, tex, s, e, trade, noint = _G.UnitChannelInfo(unit) return n, t, tex, s, e, trade, noint end,
  GetSpellTexture = function(id) return (select(3, _G.GetSpellInfo(id))) end,
}
C_Item = {}
C_Container = false

-- your own auras by a number: buffs 1 to 100, debuffs from 101
local function own(id)
  if not id or id < 0 then return end
  if id > 100 then return id - 100, "HARMFUL" end
  return id, "HELPFUL"
end
function GetPlayerBuff(i, filter)
  local harmful = filter and strfind(filter, "HARMFUL")
  -- (counted from 0, as in 1.12: PLAYER_BUFF_START_ID + 1 is your first one. 1 Jan 2027: it was 0 here, so the first buff and
  -- the first debuff were never shown, and where both ways of counting met an icon had its neighbour's time)
  local n = i + 1
  if n < 1 or not _G.UnitAura("player", n, harmful and "HARMFUL" or "HELPFUL") then return -1, 0 end
  return n + (harmful and 100 or 0), select(7, _G.UnitAura("player", n, harmful and "HARMFUL" or "HELPFUL")) == 0 and 1 or 0
end
function GetPlayerBuffTexture(id) local i, f = own(id) return i and (select(3, _G.UnitAura("player", i, f))) end
function GetPlayerBuffApplications(id) local i, f = own(id) return i and (select(4, _G.UnitAura("player", i, f))) or 0 end
function GetPlayerBuffDispelType(id) local i, f = own(id) return i and (select(5, _G.UnitAura("player", i, f))) end
function GetPlayerBuffID(id) local i, f = own(id) return i and (select(11, _G.UnitAura("player", i, f))) end
function GetPlayerBuffTimeLeft(id)
  local i, f = own(id)
  local expires = i and select(7, _G.UnitAura("player", i, f))
  return expires and expires > 0 and max(expires - GetTime(), 0) or 0
end
function CancelPlayerBuff(id) local i, f = own(id) if i and f == "HELPFUL" and not InCombatLockdown() then CancelUnitBuff("player", i) end end

-- 3.3.5 knows PLAYER_AURAS_CHANGED but never sends it (1 Jan 2027: debuffs stayed long after their time was up: the icons were
-- only looked at when something else happened). The frames that wait for it get it from here when your own auras change, ten
-- times a second at most; those of the game itself are left alone.
do
  local EVENT, games = "PLAYER_AURAS_CHANGED", {}
  for _, f in ipairs({ _G.GetFramesRegisteredForEvent(EVENT) }) do games[f] = true end
  local hub = _G.CreateFrame("Frame", "pfOwnAuras")
  hub:Hide()
  hub:RegisterEvent("UNIT_AURA")
  hub:SetScript("OnEvent", function(self, _, unit) if unit == "player" then self:Show() end end)
  hub:SetScript("OnUpdate", function(self)
    local now = GetTime()
    if now < (self.at or 0) and now > (self.at or 0) - 1 then return end
    self.at = now + .1
    self:Hide()
    local this, event, arg1 = _G.this, _G.event, _G.arg1
    for _, f in ipairs({ _G.GetFramesRegisteredForEvent(EVENT) }) do
      local handler = not games[f] and f:GetScript("OnEvent")
      if handler then
        _G.this, _G.event, _G.arg1 = f, EVENT, nil
        local good, err = pcall(handler, f, EVENT)
        if not good then _G.geterrorhandler()(err) end
      end
    end
    _G.this, _G.event, _G.arg1 = this, event, arg1
  end)
end

--[[ Other names ]]--
GetDifficultyColor = _G.GetQuestDifficultyColor or function() return { r = 1, g = 1, b = 0 } end
CooldownFrame_SetTimer = _G.CooldownFrame_SetTimer or function(self, start, duration, enable)
  if start and start > 0 and duration > 0 and (not enable or enable > 0) then self:SetCooldown(start, duration) self:Show() else self:Hide() end
end
-- the menus' functions take the menu first here, the value second
for _, name in ipairs({ "SetWidth", "SetButtonWidth", "SetText", "JustifyText" }) do
  local game = _G["UIDropDownMenu_" .. name]
  pfUI.env["UIDropDownMenu_" .. name] = function(value, menu, extra)
    if type(value) == "table" then return game(value, menu, extra) end
    return game(menu or this, value, extra)
  end
end
-- these want their frame first, which 1.12 took from "this"
local function framed(name)
  local game = _G[name]
  if game then pfUI.env[name] = function(a, ...)
    if type(a) == "table" then return game(a, ...) end
    return game(this, a, ...)
  end end
end
framed("CombatFeedback_OnUpdate")
framed("CombatFeedback_OnCombatEvent")
framed("CursorUpdate")
framed("MailFrameTab_OnClick")
FCF_SetChatWindowFontSize = function(a, b, c)
  if type(b) == "number" then return _G.FCF_SetChatWindowFontSize(nil, a, b) end
  return _G.FCF_SetChatWindowFontSize(a, b, c)
end
-- 1.12: collectgarbage(KB) said when to clean up next. Lua cleans up bit by bit here and CoA lets nobody steer it
collectgarbage = function(what, value)
  if type(what) == "number" then return end
  return _G.collectgarbage(what, value)
end
-- CoA's second tooltip (enchants) takes over the look of the first each time that one shows, and an add-on's tooltip has no backdrop
-- of the game's to take over: "nothing" is handed on as nothing
for _, name in ipairs({ "EnchantTooltip", "ItemRefEnchantTooltip" }) do
  local tip = _G[name]
  if tip then
    local back, color, edge = tip.SetBackdrop, tip.SetBackdropColor, tip.SetBackdropBorderColor
    tip.SetBackdrop = function(self, b) if b then back(self, b) end end
    tip.SetBackdropColor = function(self, r, ...) if r then color(self, r, ...) end end
    tip.SetBackdropBorderColor = function(self, r, ...) if r then edge(self, r, ...) end end
  end
end
-- Shift, Ctrl or Alt pressed: CoA has a tooltip's owner say it again, straight through the owner's function. Ours ask "this" who they
-- are, and that would be the tooltip itself
do
  local game = _G.GameTooltip_OnEvent
  if game then _G.GameTooltip_OnEvent = function(self, event, ...)
    local owner = event == "MODIFIER_STATE_CHANGED" and self:GetOwner()
    if not owner then return game(self, event, ...) end
    local was = _G.this
    _G.this = owner
    game(self, event, ...)
    _G.this = was
  end end
end
-- the colour of a power: CoA's own powers have none in the game's list, they get mana's
ManaBarColor = setmetatable({}, { __index = function(_, power) return _G.PowerBarColor[power] or _G.PowerBarColor[0] end })
-- every chat window has a typing box of its own; with the "classic" style the game uses the first one's for all
ChatFrameEditBox = _G.ChatFrameEditBox or _G.ChatFrame1EditBox
ChatFrameEditBoxLanguage = _G.ChatFrameEditBoxLanguage or _G.ChatFrame1EditBoxLanguage
InviteByName = InviteUnit
UninviteByName = UninviteUnit
CancelTrackingBuff = function() SetTracking(nil) end
TargetByName = function(name, exact) if not InCombatLockdown() then _G.TargetUnit(name, exact) end end
DebuffTypeColor = _G.DebuffTypeColor or { none = { r = .8, g = 0, b = 0 }, Magic = { r = .2, g = .6, b = 1 }, Curse = { r = .6, g = 0, b = 1 },
  Disease = { r = .6, g = .4, b = 0 }, Poison = { r = 0, g = .6, b = 0 }, [""] = { r = .8, g = 0, b = 0 } }
UnitReactionColor = _G.FACTION_BAR_COLORS or { { r = .8, g = .3, b = .22 }, { r = .8, g = .3, b = .22 }, { r = .75, g = .27, b = 0 }, { r = .9, g = .7, b = 0 },
  { r = 0, g = .6, b = .1 }, { r = 0, g = .6, b = .1 }, { r = 0, g = .6, b = .1 }, { r = 0, g = .6, b = .1 } }
ToggleQuestLog = _G.ToggleQuestLog or function() ToggleFrame(QuestLogFrame) end
SetItemButtonDesaturated = _G.SetItemButtonDesaturated or function(button, gray)
  local icon = button and _G[(button:GetName() or "") .. "IconTexture"]
  if icon then icon:SetDesaturated(gray) end
end
GetWorldDetail, SetWorldDetail = function() return 0 end, function() end
SitOrStand = SitStandOrDescendStart

-- nameplates are settings here
local function plates(cvar, on) return function() SetCVar(cvar, on) end end
ShowNameplates, HideNameplates = plates("nameplateShowEnemies", "1"), plates("nameplateShowEnemies", "0")
ShowFriendNameplates, HideFriendNameplates = plates("nameplateShowFriends", "1"), plates("nameplateShowFriends", "0")

-- professions have one window here: nothing answers to the enchanter's old one
GetNumCrafts = function() return 0 end
GetCraftDisplaySkillLine, GetCraftInfo, GetCraftSelectionIndex = function() end, function() end, function() return 0 end
GetPetTrainingPoints = function() return 0, 0 end

-- the keyring says how many keys there are, not how many places
function GetContainerNumSlots(bag)
  if bag == -2 and pfUI.bag and not pfUI.bag.showKeyring then return 0 end
  return _G.GetContainerNumSlots(bag)
end

--[[ What frames could do in 1.12 and can't here ]]--
do
  -- a button's own text: its font string has these now
  local function text(self)
    local fs = self:GetFontString()
    if not fs then
      fs = self:CreateFontString(nil, "OVERLAY")
      fs:SetPoint("CENTER", self, "CENTER", 0, 0)
      fs:SetFont(pfUI.font_default or STANDARD_TEXT_FONT, 12)
      self:SetFontString(fs)
    end
    return fs
  end
  local add = {
    SetFont = function(self, ...) return text(self):SetFont(...) end,
    GetFont = function(self) return text(self):GetFont() end,
    SetTextColor = function(self, ...) return text(self):SetTextColor(...) end,
    GetTextColor = function(self) return text(self):GetTextColor() end,
    SetShadowColor = function(self, ...) return text(self):SetShadowColor(...) end,
    SetShadowOffset = function(self, ...) return text(self):SetShadowOffset(...) end,
    SetTextFontObject = function(self, font) return self:SetNormalFontObject(font) end,
    GetTextFontObject = function(self) return self:GetNormalFontObject() end,
    SetHighlightTextColor = function() end,
    SetDisabledTextColor = function() end,
  }
  -- (only names the game's own buttons don't have: nothing of theirs is replaced)
  for _, kind in ipairs({ "Button", "CheckButton" }) do
    local methods = getmetatable(CreateFrame(kind)).__index
    for name, func in pairs(add) do if not methods[name] then methods[name] = func end end
  end
  for _, kind in ipairs({ "Frame", "Button", "CheckButton", "EditBox", "ScrollFrame", "Slider", "StatusBar", "ScrollingMessageFrame", "MessageFrame", "SimpleHTML", "Model",
    "PlayerModel", "DressUpModel", "Cooldown", "GameTooltip", "ColorSelect", "Minimap" }) do
    local frame = kind == "Minimap" and _G.Minimap or kind == "GameTooltip" and _G.GameTooltip or CreateFrame(kind)
    local methods = getmetatable(frame).__index
    if not methods.IsFrameType then methods.IsFrameType = methods.IsObjectType end
    frame:Hide()
    if frame == _G.Minimap then frame:Show() end
  end
  -- a tooltip of your own auras by number (GetPlayerBuff above)
  local tip = getmetatable(_G.GameTooltip).__index
  if not tip.SetPlayerBuff then
    tip.SetPlayerBuff = function(self, id)
      if id and id > 100 then return self:SetUnitDebuff("player", id - 100) end
      return self:SetUnitBuff("player", id)
    end
  end
  if not tip.SetTrackingSpell then tip.SetTrackingSpell = function() end end
end

--[[ The Escape menu ]]--
-- CoA has one of its own, with a call for exactly this
do
  local wait = CreateFrame("Frame")
  wait:RegisterEvent("PLAYER_LOGIN")
  wait:SetScript("OnEvent", function()
    this:UnregisterAllEvents()
    local menu, section = _G.EscapeMenu, _G.EscapeMenuSection
    if not (menu and menu.AddButton and section and section.AddOns) then return end
    menu:AddButton("|cff33b3ffUpsi|cffffffffUI", section.AddOns, function() if pfUI.gui then pfUI.gui:Show() end end, nil, true)
  end)
end

-- ---------------------------------------------------------------- the parts about fights
-- Damage meters, combat text, DoT bars, swing timer, cooldown bars and procs were written for 1.12 with client DLLs
-- (SuperWoW, nampower, ClassicAPI): units by GUID, cast events, a combat log read with a function. They run in an
-- environment of their own (pfUI.FightEnv), which has all that made from what 3.3.5 and CoA have. The game's own
-- functions and globals stay as they are.
do
  local G = _G
  local band, format, sub, GetTime = G.bit.band, string.format, string.sub, G.GetTime
  local UnitGUID, NOBODY = G.UnitGUID, "0x0000000000000000"

  -- units by GUID: any unit the game has a name for just now (your target, the group's, nameplates ..); what only the
  -- combat log knows is kept for a moment (name, side, alive)
  local names, flags, seen, dead, hp, auras = {}, {}, {}, {}, {}, {}
  local plates, map, scanned = {}, {}, -1
  local TOKENS = { "player", "target", "pet", "focus", "mouseover", "targettarget", "pettarget", "focustarget" }
  local function IsG(u) return type(u) == "string" and #u == 18 and sub(u, 1, 2) == "0x" end
  local function Note(u) local g = UnitGUID(u) if g and not map[g] then map[g] = u end end
  local function Token(g)
    local u = map[g]
    if u and UnitGUID(u) == g then return u end
    local now = GetTime()
    if now - scanned < .1 then return end
    scanned, map = now, {}
    for i = 1, #TOKENS do Note(TOKENS[i]) end
    for p in pairs(plates) do Note(p) end
    local raid = GetNumRaidMembers()
    local pre, n = raid > 0 and "raid" or "party", raid > 0 and raid or GetNumPartyMembers()
    for i = 1, n do Note(pre .. i) Note(pre .. "pet" .. i) Note(pre .. i .. "target") end
    return map[g]
  end
  local function Alive(g) return seen[g] and not dead[g] and GetTime() - seen[g] < 10 end

  -- what a unit function says about a GUID no unit stands for
  local UNSEEN = {
    UnitName = function(g) return names[g] end,
    UnitExists = function(g) if Alive(g) then return 1, g end end,
    UnitIsDead = function(g) return dead[g] and 1 or nil end,
    UnitIsDeadOrGhost = function(g) return dead[g] and 1 or nil end,
    UnitAffectingCombat = function(g) return Alive(g) and 1 or nil end,
    UnitIsPlayer = function(g) return flags[g] and band(flags[g], 0x400) ~= 0 and 1 or nil end,
    UnitHealth = function(g) return hp[g] and hp[g][1] or 100 end,
    UnitHealthMax = function(g) return hp[g] and hp[g][2] or 100 end,
    UnitLevel = function() return 0 end,
  }
  local PAIRS = {
    UnitCanAttack = function(_, g) return IsG(g) and flags[g] and band(flags[g], 0x60) ~= 0 and 1 or nil end,
    UnitIsFriend = function(_, g) return IsG(g) and flags[g] and band(flags[g], 0x10) ~= 0 and 1 or nil end,
    UnitIsUnit = function(a, b) return a == b and 1 or nil end,
  }

  -- one unit's auras in the shape of C_UnitAuras.GetUnitAuras; the list belongs to the GUID and is filled again
  function pfUI.AurasOf(g, filter)
    local u = g
    if IsG(g) then u = Token(g) end
    local key = (IsG(g) and g or UnitGUID(g) or g) .. filter
    local list, now = auras[key], GetTime()
    if not u then
      if not list then return end
      for i = #list, 1, -1 do
        local e = list[i].expirationTime
        if e and e > 0 and e < now then table.remove(list, i) end
      end
      return list
    end
    if not list then list = {} auras[key] = list end
    local n = 0
    for i = 1, 40 do
      local name, _, icon, count, _, dur, ends, caster, _, _, id = G.UnitAura(u, i, filter)
      if not name then break end
      n = n + 1
      local a = list[n]
      if not a then a = {} list[n] = a end
      a.name, a.icon, a.applications, a.duration, a.expirationTime, a.spellId = name, icon, count, dur, ends, id
      a.sourceGUID = caster and UnitGUID(caster) or nil
    end
    for i = #list, n + 1, -1 do list[i] = nil end
    return list
  end
  -- the units of the nameplates on screen; the GUID of a nameplate, the nameplate of a GUID
  function pfUI.PlateUnits() return plates end
  local function PlateOf(unit) local np = G.C_NamePlate return np and np.GetNamePlateForUnit and np.GetNamePlateForUnit(unit) end
  function pfUI.PlateGuid(f)
    for u, g in pairs(plates) do if PlateOf(u) == f then return UnitGUID(u) or g end end
  end
  local function PlateForGuid(g)
    for u in pairs(plates) do if UnitGUID(u) == g then return PlateOf(u) end end
  end

  -- the old events, for the frames of these parts that ask for them. Their handlers read event and arg1.. from their
  -- environment: set there for the call, never in the game's globals
  local OLD = {}
  for e in string.gmatch("SPELLCAST_START SPELLCAST_STOP SPELLCAST_FAILED SPELLCAST_INTERRUPTED SPELLCAST_DELAYED UNIT_CASTEVENT " ..
    "PLAYER_AURAS_CHANGED PLAYER_COMBO_POINTS AUTO_ATTACK_OTHER BUFF_ADDED_SELF BUFF_REMOVED_SELF DEBUFF_ADDED_SELF DEBUFF_REMOVED_SELF " ..
    "CHAT_MSG_COMBAT_SELF_HITS CHAT_MSG_COMBAT_SELF_MISSES CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES CHAT_MSG_COMBAT_HOSTILE_DEATH " ..
    "CHAT_MSG_SPELL_SELF_DAMAGE CHAT_MSG_SPELL_SELF_BUFF", "%S+") do OLD[e] = {} end
  local ARGS = { "arg1", "arg2", "arg3", "arg4", "arg5", "arg6", "arg7", "arg8", "arg9" }
  local function Fire(e, ...)
    for f, env in pairs(OLD[e]) do
      local handler = f:GetScript("OnEvent")
      if handler then
        local kept = {}
        for i = 1, 9 do kept[i] = rawget(env, ARGS[i]) end
        local wasthis, wasevent = rawget(env, "this"), rawget(env, "event")
        rawset(env, "this", f) rawset(env, "event", e)
        for i = 1, 9 do rawset(env, ARGS[i], (select(i, ...)) or false) end
        local ok, err = pcall(handler, f, e, ...)
        for i = 1, 9 do rawset(env, ARGS[i], kept[i]) end
        rawset(env, "this", wasthis) rawset(env, "event", wasevent)
        if not ok then geterrorhandler()(err) end
      end
    end
  end

  -- the lines the parts look for, in one wording for every language (written and read here only)
  local LINES = {
    SELFKILLOTHER = "You have slain %s!", VSPARRYSELFOTHER = "You attack. %s parries.", VSPARRYOTHERSELF = "%s attacks. You parry.",
    SPELLINTERRUPTSELFOTHER = "You interrupt %s's %s.", SPELLEXTRAATTACKSSELF = "You gain %d extra attacks through %s.",
    SPELLEXTRAATTACKSSELF_SINGULAR = "You gain %d extra attack through %s.",
    SPELLRESISTSELFOTHER = "Your %s was resisted by %s.", SPELLIMMUNESELFOTHER = "Your %s failed. %s is immune.",
    SPELLMISSSELFOTHER = "Your %s missed %s.", SPELLDODGEDSELFOTHER = "Your %s was dodged by %s.",
    SPELLPARRIEDSELFOTHER = "Your %s was parried by %s.", SPELLBLOCKEDSELFOTHER = "Your %s was blocked by %s.",
    SPELLEVADEDSELFOTHER = "Your %s was evaded by %s.", SPELLREFLECTSELFOTHER = "Your %s was reflected back by %s.",
  }
  local MISS = { RESIST = "SPELLRESISTSELFOTHER", IMMUNE = "SPELLIMMUNESELFOTHER", MISS = "SPELLMISSSELFOTHER", DODGE = "SPELLDODGEDSELFOTHER",
    PARRY = "SPELLPARRIEDSELFOTHER", BLOCK = "SPELLBLOCKEDSELFOTHER", EVADE = "SPELLEVADEDSELFOTHER", REFLECT = "SPELLREFLECTSELFOTHER" }
  local NEXTSWING = { ["Heroic Strike"] = true, Cleave = true, Maul = true, ["Raptor Strike"] = true }

  local me, swept = nil, 0
  local function Log(_, what, sg, sn, sf, dg, dn, df, id, name, _, a, b)
    local now = GetTime()
    if sg and sg ~= NOBODY then names[sg], flags[sg], seen[sg] = sn or names[sg], sf, now end
    if dg and dg ~= NOBODY then
      names[dg], flags[dg] = dn or names[dg], df
      if what == "UNIT_DIED" or what == "UNIT_DESTROYED" then dead[dg] = now else seen[dg] = now end
    end
    if now - swept > 60 then
      swept = now
      for g, t in pairs(seen) do
        if now - t > 120 then
          names[g], flags[g], seen[g], dead[g], hp[g] = nil, nil, nil, nil, nil
          auras[g .. "HARMFUL"], auras[g .. "HELPFUL"] = nil, nil
        end
      end
    end
    me = me or UnitGUID("player")
    local mine, onme = sg == me, dg == me
    if what == "SWING_DAMAGE" or what == "SWING_MISSED" then
      -- (a miss: the 9th value is its kind)
      local parry = what == "SWING_MISSED" and id == "PARRY"
      if mine then Fire(parry and "CHAT_MSG_COMBAT_SELF_MISSES" or "CHAT_MSG_COMBAT_SELF_HITS", parry and format(LINES.VSPARRYSELFOTHER, dn or "?") or "") return end
      if onme and parry then Fire("CHAT_MSG_COMBAT_CREATURE_VS_SELF_MISSES", format(LINES.VSPARRYOTHERSELF, sn or "?")) end
      Fire("AUTO_ATTACK_OTHER", sg, dg)
    elseif what == "SPELL_CAST_SUCCESS" then
      Fire("UNIT_CASTEVENT", sg, dg ~= NOBODY and dg or "", "CAST", id, 0)
      if mine and NEXTSWING[name] then Fire("CHAT_MSG_SPELL_SELF_DAMAGE", "Your " .. name .. " hits.") end
    elseif onme and (what == "SPELL_AURA_APPLIED" or what == "SPELL_AURA_APPLIED_DOSE" or what == "SPELL_AURA_REMOVED") then
      local gone = what == "SPELL_AURA_REMOVED"
      Fire((a == "DEBUFF" and "DEBUFF_" or "BUFF_") .. (gone and "REMOVED_SELF" or "ADDED_SELF"), dg, 1, id, tonumber(b) or 1, 0, 0,
        gone and 1 or what == "SPELL_AURA_APPLIED_DOSE" and 2 or 0)
    elseif mine then
      if what == "SPELL_MISSED" and MISS[a] then Fire("CHAT_MSG_SPELL_SELF_DAMAGE", format(LINES[MISS[a]], name or "?", dn or "?"))
      elseif what == "SPELL_INTERRUPT" then Fire("CHAT_MSG_SPELL_SELF_DAMAGE", format(LINES.SPELLINTERRUPTSELFOTHER, dn or "?", b or "?"))
      elseif what == "SPELL_EXTRA_ATTACKS" then
        Fire("CHAT_MSG_SPELL_SELF_BUFF", format(a == 1 and LINES.SPELLEXTRAATTACKSSELF_SINGULAR or LINES.SPELLEXTRAATTACKSSELF, tonumber(a) or 1, name or "?"))
      elseif what == "PARTY_KILL" then Fire("CHAT_MSG_COMBAT_HOSTILE_DEATH", format(LINES.SELFKILLOTHER, dn or "?")) end
    end
  end

  -- your casts, in the old events' values (name, milliseconds)
  local casting, castends
  local CASTS = {
    UNIT_SPELLCAST_START = function()
      local name, _, _, _, s, e = G.UnitCastingInfo("player")
      if not name then return end
      casting, castends = name, e
      Fire("SPELLCAST_START", name, e - s)
    end,
    UNIT_SPELLCAST_DELAYED = function()
      local name, _, _, _, _, e = G.UnitCastingInfo("player")
      if name and castends then Fire("SPELLCAST_DELAYED", e - castends) castends = e end
    end,
    -- (this client says "interrupted" several times over: once is enough)
    UNIT_SPELLCAST_INTERRUPTED = function() if casting then casting = nil Fire("SPELLCAST_INTERRUPTED") end end,
    UNIT_SPELLCAST_FAILED = function() if not G.UnitCastingInfo("player") then casting = nil Fire("SPELLCAST_FAILED") end end,
    UNIT_SPELLCAST_STOP = function() if casting then casting = nil Fire("SPELLCAST_STOP") end end,
    UNIT_AURA = function() Fire("PLAYER_AURAS_CHANGED") end,
  }

  local hub
  local function Start()
    hub = CreateFrame("Frame", "pfFightEvents")
    for e in pairs(CASTS) do hub:RegisterEvent(e) end
    for _, e in ipairs({ "COMBAT_LOG_EVENT_UNFILTERED", "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "UNIT_COMBO_POINTS",
      "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "PLAYER_ENTERING_WORLD" }) do hub:RegisterEvent(e) end
    hub:SetScript("OnEvent", function(self, e, a, ...)
      if e == "COMBAT_LOG_EVENT_UNFILTERED" then Log(a, ...)
      elseif CASTS[e] then if a == "player" then CASTS[e]() end
      elseif e == "NAME_PLATE_UNIT_ADDED" then if a then plates[a] = UnitGUID(a) or "" scanned = -1 end
      elseif e == "NAME_PLATE_UNIT_REMOVED" then if a then plates[a] = nil end
      elseif e == "UNIT_COMBO_POINTS" then Fire("PLAYER_COMBO_POINTS")
      elseif e == "PLAYER_ENTERING_WORLD" then
        me, names, flags, seen, dead, hp, auras, map, plates = UnitGUID("player"), {}, {}, {}, {}, {}, {}, {}, {}
      else scanned = -1 end
    end)
  end

  local function real(f, method) return getmetatable(f).__index[method] end
  local function told()
    UIErrorsFrame:AddMessage("This game doesn't let an add-on's own button do that: use your action bar", 1, .5, .2)
  end
  -- the environment, on top of "parent" (pfUI's, or the game's globals for the files that aren't modules)
  local function Env(parent)
    if not hub then Start() end
    local env = {}
    -- its _G: what is made here first, else the game's; what a part writes there goes to the game's, as it means to
    local globals = setmetatable({}, { __newindex = G, __index = function(_, k)
      local v = rawget(env, k)
      if v ~= nil then return v end
      return G[k]
    end })
    env._G = globals
    for name, line in pairs(LINES) do env[name] = line end
    for name, unseen in pairs(UNSEEN) do
      local fn = parent[name]
      if name == "UnitExists" then
        env[name] = function(u)
          if not u then return end
          if IsG(u) then
            if Token(u) then return 1, u end
            return unseen(u)
          end
          if fn(u) then return 1, UnitGUID(u) end
        end
      elseif name == "UnitHealth" or name == "UnitHealthMax" then
        env[name] = function(u)
          if not IsG(u) then return fn(u) end
          local t = Token(u)
          if not t then return unseen(u) end
          local h = hp[u]
          if not h then h = {} hp[u] = h end
          h[1], h[2] = G.UnitHealth(t), G.UnitHealthMax(t)
          return fn(t)
        end
      else
        env[name] = function(u)
          if not IsG(u) then return fn(u) end
          local t = Token(u)
          if t then return fn(t) end
          return unseen(u)
        end
      end
    end
    for name, unseen in pairs(PAIRS) do
      local fn = parent[name]
      env[name] = function(a, b)
        local x, y = a, b
        if IsG(a) then x = Token(a) end
        if IsG(b) then y = Token(b) end
        if x and y then return fn(x, y) end
        return unseen(a, b)
      end
    end
    for _, name in ipairs({ "UnitClass", "UnitClassification", "UnitCreatureType", "UnitReaction", "GetRaidTargetIndex", "UnitPowerType", "UnitMana",
      "UnitManaMax", "UnitIsTapped", "UnitIsTappedByPlayer", "UnitSex", "UnitRace", "UnitBuff", "UnitDebuff", "CheckInteractDistance", "UnitFactionGroup" }) do
      local fn = parent[name]
      if fn then
        env[name] = function(u, ...)
          if IsG(u) then u = Token(u) if not u then return end end
          return fn(u, ...)
        end
      end
    end
    env.GetUnitGUID = function(u)
      if IsG(u) then return (Token(u) or names[u]) and u or nil end
      return u and UnitGUID(u) or nil
    end
    env.SpellInfo = function(id) return G.GetSpellInfo(id) end -- (name, rank, icon: as SuperWoW's)
    env.C_Spell, env.IsSpellPassive = C_Spell, G.IsPassiveSpell
    env.C_NamePlate = { GetNamePlateForGUID = PlateForGuid }
    env.GetComboPoints = function() return G.GetComboPoints("player", "target") or 0 end
    -- the event being handled, in the newer layout: 3.3.5 leaves out hideCaster and the two raid flags
    env.CombatLogGetCurrentEventInfo = function()
      return G.arg1, G.arg2, false, G.arg3, G.arg4, G.arg5, 0, G.arg6, G.arg7, G.arg8, 0, G.arg9, G.arg10, G.arg11, G.arg12,
        G.arg13, G.arg14, G.arg15, G.arg16, G.arg17, G.arg18, G.arg19, G.arg20
    end
    rawset(globals, "CombatLogGetCurrentEventInfo", env.CombatLogGetCurrentEventInfo) -- (asked for with rawget)
    -- nothing here may cast, use or target for you: the game would report a blocked action
    for _, name in ipairs({ "CastSpellByName", "CastSpell", "UseInventoryItem", "UseContainerItem", "UseItemByName", "TargetUnit", "RunMacro", "RunMacroText" }) do env[name] = told end

    local make = parent.CreateFrame
    local register = function(self, e)
      if OLD[e] then OLD[e][self] = env return end
      return real(self, "RegisterEvent")(self, e)
    end
    local unregister = function(self, e)
      if OLD[e] then OLD[e][self] = nil return end
      return real(self, "UnregisterEvent")(self, e)
    end
    local unregisterall = function(self)
      for _, frames in pairs(OLD) do frames[self] = nil end
      return real(self, "UnregisterAllEvents")(self)
    end
    env.CreateFrame = function(kind, ...)
      local f = make(kind, ...)
      f.RegisterEvent, f.UnregisterEvent, f.UnregisterAllEvents = register, unregister, unregisterall
      return f
    end
    return setmetatable(env, { __index = parent, __newindex = parent })
  end

  local fight, files
  local PARTS = { meters = true, sct = true, dots = true, swing = true, cdm = true, combo = true, procs = true }
  -- the environment a module starts in (pfUI.lua asks)
  function pfUI.EnvFor(name)
    if not PARTS[string.match(name, "^%l+") or ""] then return end
    fight = fight or Env(pfUI:GetEnvironment())
    return fight
  end
  -- and the one of the combat text's files, which are not modules
  function pfUI.FileEnv()
    files = files or Env(G)
    return files
  end

  -- threat from the game itself, in the words the threat window reads: "TWTv4=name:tank:threat:percent:melee;..".
  -- nil = nobody has any on that mob
  local function Threat(out, unit, mob)
    if not UnitExists(unit) then return end
    local tank, _, _, raw, value = G.UnitDetailedThreatSituation(unit, mob)
    if not value or value <= 0 then return end
    out[#out + 1] = format("%s:%d:%d:%.1f:%d", UnitName(unit), tank and 1 or 0, value / 100, tank and 100 or raw or 0,
      (tank or CheckInteractDistance(unit, 3)) and 1 or 0)
  end
  function pfUI.ThreatLine(mob)
    local out = {}
    Threat(out, "player", mob) Threat(out, "pet", mob)
    local raid = GetNumRaidMembers()
    if raid > 0 then
      for i = 1, raid do if not UnitIsUnit("raid" .. i, "player") then Threat(out, "raid" .. i, mob) Threat(out, "raidpet" .. i, mob) end end
    else
      for i = 1, GetNumPartyMembers() do Threat(out, "party" .. i, mob) Threat(out, "partypet" .. i, mob) end
    end
    return out[1] and "TWTv4=" .. table.concat(out, ";") or nil
  end
end
