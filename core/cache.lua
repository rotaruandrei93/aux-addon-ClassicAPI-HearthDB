module 'aux.util.info'

local T = require 'T'
local aux = require 'aux'
local persistence = require 'aux.util.persistence'

local MIN_ITEM_ID = 1
local MAX_ITEM_ID = 99999
local WDB_SCAN_ID_BUDGET = 500

local items_schema = {'tuple', '#', {name='string'}, {quality='number'}, {level='number'}, {class='string'}, {subclass='string'}, {slot='string'}, {max_stack='number'}, {texture='string'}}
local merchant_buy_schema = {'tuple', '#', {unit_price='number'}, {limited='boolean'}}

local merchant_update_frame

function aux.handle.LOAD()
	scan_wdb()
	merchant_update_frame = CreateFrame('Frame', nil, MerchantFrame)

	aux.event_listener('MERCHANT_SHOW', on_merchant_show)
	aux.event_listener('MERCHANT_CLOSED', on_merchant_closed)
	aux.event_listener('MERCHANT_UPDATE', on_merchant_update)
	aux.event_listener('BAG_UPDATE', on_bag_update)

	aux.event_listener('NEW_AUCTION_UPDATE', function()
		local data = auction_sell_item()
		if data then
			local item_id = item_id(data.name)
			if item_id then
				aux.account_data.merchant_sell[item_id] = data.vendor_price / (max_item_charges(item_id) or data.count)
			end
		end
	end)
end

do
	local characters = {}
	function M.is_player(name)
		return not not characters[name]
	end
	function aux.handle.LOAD()
		characters = aux.realm_data.characters
		for k, v in characters do
			if GetTime() > v + 60 * 60 * 24 * 30 then
				characters[k] = nil
			end
		end
		characters[UnitName'player'] = GetTime()
	end
end

do
	local sell_scan_queued, incomplete_buy_data
	function on_merchant_show()
		merchant_sell_scan()
		incomplete_buy_data = not merchant_buy_scan()
	end
	function on_merchant_closed()
		sell_scan_queued = nil
		incomplete_buy_data = false
		merchant_update_frame:SetScript('OnUpdate', nil)
	end
	function on_merchant_update()
		if incomplete_buy_data then
			incomplete_buy_data = not merchant_buy_scan()
		end
	end
	function on_bag_update()
		if MerchantFrame:IsVisible() then
			sell_scan_queued = true
			if not merchant_update_frame:GetScript('OnUpdate') then
				merchant_update_frame:SetScript('OnUpdate', merchant_on_update)
			end
		end
	end
	function merchant_on_update()
		if sell_scan_queued then
			sell_scan_queued = nil
			merchant_sell_scan()
		end
		merchant_update_frame:SetScript('OnUpdate', nil)
	end
end

function merchant_loaded()
	for i = 1, GetMerchantNumItems() do
		if not GetMerchantItemLink(i) then
			return false
		end
	end
	return true
end

function M.merchant_info(item_id)
	local buy_info
	if aux.account_data.merchant_buy[item_id] then
		buy_info = persistence.read(merchant_buy_schema, aux.account_data.merchant_buy[item_id])
	end
	return aux.account_data.merchant_sell[item_id], buy_info and buy_info.unit_price, buy_info and buy_info.limited
end

-- What a vendor pays for one item (one charge for items with charges), nil if unknown.
-- Sources: ClassicAPI, what aux has seen itself, then the price lists of ShaguTweaks and pfUI.
function M.vendor_value(item_id)
	if not item_id then return end
	local max_charges, api = max_item_charges(item_id), C_Item
	-- ClassicAPI returns a per-item value and can request data on a cache miss.
	if not max_charges and api and type(api.IsItemDataCachedByID) == 'function' and type(api.GetItemSellPriceByID) == 'function' then
		local ok, cached = pcall(api.IsItemDataCachedByID, item_id)
		if ok and cached then
			local good, price = pcall(api.GetItemSellPriceByID, item_id)
			if good and type(price) == 'number' and price >= 0 then return price end
		end
	end
	local price = merchant_info(item_id)
	if price then return price end
	local prices = ShaguTweaks and ShaguTweaks.SellValueDB
	price = type(prices) == 'table' and prices[item_id]
	if type(price) ~= 'number' then
		-- pfUI: 'sell,buy'. The Turtle WoW list only exists in pfUI's own environment, which falls back to the global one.
		prices = pfUI and type(pfUI.env) == 'table' and pfUI.env.pfSellData or pfSellData
		local entry = type(prices) == 'table' and prices[item_id]
		price = type(entry) == 'string' and tonumber(aux.select(3, strfind(entry, '^(%d+),')))
	end
	return price and price / (max_charges or 1) or nil
end

function M.item_info(item_id)
	local data_string = aux.account_data.items[item_id]
	if data_string then
		-- The parser already returns every item field. Transfer ownership
		-- of the decoded tuple instead of copying it into a second table.
		local result = T.static(persistence.read(items_schema, data_string))
		result.itemstring = 'item:' .. item_id .. ':0:0:0'
		return result
	end
end

function M.item_id(item_name)
	return aux.account_data.item_ids[strlower(item_name)]
end

function merchant_buy_scan()
	local incomplete_data
	for i = 1, GetMerchantNumItems() do
		local _, _, price, count, stock = GetMerchantItemInfo(i)
		local link = GetMerchantItemLink(i)
		if link then
			local item_id = parse_link(link)
			local new_unit_price, new_limited = price / count, stock >= 0
			if aux.account_data.merchant_buy[item_id] then
				local buy_info = persistence.read(merchant_buy_schema, aux.account_data.merchant_buy[item_id])

				local unit_price
				if buy_info.limited and not new_limited then
					unit_price = new_unit_price
				elseif new_limited and not buy_info.limited then
					unit_price = buy_info.unit_price
				else
					unit_price = min(buy_info.unit_price, new_unit_price)
				end

                aux.account_data.merchant_buy[item_id] = persistence.write(merchant_buy_schema, T.temp-T.map(
					'unit_price', unit_price,
					'limited', buy_info.limited and new_limited
				))
			else
				aux.account_data.merchant_buy[item_id] = persistence.write(merchant_buy_schema, T.temp-T.map(
					'unit_price', new_unit_price,
					'limited', new_limited
				))
			end
		else
			incomplete_data = true
		end
	end

	return not incomplete_data
end

function merchant_sell_scan()
	for slot in inventory() do
		T.temp(slot)
		local item_info = T.temp-container_item(unpack(slot))
		if item_info then
			aux.account_data.merchant_sell[item_info.item_id] = item_info.tooltip_money / item_info.aux_quantity
		end
	end
end

local found_item, finished, name_reader, retried

-- VARIABLES_LOADED can precede the client populating its item cache.
-- Retry a completely empty index once, after login, only with cache-only APIs.
function aux.handle.LOAD2()
	if found_item then return end
	if type(DP_GetCachedItemIds) ~= 'function' and
		not (C_Item and type(C_Item.IsItemDataCachedByID) == 'function') then return end
	aux.thread(aux.when, aux.later(8), function()
		if finished and not found_item and not retried then
			retried = true
			scan_wdb()
		end
	end)
end

local function before(a, b)
	local x, y = strlen(a), strlen(b)
	return x < y or (x == y and a < b)
end

function scan_wdb(cursor, cached_ids)
	if not cursor then
		found_item, finished = false, false
		name_reader = C_Item and C_Item.GetItemNameByID
		if type(name_reader) ~= 'function' then name_reader = nil end
	end
	if not cursor and type(DP_GetCachedItemIds) == 'function' then
		local ok, ids = pcall(DP_GetCachedItemIds, MIN_ITEM_ID, MAX_ITEM_ID)
		if ok and type(ids) == 'table' then
			local fallback = retried and C_Item and type(C_Item.IsItemDataCachedByID) == 'function'
			if table.getn(ids) > 0 or not fallback then cached_ids = ids end
		end
	end
	cursor = cursor or MIN_ITEM_ID
	local last = cached_ids and table.getn(cached_ids) or MAX_ITEM_ID

	local processed, scanned = 0, 0
	-- ClassicAPI's GetItemInfo warms missing items. This scan only indexes
	-- existing WDB entries; explicit population remains in populate_wdb.
	local is_cached = C_Item and C_Item.IsItemDataCachedByID
	if type(is_cached) ~= 'function' then is_cached = nil end
	while processed <= 100 and scanned < WDB_SCAN_ID_BUDGET and cursor <= last do
		local item_id = cached_ids and cached_ids[cursor] or cursor
		local itemstring
		local name, _, quality, level, class, subclass, max_stack, slot, texture
		local loaded = cached_ids or (is_cached and is_cached(item_id))
		if (loaded and loaded ~= 0) or not is_cached then
			-- NameByID can request uncached data. Only call it for confirmed
			-- hits and keep the full lookup for new, missing or renamed items.
			local known = aux.account_data.items[item_id]
			local indexed
			if loaded and known and name_reader then
				local ok, base = pcall(name_reader, item_id)
				if not ok then name_reader = nil
				elseif type(base) == 'string' then
					indexed = aux.account_data.item_ids[strlower(base)] == item_id
				end
			end
			if not indexed then
				itemstring = 'item:' .. item_id
				name, _, quality, level, class, subclass, max_stack, slot, texture = GetItemInfo(itemstring)
			end
			if indexed or name then found_item = true end
		end
		if name then
			local lower_name = strlower(name)
			if not aux.account_data.item_ids[lower_name] then
				aux.account_data.item_ids[lower_name] = item_id
				aux.account_data.items[item_id] = persistence.write(items_schema, T.temp-T.map(
					'name', name,
					'quality', quality,
					'level', level,
					'class', class,
					'subclass', subclass,
					'slot', slot,
					'max_stack', max_stack,
					'texture', texture
				))
				local tooltip = tooltip('link', itemstring)
				if auctionable(tooltip, quality) then
					tinsert(aux.account_data.auctionable_items, lower_name)
				end
				processed = processed + 1
			end
		end
		scanned = scanned + 1
		cursor = cursor + 1
	end

	if cursor <= last then
		if processed > 100 then
			-- Preserve the original half-second pause when many new cached items are discovered.
			aux.thread(aux.when, aux.later(.5), scan_wdb, cursor, cached_ids)
		else
			-- Yield at least one frame when the ID budget is reached, avoiding a single 1..99999 burst.
			aux.thread(aux.when, aux.later(0), scan_wdb, cursor, cached_ids)
		end
	else
		-- A previous session may have ended mid-index. Check order even
		-- when this login discovered no new auctionable items.
		local names = aux.account_data.auctionable_items
		for i = 2, table.getn(names) do
			if before(names[i], names[i-1]) then
				sort(names, before)
				break
			end
		end
		finished, name_reader = true, nil
	end
end

function M.populate_wdb(item_id)
	item_id = item_id or MIN_ITEM_ID
	if item_id > MAX_ITEM_ID then
		aux.print('Cache populated.')
		return
	end
	if not GetItemInfo('item:' .. item_id) then
		aux.print('Fetching item ' .. item_id .. '.')
		AuxTooltip:SetHyperlink('item:' .. item_id)
	end
	aux.thread(populate_wdb, item_id + 1)
end
