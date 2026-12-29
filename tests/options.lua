dofile('libs/package.lua')
local panels,widgets,commands={},{},{}
local methods={}
function methods:SetScript(k,f) self[k]=f end
function methods:SetText(t) self.text=tostring(t); if self.OnTextChanged then self.OnTextChanged() end end
function methods:GetText() return self.text end
function methods:SetChecked(v) self.checked=v end
function methods:GetChecked() return self.checked end
function methods:CreateFontString() return CreateFrame('Label') end
local function noop() end
methods.Hide,methods.SetWidth,methods.SetHeight,methods.SetPoint,methods.SetAutoFocus,methods.SetMaxLetters=noop,noop,noop,noop,noop,noop
function CreateFrame(kind,name)
    local w=setmetatable({kind=kind},{__index=methods})
    if name then widgets[name]=w end
    table.insert(widgets,w)
    return w
end
module 'aux'
M.account_data={post_duration=1440,scale=1,theme='blizzard',undercut=false,undercut_percent=0,undercut_start_percent=0,bag_click='auto'}
M.character_data={tooltip={value=true}}
M.market_label='Test'
M.faction_data={}
M.handle={}
module 'aux.core.maintenance'
M.command=function(action,arg) table.insert(commands,action) end
module 'aux.tabs.post'
M.update_prices=function() table.insert(commands,'update prices') end
setfenv(1,getfenv(0))
SlashCmdList={AUX=function(s) table.insert(commands,s) end}
dofile('core/options.lua')
local login=require('aux').handle.LOAD2
login()
assert(not next(widgets))
function InterfaceOptions_AddCategory(p) panels[p.name]=p end
login()
local main,db=panels.Aux,panels['Price History']
assert(db.parent=='Aux' and table.getn(widgets)==2)
main.OnShow()
local price=widgets.AuxOptions_value
assert(price.checked)
price:SetChecked(false)
price.OnClick()
main.refresh()
assert(not price.checked)
main.cancel()
main.okay()
assert(price.checked and not next(commands))
price:SetChecked(false)
price.OnClick()
widgets.AuxOptionsScale:SetText('110')
main.okay()
assert(commands[1]=='tooltip value' and commands[2]=='scale 1.1')
main.okay()
assert(table.getn(commands)==2)
for _,b in ipairs(widgets) do
    if b.text=='Right-click bag item: by open tab' then b.OnClick() end
end
main.okay()
assert(table.remove(commands)=='bag click search')
local undercut=widgets.AuxOptionsUndercut
undercut:SetText('7.5')
main.okay()
local account=require('aux').account_data
assert(table.remove(commands)=='update prices' and account.undercut_percent==7.5 and account.undercut_start_percent==7.5 and not account.undercut)
db.OnShow()
for _,b in ipairs(widgets) do
    if b.text=='Delete history...' then b.OnClick() end
end
assert(commands[3]=='purge')
print('PASS optional settings, lazy controls, cancel, commit and purge button')
