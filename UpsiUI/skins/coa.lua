if UpsiUI_Skip then return end
-- UpsiUI for Conquest of AzerothCore (3.3.5): skins of the windows that are other windows there than in 1.12. Read before
-- skins\blizzard: a name taken here is not taken again. The parts keep the places the game gives them, only their looks change.
setfenv(1, pfUI:GetEnvironment())
if pfUI.expansion ~= "wotlk" then return end

local function Buttons(...)
  for i = 1, select("#", ...) do
    local button = _G[(select(i, ...))]
    if button then SkinButton(button) end
  end
end

local function Scrollbar(name)
  local bar = _G[name]
  if bar and _G[name .. "ScrollUpButton"] and _G[name .. "ScrollDownButton"] and bar:GetThumbTexture() then SkinScrollbar(bar) end
end

-- the page behind a quest's text: parchment, or dark with light text (C.appearance.questdark)
local PAGE = "Interface\\Stationery\\StationeryTest1"
local function Dark() return C.appearance and C.appearance.questdark == "1" end
local function Light(frame)
  for _, r in ipairs({ frame:GetRegions() }) do
    if r:GetObjectType() == "FontString" then
      local n = r:GetName()
      if n and (strfind(n, "Title") or strfind(n, "Header")) then r:SetTextColor(1, .82, 0) else r:SetTextColor(.9, .9, .88) end
    end
  end
  for _, k in ipairs({ frame:GetChildren() }) do if not k.backdrop then Light(k) end end
end

pfUI:RegisterSkin("Quest Log", "wotlk", function()
  local page
  for _, name in ipairs({ "QuestLogFrame", "QuestLogDetailFrame" }) do
    local frame = _G[name]
    StripTextures(frame)
    CreateBackdrop(frame, nil, nil, .75)
    frame.backdrop:SetPoint("TOPLEFT", 10, -11)
    frame.backdrop:SetPoint("BOTTOMRIGHT", -1, 3)
    CreateBackdropShadow(frame)
    EnableMovable(frame)
    SkinCloseButton(_G[name .. "CloseButton"], frame.backdrop, -6, -6)
  end
  StripTextures(EmptyQuestLogFrame)
  StripTextures(QuestLogCount)
  Buttons("QuestLogFrameAbandonButton", "QuestLogFrameTrackButton", "QuestLogFramePushQuestButton", "QuestLogFrameCancelButton")
  StripTextures(QuestLogScrollFrame)
  Scrollbar("QuestLogScrollFrameScrollBar")
  StripTextures(QuestLogDetailScrollFrame)
  Scrollbar("QuestLogDetailScrollFrameScrollBar")

  page = QuestLogDetailScrollFrame:CreateTexture(nil, "BACKGROUND")
  page:SetAllPoints()
  local function Paint()
    if Dark() then
      page:SetTexture(.07, .07, .07, .95)
      Light(QuestLogDetailScrollChildFrame)
    else
      page:SetTexture(PAGE)
      page:SetTexCoord(.1, 1, 0, 1)
    end
  end
  Paint()
  hooksecurefunc("QuestLog_UpdateQuestDetails", Paint)
end)

pfUI:RegisterSkin("Friends", "wotlk", function()
  StripTextures(FriendsFrame)
  CreateBackdrop(FriendsFrame, nil, nil, .75)
  FriendsFrame.backdrop:SetPoint("TOPLEFT", 8, -10)
  FriendsFrame.backdrop:SetPoint("BOTTOMRIGHT", -32, 74)
  CreateBackdropShadow(FriendsFrame)
  EnableMovable("FriendsFrame")
  SkinCloseButton(FriendsFrameCloseButton, FriendsFrame.backdrop, -6, -6)

  Buttons("FriendsFrameAddFriendButton", "FriendsFrameSendMessageButton", "FriendsFrameIgnorePlayerButton", "FriendsFrameUnsquelchButton",
    "FriendsFrameMutePlayerButton", "WhoFrameWhoButton", "WhoFrameAddFriendButton", "WhoFrameGroupInviteButton",
    "GuildFrameControlButton", "GuildFrameAddMemberButton", "GuildFrameGuildInformationButton", "ChannelFrameNewButton",
    "RaidFrameConvertToRaidButton", "RaidFrameRaidInfoButton")
  for _, name in ipairs({ "FriendsFrameFriendsScrollFrame", "FriendsFrameIgnoreScrollFrame", "FriendsFramePendingScrollFrame",
    "WhoListScrollFrame", "GuildListScrollFrame", "ChannelListScrollFrame", "ChannelRosterScrollFrame" }) do
    if _G[name] then
      StripTextures(_G[name])
      Scrollbar(name .. "ScrollBar")
    end
  end
  for i = 1, 5 do
    if _G["WhoFrameColumnHeader" .. i] then StripTextures(_G["WhoFrameColumnHeader" .. i]) end
    if _G["GuildFrameColumnHeader" .. i] then StripTextures(_G["GuildFrameColumnHeader" .. i]) end
    if _G["GuildFrameGuildStatusColumnHeader" .. i] then StripTextures(_G["GuildFrameGuildStatusColumnHeader" .. i]) end
  end
  for name, close in pairs({ GuildMemberDetailFrame = "GuildMemberDetailCloseButton", GuildInfoFrame = "GuildInfoCloseButton", RaidInfoFrame = "RaidInfoCloseButton" }) do
    if _G[name] then
      StripTextures(_G[name])
      CreateBackdrop(_G[name], nil, true, .75)
      SkinCloseButton(_G[close], _G[name], -6, -6)
    end
  end
end)
