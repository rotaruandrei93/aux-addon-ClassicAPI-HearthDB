-- Right-click on bag items: which tab opens, for every setting, with and without Alt.
dofile('libs/package.lua')
strfind = string.find
local shift, ctrl, alt, used, log
function IsShiftKeyDown() return shift end
function IsControlKeyDown() return ctrl end
function IsAltKeyDown() return alt end
function UseContainerItem() used = true end
function SetItemRef() end
module 'T'
M.vararg = setmetatable({}, {__sub=function(_, f) return function(...) return f(arg) end end})
module 'aux'
M.account_data = {}
M.tab_info = {}
M.print = function(s) table.insert(log, 'print') end
local current
for i, v in {'Search', 'Post', 'Auctions', 'Bids'} do
    local name = v
    tab_info[i] = {name=name, USE_ITEM=(i <= 2) and function(item) table.insert(log, 'use ' .. name) end or nil}
end
M.get_tab = function() return tab_info[current] end
M.set_tab = function(i) current = i; table.insert(log, 'open') end
module 'aux.util.info'
M.container_item = function(bag, slot) if slot > 0 then return {tooltip=slot, link='item', lootable=slot == 3} end end
M.auctionable = function(tooltip) return tooltip ~= 2 end
setfenv(1, getfenv(0))
dofile('core/shortcut.lua')
local aux = require 'aux'

local function click(tab, setting, slot)
    current, aux.account_data.bag_click, used, log = tab, setting, false, {}
    UseContainerItem(0, slot or 1)
    return used and 'used' or table.concat(log, ',')
end
local function expect(expected, ...)
    local got = click(unpack(arg))
    assert(got == expected, 'expected "' .. expected .. '", got "' .. got .. '"')
end

for _, setting in {'auto', false} do -- anything unknown behaves like auto
    expect('use Search', 1, setting) expect('use Post', 2, setting)
    expect('open,use Post', 3, setting) expect('open,use Search', 4, setting)
end
expect('use Search', 1, 'search') expect('open,use Search', 2, 'search') expect('open,use Search', 3, 'search')
expect('open,use Post', 1, 'post') expect('use Post', 2, 'post') expect('open,use Post', 4, 'post')
alt = 1
expect('open,use Post', 1, 'auto') expect('open,use Search', 2, 'auto') expect('open,use Post', 2 + 2, 'search') expect('open,use Search', 3, 'post')
expect('used', nil, 'auto') -- aux closed
alt = nil
expect('print', 1, 'post', 2) expect('print', 2, 'auto', 3) -- soulbound, lootable: stay on the tab
expect('use Search', 1, 'auto', 2) expect('', 1, 'auto', 0)
expect('used', nil, 'auto')
shift = 1 expect('used', 1, 'auto') shift = nil
ctrl = 1 expect('used', 2, 'post')
print('PASS bag clicks search or post, Alt swaps, Shift and closed window use the item')
