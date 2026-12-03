-- patch-Y2010: character creation as in 2010. Only the ten stock races get a button, in their stock places
-- (Alliance left, Horde right, five rows), whatever else the realm's DBCs offer. Loaded last by the GlueXML.toc
-- that tools/models/y2010_build.py writes into the patch, so it wraps WHE's CharacterCreate functions.

local STOCK_ROWS = {
	HUMAN = 1, DWARF = 2, NIGHTELF = 3, GNOME = 4, DRAENEI = 5,
	ORC = 1, SCOURGE = 2, TAUREN = 3, TROLL = 4, BLOODELF = 5,
};

local function StockRow(raceIndex, ...)
	local fileString = raceIndex and select(raceIndex * 3 - 1, ...);
	return fileString and STOCK_ROWS[strupper(fileString)];
end

local enumerateRaces = CharacterCreateEnumerateRaces;
function CharacterCreateEnumerateRaces(...)
	enumerateRaces(...);
	for i = 1, MAX_RACES do
		local button = _G["CharacterCreateRaceButton"..i];
		local row = StockRow(button.raceIndex, ...);
		if ( row ) then
			local _, faction = GetFactionForRace(button.raceIndex);
			button:SetScale(1);
			button:ClearAllPoints();
			button:SetPoint("TOP", button:GetParent(), "TOP", faction == "Horde" and 50 or -50, -61 - (row - 1) * (button:GetHeight() + 21));
		else
			button:Hide();
			button.raceIndex = nil;
		end
	end
end

-- Opening the screen picks a random race, which may be one without a button: switch to a stock one.
local onShow = CharacterCreate_OnShow;
function CharacterCreate_OnShow()
	onShow();
	if ( PAID_SERVICE_TYPE or StockRow(GetSelectedRace(), GetAvailableRaces()) ) then
		return;
	end
	for i = 1, MAX_RACES do
		local button = _G["CharacterCreateRaceButton"..i];
		if ( button.raceIndex and button.enable ) then
			button:SetChecked(1);
			CharacterRace_OnClick(button, button.raceIndex);
			return;
		end
	end
end
