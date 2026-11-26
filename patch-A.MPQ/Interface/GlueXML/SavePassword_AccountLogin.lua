-- "Remember Password" under "Remember Account Name" on the login screen. The client keeps the password encrypted for
-- the Windows user (GetSavedPassword/SetSavedPassword, wowdecomp-256-bit) and logs in with it at start when the account
-- name is saved too. Clients without those functions show no checkbox.
if ( not GetSavedPassword ) then
	return;
end

local check = CreateFrame("CheckButton", "AccountLoginSavePassword", AccountLoginSaveAccountName:GetParent());
check:SetWidth(20);
check:SetHeight(20);
check:SetPoint("TOPLEFT", AccountLoginSaveAccountName, "BOTTOMLEFT", 0, 2);
check:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up");
check:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down");
check:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD");
check:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check");
check:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled");

local label = check:CreateFontString("AccountLoginSavePasswordText", "ARTWORK", "GlueFontNormalSmall");
label:SetPoint("LEFT", check, "RIGHT", 0, 0);
label:SetText("Remember Password");
label:SetTextColor(1.0, 0.78, 0);
label:SetShadowColor(0, 0, 0);
label:SetShadowOffset(1, -1);

check:SetScript("OnClick", function(self)
	if ( self:GetChecked() ) then
		PlaySound("igMainMenuOptionCheckBoxOn");
	else
		PlaySound("igMainMenuOptionCheckBoxOff");
		SetSavedPassword("");
	end
end);

local AccountLogin_OnShow_Original = AccountLogin_OnShow;
function AccountLogin_OnShow(self)
	AccountLogin_OnShow_Original(self);

	local password = GetSavedPassword();
	check:SetChecked(password ~= "" and 1 or 0);

	if ( password ~= "" and AccountLoginAccountEdit:GetText() ~= "" ) then
		AccountLoginPasswordEdit:SetText(password);
		AccountLoginPasswordEdit:SetFocus();
	end
end

-- Saved only with the account name, as the client logs in with both
local AccountLogin_Login_Original = AccountLogin_Login;
function AccountLogin_Login()
	if ( check:GetChecked() and AccountLoginSaveAccountName:GetChecked() ) then
		SetSavedPassword(AccountLoginPasswordEdit:GetText());
	else
		SetSavedPassword("");
	end

	AccountLogin_Login_Original();
end
