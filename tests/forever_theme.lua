-- The forever theme is used only when ForeverUI is loaded and has every piece of art it needs.
local file = assert(io.open('gui/forever.lua')); local source = file:read('*a'); file:close()
source = string.gsub(source, "^module 'aux.gui'", '')
M = setmetatable({}, {__newindex = function(t, k, v) rawset(t, k, v); _G[k] = v end})
function require() return {} end
mod, min, max = math.mod, math.min, math.max
assert(loadstring(source))()

assert(not M.forever_available(), 'no ForeverUI')

-- its sheets change between versions: a missing piece must not switch the theme off, nor raise an error
local missing = {}
UIAtlas = {data = setmetatable({}, {__index = function(_, name)
    if not missing[name] then return {'art', .25, .75, 0, .5, 100, 50} end
end})}
ForeverUI = {}
assert(M.forever_available(), 'atlas only')
missing['auctionhouse-nav-button'], missing['auctionhouse-ui-sortarrow'], missing['common-dropdown-a-button'] = true, true, true
assert(M.forever_available(), 'pieces are missing')

local made = {}
local function object()
    return setmetatable({}, {__index = function(t, k)
        if string.find(k, '^Create') then return function() local n = object(); table.insert(made, n); return n end end
        if k == 'GetFrameLevel' or k == 'IsEnabled' then return function() return 1 end end
        if string.find(k, '^Get.*Texture$') then return function() return object() end end
        if not string.find(k, '^%u') then return end
        return function(self, a, b, c, d) rawset(self, '_' .. k, {a, b, c, d}) end
    end})
end
function CreateFrame() return object() end
local head = object()
M.forever_head(head)
M.forever_sort(head, 'up')
M.forever_sort(head)

-- a progress fill shows only the matching part of its picture
local fill
local show = M.forever_progress(object(), object())
fill = made[table.getn(made)]
show(.5, 200)
assert(fill._SetWidth[1] == 100 and fill._SetTexCoord[2] == .5, 'half')
show(0, 200)
assert(rawget(fill, '_Hide'), 'empty bar hides its fill')
missing['ui-frame-metal-cornertopright'] = true
assert(not M.forever_available(), 'no window art')

local slash = assert(io.open('core/slash.lua')):read('*a')
assert(string.find(slash, "pfui = 'forever', forever = 'auto'", 1, true), 'theme cycle')
-- auto follows the installed UI addon
local core = assert(io.open('gui/core.lua')):read('*a')
local first = string.find(core, 'function M.auto_theme()', 1, true)
local last = string.find(core, 'function M.is_blizzard()', 1, true)
aux = {set_color_theme = function() end, immutable = setmetatable({}, {__sub = function(_, t) return t end})}
strfind = string.find
assert(loadstring("local current_theme = 'blizzard'\n" .. string.sub(core, first, last - 1)))()
local function check(forever, pf, setting, expected)
    ForeverUI, UIAtlas.data = forever and {} or nil, forever and setmetatable({}, {__index = function() return {'art', 0, 1, 0, 1, 9, 9} end}) or {}
    pfUI = pf and {} or nil
    M.set_global_theme(setting)
    assert(M.get_theme() == expected, tostring(setting) .. ' gave ' .. M.get_theme() .. ', not ' .. expected)
end
check(false, false, 'auto', 'blizzard')
check(false, false, 'forever', 'blizzard')
check(false, true, nil, 'pfui')
check(false, true, 'blizzard', 'blizzard')
check(true, false, 'auto', 'forever')
check(true, true, 'auto', 'forever')
check(true, true, 'pfui', 'pfui')
assert(M.migrate_theme('blizzard') == 'auto' and M.migrate_theme('pfui') == 'auto' and M.migrate_theme('modern') == 'modern')
check(false, false, 'auto', 'blizzard')
assert(M.migrate_theme('pfui') == 'pfui', 'pfui look without pfUI was a choice')

print('PASS forever theme needs ForeverUI and its art')
