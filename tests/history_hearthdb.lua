-- Price history and /aux db maintenance on top of HearthDB (HDB_* replaced by a small fake).
dofile('libs/package.lua')
local now, day = 1800000000, 86400
function time() return now end
date = os.date
GetTime = time
getn, ceil, format, gsub, strfind, strsub, strupper, tinsert, sort =
    table.getn, math.ceil, string.format, string.gsub, string.find, string.sub, string.upper, table.insert, table.sort
function GetChannelName() return 1, 'LFT' end
function GetCVar() return 'Nordanaar' end
function CreateFrame() return {RegisterEvent=function() end, SetScript=function() end} end

-- fake database
local rows, queue, reads = {}, {}, 0
local function run(sql)
    for scope, key, data in string.gfind(sql, "INSERT OR REPLACE INTO history VALUES %('([^']*)','([^']*)','([^']*)'%);") do rows[key] = data end
    for scope, key, data in string.gfind(sql, "INSERT OR IGNORE INTO history VALUES %('([^']*)','([^']*)','([^']*)'%);") do rows[key] = rows[key] or data end
    for scope, key in string.gfind(sql, "DELETE FROM history WHERE scope='([^']*)' AND item_key='([^']*)';") do rows[key] = nil end
    if string.find(sql, "^DELETE FROM history WHERE scope='[^']*'$") then rows = {} end
end
function HDB_Open() return 1 end
function HDB_Execute(_, sql) run(sql) end
function HDB_ExecuteAsync(_, sql, callback) table.insert(queue, {sql, callback}) return 1 end
function HDB_Query(_, sql)
    reads = reads + 1
    if string.find(sql, 'COUNT') then
        local n = 0
        for _ in rows do n = n + 1 end
        return {{n = tostring(n)}}
    end
    local _, _, key = string.find(sql, "item_key='([^']*)'")
    if key then return rows[key] and {{data = rows[key]}} or {} end
    local _, _, last = string.find(sql, "item_key>'([^']*)'")
    local keys, page = {}, {}
    for k in rows do if not last or k > last then table.insert(keys, k) end end
    table.sort(keys)
    for i = 1, math.min(100, table.getn(keys)) do page[i] = {item_key = keys[i], data = rows[keys[i]]} end
    return page
end
local function worker()
    while queue[1] do local q = table.remove(queue, 1); run(q[1]); q[2](1) end
end

local load, close, jobs, output = {}, nil, {}, {}
local market = {history = {}}
local function color(s) return s or '' end
module 'aux'
M.huge = 1/0
M.color = setmetatable({}, {__index = function() return color end})
M.account_data = {items = {}, item_ids = {}}
M.faction_data = market
M.market_label = 'Test'
M.handle = setmetatable({}, {__newindex = function(_, key, f)
    if key == 'LOAD2' then table.insert(load, f) elseif key == 'CLOSE' then close = f end
end})
M.print = function(s) table.insert(output, s) end
M.round = function(n) return math.floor(n + .5) end
M.later = function() end
M.when = function(_, f, a) table.insert(jobs, function() f(a) end) end
M.thread = function(f, a, b) table.insert(jobs, function() f(a, b) end) end
M.wait = function(f) table.insert(jobs, f) end
setfenv(1, getfenv(0))
local function drain()
    while jobs[1] do table.remove(jobs, 1)(); worker() end
    worker()
end

local fresh = (now + 3600) .. '#130#55@' .. (now - day)
local old = (now - day * 181) .. '#125#'
market.history['1:0'] = fresh
dofile('core/history.lua')
dofile('core/maintenance.lua')
local history = require 'aux.core.history'
local maintenance = require 'aux.core.maintenance'

for _, f in ipairs(load) do f() end
maintenance.command('stats')
assert(string.find(output[1] or '', 'still being copied', 1, true), output[1])
drain()
assert(market.history_migrated and rows['1:0'] == fresh)
print('PASS maintenance waits until the SavedVariables copy is finished')

history.process_price('1:0', 140, 500)
assert(rows['1:0'] == fresh)
history.process_price('1:0', 110, 500)
drain()
assert(rows['1:0'] == (now + 3600) .. '#110#55@' .. (now - day))
assert(history.value('99:0') == nil and rows['99:0'] == nil)
print('PASS lower price written to the database, samples preserved, unknown items stay unwritten')

for i = 1, 250 do rows['old' .. i] = old end
market.history['old7'] = old -- old copy that "/aux hdb clean" has not removed
output = {}
maintenance.command('preview')
drain()
assert(string.find(output[2], 'Preview 250 prices', 1, true), output[2])
assert(rows.old1)
maintenance.command('apply')
drain()
close()
for i = 1, 250 do assert(not rows['old' .. i]) end
assert(rows['1:0'] and not market.history.old7 and not history.raw('old7'))
print('PASS paged preview and cleanup delete database rows and the old copy')

history.process_price('1:0', 90, 500)
while not queue[1] do table.remove(jobs, 1)() end -- write submitted, worker has not finished
assert(not history.purge(market.history) and rows['1:0'])
worker()
assert(history.purge(market.history))
assert(not next(rows) and not history.value('1:0') and history.count() == 0)
print('PASS purge waits for background writes and empties the database')
