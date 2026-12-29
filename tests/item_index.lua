dofile('libs/package.lua')
local jobs, account = {}, {}
module 'aux'
M.handle = {}
M.account_data = account
M.later = function(delay) return delay end
M.thread = function(_, delay, callback, cursor, ids)
    table.insert(jobs, {callback, cursor, ids, delay})
end
module 'T'
M.temp = setmetatable({}, {__sub=function(_, obj) return obj end})
M.map = function(...) return {} end
module 'aux.util.persistence'
M.write = function() return 'packed' end
setfenv(1, getfenv(0))
strlower, strlen, sort, tinsert = string.lower, string.len, table.sort, table.insert
local calls, checks, enumerations
local available = {[2]='Cloth',[99999]='Ore'}
function GetItemInfo(link)
    calls = calls+1
    return available[tonumber(string.sub(link,6))]
end
C_Item = {IsItemDataCachedByID=function(id)
    checks = checks+1
    return available[id] ~= nil
end}
dofile('core/cache.lua')
local env = getfenv(require('aux.util.info').merchant_info)
env.tooltip = function() return {} end
env.auctionable = function() return true end
local function run(api, expected_calls, expected_checks, expected_items)
    calls, checks, enumerations = 0, 0, 0
    account.item_ids, account.items, account.auctionable_items = {}, {}, {}
    DP_GetCachedItemIds = api and function(min,max)
        assert(min==1 and max==99999)
        enumerations=enumerations+1
        if api=='error' then error('not supported') end
        return api()
    end or nil
    env.scan_wdb()
    while table.getn(jobs)>0 do
        local job=table.remove(jobs,1)
        job[1](job[2],job[3])
    end
    assert(calls==expected_calls and checks==expected_checks)
    assert(enumerations==(api and 1 or 0))
    assert(table.getn(account.auctionable_items)==expected_items)
end
run(function() return {2,99999} end,2,0,2)
run(function() return {} end,0,0,0)
run(function() return nil end,2,99999,2)
run('error',2,99999,2)
run(nil,2,99999,2)
run(function()
    local ids={}
    for i=1,501 do ids[i]=i end
    return ids
end,501,0,1)
print('PASS cached IDs, empty snapshot, continuation, absent/unsupported API fallback')

local info=require 'aux.util.info'
account.items={[2]='saved',[17]='offline'}
account.item_ids={cloth=2,missing=17}
account.auctionable_items={'missing','cloth'}
local sorted,reads=0,0
sort=function(t,cmp) sorted=sorted+1; table.sort(t,cmp) end
C_Item.GetItemNameByID=function(id)
    reads=reads+1
    assert(id==2)
    return available[id]
end
DP_GetCachedItemIds=function() return {2,99999} end
calls=0
env.scan_wdb()
assert(account.items[99999]=='packed' and reads==1 and calls==1)
assert(sorted==1 and account.auctionable_items[1]=='ore' and account.items[17]=='offline')
C_Item.GetItemNameByID=function(id) return available[id] end
env.scan_wdb()
assert(sorted==1 and calls==1)
C_Item.GetItemNameByID=function() error('unsupported') end
env.scan_wdb()
assert(calls==3 and sorted==1)
C_Item.GetItemNameByID=function() return nil end
env.scan_wdb()
assert(calls==5 and sorted==1)
available[2]='New Cloth'
C_Item.GetItemNameByID=function(id) return available[id] end
env.scan_wdb()
assert(account.item_ids['new cloth']==2 and calls==6)
print('PASS saved-only records, warm index, name API fallback and unchanged sort')

module 'T'
M.static=function(t) return t end
module 'aux.util.persistence'
M.read=function(schema,raw)
    assert(raw=='offline')
    return {name='Missing', quality=2, class='Trade Goods',slot='',max_stack=20}
end
setfenv(1,getfenv(0))
local data=info.item_info(17)
assert(data.name=='Missing' and data.itemstring=='item:17:0:0:0' and data.max_stack==20)
strupper,strfind,getn=string.upper,string.find,table.getn
function IsControlKeyDown() return false end
dofile('util/completion.lua')
local complete=require('aux.util.completion').complete
local box={GetText=function(self) return self.text end,SetText=function(self,s) self.text=s end,
    HighlightText=function(self,n) self.start=n end}
local fill=complete(function() return {'ore','a%b','missing'} end,true)
box.text='MiS'
fill(box)
assert(box.text=='missing' and box.start==3)
box.text='a%'
fill(box)
assert(box.text=='a%b')
box.text='fi'
complete(function() return {'Fire'} end)(box)
assert(box.text=='fire')
print('PASS saved item fields and mixed-case and literal autocomplete')
DP_GetCachedItemIds=function() return {} end
C_Item.GetItemNameByID=nil
env.scan_wdb()
calls, checks = 0, 0
require('aux').handle.LOAD2()
while table.getn(jobs)>0 do
    local job=table.remove(jobs,1)
    job[1](job[2],job[3])
end
assert(calls==2 and checks==99999)
print('PASS empty login snapshot retries using bounded ClassicAPI scan')
