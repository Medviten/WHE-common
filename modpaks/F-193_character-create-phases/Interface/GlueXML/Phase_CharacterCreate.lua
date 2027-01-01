--[[
    The world phase a new character starts in (F-193): a "< Cataclysm >" row at the top of Character Creation.

    Realms with F-193 in their manifest get this file; the others keep the empty one in the shared patch-A. A phase is
    offered when the realm's Map.dbc has its terrain swap maps and this client has their files. The server gives the
    character the phase's aura and its mirror (world table character_create_phase, same ids).

    Client functions used: SetCreatePhase(id), IsMapInstalled(mapID). An older client has neither and shows no row.
--]]

-- A new phase: a line here and a row in character_create_phase
CHARACTER_CREATE_PHASES = {
    { id = 0, name = "Wrath of the Lich King", text = "The normal world." },
    -- scenes: race file string (upper case) to the phase's own scene, UI_<scene> (patch-TurtleWorld's UI_TurtleGoblin)
    { id = 1, name = "Turtle WoW", maps = { 3161, 3162 }, text = "The Eastern Kingdoms and Kalimdor as Turtle WoW made them.",
      scenes = { ["GOBLIN"] = "TurtleGoblin", ["HIGHELF"] = "HighElf" } },
    { id = 2, name = "Cataclysm", maps = { 3153, 3154 }, text = "The Eastern Kingdoms and Kalimdor as the Cataclysm left them.", ownScenes = true },
    { id = 3, name = "WoW Forever", maps = { 3173, 3174 }, text = "The Eastern Kingdoms and Kalimdor as WoW Forever has them." },
};

local MIRROR_TEXT = "You also get the mirror that turns this phase on and off.\nCharacters who start in Acherus, Kezan or Gilneas begin in the\nnormal world: use the mirror once you have left.";

if ( SetCreatePhase and IsMapInstalled ) then
    local offered = { CHARACTER_CREATE_PHASES[1] };
    local selected = 1;

    local row = CreateFrame("Frame", "CharacterCreatePhaseRow", CharacterCreateFrame, "CharacterCustomizationFrameTemplate");
    row:ClearAllPoints();
    row:SetPoint("TOP", CharacterCreateFrame, "TOP", 0, -12);
    row:EnableMouse(true);
    row:Hide();

    -- Gnomes and Trolls got their own scenes (F-141) in Cataclysm: the Dwarf and Orc scenes everywhere else, and on
    -- character select, which does not know a character's phase
    local SHARED_SCENES = { ["GNOME"] = "Dwarf", ["TROLL"] = "Orc" };
    local originalGetCreateBackgroundModel = GetCreateBackgroundModel;
    function GetCreateBackgroundModel()
        local name, race = originalGetCreateBackgroundModel();
        if ( not offered[selected].ownScenes ) then
            name = SHARED_SCENES[strupper(name)] or name;
        end
        return name, race;
    end

    local originalGetSelectBackgroundModel = GetSelectBackgroundModel;
    function GetSelectBackgroundModel(id)
        local name, race, faction = originalGetSelectBackgroundModel(id);
        return name and SHARED_SCENES[strupper(name)] or name, race, faction;
    end

    local function ShowTooltip()
        local phase = offered[selected];
        GlueTooltip_SetOwner(row, CharacterCreateTooltip, -3, -5);
        GlueTooltip_SetText(phase.id == 0 and phase.text or phase.text.."\n"..MIRROR_TEXT, CharacterCreateTooltip);
        -- The row is at the top of the screen, so below it. Still by BOTTOMLEFT: the race and class buttons share this
        -- tooltip and set only that point, so any other one would stay and stretch theirs
        GlueTooltip_SetOwner(row, CharacterCreateTooltip, (row:GetWidth() - CharacterCreateTooltip:GetWidth()) / 2,
            -4 - CharacterCreateTooltip:GetHeight(), "BOTTOMLEFT", "BOTTOMLEFT");
    end

    local function Select(index)
        selected = index;
        CreatePhaseScenes = offered[index].scenes;   -- read by SetBackgroundModel (GlueParent.lua)
        SetCreatePhase(offered[index].id);
        CharacterCreatePhaseRowText:SetText(offered[index].name);
    end

    local function Step(delta)
        PlaySound("gsCharacterCreationLook");
        Select((selected - 1 + delta) % #offered + 1);
        local scene, race = GetCreateBackgroundModel();
        SetBackgroundModel(CharacterCreate, scene, race);
        if ( CharacterCreateTooltip:IsShown() ) then
            ShowTooltip();
        end
    end

    CharacterCreatePhaseRowLeftButton:SetScript("OnClick", function() Step(-1); end);
    CharacterCreatePhaseRowRightButton:SetScript("OnClick", function() Step(1); end);
    row:SetScript("OnEnter", ShowTooltip);
    row:SetScript("OnLeave", function() CharacterCreateTooltip:Hide(); end);

    -- Every visit starts at the normal world. Before the original, which already picks a race and its scene
    local originalOnShow = CharacterCreate_OnShow;
    function CharacterCreate_OnShow()
        offered = {};
        for _, phase in ipairs(CHARACTER_CREATE_PHASES) do
            local installed = true;
            for _, map in ipairs(phase.maps or {}) do
                installed = installed and IsMapInstalled(map);
            end
            if ( installed ) then
                table.insert(offered, phase);
            end
        end
        Select(1);

        -- Race and faction changes and customizing keep the character's phase
        if ( #offered > 1 and not PAID_SERVICE_TYPE ) then
            row:Show();
        else
            row:Hide();
        end
        originalOnShow();
    end
end
