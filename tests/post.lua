dofile('libs/package.lua')
local function setup(name, code)
    assert(loadstring("module '" .. name .. "'\n" .. code))()
end
setup('aux', [[
M.print = function(message) table.insert(messages, message) end
M.tab = function() return {} end
M.handle = {}
M.account_data = {post_duration = 120}
]])
setup('T', [[
M.temp = setmetatable({}, {__sub=function(_, value) return value end})
M.map = function(...)
    local result = {}
    for i = 1, arg.n, 2 do result[arg[i] ] = arg[i+1] end
    return result
end
]])
messages = {}
dofile('tabs/post/core.lua')
local post = getfenv(require('aux.tabs.post').select_item)
assert(post.read_settings().stack_size == 1)
post.write_settings({})
post.set_bid_selection({})
post.set_buyout_selection({})
assert(post.get_bid_selection() == nil and post.get_buyout_selection() == nil)

-- undercutting: unit prices for a stack of 5, from an auction at 1g per unit
ceil, floor, min, max = math.ceil, math.floor, math.min, math.max
local account = require('aux').account_data
local other, own = {unit_price=10000, stack_size=10}, {unit_price=10000, stack_size=10, own=true}
local function near(a, b) return math.abs(a - b) < 1e-6 end
account.undercut = true
assert(near(post.undercut(other, 5), 49999 / 5) and near(post.undercut(other, 5, nil, 0), 49999 / 5))
assert(near(post.undercut(other, 5, nil, 5), 9500) and near(post.undercut(other, 5, nil, 2.5), 9750))
assert(near(post.undercut(other, 5, true, 10), 18000)) -- bid: compares whole stacks
assert(near(post.undercut({unit_price=3, stack_size=1}, 1, nil, 5), 2)) -- never less than 1 copper off
assert(near(post.undercut({unit_price=1, stack_size=1}, 1, nil, 50), 1)) -- never free
assert(near(post.undercut(own, 5, nil, 5), 10000))
account.undercut = false
assert(near(post.undercut(other, 5, nil, 5), 10000))
gsub = string.gsub
account.undercut, account.undercut_percent, account.undercut_start_percent = false, 5, 5
assert(post.undercut_text() == 'off')
for _, bad in {'', 'off', '51', '-1', 'x'} do assert(not post.set_undercut(bad)) end
assert(not post.set_undercut(nil) and not account.undercut and account.undercut_percent == 5)
post.refresh = false
assert(post.set_undercut('2.5%') and account.undercut and post.undercut_text() == '2.5' and post.refresh)
post.refresh = false
assert(post.set_undercut('2.5') and not post.refresh) -- unchanged
assert(post.set_undercut('10', 'start') and account.undercut_start_percent == 10 and account.undercut_percent == 2.5)
assert(post.set_undercut('0', 'buyout') and post.undercut_text('start') == '10' and post.undercut_text('buyout') == '0')
-- both prices from one clicked auction
do
    local env = getfenv(post.price_update)
    local prices = {}
    env.selected_item = {key='x'}
    setup('aux.core.history', 'M.value = function() end')
    setup('aux.util.money', 'M.to_string = function() end')
    env.stack_size_slider = {GetValue=function() return 1 end}
    local box = {SetText=function() end}
    env.unit_start_price_input, env.unit_buyout_price_input, env.start_price_percentage, env.buyout_price_percentage = box, box, box, box
    env.set_unit_start_price = function(v) prices.start = v end
    env.set_unit_buyout_price = function(v) prices.buyout = v end
    env.get_unit_start_price, env.get_unit_buyout_price = function() end, function() end
    env.set_buyout_selection({unit_price=10000, stack_size=1})
    account.undercut_start_percent, account.undercut_percent = 10, 5
    post.price_update() assert(prices.start == 9000 and prices.buyout == 9500)
    account.undercut_start_percent = 0
    post.price_update() assert(prices.start == 9500 and prices.buyout == 9500) -- capped at the buyout
    env.set_buyout_selection() env.set_bid_selection({unit_price=8000, stack_size=1})
    prices = {} post.price_update() assert(prices.start == 7999 and not prices.buyout)
end
print('PASS undercut by copper or percent, own auctions and disabled undercut')

function CreateFrame() AuxTooltip = {SetScript=function() end} end
gsub = string.gsub
ITEM_SPELL_CHARGES_P1 = '%d Charges'
DURABILITY_TEMPLATE = 'Durability %d / %d'
dofile('util/info.lua')
local info = require 'aux.util.info'
local env = getfenv(info.container_item)
env.parse_link = function() return 1, 0 end
env.item = function() return {itemstring='item:1'} end
local tooltip_reads = 0
env.tooltip = function() tooltip_reads = tooltip_reads + 1; return {}, 0 end
local stock_reads = 0
function GetContainerItemLink() stock_reads = stock_reads + 1; return 'item:1' end
function GetContainerItemInfo() return 'stock icon', 3 end
local buffer = {}
C_Container = {GetContainerItemInfo=function(bag, slot, buf)
    assert(buf == buffer)
    if slot == 2 then return nil end
    if slot == 3 then return {hyperlink='item:1'} end
    buf.hyperlink, buf.iconFileID, buf.stackCount, buf.hasLoot = 'item:1', 'native icon', 7, false
    return buf
end}
assert(info.container_item(0, 1, buffer).count == 7 and stock_reads == 0)
assert(info.container_item(0, 2, buffer) == nil and tooltip_reads == 1)
assert(info.container_item(0, 3, buffer).count == 3 and stock_reads == 1)
assert(info.container_item(0, 1).count == 3 and stock_reads == 2)
C_Container = nil
assert(info.container_item(0, 1, buffer).count == 3 and stock_reads == 3)
print('PASS empty Post selection, and native/empty/incomplete/stock bag reads')
