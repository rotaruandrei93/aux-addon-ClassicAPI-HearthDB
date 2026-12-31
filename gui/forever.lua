module 'aux.gui'

-- The 'forever' theme: the look of ForeverUI (https://github.com/rotaruandrei93/ForeverUI-Turtle).
-- Nothing of its art is copied: the pieces are looked up by name in the installed ForeverUI, which loads its
-- files at ADDON_LOADED, before aux builds its windows. Without ForeverUI aux uses the blizzard theme.

local aux = require 'aux'

local ART = [[Interface\AddOns\ForeverUI\art\]]
local BRONZE = {.62, .52, .32}

-- { file, left, right, top, bottom, width, height }, coordinates from 0 to 1
local function entry(name)
    local fui, atlas = _G.ForeverUI, _G.UIAtlas
    local templates = type(fui) == 'table' and fui.Templates
    -- the templates carry the sizes the window pieces are drawn at, the atlas has everything else
    local e = type(templates) == 'table' and type(templates.Art) == 'function' and templates.Art(name)
    e = e or type(atlas) == 'table' and type(atlas.data) == 'table' and atlas.data[name]
    if type(e) == 'table' and type(e[1]) == 'string' and e[5] and e[6] and e[7] then return e end
end

-- True when ForeverUI is loaded with its window art. Its sheets change between versions, so single pieces may be
-- missing: those are left out (see draw), the rest of the theme stays.
function M.forever_available()
    return entry('ui-frame-metal-cornertopright') and entry('128-redbutton-left') and true or false
end

-- ForeverUI's own functions put its pieces on textures: they give the art of the theme chosen in ForeverUI
-- (Crypt, Wildwood) and change it when the player does.
local function apply(texture, name, e)
    local fui = _G.ForeverUI
    local templates = fui.Templates
    if type(templates) == 'table' and type(templates.Art) == 'function' and templates.Art(name) and type(templates.Place) == 'function' then
        templates.Place(texture, name)
    elseif type(fui.SetAtlas) == 'function' then
        fui.SetAtlas(texture, name, true)
    else
        texture:SetTexture(e[1])
    end
end

local function file(texture, path)
    local env = _G.ForeverUI_Env
    local set = type(env) == 'table' and type(env._M) == 'table' and env._M.SetTexture
    if type(set) == 'function' then set(texture, path) else texture:SetTexture(path) end
end

-- Shows a piece on a texture. x1, x2, y1, y2: only this part of it, in the piece's own pixels
local BLANK = {'', 0, 1, 0, 1, 16, 16}
local function draw(texture, name, x1, x2, y1, y2)
    local e = entry(name)
    if not e then
        texture:SetTexture(0, 0, 0, 0)
        return BLANK
    end
    apply(texture, name, e)
    local w, h = (e[3] - e[2]) / e[6], (e[5] - e[4]) / e[7]
    texture:SetTexCoord(e[2] + (x1 or 0) * w, e[2] + (x2 or e[6]) * w, e[4] + (y1 or 0) * h, e[4] + (y2 or e[7]) * h)
    return e
end

-- A state of a button: the client makes its texture from a file, then the piece is drawn on it
local function state(button, name, art)
    local e = entry(art)
    if not e then return end
    button['Set' .. name .. 'Texture'](button, e[1])
    local texture = button['Get' .. name .. 'Texture'](button)
    draw(texture, art)
    if name == 'Highlight' then texture:SetBlendMode('ADD') end
    return texture
end

local function piece(frame, name, layer, width, height)
    local texture = frame:CreateTexture(nil, layer or 'BACKGROUND')
    local e = draw(texture, name)
    texture:SetWidth(width or e[6])
    texture:SetHeight(height or e[7])
    return texture
end

-- A row of three textures over a frame: the ends keep their width, the middle stretches.
-- o: { names = {left, middle, right} or name, crop = {x1, x2, y1, y2}, ends = width in art pixels, width = on screen,
--      out = how far it goes beyond the frame }
local function three(frame, layer, o)
    local out, width, crop, ends = o.out or 0, o.width, o.crop, o.ends
    local left, middle, right = frame:CreateTexture(nil, layer), frame:CreateTexture(nil, layer), frame:CreateTexture(nil, layer)
    if o.names then
        draw(left, o.names[1])
        draw(middle, o.names[2])
        draw(right, o.names[3])
    else
        draw(left, o.name, crop[1], crop[1] + ends, crop[3], crop[4])
        draw(middle, o.name, crop[1] + ends, crop[2] - ends, crop[3], crop[4])
        draw(right, o.name, crop[2] - ends, crop[2], crop[3], crop[4])
    end
    left:SetWidth(width)
    left:SetPoint('TOPLEFT', frame, 'TOPLEFT', -out, out)
    left:SetPoint('BOTTOMLEFT', frame, 'BOTTOMLEFT', -out, -out)
    right:SetWidth(width)
    right:SetPoint('TOPRIGHT', frame, 'TOPRIGHT', out, out)
    right:SetPoint('BOTTOMRIGHT', frame, 'BOTTOMRIGHT', out, -out)
    middle:SetPoint('TOPLEFT', left, 'TOPRIGHT', 0, 0)
    middle:SetPoint('BOTTOMRIGHT', right, 'BOTTOMLEFT', 0, 0)
    return {left, middle, right}
end

local function shown(textures, yes)
    for _, texture in textures do
        if yes then texture:Show() else texture:Hide() end
    end
end

-- Four corners and the edges between them. c: name, x, y of the corners top left, top right, bottom left, bottom right;
-- edges: top, bottom, left, right
local function border(frame, layer, c, edges)
    local points, corner = {'TOPLEFT', 'TOPRIGHT', 'BOTTOMLEFT', 'BOTTOMRIGHT'}, {}
    for i = 1, 4 do
        corner[i] = piece(frame, c[i][1], layer)
        corner[i]:SetPoint(points[i], frame, points[i], c[i][2], c[i][3])
    end
    local function edge(name, a, from, b, to)
        local texture = piece(frame, name, layer)
        texture:SetPoint(a, corner[from], b)
        texture:SetPoint(b, corner[to], a)
    end
    edge(edges[1], 'TOPLEFT', 1, 'TOPRIGHT', 2)
    edge(edges[2], 'BOTTOMLEFT', 3, 'BOTTOMRIGHT', 4)
    edge(edges[3], 'TOPLEFT', 1, 'BOTTOMLEFT', 3)
    edge(edges[4], 'TOPRIGHT', 2, 'BOTTOMRIGHT', 4)
end

-- The font of ForeverUI's buttons and titles: the client's own
function M.forever_font()
    local font = _G.GameFontNormal and _G.GameFontNormal:GetFont()
    return type(font) == 'string' and font or [[Fonts\FRIZQT__.TTF]]
end

-- Room taken by the metal frame around the aux window; the title bar stands above it
M.FOREVER_TITLE = 22
local SIDE = 4

-- A picture repeated over an area of the frame, in tiles of size x size
local function tiles(frame, path, size, left, top, width, height)
    for x = 0, width - 1, size do
        for y = 0, height - 1, size do
            local texture = frame:CreateTexture(nil, 'BACKGROUND')
            local w, h = min(size, width - x), min(size, height - y)
            file(texture, path)
            texture:SetTexCoord(0, w / size, 0, h / size)
            texture:SetWidth(w)
            texture:SetHeight(h)
            texture:SetPoint('TOPLEFT', left + x, top - y)
        end
    end
end

-- width, height: of the frame, whose size is not set yet
function M.forever_window(frame, width, height)
    tiles(frame, ART .. [[framegeneral\ui-background-rock]], 512, -SIDE, 2, width + 2 * SIDE, height + SIDE + 2)
    local streaks = piece(frame, '_ui-frame-toptilestreaks', 'BORDER')
    streaks:SetPoint('TOPLEFT', -SIDE, 1)
    streaks:SetPoint('TOPRIGHT', SIDE, 1)

    -- the auctioneer in the ring of the upper left corner
    local ring = entry('ui-frame-portraitmetal-cornertopleft') and true
    local face = CreateFrame('Frame', nil, frame)
    face:SetAllPoints(frame)
    face:SetFrameLevel(frame:GetFrameLevel() + 19)
    if ring then
        local portrait = face:CreateTexture(nil, 'OVERLAY')
        portrait:SetWidth(50)
        portrait:SetHeight(50)
        portrait:SetPoint('CENTER', frame, 'TOPLEFT', 21, 0)
        frame.forever_portrait = portrait
        face:SetScript('OnShow', function() SetPortraitTexture(portrait, 'npc') end)
    end

    -- the metal lies over the contents; its upper corners are drawn with the title bar
    local metal = CreateFrame('Frame', nil, frame)
    metal:SetPoint('TOPLEFT', -SIDE, FOREVER_TITLE)
    metal:SetPoint('BOTTOMRIGHT', SIDE, -SIDE)
    metal:SetFrameLevel(frame:GetFrameLevel() + 20)
    border(metal, 'OVERLAY', {
        {ring and 'ui-frame-portraitmetal-cornertopleft' or 'ui-frame-metal-cornertopleft', -13, 16}, {'ui-frame-metal-cornertopright', 2, 16},
        {'ui-frame-metal-cornerbottomleft', -13, -8}, {'ui-frame-metal-cornerbottomright', 2, -8},
    }, {'_ui-frame-metal-edgetop', '_ui-frame-metal-edgebottom', '!ui-frame-metal-edgeleft', '!ui-frame-metal-edgeright'})
    -- the title bar moves the window too
    frame:SetHitRectInsets(-SIDE, -SIDE, -FOREVER_TITLE, -SIDE)

    -- above the edge that a theme of ForeverUI lays over the metal
    local bar = CreateFrame('Frame', nil, frame)
    bar:SetAllPoints(frame)
    bar:SetFrameLevel(frame:GetFrameLevel() + 32)
    local title = bar:CreateFontString(nil, 'OVERLAY')
    title:SetFont(forever_font(), 12)
    title:SetTextColor(1, .82, 0)
    title:SetShadowColor(0, 0, 0, 1)
    title:SetShadowOffset(1, -1)
    title:SetPoint('CENTER', frame, 'TOP', 0, FOREVER_TITLE / 2)
    title:SetText('Auction House')

    local close = CreateFrame('Button', nil, frame)
    set_size(close, 24, 24)
    close:SetFrameLevel(frame:GetFrameLevel() + 33)
    close:SetPoint('TOPRIGHT', frame, 'TOPRIGHT', SIDE - 1, FOREVER_TITLE + 1)
    state(close, 'Normal', 'redbutton-exit')
    state(close, 'Pushed', 'redbutton-exit-pressed')
    state(close, 'Highlight', 'redbutton-highlight')
    close:SetScript('OnClick', function() frame:Hide() end)
end

-- The boxes inside the window: dark leather with a thin metal edge
function M.forever_panel(frame, art)
    local background = frame.forever_ground or frame:CreateTexture(nil, 'BACKGROUND')
    draw(background, art or 'auctionhouse-background-index')
    if frame.forever_ground then return end
    frame.forever_ground = background
    background:SetPoint('TOPLEFT', 2, -2)
    background:SetPoint('BOTTOMRIGHT', -2, 2)
    border(frame, 'BORDER', {
        {'ui-frame-innertopleft', 0, 0}, {'ui-frame-innertopright', 0, 0}, {'ui-frame-innerbotleftcorner', 0, -1}, {'ui-frame-innerbotright', 0, -1},
    }, {'_ui-frame-innertoptile', '_ui-frame-innerbottile', '!ui-frame-innerlefttile', '!ui-frame-innerrighttile'})
end

-- A dark plate with a bronze edge, as ForeverUI gives to meters and lists
function M.forever_plate(frame, alpha)
    frame:SetBackdrop{bgFile=[[Interface\Tooltips\UI-Tooltip-Background]], edgeFile=[[Interface\Tooltips\UI-Tooltip-Border]], tile=true, tileSize=16, edgeSize=12, insets={left=3, right=3, top=3, bottom=3}}
    frame:SetBackdropColor(.03, .03, .03, alpha or .9)
    frame:SetBackdropBorderColor(unpack(BRONZE))
end

-- Red button. Its ends are drawn at the button's height, so they follow its size.
function M.forever_button(button)
    local left, middle, right = button:CreateTexture(nil, 'BACKGROUND'), button:CreateTexture(nil, 'BACKGROUND'), button:CreateTexture(nil, 'BACKGROUND')
    left:SetPoint('TOPLEFT', 0, 0)
    left:SetPoint('BOTTOMLEFT', 0, 0)
    right:SetPoint('TOPRIGHT', 0, 0)
    right:SetPoint('BOTTOMRIGHT', 0, 0)
    middle:SetPoint('TOPLEFT', left, 'TOPRIGHT', 0, 0)
    middle:SetPoint('BOTTOMRIGHT', right, 'BOTTOMLEFT', 0, 0)
    button.forever_art = {left, middle, right}

    function button.forever_paint(pressed)
        local suffix = button:IsEnabled() ~= 1 and '-disabled' or pressed and '-pressed' or ''
        local l, r = entry('128-redbutton-left' .. suffix), entry('128-redbutton-right' .. suffix)
        if not (l and r) then return end
        local height = button:GetHeight()
        local scale = (height and height > 0 and height or 24) / l[7]
        local ends = min(l[6] * scale, button:GetWidth() / 2)
        left:SetWidth(ends)
        right:SetWidth(ends)
        draw(left, '128-redbutton-left' .. suffix, 0, ends / scale)
        draw(right, '128-redbutton-right' .. suffix, r[6] - ends / scale, r[6])
        draw(middle, '_128-redbutton-center' .. suffix)
    end
    button:SetScript('OnMouseDown', function() if this:IsEnabled() == 1 then this.forever_paint(true) end end)
    button:SetScript('OnMouseUp', function() this.forever_paint() end)
    button:SetScript('OnShow', function() this.forever_paint() end)
    button:SetScript('OnSizeChanged', function() this.forever_paint() end)

    local highlight = state(button, 'Highlight', '128-redbutton-highlight')
    if highlight then
        highlight:ClearAllPoints()
        highlight:SetAllPoints(button)
    end
    button.forever_paint()
end

function M.forever_input(editbox)
    three(editbox, 'BACKGROUND', {names={'common-search-border-left', 'common-search-border-middle', 'common-search-border-right'}, width=8})
end

function M.forever_checkbox(checkbox)
    for name, art in {Normal='checkbox-minimal', Pushed='checkbox-minimal', Checked='checkmark-minimal'} do
        local texture = state(checkbox, name, art)
        if texture then
            texture:ClearAllPoints()
            texture:SetAllPoints(checkbox)
        end
    end
    checkbox:GetHighlightTexture():SetTexture(0, 0, 0, 0)
end

-- The buttons that choose a page: the auction house's own dark plates, the chosen one in gold
function M.forever_nav(button)
    button.forever_paint = nil
    for _, script in {'OnMouseDown', 'OnMouseUp', 'OnShow', 'OnSizeChanged'} do button:SetScript(script, nil) end
    for _, texture in button.forever_art do texture:Hide() end
    three(button, 'BACKGROUND', {name='auctionhouse-nav-button', crop={5, 267, 1, 43}, ends=20, width=11})
    local chosen = three(button, 'BORDER', {name='auctionhouse-nav-button-select', crop={0, 264, 0, 42}, ends=20, width=11})
    shown(chosen, false)
    local hover = state(button, 'Highlight', 'auctionhouse-nav-button-highlight')
    if hover then
        hover:SetAllPoints(button)
        hover:SetAlpha(.6)
    end
    function button.LockHighlight(self)
        shown(chosen, true)
        self:GetFontString():SetTextColor(1, 1, 1)
    end
    function button.UnlockHighlight(self)
        shown(chosen, false)
        self:GetFontString():SetTextColor(1, .82, 0)
    end
    button:UnlockHighlight()
end

-- top, bottom: how much of the frame's height the menu leaves free
function M.forever_dropdown(dropdown, button, top, bottom)
    local box = CreateFrame('Frame', nil, dropdown)
    box:SetFrameLevel(dropdown:GetFrameLevel())
    box:SetPoint('TOPLEFT', 0, -top)
    box:SetPoint('BOTTOMRIGHT', 0, bottom)
    -- the piece has a shadow around its box, which spans 8 to 46 of 54 and 7 to 32 of 41
    three(box, 'BACKGROUND', {name='common-dropdown-textholder-c60', crop={8, 46, 7, 32}, ends=11, width=11})
    for _, state in {'Normal', 'Pushed', 'Disabled', 'Highlight'} do
        local texture = button['Get' .. state .. 'Texture'](button)
        if texture then texture:SetAlpha(0) end
    end
    local arrow = piece(button, 'common-dropdown-a-button', 'OVERLAY')
    arrow:SetPoint('RIGHT', box, 'RIGHT', 1, -3)
end

-- The client's scroll bar keeps working; ForeverUI's thin track, thumb and arrows lie over it
function M.forever_scrollbar(bar)
    local thumb = bar:GetThumbTexture()
    thumb:SetAlpha(0)
    local art = CreateFrame('Frame', nil, bar)
    art:SetAllPoints(bar)
    art:SetFrameLevel(bar:GetFrameLevel() + 5)
    for direction, name in {Up='minimal-scrollbar-arrow-top-c60', Down='minimal-scrollbar-arrow-bottom-c60'} do
        local button = _G[bar:GetName() .. 'Scroll' .. direction .. 'Button']
        for _, state in {'Normal', 'Pushed', 'Disabled', 'Highlight'} do
            local texture = button['Get' .. state .. 'Texture'](button)
            if texture then texture:SetAlpha(0) end
        end
        piece(art, name, 'ARTWORK'):SetPoint('CENTER', button, 'CENTER', 0, 0)
    end
    local function column(layer, over, top, middle, bottom, flip)
        local t, m, b = piece(art, top, layer), piece(art, middle, layer), piece(art, bottom, layer)
        if flip then
            local e = entry(bottom) or BLANK
            b:SetTexCoord(e[2], e[3], e[5], e[4])
        end
        t:SetPoint('TOP', over, 'TOP', 0, 0)
        b:SetPoint('BOTTOM', over, 'BOTTOM', 0, 0)
        m:SetPoint('TOP', t, 'BOTTOM', 0, 0)
        m:SetPoint('BOTTOM', b, 'TOP', 0, 0)
    end
    column('BACKGROUND', bar, 'minimal-scrollbar-track-top-c60', '!minimal-scrollbar-track-middle-c60', 'minimal-scrollbar-track-bottom-c60')
    column('ARTWORK', thumb, 'minimal-scrollbar-thumb-top-c60', 'minimal-scrollbar-thumb-middle-c60', 'minimal-scrollbar-thumb-top-c60', true)
end

function M.forever_slider(slider)
    local left, right = piece(slider, 'minimal_sliderbar_left'), piece(slider, 'minimal_sliderbar_right')
    left:SetPoint('LEFT', -2, 0)
    right:SetPoint('RIGHT', 2, 0)
    local middle = piece(slider, '_minimal_sliderbar_middle')
    middle:SetPoint('TOPLEFT', left, 'TOPRIGHT', 0, 0)
    middle:SetPoint('BOTTOMRIGHT', right, 'BOTTOMLEFT', 0, 0)
    slider:SetThumbTexture(piece(slider, 'minimal_sliderbar_button', 'ARTWORK'))
end

-- Bottom tabs
function M.forever_tab(tab)
    local function set(names, x1, x2, layer)
        local left, right = piece(tab, names[1], layer), piece(tab, names[3], layer)
        local middle = piece(tab, names[2], layer)
        left:SetPoint('TOPLEFT', x1, 0)
        right:SetPoint('TOPRIGHT', x2, 0)
        middle:SetPoint('TOPLEFT', left, 'TOPRIGHT', 0, 0)
        middle:SetPoint('BOTTOMRIGHT', right, 'BOTTOMLEFT', 0, 0)
        return {left, middle, right}
    end
    local idle = {'uiframe-tab-left-c60', '_uiframe-tab-center-c60', 'uiframe-tab-right-c60'}
    tab.forever_active = set({'uiframe-activetab-left', '_uiframe-activetab-center', 'uiframe-activetab-right'}, -1, 8, 'BACKGROUND')
    tab.forever_idle = set(idle, -3, 7, 'BACKGROUND')
    for _, texture in set(idle, -3, 7, 'HIGHLIGHT') do
        texture:SetBlendMode('ADD')
        texture:SetAlpha(.4)
    end
end

function M.forever_select_tab(tab, selected)
    shown(tab.forever_active, selected)
    shown(tab.forever_idle, not selected)
    tab.text:ClearAllPoints()
    tab.text:SetPoint('CENTER', 0, selected and -3 or 2)
    if selected then
        tab.text:SetTextColor(1, 1, 1)
        tab:Disable()
    else
        tab.text:SetTextColor(1, .82, 0)
        tab:Enable()
    end
end

-- Column heads. The piece's box spans 5 to 267 of 272 and 1 to 43 of 64, the rest is its shadow.
function M.forever_head(cell)
    if cell.forever_sorted then return end
    three(cell, 'BACKGROUND', {name='auctionhouse-nav-button', crop={5, 267, 1, 43}, ends=20, width=10})
    cell.forever_sorted = three(cell, 'BORDER', {name='auctionhouse-nav-button-select', crop={0, 264, 0, 42}, ends=20, width=10})
    for _, texture in cell.forever_sorted do texture:SetAlpha(.7) end
    shown(cell.forever_sorted, false)
    cell.forever_arrow = piece(cell, 'auctionhouse-ui-sortarrow', 'ARTWORK')
    cell.forever_arrow:SetPoint('BOTTOMRIGHT', -3, 4)
    cell.forever_arrow:Hide()
end

-- direction: nil when the list isn't sorted by this column
function M.forever_sort(cell, direction)
    shown(cell.forever_sorted, direction)
    shown({cell.forever_arrow}, direction)
    local e = entry'auctionhouse-ui-sortarrow' or BLANK
    if direction == 'up' then
        cell.forever_arrow:SetTexCoord(e[2], e[3], e[5], e[4])
    else
        cell.forever_arrow:SetTexCoord(e[2], e[3], e[4], e[5])
    end
end

function M.forever_stripe(texture, i)
    draw(texture, mod(i, 2) == 1 and 'auctionhouse-rowstripe-1' or 'auctionhouse-rowstripe-2')
end

function M.forever_row_highlight(texture)
    draw(texture, 'auctionhouse-ui-row-select')
    texture:SetBlendMode('ADD')
end

-- An item slot: the auction house's empty slot, which the item's icon covers, and its edge
function M.forever_icon(button)
    local empty = button:CreateTexture(nil, 'BACKGROUND')
    draw(empty, 'auctionhouse-itemicon-empty')
    empty:SetAllPoints(button)
    local icon = _G[button:GetName() .. 'IconTexture'] or _G[button:GetName() .. 'Icon']
    if icon then icon:SetDrawLayer('BORDER') end
    local edge = piece(button, 'auctionhouse-itemicon-small-border', 'OVERLAY', 39, 39)
    edge:SetPoint('CENTER', 0, 0)
end

-- The plate behind an item and its name
function M.forever_item_plate(button, width)
    local plate = CreateFrame('Frame', nil, button:GetParent())
    plate:SetFrameLevel(button:GetParent():GetFrameLevel())
    plate:SetPoint('TOPLEFT', button, 'TOPLEFT', -5, 5)
    plate:SetPoint('BOTTOMRIGHT', button, 'BOTTOMLEFT', width, -5)
    three(plate, 'BORDER', {name='auctionhouse-itemheaderframe', crop={0, 684, 0, 144}, ends=40, width=13})
end

-- Separators: a bronze rod with an end piece on both sides
function M.forever_line(parent, y)
    local rod = CreateFrame('Frame', nil, parent)
    rod:SetFrameLevel(parent:GetFrameLevel())
    rod:SetHeight(12)
    rod:SetPoint('TOPLEFT', 2, y + 5)
    rod:SetPoint('TOPRIGHT', -2, y + 5)
    three(rod, 'ARTWORK', {name='bank-divider-c60', crop={0, 432, 0, 16}, ends=18, width=13})
    return rod
end

function M.forever_vertical_line(parent, x, top, bottom)
    local rod = CreateFrame('Frame', nil, parent)
    rod:SetFrameLevel(parent:GetFrameLevel())
    rod:SetWidth(9)
    rod:SetPoint('TOPLEFT', x - 4, top)
    rod:SetPoint('BOTTOMLEFT', x - 4, bottom)
    local function part(y1, y2)
        local texture = rod:CreateTexture(nil, 'ARTWORK')
        draw(texture, 'common-framedivider', 0, 11, y1, y2)
        return texture
    end
    local up, middle, down = part(0, 10), part(10, 40), part(40, 50)
    up:SetPoint('TOPLEFT', 0, 0)
    up:SetPoint('TOPRIGHT', 0, 0)
    up:SetHeight(8)
    down:SetPoint('BOTTOMLEFT', 0, 0)
    down:SetPoint('BOTTOMRIGHT', 0, 0)
    down:SetHeight(8)
    middle:SetPoint('TOPLEFT', up, 'BOTTOMLEFT', 0, 0)
    middle:SetPoint('BOTTOMRIGHT', down, 'TOPRIGHT', 0, 0)
    return rod
end

-- Progress bar: ForeverUI's cast bar. Returns the function that shows a value from 0 to 1.
function M.forever_progress(holder, bar)
    -- on the holder: the bar fades out when idle, its box stays
    local back = holder:CreateTexture(nil, 'BACKGROUND')
    back:SetTexture(.03, .03, .03, .85)
    back:SetAllPoints(bar)
    local frame = CreateFrame('Frame', nil, holder)
    frame:SetAllPoints(holder)
    frame:SetFrameLevel(bar:GetFrameLevel() + 1)
    -- the rim: 46 to 466 of 512 and 45 to 93 of 128 in its file
    local skin = _G.ForeverUI.Skin
    local path = type(skin) == 'table' and type(skin.Art) == 'function' and skin.Art('cast') or ART .. [[skin\cast]]
    local function rim(x1, x2)
        local texture = frame:CreateTexture(nil, 'OVERLAY')
        file(texture, path)
        texture:SetTexCoord(x1 / 512, x2 / 512, 45 / 128, 93 / 128)
        return texture
    end
    local left, middle, right = rim(46, 76), rim(76, 436), rim(436, 466)
    left:SetWidth(17)
    left:SetPoint('TOPLEFT', -2, 2)
    left:SetPoint('BOTTOMLEFT', -2, -2)
    right:SetWidth(17)
    right:SetPoint('TOPRIGHT', 2, 2)
    right:SetPoint('BOTTOMRIGHT', 2, -2)
    middle:SetPoint('TOPLEFT', left, 'TOPRIGHT', 0, 0)
    middle:SetPoint('BOTTOMRIGHT', right, 'BOTTOMLEFT', 0, 0)

    local fill = bar:CreateTexture(nil, 'ARTWORK')
    file(fill, ART .. [[skin\fill-cast]])
    fill:SetVertexColor(1, .7, 0)
    fill:SetPoint('TOPLEFT', 0, 0)
    fill:SetPoint('BOTTOMLEFT', 0, 0)
    fill:Hide()
    return function(value, width)
        if value * width < 1 then
            fill:Hide()
            return
        end
        fill:SetTexCoord(0, value, 0, 1)
        fill:SetWidth(width * value)
        fill:Show()
    end
end

-- The gold edge around the player's money: three parts of one file
function M.forever_money(frame, money_frame, width)
    local function part(u1, u2, v1, v2)
        local texture = frame:CreateTexture(nil, 'ARTWORK')
        file(texture, ART .. [[common\moneyframe]])
        texture:SetTexCoord(u1, u2, v1, v2)
        texture:SetHeight(19)
        return texture
    end
    local left, right = part(.953125, .9921875, 0, .296875), part(0, .0546875, 0, .296875)
    local middle = part(0, .9921875, .3125, .609375)
    right:SetWidth(7)
    right:SetPoint('RIGHT', money_frame, 'RIGHT', -8, 0)
    left:SetWidth(7)
    left:SetPoint('RIGHT', right, 'LEFT', 14 - width, 0)
    middle:SetPoint('LEFT', left, 'RIGHT', 0, 0)
    middle:SetPoint('RIGHT', right, 'LEFT', 0, 0)
end
