-- The forever theme is used only when ForeverUI is loaded and has every piece of art it needs.
local file = assert(io.open('gui/forever.lua')); local source = file:read('*a'); file:close()
source = string.gsub(source, "^module 'aux.gui'", '')
M = setmetatable({}, {__newindex = function(t, k, v) rawset(t, k, v); _G[k] = v end})
function require() return {} end
mod, min, max = math.mod, math.min, math.max
assert(loadstring(source))()

assert(not M.forever_available(), 'no ForeverUI')

local missing
UIAtlas = {data = setmetatable({}, {__index = function(_, name)
    if name ~= missing then return {'art', .25, .75, 0, .5, 100, 50} end
end})}
ForeverUI = {}
assert(M.forever_available(), 'atlas only')
missing = 'auctionhouse-nav-button'
assert(not M.forever_available(), 'a piece is missing')
ForeverUI.Templates = {Art = function(name) return UIAtlas.data[name] or name == missing and {'art', 0, 1, 0, 1, 10, 10} or nil end}
assert(M.forever_available(), 'the piece is in the templates')

-- a progress fill shows only the matching part of its piece
missing = nil
ForeverUI = {}
local made = {}
local function object()
    local o = setmetatable({}, {__index = function(t, k)
        if string.find(k, '^Create') then return function() local n = object(); table.insert(made, n); return n end end
        if k == 'GetFrameLevel' then return function() return 1 end end
        return function(self, a, b, c, d) rawset(self, '_' .. k, {a, b, c, d}) end
    end})
    return o
end
function CreateFrame() return object() end
local show = M.forever_progress(object(), object())
local fill = made[table.getn(made)]
show(.5, 200)
assert(fill._SetWidth[1] == 100 and math.abs(fill._SetTexCoord[2] - .5) < 1e-9, 'half')
show(0, 200)
fill._shown = nil
assert(rawget(fill, '_Hide'), 'empty bar hides its fill')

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
