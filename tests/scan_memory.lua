dofile('libs/package.lua')
max=math.max
getn,ceil,min,tinsert=table.getn,math.ceil,math.min,table.insert
local function noop() end
module 'aux'
M.account_data={}
M.handle={}
M.enum=function() return 1,2,3 end
M.huge=1/0
module 'aux.util.info'
M.parse_link=function(link) return link,0 end
M.max_item_charges=function(id) return id==2 end
local full=0
M.auction=function(i)
    full=full+1
    if i<=3 then return {owner='seller',index=i} end
end
module 'aux.core.history'
local normal,quick=0,0
M.process_price=function(key,price,pages)
    assert(key=='1:0' and price==34 and pages==0)
    quick=quick+1
end
M.process_auction=function(record) normal=normal+1 end
module 'T'
M.acquire=function() return {} end
M.map=function(...)
    local t={}
    for i=1,arg.n,2 do t[arg[i] ]=arg[i+1] end
    return t
end
setfenv(1,getfenv(0))
dofile('core/scan.lua')
local env=getfenv(require('aux.core.scan').start)
local missing=false
function GetAuctionItemLink(_,i) if i<=3 then return i end end
function GetAuctionItemInfo(_,i)
    local owner
    if not missing then owner='seller' end
    return 'x',nil,3,1,true,1,4,1,i==3 and 0 or 100,0,nil,owner
end
local params={type='list',history_only=function() return true end}
local state={params=params,page=0,total_auctions=3}
env.get_state=function() return state end
env.get_query=function() return {blizzard_query={}} end
env.scan=noop
assert(env.owner_data_complete() and full==0)
missing=true
assert(not env.owner_data_complete() and full==0)
missing=false
env.scan_page()
assert(quick==1 and full==1 and normal==1)
params.auto_buy_validator=function() return false end
env.scan_page()
assert(quick==1 and normal==4)
print('PASS seller checks, capped scan, charges, bid-only auctions and auto filters')

dofile('tabs/search/results.lua')
local s=getfenv(require('aux').handle.CLOSE)
local function widget()
    return setmetatable({ClearDatabase=function(self) self.records={} end},{__index=function() return noop end})
end
s.status_bars={widget(),widget()}
s.tables={widget(),widget()}
s.search_box,s.first_page_input,s.last_page_input=widget(),widget(),widget()
s.previous_button,s.next_button,s.range_button,s.real_time_button=widget(),widget(),widget(),widget()
s.update_real_time=noop
s.bid_button,s.buyout_button=widget(),widget()
s.update_continuation,s.update_start_stop=noop,noop
s.new_search('a')
local first=s.current_search()
first.records[1]={}
s.new_search('b')
local second=s.current_search()
second.records[1]={}
assert(first.records[1] and second.records[1])
require('aux').handle.CLOSE()
assert(second.records==second.table.records)
assert(not next(first.records) and not next(second.records) and first.filter_string=='a' and first.records==first.table.records)
print('PASS auction close releases search rows and keeps filters')
