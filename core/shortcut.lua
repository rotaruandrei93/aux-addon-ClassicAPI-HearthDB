module 'aux.core.shortcut'

local T = require 'T'
local aux = require 'aux'
local info = require 'aux.util.info'

do
    local orig = SetItemRef
    _G.SetItemRef = T.vararg-function(arg)
        if arg[3] ~= 'RightButton' or not aux.index(aux.get_tab(), 'CLICK_LINK') or not strfind(arg[1], '^item:%d+') then
            return orig(unpack(arg))
        end
        local item_info = info.item(tonumber(aux.select(3, strfind(arg[1], '^item:(%d+)'))))
        if item_info then
            return aux.get_tab().CLICK_LINK(item_info)
        end
    end
end

-- Right-click on a bag item while the auction house is open: search for it or select it for posting.
-- account_data.bag_click is 'search', 'post' or 'auto' (depends on the open tab). Alt does the other one.
do
    local TAB_IDS = {search = 1, post = 2}
    local AUTO = {Search = 'search', Post = 'post', Auctions = 'post', Bids = 'search'}

    function bag_action(tab_name, setting, alternative)
        local action = TAB_IDS[setting] and setting or AUTO[tab_name] or 'search'
        if alternative then
            action = action == 'search' and 'post' or 'search'
        end
        return action
    end

    local orig = UseContainerItem
    _G.UseContainerItem = T.vararg-function(arg)
        if not aux.get_tab() or IsShiftKeyDown() or IsControlKeyDown() then
            return orig(unpack(arg))
        end
        local item_info = info.container_item(arg[1], arg[2])
        if not item_info then return end
        local action = bag_action(aux.get_tab().name, aux.account_data.bag_click, IsAltKeyDown())
        if action == 'post' and (item_info.lootable or not info.auctionable(item_info.tooltip, nil, true)) then
            aux.print(item_info.link .. ' cannot be auctioned.')
            return
        end
        if aux.get_tab() ~= aux.tab_info[TAB_IDS[action]] then
            aux.set_tab(TAB_IDS[action])
        end
        aux.get_tab().USE_ITEM(item_info)
    end
end