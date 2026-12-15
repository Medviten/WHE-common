-- WHE F-150: the world map's dig sites (ArchaeologyDigSites.xml). Cataclysm redrew the outlines every frame and showed
-- the sites as map landmarks; here they are redrawn when the map or the sites change, with a marker button each.

ARCHAEOLOGY_DIG_SITE_FINDS = ARCHAEOLOGY_DIG_SITE_FINDS or "Finds: %d/3";
local MARKER = "Interface\\Archeology\\Arch-Icon-Marker";

function ArchaeologyDigSites_OnLoad(self)
	if ( not ArchaeologyMapUpdateAll or not self.DrawBlob ) then	-- a client without the archaeology API
		self:Hide();
		return;
	end
	self:SetFillAlpha(128);
	self:SetFillTexture("Interface\\WorldMap\\UI-ArchaeologyBlob-Inside");
	self:SetBorderTexture("Interface\\WorldMap\\UI-ArchaeologyBlob-Outside");
	self:EnableSmoothing(true);
	self:SetBorderScalar(0.5);
	self:SetFrameLevel(WorldMapDetailFrame:GetFrameLevel() + 1);
	RegisterCVar("digSites", "1");
	self:RegisterEvent("PLAYER_ENTERING_WORLD");
	self:RegisterEvent("SKILL_LINES_CHANGED");
	self:RegisterEvent("WORLD_MAP_UPDATE");
	self:RegisterEvent("ARTIFACT_DIG_SITE_UPDATED");
	self.markers = {};
end

function ArchaeologyDigSites_OnEvent(self, event)
	if ( event == "PLAYER_ENTERING_WORLD" or event == "SKILL_LINES_CHANGED" ) then
		local _, _, rank = GetArchaeologyInfo();
		if ( GetNumArchaeologyRaces() > 0 and rank and rank > 0 ) then
			local show = GetCVarBool("digSites");
			WorldMapShowDigSites:Show();
			WorldMapShowDigSites:SetChecked(show);
			if ( show ) then
				self:Show();
			else
				self:Hide();
			end
		else
			WorldMapShowDigSites:Hide();
			self:Hide();
		end
	end
	if ( self:IsShown() ) then
		ArchaeologyDigSites_Update(self);
	end
end

function ArchaeologyDigSites_Update(self)
	self:DrawNone();
	local count = ArchaeologyMapUpdateAll();
	local width, height = WorldMapButton:GetWidth(), WorldMapButton:GetHeight();
	for i = 1, count do
		self:DrawBlob(ArcheologyGetVisibleBlobID(i), true);
		local name, x, y, finds = ArchaeologyGetDigSiteInfo(i);
		local marker = self.markers[i];
		if ( not marker ) then
			marker = CreateFrame("Button", "WorldMapDigSite"..i, WorldMapButton);
			marker:SetSize(20, 20);
			marker:SetNormalTexture(MARKER);
			marker:SetHighlightTexture(MARKER, "ADD");
			marker:SetScript("OnEnter", ArchaeologyDigSiteMarker_OnEnter);
			marker:SetScript("OnLeave", ArchaeologyDigSiteMarker_OnLeave);
			self.markers[i] = marker;
		end
		marker.name, marker.finds = name, finds;
		marker:ClearAllPoints();
		marker:SetPoint("CENTER", WorldMapButton, "TOPLEFT", x * width, -y * height);
		marker:SetFrameLevel(WorldMapButton:GetFrameLevel() + 1);
		marker:Show();
	end
	for i = count + 1, #self.markers do
		self.markers[i]:Hide();
	end
end

function ArchaeologyDigSites_OnHide(self)
	self:DrawNone();
	for _, marker in ipairs(self.markers or {}) do
		marker:Hide();
	end
end

function ArchaeologyDigSiteMarker_OnEnter(self)
	WorldMapTooltip:SetOwner(self, "ANCHOR_RIGHT");
	WorldMapTooltip:SetText(self.name);
	WorldMapTooltip:AddLine(format(ARCHAEOLOGY_DIG_SITE_FINDS, self.finds), 1, 1, 1);
	WorldMapTooltip:Show();
end

function ArchaeologyDigSiteMarker_OnLeave(self)
	WorldMapTooltip:Hide();
end
