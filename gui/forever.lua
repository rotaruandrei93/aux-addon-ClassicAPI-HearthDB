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

local NEEDED = {
    'ui-frame-metal-cornertopleft', 'ui-frame-metal-cornertopright', 'ui-frame-metal-cornerbottomleft', 'ui-frame-metal-cornerbottomright',
    '_ui-frame-metal-edgetop', '_ui-frame-metal-edgebottom', '!ui-frame-metal-edgeleft', '!ui-frame-metal-edgeright',
    '_ui-frame-toptilestreaks', 'ui-frame-innertopleft', 'ui-frame-innertopright', 'ui-frame-innerbotleftcorner', 'ui-frame-innerbotright',
    '_ui-frame-innertoptile', '_ui-frame-innerbottile', '!ui-frame-innerlefttile', '!ui-frame-innerrighttile',
    '128-redbutton-left', '128-redbutton-left-pressed', '128-redbutton-left-disabled',
    '_128-redbutton-center', '_128-redbutton-center-pressed', '_128-redbutton-center-disabled',
    '128-redbutton-right', '128-redbutton-right-pressed', '128-redbutton-right-disabled', '128-redbutton-highlight',
    'redbutton-exit', 'redbutton-exit-pressed', 'redbutton-highlight', 'checkbox-minimal', 'checkmark-minimal',
    'minimal_sliderbar_left', 'minimal_sliderbar_right', '_minimal_sliderbar_middle', 'minimal_sliderbar_button',
    'common-dropdown-textholder-c60', 'common-dropdown-a-button', 'common-search-border-left', 'common-search-border-middle', 'common-search-border-right',
    'uiframe-activetab-left', '_uiframe-activetab-center', 'uiframe-activetab-right', 'uiframe-tab-left-c60', '_uiframe-tab-center-c60', 'uiframe-tab-right-c60',
    'minimal-scrollbar-arrow-top-c60', 'minimal-scrollbar-arrow-bottom-c60', 'minimal-scrollbar-track-top-c60', '!minimal-scrollbar-track-middle-c60',
    'minimal-scrollbar-track-bottom-c60', 'minimal-scrollbar-thumb-top-c60', 'minimal-scrollbar-thumb-middle-c60',
    'auctionhouse-background-index', 'auctionhouse-nav-button', 'auctionhouse-nav-button-select', 'auctionhouse-nav-button-highlight',
    'auctionhouse-rowstripe-1', 'auctionhouse-rowstripe-2', 'auctionhouse-ui-row-highlight', 'auctionhouse-ui-row-select',
    'auctionhouse-ui-sortarrow', 'auctionhouse-itemicon-small-border',
    'ui-castingbar-filling-standard', 'ui-castingbar-frame',
}

-- True when ForeverUI is loaded and has every piece used here
function M.forever_available()
    for _, name in NEEDED do
        if not entry(name) then return false end
    end
    return true
end

-- Shows a piece on a texture. x1, x2, y1, y2: only this part of it, in the piece's own pixels
local function draw(texture, name, x1, x2, y1, y2)
    local e = entry(name)
    local w, h = (e[3] - e[2]) / e[6], (e[5] - e[4]) / e[7]
    texture:SetTexture(e[1])
    texture:SetTexCoord(e[2] + (x1 or 0) * w, e[2] + (x2 or e[6]) * w, e[4] + (y1 or 0) * h, e[4] + (y2 or e[7]) * h)
    return e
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

function M.forever_window(frame)
    local background = frame:CreateTexture(nil, 'BACKGROUND')
    background:SetTexture(.07, .066, .07, .96)
    background:SetPoint('TOPLEFT', -SIDE, 2)
    background:SetPoint('BOTTOMRIGHT', SIDE, -SIDE)
    local streaks = piece(frame, '_ui-frame-toptilestreaks', 'BORDER')
    streaks:SetPoint('TOPLEFT', -SIDE, 1)
    streaks:SetPoint('TOPRIGHT', SIDE, 1)
    -- the corners' own offsets in ForeverUI, moved out by the room above
    border(frame, 'ARTWORK', {
        {'ui-frame-metal-cornertopleft', -8 - SIDE - 5, 16 + FOREVER_TITLE}, {'ui-frame-metal-cornertopright', 2 + SIDE, 16 + FOREVER_TITLE},
        {'ui-frame-metal-cornerbottomleft', -8 - SIDE - 5, -8 - SIDE}, {'ui-frame-metal-cornerbottomright', 2 + SIDE, -8 - SIDE},
    }, {'_ui-frame-metal-edgetop', '_ui-frame-metal-edgebottom', '!ui-frame-metal-edgeleft', '!ui-frame-metal-edgeright'})
    -- the title bar moves the window too
    frame:SetHitRectInsets(-SIDE, -SIDE, -FOREVER_TITLE, -SIDE)

    local title = frame:CreateFontString(nil, 'OVERLAY')
    title:SetFont(forever_font(), 12)
    title:SetTextColor(1, .82, 0)
    title:SetShadowColor(0, 0, 0, 1)
    title:SetShadowOffset(1, -1)
    title:SetPoint('CENTER', frame, 'TOP', 0, FOREVER_TITLE / 2)
    title:SetText('Auction House')

    local close = CreateFrame('Button', nil, frame)
    set_size(close, 24, 24)
    close:SetPoint('TOPRIGHT', frame, 'TOPRIGHT', SIDE - 1, FOREVER_TITLE + 1)
    for state, name in {Normal='redbutton-exit', Pushed='redbutton-exit-pressed', Highlight='redbutton-highlight'} do
        close['Set' .. state .. 'Texture'](close, entry(name)[1])
        local texture = close['Get' .. state .. 'Texture'](close)
        draw(texture, name)
        if state == 'Highlight' then texture:SetBlendMode('ADD') end
    end
    close:SetScript('OnClick', function() frame:Hide() end)
end

-- The boxes inside the window: dark leather with a thin metal edge
function M.forever_panel(frame)
    local background = frame:CreateTexture(nil, 'BACKGROUND')
    draw(background, 'auctionhouse-background-index')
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

    function button.forever_paint(pressed)
        local suffix = button:IsEnabled() ~= 1 and '-disabled' or pressed and '-pressed' or ''
        local l, r = entry('128-redbutton-left' .. suffix), entry('128-redbutton-right' .. suffix)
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

    button:SetHighlightTexture(entry'128-redbutton-highlight'[1])
    local highlight = button:GetHighlightTexture()
    draw(highlight, '128-redbutton-highlight')
    highlight:ClearAllPoints()
    highlight:SetAllPoints(button)
    highlight:SetBlendMode('ADD')
    button.forever_paint()
end

function M.forever_input(editbox)
    three(editbox, 'BACKGROUND', {names={'common-search-border-left', 'common-search-border-middle', 'common-search-border-right'}, width=8})
end

function M.forever_checkbox(checkbox)
    for state, name in {Normal='checkbox-minimal', Pushed='checkbox-minimal', Checked='checkmark-minimal'} do
        checkbox['Set' .. state .. 'Texture'](checkbox, entry(name)[1])
        local texture = checkbox['Get' .. state .. 'Texture'](checkbox)
        draw(texture, name)
        texture:ClearAllPoints()
        texture:SetAllPoints(checkbox)
    end
    checkbox:GetHighlightTexture():SetTexture(0, 0, 0, 0)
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
            local e = entry(bottom)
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
    local e = entry'auctionhouse-ui-sortarrow'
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

function M.forever_icon(button)
    local edge = piece(button, 'auctionhouse-itemicon-small-border', 'OVERLAY', 39, 39)
    edge:SetPoint('CENTER', 0, 0)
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
    local edge = frame:CreateTexture(nil, 'OVERLAY')
    draw(edge, 'ui-castingbar-frame')
    edge:SetAllPoints(frame)
    local fill = bar:CreateTexture(nil, 'ARTWORK')
    fill:SetPoint('TOPLEFT', 0, 0)
    fill:SetPoint('BOTTOMLEFT', 0, 0)
    fill:Hide()
    local full = entry'ui-castingbar-filling-standard'[6]
    return function(value, width)
        if value * width < 1 then
            fill:Hide()
            return
        end
        draw(fill, 'ui-castingbar-filling-standard', 0, full * value)
        fill:SetWidth(width * value)
        fill:Show()
    end
end

-- The gold edge around the player's money: three parts of one file
function M.forever_money(frame, money_frame, width)
    local function part(u1, u2, v1, v2)
        local texture = frame:CreateTexture(nil, 'ARTWORK')
        texture:SetTexture(ART .. [[common\moneyframe]])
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
