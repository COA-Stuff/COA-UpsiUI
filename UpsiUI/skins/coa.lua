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

-- who is in the chat channel that was clicked: Ascension took this out of the game's window (ChannelRoster_Update does nothing
-- there), so its 22 lines said "Player Name" for good. The client still asks the server for the list and knows the names.
local function ChannelMembers()
  local shown, selected, count = MAX_CHANNEL_MEMBER_BUTTONS or 22, nil, 0
  local note = ChannelFrame:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  note:SetPoint("TOP", ChannelMemberButton1, "TOP", 0, -20)
  note:SetWidth(130)

  local function Fill()
    local offset = FauxScrollFrame_GetOffset(ChannelRosterScrollFrame) or 0
    local filled = 0
    for i = 1, shown do
      local button = _G["ChannelMemberButton" .. i]
      local name, owner, moderator
      -- only for the channel the client has the list of: asked about another one it would send for that list
      if selected and selected == GetSelectedDisplayChannel() and i + offset <= count then
        name, owner, moderator = GetChannelRosterInfo(selected, i + offset)
      end
      if name then
        filled = filled + 1
        local rank = _G["ChannelMemberButton" .. i .. "RankTexture"]
        local text = _G["ChannelMemberButton" .. i .. "Name"]
        button:SetID(i + offset)
        text:SetText(name)
        if owner or moderator then
          rank:SetTexture("Interface\\GroupFrame\\" .. (owner and "UI-Group-LeaderIcon" or "UI-Group-AssistantIcon"))
          rank:Show()
        else
          rank:Hide()
        end
        local speaker = _G["ChannelMemberButton" .. i .. "SpeakerFrame"]
        if speaker then speaker:Hide() end
        button:Show()
      else
        button:Hide()
      end
    end
    ChannelRosterChannelName:SetText(selected and (GetChannelDisplayInfo(selected)) or "")
    ChannelRosterChannelCount:SetText(count > 0 and "(" .. count .. ")" or "")
    if filled > 0 then note:SetText("")
    elseif selected then note:SetText(T["No names from the server yet"])
    else note:SetText(T["Click a channel to see who is in it"]) end
    FauxScrollFrame_Update(ChannelRosterScrollFrame, count, shown, CHANNEL_ROSTER_HEIGHT or 15)
  end

  hooksecurefunc("ChannelRoster_Update", function(id)
    local name, header, active
    if id and id > 0 then
      name, header = GetChannelDisplayInfo(id)
      active = select(6, GetChannelDisplayInfo(id))
    end
    local now = name and not header and active and id or nil
    if now ~= selected then FauxScrollFrame_SetOffset(ChannelRosterScrollFrame, 0) end
    selected = now
    count = selected and selected == GetSelectedDisplayChannel() and GetNumChannelMembers(selected) or 0
    Fill()
  end)
  ChannelRosterScrollFrame:SetScript("OnVerticalScroll", function(self, offset)
    FauxScrollFrame_OnVerticalScroll(self, offset, CHANNEL_ROSTER_HEIGHT or 15, Fill)
  end)
  Fill()
end

pfUI:RegisterSkin("Friends", "wotlk", function()
  -- the window keeps the game's own frame with the round picture: the game puts its parts back with every tab, so taking them
  -- away never lasted, only the picture stayed away (1 Jan 2027)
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
  -- (the scroll bars stay the game's, like the frame round them)
  if ChannelRoster_Update and ChannelMemberButton1 and GetChannelRosterInfo then ChannelMembers() end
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
