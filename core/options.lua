module 'aux.core.options'

local aux = require 'aux'
local maintenance = require 'aux.core.maintenance'
local history = require 'aux.core.history'

local THEME_NAMES = {auto = 'Auto *', blizzard = 'Blizzard *', modern = 'Modern *', pfui = 'pfUI *', forever = 'ForeverUI *'}
local NEXT_THEME = {auto = 'blizzard', blizzard = 'modern', modern = 'pfui', pfui = 'forever', forever = 'auto'}

local BAG_CLICK_NAMES = {auto = 'by open tab', search = 'search', post = 'post'}
local NEXT_BAG_CLICK = {auto = 'search', search = 'post', post = 'auto'}

local function label(parent, x, y, text, style)
    local fs = parent:CreateFontString(nil, 'ARTWORK', style or 'GameFontHighlightSmall')
    fs:SetPoint('TOPLEFT', parent, 'TOPLEFT', x, -y)
    fs:SetText(text)
    return fs
end

local function button(parent, x, y, w, text, click)
    local b = CreateFrame('Button', nil, parent, 'UIPanelButtonTemplate')
    b:SetPoint('TOPLEFT', parent, 'TOPLEFT', x, -y)
    b:SetWidth(w)
    b:SetHeight(23)
    b:SetText(text)
    b:SetScript('OnClick', click)
    return b
end

local function field(parent, name, x, y, width)
    local edit = CreateFrame('EditBox', name, parent, 'InputBoxTemplate')
    edit:SetPoint('TOPLEFT', parent, 'TOPLEFT', x, -y)
    edit:SetWidth(width)
    edit:SetHeight(22)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(5)
    edit:SetScript('OnEnterPressed', function() this:ClearFocus() end)
    edit:SetScript('OnEscapePressed', function() this:ClearFocus() end)
    return edit
end

local function build_main(panel)
    local a, tooltip = aux.account_data, aux.character_data.tooltip
    local checks, dirty = {}, false
    local function changed() dirty = true end
    local function check(x, y, title, target, key, command)
        local b = CreateFrame('CheckButton', 'AuxOptions_' .. key, panel, 'UICheckButtonTemplate')
        b:SetScript('OnClick', changed)
        b:SetWidth(24)
        b:SetHeight(24)
        b:SetPoint('TOPLEFT', panel, 'TOPLEFT', x, -y)
        label(panel, x+25, y+6, title)
        table.insert(checks, {widget=b, target=target, key=key, command=command})
    end
    label(panel, 16, 12, 'Aux', 'GameFontNormalLarge')
    label(panel, 16, 42, 'Tooltips on this character', 'GameFontNormal')
    check(12, 62, 'Historical price', tooltip, 'value', 'tooltip value')
    check(220, 62, 'Daily low', tooltip, 'daily', 'tooltip daily')
    check(12, 86, 'Vendor sell price', tooltip, 'merchant_sell', 'tooltip merchant sell')
    check(220, 86, 'Vendor buy price', tooltip, 'merchant_buy', 'tooltip merchant buy')
    check(12, 110, 'Disenchant value', tooltip, 'disenchant_value', 'tooltip disenchant value')
    check(220, 110, 'Disenchant materials', tooltip, 'disenchant_distribution', 'tooltip disenchant distribution')

    label(panel, 16, 146, 'Auction house on this account', 'GameFontNormal')
    check(12, 166, 'Grouped results', a, 'grouped_buying')
    check(220, 166, 'Ignore missing sellers', a, 'ignore_owner', 'ignore owner')
    check(12, 190, 'Purchase summary', a, 'purchase_summary', 'purchase summary')
    check(220, 190, 'Purchase sidebar', a, 'purchase_sidebar', 'purchase sidebar')
    check(12, 214, 'Automatic undercut (%)', a, 'undercut', 'undercut')
    local undercut = field(panel, 'AuxOptionsUndercut', 174, 215, 34)
    undercut:SetScript('OnTextChanged', changed)
    local undercut_initial
    check(220, 214, 'Remember stack size', a, 'post_stack', 'post stack')
    check(12, 238, 'Show hidden items', a, 'showhidden', 'show hidden')
    check(220, 238, 'Show bids in Post *', a, 'post_bid', 'post bid')
    check(12, 262, 'Crafting cost', a, 'crafting_cost', 'crafting cost')
    check(220, 262, 'LFT price sharing *', a, 'sharing', 'sharing')
    label(panel, 16, 304, 'Scale (%)')
    local scale = field(panel, 'AuxOptionsScale', 83, 298, 46)
    scale:SetScript('OnTextChanged', changed)
    local hours, theme, bag_click, duration, style, bag
    local function captions()
        duration:SetText('Post: ' .. hours .. 'h')
        style:SetText(THEME_NAMES[theme] or THEME_NAMES.auto)
        bag:SetText('Right-click bag item: ' .. (BAG_CLICK_NAMES[bag_click] or BAG_CLICK_NAMES.auto))
    end
    duration = button(panel, 152, 298, 110, '', function()
        changed()
        hours = hours == 6 and 24 or hours == 24 and 72 or 6
        captions()
    end)
    style = button(panel, 276, 298, 120, '', function()
        changed()
        theme = NEXT_THEME[theme] or 'auto'
        captions()
    end)
    bag = button(panel, 152, 326, 244, '', function()
        changed()
        bag_click = NEXT_BAG_CLICK[bag_click] or 'auto'
        captions()
    end)
    label(panel, 16, 360, '* Reload the UI for these changes to take full effect.')
    label(panel, 16, 378, 'For cleanup and deletion, open Price History under Aux.')

    local function refresh()
        for _, entry in ipairs(checks) do
            entry.initial = not not entry.target[entry.key]
            entry.widget:SetChecked(entry.initial)
        end
        scale:SetText(math.floor(a.scale * 100 + .5))
        -- one box for both prices: empty while they differ
        undercut_initial = a.undercut_start_percent == a.undercut_percent and tostring(a.undercut_percent) or ''
        undercut:SetText(undercut_initial)
        hours, theme, bag_click = a.post_duration / 20, a.theme, a.bag_click
        captions()
        dirty = false
    end
    panel.refresh = function() if not dirty then refresh() end end
    panel.cancel = refresh
    panel.okay = function()
        if not dirty then return end
        for _, entry in ipairs(checks) do
            local checked = entry.widget:GetChecked()
            local enabled = checked == true or checked == 1
            if enabled ~= entry.initial and enabled ~= (not not entry.target[entry.key]) then
                if entry.command then SlashCmdList.AUX(entry.command)
                else require('aux.tabs.search').set_grouped(enabled) end
            end
        end
        local pct = tonumber(scale:GetText())
        if not pct or pct < 50 or pct > 200 then
            aux.print('Scale must be between 50 and 200 percent.')
        elseif pct ~= math.floor(a.scale * 100 + .5) then
            SlashCmdList.AUX('scale ' .. pct / 100)
        end
        -- set directly: the slash command would also turn undercutting on
        local percent = tonumber(undercut:GetText())
        if undercut:GetText() == undercut_initial then
            -- unchanged
        elseif not percent or not (percent >= 0 and percent <= 50) then
            aux.print('The undercut must be between 0 and 50 percent. 0 undercuts by 1 copper.')
        else
            a.undercut_start_percent, a.undercut_percent = percent, percent
            require('aux.tabs.post').update_prices()
        end
        if hours ~= a.post_duration / 20 then SlashCmdList.AUX('post duration ' .. hours) end
        if theme ~= a.theme then SlashCmdList.AUX('theme ' .. theme) end
        if bag_click ~= a.bag_click then SlashCmdList.AUX('bag click ' .. bag_click) end
        refresh()
    end
    refresh()
end

local function build_history(panel)
    label(panel, 16, 14, 'Price History', 'GameFontNormalLarge')
    label(panel, 16, 44, aux.market_label, 'GameFontHighlight')
    label(panel, 16, 68, 'Shared by characters in this market on this account.')
    label(panel, 16, 105, 'Maintenance', 'GameFontNormal')
    local status = label(panel, 16, 131, '')
    label(panel, 16, 165, 'Days (1 to 3650)')
    local days = field(panel, 'AuxOptionsDays', 130, 159, 56)
    local function refresh()
        local n = aux.faction_data.expire_days
        days:SetText(n or 90)
        status:SetText(n and 'Automatic expiration after ' .. n .. ' days' or 'Automatic expiration is off')
    end
    button(panel, 202, 158, 108, 'Enable', function()
        maintenance.command('auto', days:GetText())
        refresh()
    end)
    button(panel, 316, 158, 86, 'Disable', function()
        maintenance.command('auto', 'off')
        refresh()
    end)
    label(panel, 16, 195, 'Expiration runs at login. These buttons take effect immediately.')
    button(panel, 16, 222, 110, 'Statistics', function() maintenance.command('stats') end)
    button(panel, 136, 222, 152, 'Preview cleanup', function() maintenance.command('preview', days:GetText()) end)
    label(panel, 16, 255, 'Review the results in chat. Use /aux db apply to confirm cleanup.')
    label(panel, 16, 296, 'Delete all price records', 'GameFontNormal')
    label(panel, 16, 320, 'Includes daily lows. Keeps favorites, searches and vendor data.')
    button(panel, 16, 345, 178, 'Delete history...', function() maintenance.command('purge') end)
    button(panel, 204, 345, 178, 'HearthDB status', function() history.hdb_report() end)
    panel.refresh = refresh
    refresh()
end

-- Build controls only on first visit. Slash commands work without ClassicAPI.
local function register(name, parent, build)
    local panel = CreateFrame('Frame')
    panel.name, panel.parent = name, parent
    panel:Hide()
    panel:SetScript('OnShow', function()
        if not aux.faction_data then return end
        panel:SetScript('OnShow', nil)
        build(panel)
    end)
    InterfaceOptions_AddCategory(panel)
end

function aux.handle.LOAD2()
    if type(InterfaceOptions_AddCategory) ~= 'function' then return end
    register('Aux', nil, build_main)
    register('Price History', 'Aux', build_history)
end
