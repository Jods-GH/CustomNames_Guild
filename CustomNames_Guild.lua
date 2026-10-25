local lib = LibStub("CustomNames")

local function GetBattleTag(bnetIDAccount)
	if issecretvalue(bnetIDAccount) or not bnetIDAccount then return end
	local info = C_BattleNet.GetAccountInfoByID(bnetIDAccount)
	if not info then return end
	local tag = info.battleTag
	if tag == nil or issecretvalue(tag) then return end
	return tag
end

local function updateGuildRoster(self, ...)
	local frame = ...
	local name = frame.NameFrame.Name:GetText()
	if issecretvalue(name) then return end
	if name then
		local memberInfo = frame:GetMemberInfo()
		if memberInfo and memberInfo.clubType == Enum.ClubType.BattleNet then
			name = GetBattleTag(memberInfo.bnetAccountId)
			if not name then return end
		end
		local customName = lib.Get(name)
		if customName and customName ~= name then
			frame.NameFrame.Name:SetText(customName)
			frame.NameFrame.RankIcon:ClearAllPoints();
			frame.NameFrame.RankIcon:SetPoint("LEFT", frame.NameFrame.Name, "LEFT", frame.NameFrame.Name:GetStringWidth(),
				0);
		end
	end
end
ScrollUtil.AddInitializedFrameCallback(CommunitiesFrame.MemberList.ScrollBox, updateGuildRoster)

local function replaceDisplayName(link, display, name, customName)
	local s, e = display:find(name, 1, true)
	if s then
		return link .. display:sub(1, s - 1) .. customName .. display:sub(e + 1) .. "|h"
	end
end

local function convertName(link, name, display)
	local customName = lib.Get(name)
	if customName and customName ~= name then
		return replaceDisplayName(link, display, name, customName)
	end
end

local function convertBNName(link, name, bnetIDAccount, display)
	local btag = GetBattleTag(tonumber(bnetIDAccount))
	if not btag then return end
	local customName = lib.Get(btag)
	if customName and customName ~= btag then
		return replaceDisplayName(link, display, name, customName)
	end
end

local function updateCommunityChat(messageFrame)
	for _, line in ipairs(messageFrame.visibleLines) do
		local text = line:GetText()
		if not issecretvalue(text) and text then
			text = text:gsub("(|HplayerCommunity:([^:]+).-|h)(.-)|h", convertName)
			text = text:gsub("(|HBNplayerCommunity:([^:]+):([^:]+).-|h)(.-)|h", convertBNName)
			line:SetText(text)
		end
	end
end
CommunitiesFrame.Chat.MessageFrame:AddOnDisplayRefreshedCallback(updateCommunityChat)
