--[[
    Adds a "View Distance" number field to Video Options > Effects, under the Disable Fog checkbox, for setting the
    farclip CVar past the stock slider's 1277 yards. Typing a number and pressing Enter applies it at once; Okay or
    Apply also apply a number typed without Enter, and Escape puts the field back.

    When the number is above what the client would allow (the stock cap of ~791 yards on old-world maps, or the
    custom client's farClipLimit CVar when set), farClipLimit is raised to it first. The client holds farClipLimit
    to 10000, so the field does too (on Vulkan, past terrainDetailDistance only the horizon draws). The View Distance slider's range follows GetCVarMax, so after
    a raise it reaches the new limit, and slider and field show each other's value.

    A stock client has no farClipLimit CVar; there the field isn't made.
]]

FARCLIP_CUSTOM = "View Distance (yards)";
OPTION_TOOLTIP_FARCLIP_CUSTOM = "Type a view distance and press Enter. Up to 10000 yards; far distances cost frame rate and memory.";

local FARCLIP_MIN = 177;		-- GetCVarMin("farclip")
local FARCLIP_MAX = 10000;		-- the client's farClipLimit maximum (WorldParam_CVar.cpp)
local FARCLIP_STOCK_CAP = 791;	-- lowest stock cap (2375 / 3, old-world maps without farClipOverride)

if ( pcall(GetCVarDefault, "farClipLimit") ) then
	local panel = VideoOptionsEffectsPanel;
	local slider = VideoOptionsEffectsPanelViewDistance;

	local label = panel:CreateFontString("VideoOptionsEffectsPanelFarClipLabel", "ARTWORK", "GameFontNormalSmall");
	label:SetPoint("TOPLEFT", VideoOptionsEffectsPanelDisableFog or VideoOptionsEffectsPanelShaders, "BOTTOMLEFT", 4, -6);
	label:SetText(FARCLIP_CUSTOM);

	local box = CreateFrame("EditBox", "VideoOptionsEffectsPanelFarClip", panel, "InputBoxTemplate");
	box:SetSize(52, 20);
	box:SetPoint("LEFT", label, "RIGHT", 10, 0);
	box:SetAutoFocus(false);
	box:SetNumeric(true);
	box:SetMaxLetters(5);

	local function CurrentFarClip ()
		return floor((tonumber(GetCVar("farclip")) or FARCLIP_MIN) + 0.5);
	end

	local function ShowCurrent ()
		box:SetText(CurrentFarClip());
	end

	local function Apply (text)
		local value = tonumber(text or box:GetText());
		if ( not value ) then
			ShowCurrent();
			return;
		end
		value = max(FARCLIP_MIN, min(FARCLIP_MAX, floor(value)));

		local limit = tonumber(GetCVar("farClipLimit")) or 0;
		if ( value > FARCLIP_STOCK_CAP and value > limit ) then
			SetCVar("farClipLimit", value);
		end
		SetCVar("farclip", value);

		-- Widen the slider to the new limit and make its saved value the new one, so the panel's Okay (which writes
		-- the slider's value back to farclip) keeps it instead of undoing it.
		local maxValue = tonumber(GetCVarMax("farclip")) or 1277;
		slider:SetMinMaxValues(FARCLIP_MIN, maxValue);
		slider:SetValueStep((maxValue - FARCLIP_MIN) / 10);
		slider:SetDisplayValue(value);
		slider.value = value;
		slider.newValue = nil;

		box:SetText(value);
	end

	box:SetScript("OnEnterPressed", function (self)
		Apply();
		self:ClearFocus();
	end);
	box:SetScript("OnEscapePressed", function (self)
		ShowCurrent();
		self:ClearFocus();
	end);
	box:SetScript("OnEnter", function (self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
		GameTooltip:SetText(OPTION_TOOLTIP_FARCLIP_CUSTOM, nil, nil, nil, nil, 1);
	end);
	box:SetScript("OnLeave", GameTooltip_Hide);

	slider:HookScript("OnValueChanged", function (self, value)
		if ( not box:HasFocus() ) then
			box:SetText(floor(value + 0.5));
		end
	end);
	panel:HookScript("OnShow", ShowCurrent);

	local okay = panel.okay;
	panel.okay = function (self, ...)
		-- Read the field first: the stock Okay moves the slider, whose hook would overwrite it.
		local text = box:GetText();
		local pending = tonumber(text) and tonumber(text) ~= CurrentFarClip();
		okay(self, ...);
		if ( pending ) then
			Apply(text);
		end
		box:ClearFocus();
	end

	local cancel = panel.cancel;
	panel.cancel = function (self, ...)
		cancel(self, ...);
		box:ClearFocus();
		ShowCurrent();
	end

	-- Detail Distance (yards): the terrainDetailDistance CVar, how far full-detail terrain, buildings and doodads load
	-- on Vulkan; the horizon draws the rest of the view distance. Enter applies it; Okay applies a typed value too.
	if ( pcall(GetCVarDefault, "terrainDetailDistance") ) then
		local DETAIL_MIN, DETAIL_MAX = 300, 5000;	-- the client's range (WorldParam_CVar.cpp, World::DetailFarClip)

		local detailLabel = panel:CreateFontString("VideoOptionsEffectsPanelDetailDistanceLabel", "ARTWORK", "GameFontNormalSmall");
		detailLabel:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -12);
		detailLabel:SetText("Detail Distance (yards)");

		local detail = CreateFrame("EditBox", "VideoOptionsEffectsPanelDetailDistance", panel, "InputBoxTemplate");
		detail:SetSize(52, 20);
		detail:SetPoint("LEFT", detailLabel, "RIGHT", 10, 0);
		detail:SetAutoFocus(false);
		detail:SetNumeric(true);
		detail:SetMaxLetters(4);

		local function DetailCurrent ()
			detail:SetText(floor((tonumber(GetCVar("terrainDetailDistance")) or 2000) + 0.5));
		end

		local function DetailApply ()
			local value = tonumber(detail:GetText());
			-- Only on a change: each set rebuilds the terrain pools
			if ( value and value ~= tonumber(GetCVar("terrainDetailDistance")) ) then
				SetCVar("terrainDetailDistance", max(DETAIL_MIN, min(DETAIL_MAX, floor(value))));
			end
			DetailCurrent();
		end

		detail:SetScript("OnEnterPressed", function (self)
			DetailApply();
			self:ClearFocus();
		end);
		detail:SetScript("OnEscapePressed", function (self)
			DetailCurrent();
			self:ClearFocus();
		end);
		detail:SetScript("OnEnter", function (self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
			GameTooltip:SetText("Vulkan only: how far full-detail terrain, buildings and doodads load (300-5000 yards). Past it, only the low-detail horizon draws, out to the view distance. Lower is faster.", nil, nil, nil, nil, 1);
		end);
		detail:SetScript("OnLeave", GameTooltip_Hide);
		panel:HookScript("OnShow", DetailCurrent);

		local detailOkay = panel.okay;
		panel.okay = function (self, ...)
			detailOkay(self, ...);
			DetailApply();
			detail:ClearFocus();
		end
	end
end
