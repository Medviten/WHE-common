--[[
    Fills in the auction house's buyout and starting price with a price the server's buyer bot (mod-ah-bot-plus with
    WHE's patch) pays on most of its looks, when an item is put in the Auctions tab's sell slot.

    The price comes from the server: an addon whisper to oneself, "WHE_AHPRICE" / "<itemID>", is answered with
    "<itemID>:<unitCopper>:<stackCapCopper>", the most per item and a cap on a whole stack (0 = none). The bot buys
    only below a price it picks at random each time it looks; this is the item's base value, which it beats about 60% of
    the time (vendor-sold items: the vendor's price, which it nearly always beats), so an auction at it sells, if not at once.

    The buyout follows the stack size until the buyout is edited by hand (switching per item/per stack counts as an
    edit; the stock UI converts the price itself). The starting bid is set to the buyout: when the bot's random price is under the buyout it bids the starting price, so a lower start would only sell lower. On a server without the patch the whisper comes back
    unanswered and nothing changes.

    GetAuctionSellItemInfo has no item ID, so it is read from a hidden tooltip of the sell slot (SetAuctionSellItem),
    which works however the item got there: dropped, clicked, or right-clicked in a bag (UseContainerItem, which
    bypasses ClickAuctionSellItemButton).
]]

local PREFIX = "WHE_AHPRICE";
local PRICE_TYPE_UNIT = 1;	-- Blizzard_AuctionUI's value; its own PRICE_TYPE_UNIT is a local we can't see

local scanTip;			-- hidden tooltip that reads the sell slot's item link
local itemID;			-- item asked for
local unitPrice, stackCap;	-- the server's answer for itemID
local suggested;		-- the buyout last filled in, in the field's own units

local function AuctionBuyerPrice_Apply(force)
	if ( not unitPrice or unitPrice <= 0 ) then
		return;
	end
	if ( not force and MoneyInputFrame_GetCopper(BuyoutPrice) ~= suggested ) then
		return;		-- edited by hand
	end
	local count = AuctionsStackSizeEntry:GetNumber();
	if ( not count or count < 1 ) then
		count = 1;
	end
	local stack = unitPrice * count;
	if ( stackCap > 0 and stack > stackCap ) then
		stack = stackCap;
	end
	local value = stack;
	if ( AuctionFrameAuctions.priceType == PRICE_TYPE_UNIT ) then
		value = floor(stack / count);
	end
	if ( value <= 0 ) then
		return;
	end
	suggested = value;
	MoneyInputFrame_SetCopper(BuyoutPrice, value);
	-- the bot bids the starting price when its random price is under the buyout, so a lower start only sells lower
	MoneyInputFrame_SetCopper(StartPrice, value);
	AuctionsFrameAuctions_ValidateAuction();
end

local function AuctionBuyerPrice_OnSellItem()
	itemID, unitPrice, stackCap, suggested = nil, nil, nil, nil;
	if ( not GetAuctionSellItemInfo() ) then
		return;
	end
	scanTip:SetOwner(UIParent, "ANCHOR_NONE");
	scanTip:SetAuctionSellItem();
	local _, link = scanTip:GetItem();
	scanTip:Hide();
	itemID = link and tonumber(strmatch(link, "item:(%d+)"));
	if ( not itemID ) then
		return;
	end
	SendAddonMessage(PREFIX, tostring(itemID), "WHISPER", UnitName("player"));
end

local function AuctionBuyerPrice_Install()
	scanTip = CreateFrame("GameTooltip", "AuctionBuyerPriceScanTip", UIParent, "GameTooltipTemplate");
	AuctionsItemButton:HookScript("OnEvent", function(self, event)
		if ( event == "NEW_AUCTION_UPDATE" ) then
			AuctionBuyerPrice_OnSellItem();
		end
	end);
	AuctionsStackSizeEntry:HookScript("OnTextChanged", function()
		AuctionBuyerPrice_Apply(false);
	end);
end

local frame = CreateFrame("Frame");
frame:RegisterEvent("ADDON_LOADED");
frame:RegisterEvent("CHAT_MSG_ADDON");
frame:SetScript("OnEvent", function(self, event, arg1, arg2, arg3, arg4)
	if ( event == "ADDON_LOADED" ) then
		if ( arg1 == "Blizzard_AuctionUI" ) then
			AuctionBuyerPrice_Install();
			self:UnregisterEvent("ADDON_LOADED");
		end
	elseif ( arg1 == PREFIX and arg3 == "WHISPER" and arg4 == UnitName("player") ) then
		local id, unit, cap = strmatch(arg2, "^(%d+):(%d+):(%d+)$");
		if ( id and tonumber(id) == itemID ) then
			unitPrice, stackCap = tonumber(unit), tonumber(cap);
			AuctionBuyerPrice_Apply(true);
		end
	end
end);
