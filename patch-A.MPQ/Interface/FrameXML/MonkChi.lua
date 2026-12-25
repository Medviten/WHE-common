--[[
    WHE F-004: the Monk's Chi as four orbs under the player frame. The server keeps Chi in the player's unused Happiness
    slot (power 4); the stock UI only shows the main power and, under it, mana (the alternate bar), so nothing else
    shows it. Lit orbs are the share of the maximum, whatever display divisor the client applies to slot 4.
]]

local CHI_POWER, CHI_ORBS = 4, 4

local frame = CreateFrame("Frame", "MonkChiFrame", PlayerFrame)
frame:SetSize(CHI_ORBS * 14, 16)
frame:SetPoint("TOPLEFT", PlayerFrame, "BOTTOMLEFT", 122, 22)
frame:Hide()

frame.orbs = {}
for i = 1, CHI_ORBS do
    local back = frame:CreateTexture(nil, "BACKGROUND")
    back:SetTexture("Interface\\ComboFrame\\ComboPoint")
    back:SetTexCoord(0, 0.375, 0, 1)
    back:SetSize(12, 16)
    back:SetPoint("LEFT", frame, "LEFT", (i - 1) * 14, 0)
    local lit = frame:CreateTexture(nil, "ARTWORK")
    lit:SetTexture("Interface\\ComboFrame\\ComboPoint")
    lit:SetTexCoord(0.375, 0.5625, 0, 1)
    lit:SetSize(8, 16)
    lit:SetPoint("LEFT", back, "LEFT", 2, 0)
    lit:SetVertexColor(0.5, 1, 0.8)
    frame.orbs[i] = lit
end

local function MonkChi_Update()
    local max = UnitPowerMax("player", CHI_POWER)
    local lit = max > 0 and floor(UnitPower("player", CHI_POWER) * CHI_ORBS / max + 0.5) or 0
    for i = 1, CHI_ORBS do
        if ( i <= lit ) then
            frame.orbs[i]:Show()
        else
            frame.orbs[i]:Hide()
        end
    end
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(self, event, unit)
    if ( event == "PLAYER_ENTERING_WORLD" ) then
        if ( select(2, UnitClass("player")) ~= "MONK" ) then
            return
        end
        self:RegisterEvent("UNIT_HAPPINESS")
        self:RegisterEvent("UNIT_MAXHAPPINESS")
        self:Show()
    elseif ( unit ~= "player" ) then
        return
    end
    MonkChi_Update()
end)
