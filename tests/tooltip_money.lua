dofile('libs/package.lua')
module 'aux'
M.handle = {}
M.round = function(n) return math.floor(n+.5) end
local function color() return 1,1,1 end
M.color = {tooltip={merchant=color,value=color}}
module 'aux.util.info'
M.max_item_charges = function() return nil end
M.parse_link = function() return 1,0 end
M.item = function() return nil end
M.merchant_info = function() return 125 end
module 'T'
M.temp = setmetatable({}, {__sub=function(_, v) return v end})
module 'aux.core.history'
M.value = function() return 12345 end
setfenv(1,getfenv(0))
GRAY_FONT_COLOR_CODE, FONT_COLOR_CODE_CLOSE = '', ''
floor, mod, max, format = math.floor, math.mod, math.max, string.format
function IsShiftKeyDown() return false end
local frames = {}
function getglobal(name) return frames[name] end
local function noop() end
local methods = {SetTexture=noop,SetTextColor=noop,SetHeight=noop,SetTexCoord=noop,
    ClearAllPoints=noop,GetLeft=noop,GetRight=noop,ClearLines=noop}
function CreateFrame(_,name)
    local f = setmetatable({name=name,width=10,count=0},{__index=methods})
    if name then frames[name]=f end
    return f
end
methods.CreateFontString, methods.CreateTexture = CreateFrame, CreateFrame
function methods:SetScript(key,f) self[key]=f end
function methods:GetScript(key) return self[key] end
function methods:GetName() return self.name end
function methods:SetPoint(_,anchor) self.anchor=anchor end
function methods:SetWidth(w) self.width=w end
function methods:GetWidth() return self.width end
function methods:GetStringWidth() return string.len(self.text)*6 end
function methods:GetText() return self.text end
function methods:SetText(t) self.text=t end
function methods:Show() self.visible=true end
function methods:Hide() self.visible=false end
function methods:IsShown() return self.visible end
function methods:NumLines() return self.count end
function methods:AddLine(s)
    self.count=self.count+1
    local label=CreateFrame(nil,self.name..'TextLeft'..self.count)
    label:SetText(s)
    label:Show()
end
dofile('core/tooltip.lua')
local extend=require('aux.core.tooltip').extend_tooltip
getfenv(extend).settings={merchant_sell=true,value=true}
local tip=CreateFrame(nil,'Test')
tip:AddLine('Plans')
extend(tip,'link',1)
local vendor,aux=frames.TestAuxMoneyRow1,frames.TestAuxMoneyRow2
assert(vendor.visible and aux.visible and tip.width>10)
frames.TestTextLeft2:SetText('Armor')
tip:AddLine('Vendor:')
vendor.OnUpdate()
assert(vendor.anchor==frames.TestTextLeft4 and not vendor.OnUpdate)
frames.TestTextLeft3:SetText('Legs')
tip:Show()
assert(not vendor.visible and not aux.visible)
extend(tip,'link',1)
frames.TestTextLeft4:SetText('Requires')
frames.TestTextLeft5:SetText('Mail')
vendor.OnUpdate()
assert(not vendor.visible and not aux.visible and not vendor.OnUpdate)
extend(tip,'link',1)
assert(vendor.visible and aux.visible)
tip:ClearLines()
assert(not vendor.visible and not aux.visible and not vendor.OnUpdate)
print('PASS first-hover label moves, recycled lines, row reuse and cleanup')
