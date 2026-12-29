-- Vendor price lookup: order of the sources, charges, and the vendor-profit filter built on it.
dofile('libs/package.lua')
strfind, strlower, gsub, getn, tinsert = string.find, string.lower, string.gsub, table.getn, table.insert
local charges = {[5] = 5}
module 'T'
M.temp = setmetatable({}, {__sub=function(_, v) return v end})
M.list = function(...) return arg end
M.map = function() return {} end
module 'aux'
M.handle = {}
M.select = function(i, ...) return arg[i] end
M.account_data = {merchant_sell={[1]=100, [9]=0}, merchant_buy={}}
module 'aux.util.info'
M.max_item_charges = function(id) return charges[id] end
setfenv(1, getfenv(0))
dofile('core/cache.lua')
dofile('util/filter.lua')
local value = require('aux.util.info').vendor_value
assert(value(1) == 100 and value(9) == 0 and value(2) == nil and value(nil) == nil)
pfSellData = {[1]='7,9', [2]='30,120', [3]='11,44'}
assert(value(1) == 100 and value(2) == 30) -- what aux has seen wins
pfUI = {env=setmetatable({}, {__index=getfenv(0)})}
assert(value(2) == 30)
pfUI.env.pfSellData = {[2]='35,140', [5]='500,2000'} -- Turtle WoW list
assert(value(2) == 35 and value(3) == nil and value(5) == 100)
ShaguTweaks = {SellValueDB={[2]=40, [5]=1000}}
assert(value(2) == 40 and value(5) == 200)
C_Item = {IsItemDataCachedByID=function(id) return id == 2 end, GetItemSellPriceByID=function() return 45 end}
assert(value(2) == 45 and value(1) == 100 and value(5) == 200)

local filters = require('aux.util.filter').filters
local function deal(name, record) return not not filters[name].validator(1)(record) end
assert(deal('vendor-profit', {item_id=1, aux_quantity=5, buyout_price=499, bid_price=1}))
assert(not deal('vendor-profit', {item_id=1, aux_quantity=5, buyout_price=500, bid_price=1})) -- same price: no profit
assert(not deal('vendor-profit', {item_id=1, aux_quantity=5, buyout_price=0, bid_price=1})) -- no buyout
assert(not deal('vendor-profit', {item_id=8, aux_quantity=5, buyout_price=1, bid_price=1})) -- unknown price
assert(not deal('vendor-profit', {item_id=5, aux_quantity=3, buyout_price=600, bid_price=599})) -- 3 charges are worth 600
assert(deal('bid-vendor-profit', {item_id=5, aux_quantity=3, buyout_price=600, bid_price=599}))
assert(deal('vendor-profit', {item_id=1, aux_quantity=1, buyout_price=99, bid_price=1}))
local under80 = filters['vendor-percent'].validator(80)
assert(under80{item_id=1, aux_quantity=5, buyout_price=400} and not under80{item_id=1, aux_quantity=5, buyout_price=401})
assert(not under80{item_id=1, aux_quantity=5, buyout_price=0} and not under80{item_id=8, aux_quantity=1, buyout_price=1})
assert(not under80{item_id=9, aux_quantity=1, buyout_price=1}) -- worthless to vendors
print('PASS vendor price sources, charges and the vendor profit filters')
