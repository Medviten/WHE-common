--[[
    Interface > AddOns > WHE: switches for the server's per-character options, which are chat commands:
        .friendlyalliance, .friendlyhorde on|off|status  Faction Free (friendly or at war with the whole team)
        .profxp on|off|status        mod-profession-experience (experience from crafting and gathering)
        .trashtocash on|off|status   mod-junk-to-gold (gray items sold when looted)
        .dungeonrespawn on|off|status DungeonRespawn (respawn at the dungeon entrance, not the graveyard)
        .honorguard on|off|status    mod-gain-honor-guard (honor from enemy guards and elites)
        .dungeonscale on|off|status  mod-dungeon-scale (dungeons scaled to the number of players)
        .aoeloot on|off|status       mod-aoe-loot (one loot window for all nearby corpses)
        .lootmail on|off|status      mod-aoe-loot (loot that doesn't fit in the bags is mailed)
        .championing on|off|status   mod-tabard-championing (faction tabards give reputation in dungeons)

    The commands go out as a whisper to yourself: an unknown dot command from a player account is passed on as
    ordinary chat, so on a realm without these modules a /say would be heard by everyone nearby.
    The checkboxes follow the server's replies, which are hidden when this add-on asked.

    "Camouflage custom races" is the exception: it sets the WHE client's raceCamouflage CVar, and the server is not told.
--]]

local OPTIONS = {
    {
        key = "friendlyalliance",
        label = "Friendly with the Alliance",
        tooltip = "Your reputation with the Alliance's factions starts from its usual level. Off: it starts from Hated and you are at war with all of them, so you and their guards and citizens can attack each other. Reputation you have earned is kept either way. Can't be changed in combat.",
        replies = {
            { "^Friendly with the Alliance: on", true },
            { "^Friendly with the Alliance: off", false },
            { "^Friendly with the Alliance: not available", "locked" },
            { "Command 'friendlyalliance[^']*' does not exist", "locked" },
        },
    },
    {
        key = "friendlyhorde",
        label = "Friendly with the Horde",
        tooltip = "Your reputation with the Horde's factions starts from its usual level. Off: it starts from Hated and you are at war with all of them, so you and their guards and citizens can attack each other. Reputation you have earned is kept either way. Can't be changed in combat.",
        replies = {
            { "^Friendly with the Horde: on", true },
            { "^Friendly with the Horde: off", false },
            { "^Friendly with the Horde: not available", "locked" },
            { "Command 'friendlyhorde[^']*' does not exist", "locked" },
        },
    },
    {
        key = "profxp",
        label = "Gain experience from professions",
        tooltip = "Crafting and gathering give character experience. Off: only quests and kills do.",
        -- reply text -> state (true = on, false = off, "locked" = the server doesn't allow opting out)
        replies = {
            { "^Profession XP is currently enabled", true },
            { "^Profession XP is currently disabled", false },
            { "^You will now gain character experience from professions", true },
            { "^You will no longer gain character experience from professions", false },
            { "^Profession XP opt%-out is disabled on this server", "locked" },
        },
    },
    {
        key = "trashtocash",
        label = "Sell gray items when looted (Trash to Cash)",
        tooltip = "Gray items are sold the moment you loot them. Off: they go into your bags as usual.",
        replies = {
            { "^Trash to Cash is currently |cff00ff00ON", true },
            { "^Trash to Cash is currently |cffff0000OFF", false },
            { "^Trash to Cash: |cff00ff00ON", true },
            { "^Trash to Cash: |cffff0000OFF", false },
        },
    },
    {
        key = "dungeonrespawn",
        label = "Respawn at the dungeon entrance",
        tooltip = "Releasing your spirit in a dungeon or raid brings you back alive at its entrance. Off: you run back from the graveyard.",
        replies = {
            { "^Dungeon respawn is currently enabled", true },
            { "^Dungeon respawn is currently disabled", false },
            { "^Dungeon respawn enabled", true },
            { "^Dungeon respawn disabled", false },
        },
    },
    {
        key = "honorguard",
        label = "Gain honor from guards and elites",
        tooltip = "Killing guards and elite creatures gives honor and honorable kills, as the realm allows. Off: only players do.",
        replies = {
            { "^Honor from guard and elite kills is on", true },
            { "^Honor from guard and elite kills is off", false },
        },
    },
    {
        key = "dungeonscale",
        label = "Scale dungeons to group size",
        tooltip = "Enemies in dungeons and raids, and their rewards, are scaled to the number of players inside, bots included. The group leader's setting decides, for dungeons entered from now on. Off: dungeons are unchanged.",
        replies = {
            { "^Dungeon scaling is on", true },
            { "^Dungeon scaling is off", false },
            { "^Dungeon scaling is not available", "locked" },
            { "Command 'dungeonscale[^']*' does not exist", "locked" }, -- a realm without the module
        },
    },
    {
        key = "aoeloot",
        label = "Loot all nearby corpses at once (AoE loot)",
        tooltip = "Opening one corpse shows the loot of every nearby corpse you can loot. Off: one corpse at a time.",
        replies = {
            { "^AOE Loot is on for your character", true },
            { "^AOE Loot is off for your character", false },
            { "^AOE Loot is already enabled", true },
            { "^AOE Loot enabled", true },
            { "^AOE Loot is already disabled", false },
            { "^AOE Loot disabled", false },
            { "^AOE Loot is not available", "locked" },
            { "Command 'aoeloot[^']*' does not exist", "locked" },
        },
    },
    {
        key = "lootmail",
        label = "Mail loot that doesn't fit in your bags",
        tooltip = "Looting with full bags mails the item to you instead, from corpses, chests, herbs, ore and fishing. Unique and quest items with a carry limit are never mailed. Off: the loot stays where it is.",
        replies = {
            { "^Loot mail is on", true },
            { "^Loot mail is off", false },
            { "^Loot mail is not available", "locked" },
            { "Command 'lootmail[^']*' does not exist", "locked" },
        },
    },
    {
        key = "championing",
        label = "Championing: faction tabards give reputation in dungeons and raids",
        tooltip = "As in Cataclysm: wearing a faction's tabard, kills in dungeons and raids that aren't grey to you give that faction reputation (10 per kill and 150 per boss, 15 and 250 in heroics and raids). Off: tabards are only for show, as in WotLK.",
        replies = {
            { "^Tabard championing is on", true },
            { "^Tabard championing is off", false },
            { "^Tabard championing is not available", "locked" },
            { "Command 'championing[^']*' does not exist", "locked" },
        },
    },
};

local pending = {}; -- key -> replies still expected from our own commands

local function SendCommand(option, argument)
    pending[option.key] = (pending[option.key] or 0) + 1;
    SendChatMessage("." .. option.key .. " " .. argument, "WHISPER", nil, UnitName("player"));
end

local panel = CreateFrame("Frame", "WHEOptionsPanel", UIParent);
panel.name = "WHE";

local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge");
title:SetPoint("TOPLEFT", 16, -16);
title:SetText("WHE");

local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");
subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8);
subtitle:SetPoint("RIGHT", panel, "RIGHT", -32, 0);
subtitle:SetJustifyH("LEFT");
subtitle:SetText("Server options for this character. Greyed out until the server answers; a realm without them never does. The last one is this client's own.");

local anchor = subtitle;
for _, option in ipairs(OPTIONS) do
    local box = CreateFrame("CheckButton", "WHEOptionsCheck_" .. option.key, panel, "InterfaceOptionsCheckButtonTemplate");
    box:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4);
    _G[box:GetName() .. "Text"]:SetText(option.label);
    box.tooltipText = option.tooltip;
    box:Disable();
    box:SetScript("OnClick", function(self)
        SendCommand(option, self:GetChecked() and "on" or "off");
    end);
    option.box = box;
    anchor = box;
end

local camouflage = CreateFrame("CheckButton", "WHEOptionsCheck_camouflage", panel, "InterfaceOptionsCheckButtonTemplate");
camouflage:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4);
WHEOptionsCheck_camouflageText:SetText("Camouflage custom races as stock ones");
camouflage.tooltipText = "For pretending it's 2010: characters of WHE's custom races, yours included, look like one of the ten stock races, and are named so in tooltips. Goblins are Orcs, Worgen Humans, Dark Iron Dwarves Dwarves and so on. Only you see it. Saved for all your characters.";
camouflage:SetScript("OnClick", function(self)
    SetCVar("raceCamouflage", self:GetChecked() and "1" or "0");
end);
camouflage:SetScript("OnShow", function(self)
    local known, value = pcall(GetCVar, "raceCamouflage"); -- an error or nil on a client without it
    if ( known and value ) then
        self:SetChecked(value == "1");
    else
        self:Disable();
    end
end);

InterfaceOptions_AddCategory(panel);

local function SetState(option, state)
    if ( state == "locked" ) then
        option.box:Disable();
        option.box.tooltipText = option.tooltip .. "\nThis server doesn't let you change it.";
        return;
    end
    option.box:Enable();
    option.box:SetChecked(state);
end

-- The filter runs once per chat frame for the same message: count a reply once, on the next frame forget it.
local resetter = CreateFrame("Frame"); -- not the panel, which is hidden while the options are closed
resetter:SetScript("OnUpdate", function(self)
    for _, option in ipairs(OPTIONS) do option.counted = nil; end
    self:Hide();
end);
resetter:Hide();

-- Every matching reply updates the checkbox, so typing the commands by hand keeps it right; only ours are hidden.
ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", function(_, _, message)
    for _, option in ipairs(OPTIONS) do
        for _, reply in ipairs(option.replies) do
            if ( message:find(reply[1]) ) then
                if ( option.counted ) then
                    return true;
                end
                SetState(option, reply[2]);
                if ( (pending[option.key] or 0) > 0 ) then
                    pending[option.key] = pending[option.key] - 1;
                    option.counted = true;
                    resetter:Show();
                    return true;
                end
                return false;
            end
        end
    end
    return false;
end);

panel:RegisterEvent("PLAYER_ENTERING_WORLD");
panel:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_ENTERING_WORLD");
    for _, option in ipairs(OPTIONS) do
        SendCommand(option, "status");
    end
end);
