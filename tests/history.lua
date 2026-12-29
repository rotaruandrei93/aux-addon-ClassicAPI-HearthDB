dofile('libs/package.lua')
strfind, strsub, strupper, gsub, format = string.find, string.sub, string.upper, string.gsub, string.format
function GetCVar() return 'Nordanaar' end
local function setup(name, code)
    assert(loadstring("module '" .. name .. "'\n" .. code))()
end
setup('aux', [[
M.huge = 1/0
M.print = function(message) last_message = message end
M.account_data = {}
M.faction_data = {history={}}
M.handle = setmetatable({}, {__newindex=function(_, key, f)
    handlers[key] = handlers[key] or {}
    table.insert(handlers[key], f)
end})
M.round = function(n) return math.floor(n+.5) end
]])
handlers = {}
function CreateFrame() return {RegisterEvent=function() end, SetScript=function() end} end
function GetChannelName() return 1, 'LFT' end
time, date = os.time, os.date
dofile('core/history.lua')
local history = require 'aux.core.history'
for _, f in ipairs(handlers.LOAD2) do f() end
setup('aux.util.persistence', [[
M.read = function(_, packed)
    _G.reads = _G.reads + 1
    return {next_push=time()+60, daily_min_buyout=tonumber(packed), data_points={}}
end
M.write = function(_, record) return tostring(record.daily_min_buyout) end
]])
setup('T', [[
M.temp = setmetatable({}, {__sub=function(_, obj) return obj end})
M.acquire = function() return {} end
M.map = function(k,v,k2,v2) return {[k]=v,[k2]=v2} end
]])
reads, getn, ceil = 0, table.getn, math.ceil
assert(history.value('55:0')==nil and history.market_value('55:0')==nil and reads==0)
local auction = {item_key='55:0', buyout_price=240, aux_quantity=2}
history.process_auction(auction,1)
assert(history.value('55:0')==120 and history.value('55:0')==120 and reads==1)
auction.buyout_price=180
history.process_auction(auction,1)
assert(history.value('55:0')==90 and reads==3)
for _, f in ipairs(handlers.CLOSE) do f() end
assert(history.market_value('55:0')==90)
print('PASS missing, cached and updated local prices and auction close')
local stamp = time()+3600
local db = require('aux').faction_data.history
local tail='#77@'..(stamp-86400)..';40@'..(stamp-259200)
db['56:0']=stamp..'#130'..tail
history.process_price('56:0',140,500)
assert(db['56:0']==stamp..'#130'..tail)
history.process_price('56:0',110,500)
assert(db['56:0']==stamp..'#110'..tail and reads==4)
print('PASS current-day scan preserves history without decoding')
assert(history.purge(db))
assert(not history.value('55:0') and not history.market_value('55:0'))
history.process_price('56:0',300,500)
assert(history.value('56:0')==300)
assert(not history.purge(db))
print('PASS purge resets price and daily minimum caches and allows new scans')
