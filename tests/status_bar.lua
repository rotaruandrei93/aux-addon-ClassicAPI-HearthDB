-- pfUI-skin progress bar geometry: UI scale .94 makes GetWidth() of anchored frames too small.
local file = assert(io.open('gui/core.lua')); local source = file:read('*a'); file:close()
local _, _, width_code = string.find(source, '\n(function M%.frame_width.-\nend)\n')
local first = string.find(source, 'do\n\tlocal function update_bar()', 1, true)
local last = string.find(source, '\nfunction M.item(', 1, true)
M = setmetatable({}, {__newindex = function(t, k, v) rawset(t, k, v); _G[k] = v end})
max, min, abs, floor = math.max, math.min, math.abs, math.floor
sin = function(d) return math.sin(math.rad(d)) end
local now = 100
function GetTime() return now end
local SCALE, WIDTH = .94, 204
local methods = {}
local function noop() end
local function object()
    return setmetatable({points = {}, shown = true, value = 0}, {__index = function(_, k) return methods[k] or (string.find(k, '^[A-Z]') and noop or nil) end})
end
function methods:SetWidth(w) self.width = w end
function methods:GetWidth() return WIDTH * SCALE end
function methods:GetLeft() return 10 end
function methods:GetRight() return 10 + WIDTH end
function methods:GetFrameLevel() return 1 end
function methods:SetPoint(p, _, _, x) self.points[p] = x end
function methods:SetScript(k, f) self[k] = f end
function methods:SetValue(v) self.value = v end
function methods:GetValue() return self.value end
function methods:SetAlpha(a) self.alpha = a end
function methods:Show() self.shown = true end
function methods:Hide() self.shown = false end
function methods:SetText(t) self.text = t end
function methods:CreateTexture() return object() end
function methods:GetStatusBarTexture() return object() end
function methods:SetGradientAlpha(_, r, g, b, a, r2, g2, b2, a2) self.a1, self.a2 = a, a2 end
function CreateFrame() return object() end
function label() return object() end
function is_pfui() return true end
function is_forever() return false end
function blizzard_skin() return false end
function pfui_native() return false end
font_size = {medium = 12}
aux = {color = {text = {enabled = noop}}, frame = {GetLeft = function() return 0 end, GetRight = function() return 768 end, GetWidth = function() return 768 end}}
assert(loadstring(width_code .. '\n' .. string.sub(source, first, last)))()

local widget = M.status_bar(object())
local bar = widget.primary_status_bar
local function frames(n, check)
    for i = 1, n do
        now = now + 1/60
        this, arg1 = bar, 1/60
        bar.OnUpdate()
        if check then check() end
    end
end
widget:reset()
frames(30, function() assert(bar.value == 0 and not bar.spark.shown and not bar.sweep_a.shown) end)
print('PASS idle bar draws nothing')

widget:update_status(0, 0)
local reach, peak = 0, 0
frames(75, function()
    for _, tex in {bar.sweep_a, bar.sweep_b} do
        if tex.shown then
            local left, right = tex.points.TOPLEFT, tex.points.TOPLEFT + tex.width
            assert(left >= 0 and right <= WIDTH + .001 and tex.a1 >= -.001 and tex.a2 >= -.001)
            reach = max(reach, right); peak = max(peak, tex.a1, tex.a2)
        end
    end
    if bar.sweep_a.shown and bar.sweep_b.shown then assert(abs(bar.sweep_a.a2 - bar.sweep_b.a1) < .001) end
end)
assert(reach > WIDTH - 1 and peak <= .301)
print('PASS sweep reaches the right edge and is clipped, not squeezed')

widget:update_status(.5, 0, .25)
frames(120)
assert(bar.value == .25 and abs(bar.spark.points.TOPRIGHT - WIDTH * .25) < .01)
widget:update_status(1, 1)
frames(30, function() assert(abs(bar.spark.points.TOPRIGHT - bar.value * WIDTH) < .01) end)
assert(bar.value == 1 and abs(bar.spark.points.TOPRIGHT - WIDTH) < .01)
frames(150)
assert(bar.alpha == 0)
print('PASS spark stays on the fill edge, ends flush right, then fades out')
