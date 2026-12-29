module 'aux.tabs.search'

local aux = require 'aux'
local info = require 'aux.util.info'
local scan = require 'aux.core.scan'
local money = require 'aux.util.money'

local tab = aux.tab 'Search'

StaticPopupDialogs.AUX_SEARCH_TABLE_FULL = {
    text = 'Table full!\nFurther results from this search will still be processed but no longer displayed in the table.',
    button1 = 'Ok',
    showAlert = 1,
    timeout = 0,
    hideOnEscape = 1,
}

RESULTS, SAVED, FILTER = aux.enum(3)

function aux.handle.LOAD()
	set_subtab(SAVED)
end

function M.set_grouped(enabled)
    aux.account_data.grouped_buying = enabled
    grouped_buying_button:SetText(enabled and 'Grouped: On' or 'Grouped: Off')
    current_search().table:Reset()
end

function tab.OPEN()
    frame:Show()
    vendor_search_checkbox:SetChecked(aux.account_data.vendor_search)
    vendor_search_input:SetText(aux.account_data.vendor_search_min)
    grouped_buying_button:SetText(aux.account_data.grouped_buying and 'Grouped: On' or 'Grouped: Off')
    update_search_listings()
    update_filter_display()
end

function tab.CLOSE()
    current_search().table:SetSelectedRecord()
    frame:Hide()
end

function tab.CLICK_LINK(item_info)
	set_filter(strlower(item_info.name) .. '/exact')
	execute(nil, false)
end

function tab.USE_ITEM(item_info)
	set_filter(strlower(info.item(item_info.item_id).name) .. '/exact')
	execute(nil, false)
end

-- The filter for auctions with a buyout below what a vendor pays, by at least min: an amount of money per
-- auction ('5s') or a percentage ('20%'). Also returns min tidied up. Returns nil if min is neither.
function M.vendor_filter(min)
	min = strlower(gsub(min or '', '%s', ''))
	local percent = tonumber(aux.select(3, strfind(min, '^(%d+)%%$')))
	if percent then
		if percent < 1 or percent > 99 then return end
		return 'vendor-percent/' .. 100 - percent, percent .. '%'
	end
	local amount = money.from_string(min)
	if not amount or amount < 1 then return end
	min = money.to_string(floor(amount), nil, true, nil, true)
	return 'vendor-profit/' .. min, min
end

function is_vendor_search(search)
	return search.filter_string == vendor_filter(aux.account_data.vendor_search_min)
end

function set_vendor_search_min(text)
	local filter, min = vendor_filter(text)
	if not filter then return end
	if min ~= aux.account_data.vendor_search_min then
		aux.account_data.vendor_search_min = min
		if aux.account_data.vendor_search and frame:IsVisible() then start_vendor_search() end
	end
	return true
end

function M.start_vendor_search()
	local filter = vendor_filter(aux.account_data.vendor_search_min)
	set_filter(filter)
	first_page_input:SetText('')
	last_page_input:SetText('')
	-- without Auto Buy / Auto Bid: this search starts by itself, so it must never spend gold
	execute(nil, false, true)
end

function set_vendor_search(enabled)
	aux.account_data.vendor_search = enabled
	if enabled then
		start_vendor_search()
	elseif current_search().active and is_vendor_search(current_search()) then
		scan.abort(search_scan_id)
	end
end

function set_subtab(tab)
	CloseDropDownMenus()
    search_results_button:UnlockHighlight()
    saved_searches_button:UnlockHighlight()
    new_filter_button:UnlockHighlight()
    frame.results:Hide()
    frame.saved:Hide()
    frame.filter:Hide()

    if tab == RESULTS then
        frame.results:Show()
        search_results_button:LockHighlight()
    elseif tab == SAVED then
        frame.saved:Show()
        saved_searches_button:LockHighlight()
    elseif tab == FILTER then
        frame.filter:Show()
        new_filter_button:LockHighlight()
    end
end

function M.set_filter(filter_string)
	search_box:SetFocus()
    search_box:SetText(filter_string)
end

function add_filter(filter_string)
    local old_filter_string = search_box:GetText()
    old_filter_string = aux.trim(old_filter_string)

    if old_filter_string ~= '' then
        old_filter_string = old_filter_string .. ';'
    end

    set_filter(old_filter_string .. filter_string)
end

function blizzard_page_index(str)
    if tonumber(str) then
        return max(0, tonumber(str) - 1)
    end
end

