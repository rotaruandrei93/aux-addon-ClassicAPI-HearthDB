module 'aux.core.maintenance'

local aux = require 'aux'
local history = require 'aux.core.history'
local find, len, sub, fmt = string.find, string.len, string.sub, string.format
local DAY = 86400
-- Both true and false were saved before conversion began in the test build.
-- Restore interrupted conversions too, before any price history is read.
function aux.handle.LOAD()
    local a = aux.account_data
    if a.compact == nil then return end
    local icons = {'Interface\\Icons\\', 'Interface\\ICONS\\', 'Interface\\icons\\', 'INTERFACE\\ICONS\\'}
    for id, row in a.items do
        if type(row) == 'string' and find(row, '#~i', 1, true) then
            local _, _, pos, tag = find(row, '#()~i([1-4]):[^#]*$')
            if tag then a.items[id] = sub(row, 1, pos-1) .. icons[tonumber(tag)] .. sub(row, pos+4) end
        end
    end
    local rollover
    local function restore(days)
        return '@' .. (rollover - tonumber(days) * DAY)
    end
    for key, market in _G.aux.faction do
        if market.history then
            for id, row in market.history do
                if type(row) == 'string' and find(row, '@~', 1, true) then
                    local _, _, stamp = find(row, '^(%d+)#')
                    rollover = tonumber(stamp)
                    if rollover then market.history[id] = string.gsub(row, '@~(%d+)', restore) end
                end
            end
        end
    end
    a.compact = nil
end

local busy, preview, timer
local function clear_preview()
    preview = nil
    if timer then timer:SetScript('OnUpdate', nil) end
end
local function check_timeout()
    if not preview or GetTime() >= preview.until_time then clear_preview() end
end

-- A pending minimum belongs to the day ending at next_push. Without a
-- minimum, next_push can be advanced by merely reading an old tooltip.
local function newest(s, now)
    if type(s) ~= 'string' then return end
    local _, pos, rollover, minimum = find(s, '^(%d+)#(%d*)#')
    rollover = tonumber(rollover)
    if not rollover or rollover <= 0 or rollover > now + 2 * DAY then return end
    local latest
    if minimum ~= '' then
        if tonumber(minimum) <= 0 then return end
        latest = rollover
    end
    while pos < len(s) do
        local first, last, price, stamp = find(s, '(%d+)@(%d+)', pos + 1)
        if first ~= pos + 1 or tonumber(price) <= 0 then return end
        stamp = tonumber(stamp)
        if stamp <= 0 or stamp > now + 2 * DAY then return end
        if not latest or stamp > latest then latest = stamp end
        pos = last
        if pos < len(s) then
            if sub(s,pos+1,pos+1) ~= ';' or pos+1 == len(s) then return end
            pos = pos + 1
        end
    end
    return latest
end

-- The item cache has no last-use timestamps. Only prune duplicate metadata
-- whose name resolves to another stored ID and is still cached by the client.
local function redundant(a, id, raw)
    if type(id) ~= 'number' or type(raw) ~= 'string' then return false end
    local _, _, name = find(raw, '^([^#]+)#')
    local other = name and a.item_ids[string.lower(name)]
    if not other or other == id or type(a.items[other]) ~= 'string' then return false end
    if not C_Item or type(C_Item.IsItemDataCachedByID) ~= 'function' then return false end
    local _, _, other_name = find(a.items[other], '^([^#]+)#')
    if not other_name or string.lower(other_name) ~= string.lower(name) then return false end
    local ok, cached = pcall(C_Item.IsItemDataCachedByID, id)
    if not ok or not cached or cached == 0 then return false end
    local client_name, _, quality, level, class, subclass, stack, slot, texture = GetItemInfo('item:' .. id)
    return client_name == name and quality and level and class and subclass and stack and slot and texture
end

local function run(mode, days, plan)
    local a, market = aux.account_data, aux.faction_data
    local now = time()
    local cutoff = plan and plan.cutoff or now - days * DAY
    local ages = {0,0,0,0}
    local thresholds = {30,60,90,180}
    local unknown, prices, items, bytes = 0, 0, 0, 0
    local candidate = mode == 'preview' and {cutoff=cutoff,days=days,market=market,prices={},items={}}
    -- Prices come from HearthDB or SavedVariables, items always from SavedVariables.
    local function walk(t)
        local key = next(t)
        return function()
            if key == nil then return end
            -- Advance before removal so the next frame never resumes from a deleted key.
            local id = key
            key = next(t, id)
            return id, t[id]
        end
    end
    local next_record = plan and walk(plan.prices) or history.records()
    local checking_items = false
    busy = true
    local function finish()
        busy = nil
        if mode == 'stats' or candidate then
            aux.print(fmt('History older than 30d %d, 60d %d, 90d %d, 180d %d. Unknown %d.', ages[1], ages[2], ages[3], ages[4], unknown))
        end
        if mode == 'stats' then
            aux.print('Automatic expiration ' .. (market.expire_days and market.expire_days .. ' days' or 'off'))
            return
        end
        if mode ~= 'auto' or prices > 0 then
            aux.print(fmt('%s %d prices older than %dd, %d duplicate items, %.1f KiB text.',
                candidate and 'Preview' or 'Removed', prices, days, items, bytes / 1024))
        end
        if candidate and prices + items > 0 then
            candidate.until_time = GetTime() + 300
            preview = candidate
            timer = timer or CreateFrame('Frame')
            timer:SetScript('OnUpdate', check_timeout)
            aux.print('Use /aux db apply within 5 minutes to delete these records, or /aux db cancel.')
        end
    end
    local function batch()
        if mode == 'auto' and market.expire_days ~= days then busy = nil; return end
        for i = 1, 100 do
            local id, raw = next_record()
            if id == nil then
                if checking_items or mode == 'stats' or mode == 'auto' then return finish() end
                checking_items = true
                next_record = walk(plan and plan.items or a.items)
                id, raw = next_record()
                if id == nil then return finish() end
            end
            if checking_items then
                if a.items[id] == raw and redundant(a, id, raw) then
                    if candidate then candidate.items[id] = raw else a.items[id] = nil end
                    items, bytes = items + 1, bytes + len(raw)
                end
            elseif type(id) == 'string' and raw and history.raw(id) == raw then
                local stamp = newest(raw, now)
                if not stamp then
                    unknown = unknown + 1
                else
                    if candidate or mode == 'stats' then
                        for j = 1, 4 do
                            if now - stamp > thresholds[j] * DAY then ages[j] = ages[j] + 1 end
                        end
                    end
                    if stamp < cutoff and mode ~= 'stats' and (candidate or history.expire(id, raw)) then
                        if candidate then candidate.prices[id] = raw end
                        prices, bytes = prices + 1, bytes + len(id) + len(raw)
                    end
                end
            end
        end
        aux.wait(batch)
    end
    aux.thread(batch)
end

local function valid_days(value)
    local n = tonumber(value)
    if n and n >= 1 and n <= 3650 and n == math.floor(n) then return n end
end

local pending
local function confirm_purge()
    local expected = pending
    pending = nil
    if not expected then return end
    if busy or not history.purge(expected) then
        return aux.print('History changed or maintenance is running. Try again.')
    end
    clear_preview()
    aux.print('Price history deleted for ' .. aux.market_label .. '. New scans and LFT sharing can add prices again.')
end

local function request_purge(market)
    local count = history.count()
    if count == 0 then return aux.print('This market has no price history.') end
    StaticPopupDialogs.AUX_PURGE_HISTORY = StaticPopupDialogs.AUX_PURGE_HISTORY or {
        text = 'Delete all Aux price history for %s?\n\nIncludes today and all characters sharing this market on this account. This cannot be undone.',
        button1 = 'Delete history', button2 = CANCEL,
        OnAccept = confirm_purge,
        OnCancel = function() pending = nil end,
        timeout = 0, whileDead = 1, hideOnEscape = 1,
    }
    if StaticPopup_Visible and StaticPopup_Visible('AUX_PURGE_HISTORY') then return end
    pending = market.history
    StaticPopup_Show('AUX_PURGE_HISTORY', aux.market_label .. ' - ' .. count .. ' records')
end

function M.command(action, arg, extra)
    local market = aux.faction_data
    if not market then return aux.print('Wait for login to finish.') end
    if action == 'auto' and arg == 'off' and not extra then
        market.expire_days = nil
        return aux.print('Automatic expiration off.')
    end
    if busy then return aux.print('Wait for the current database operation to finish.') end
    if action ~= 'auto' and action ~= 'cancel' and not history.maintenance_ready() then
        return aux.print('Price history is still being copied to HearthDB. Try again in a minute.')
    end
    if action == 'purge' and not arg then return request_purge(market) end
    if not action then action = 'stats' end
    if action == 'stats' and not arg then return run('stats', 90) end
    if action == 'cancel' then clear_preview(); return aux.print('Preview cleared.') end
    if action == 'apply' and not arg then
        local plan = preview
        clear_preview()
        if not plan or plan.market ~= market or GetTime() >= plan.until_time then
            return aux.print('Run /aux db preview first.')
        end
        return run('apply', plan.days, plan)
    end
    local days = valid_days(arg or 90)
    if not extra and days and action == 'preview' then
        clear_preview()
        return run('preview', days)
    end
    if action == 'auto' and not arg then
        return aux.print('Automatic expiration ' .. (market.expire_days and market.expire_days .. ' days' or 'off') .. '. Use /aux db auto 90 to enable.')
    end
    if not extra and action == 'auto' and days then
        market.expire_days = days
        return aux.print(fmt('Starting next login, expire current market history older than %d days.', days))
    end
    aux.print('/aux db stats | preview [days] | apply | cancel | purge | auto [days/off] (1-3650 days)')
end

function aux.handle.LOAD2()
    local days = valid_days(aux.faction_data.expire_days)
    if days and history.maintenance_ready() then run('auto', days) end
end
