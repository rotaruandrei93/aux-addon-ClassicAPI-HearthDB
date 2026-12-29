dofile('libs/package.lua')
strfind, strsub, strupper, gsub, format = string.find, string.sub, string.upper, string.gsub, string.format
function GetCVar() return 'Nordanaar' end
local now,day=1800000000,86400
function time() return now end
GetTime=time
function GetChannelName() return 1 end
local timer
function CreateFrame()
    return {RegisterEvent=function() end, SetScript=function(_,event,f)
        if event=='OnUpdate' then timer=f end
    end}
end
local load,job,output={},nil,{}
local db={}
local market={history=db}
local a={items={[1]='Ore#foo',[2]='Ore#bar',[3]='Gem#foo'},item_ids={ore=1,gem=3}}
module 'aux'
M.account_data=a
M.character_data={tooltip={}}
M.tokenize=function(text)
    local words={}
    for word in string.gfind(text,'%S+') do table.insert(words,word) end
    return words
end
M.faction_data=market
M.market_label='Nordanaar (both factions)'
M.handle=setmetatable({},{__newindex=function(_,key,f) if key=='LOAD' then _G.restore=f elseif key=='LOAD2' then table.insert(load,f) end end})
M.print=function(s) table.insert(output,s) end
M.thread=function(f) assert(not job); job=f end
M.wait=thread
setfenv(1,getfenv(0))
dofile('core/history.lua')
dofile('core/maintenance.lua')
SlashCmdList={}
dofile('core/slash.lua')
local function drain()
    while job do local f=job; job=nil; f() end
    assert(job==nil)
end
local function login() for _,f in ipairs(load) do f() end; drain() end
local function run(cmd,arg)
    SlashCmdList.AUX('db '..cmd..(arg and ' '..arg or ''))
    drain()
end
local old=(now-day*181)..'#125#'
local oldMarket={history={old=now..'##45@~3'}}
aux={faction={here=market,other=oldMarket}}
local fresh=now..'#130#55@~200'
db.a,db.b,db.c=old,now..'##100@~91',now..'##100@~90'
db.d,db.e,db.f=fresh,now..'##11@~120;33@~1','broken'
db.g,db.h=now..'##',now..'##11@~222;bad'
db.i=now..'##11@'..(now-day*61)
a.compact=true
a.items[4]='Test#~i1:INV_Ore'
restore()
fresh=now..'#130#55@'..(now-day*200)
assert(a.compact==nil and a.items[4]=='Test#Interface\\Icons\\INV_Ore')
assert(oldMarket.history.old==now..'##45@'..(now-day*3) and db.d==fresh)
a.compact=false
a.items[4]='Test#~i2:INV_Ore'
restore()
assert(a.compact==nil and a.items[4]=='Test#Interface\\ICONS\\INV_Ore')
print('PASS standard format restored across markets and interrupted migrations')
login()
run('')
run('stats')
assert(string.find(output[1],'30d 4, 60d 4, 90d 2, 180d 1. Unknown 3',1,true))
run('apply')
assert(db.a==old and not timer)
run('preview')
assert(string.find(output[table.getn(output)-1],'2 prices older than 90d, 0 duplicate items',1,true))
now=now+301
timer()
run('apply')
assert(db.a==old and not timer)
now=now-301
C_Item={IsItemDataCachedByID=function(id) return id==2 end}
function GetItemInfo(link) return 'Ore',link,1,1,'Trade','Ore',20,'','icon' end
run('preview','90')
assert(timer and db.a and a.items[2])
db.a=fresh
run('apply')
assert(not timer and db.a==fresh and not db.b and db.c and db.d and db.e and db.f and db.g and db.h and db.i)
assert(a.items[1] and not a.items[2] and a.items[3] and a.item_ids.ore==1)
for i=1,411 do db['key'..i]=old end
run('preview')
run('cancel')
run('apply')
assert(db.key1 and not timer)
run('auto','0')
run('auto')
assert(not market.expire_days)
run('auto','90')
assert(db.key1 and market.expire_days==90)
login()
for i=1,411 do assert(not db['key'..i]) end
run('auto','off')
db.x=old
login()
assert(db.x and not market.expire_days)
print('PASS age buckets, preview, expiry, cancel, changed records, duplicates, malformed rows and opt-in login cleanup')

StaticPopupDialogs={}
CANCEL='Cancel'
local prompt
function StaticPopup_Show(key,detail)
    assert(key=='AUX_PURGE_HISTORY' and string.find(detail,'Nordanaar',1,true))
    prompt=StaticPopupDialogs[key]
end
run('preview')
assert(timer)
run('purge')
assert(prompt and market.history.x==old)
prompt.OnCancel()
assert(market.history.x==old and timer)
run('purge')
prompt.OnAccept()
assert(not next(market.history) and not timer and oldMarket.history.old)
assert(a.items[1] and a.item_ids.ore==1)
market.history.x=old
run('apply')
assert(market.history.x==old)
print('PASS purge cancel, confirmation, current market isolation and preview invalidation')
