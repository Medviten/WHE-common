--[[
    Adds a "Disable Fog" checkbox to Video Options > Effects, for the custom client's disableFog CVar (distance fog
    pushed past the horizon; underwater fog stays). It takes the place of wxl-maxzoom's fog toggle.

    The checkbox is an ordinary control of the panel: it shows the CVar when the panel opens and writes it on Okay or
    Apply, and Cancel puts it back. It isn't part of the quality presets (GraphicsQualityLevels), so ticking it doesn't
    switch the preset to Custom. It sits right of the shader box at the bottom of the panel, level with its first row.

    A stock client has no disableFog CVar; there the checkbox isn't made.
]]

DISABLE_FOG = "Disable Fog";
OPTION_TOOLTIP_DISABLE_FOG = "Pushes the distance fog past the horizon, so far terrain stays clear. Underwater fog isn't affected.";

if ( pcall(GetCVarDefault, "disableFog") ) then
	EffectsPanelOptions.disableFog = { text = "DISABLE_FOG" };

	local check = CreateFrame("CheckButton", "VideoOptionsEffectsPanelDisableFog", VideoOptionsEffectsPanel, "VideoOptionsSmallCheckButtonTemplate");
	check:SetPoint("TOPLEFT", VideoOptionsEffectsPanelShaders, "TOPRIGHT", 12, -8);
	check.type = CONTROLTYPE_CHECKBOX;
	check.cvar = "disableFog";
	BlizzardOptionsPanel_RegisterControl(check, VideoOptionsEffectsPanel);
end
