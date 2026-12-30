module 'aux.core.slash'

local T = require 'T'
local aux = require 'aux'
local info = require 'aux.util.info'
local post = require 'aux.tabs.post'
local purchase_summary = require 'aux.util.purchase_summary'
local history = require 'aux.core.history'

function status(enabled)
	return (enabled and aux.color.green'on' or aux.color.red'off')
end

function undercut_status()
    if not aux.account_data.undercut then return status(false) end
    local function amount(percent)
        return aux.color.blue(percent > 0 and percent .. '%' or '1 copper')
    end
    return status(true) .. ', start by ' .. amount(aux.account_data.undercut_start_percent) .. ', buyout by ' .. amount(aux.account_data.undercut_percent)
end

function warn_reload()
    aux.print(aux.color.orange('A relog or reload is required for this change to take effect.'))
end

_G.SLASH_AUX1 = '/aux'
function SlashCmdList.AUX(command)
	if not command then return end
	local arguments = aux.tokenize(command)
    local tooltip_settings = aux.character_data.tooltip
    if arguments[1] == 'db' then
        require('aux.core.maintenance').command(arguments[2], arguments[3], arguments[4])
    elseif arguments[1] == 'scale' and tonumber(arguments[2]) then
    	local scale = tonumber(arguments[2])
	    aux.frame:SetScale(scale)
	    aux.account_data.scale = scale
    elseif arguments[1] == 'undercut' then
        if arguments[2] then
            local price = (arguments[2] == 'start' or arguments[2] == 'buyout') and arguments[2]
            if not post.set_undercut(price and arguments[3] or not price and arguments[2], price) then
                aux.print('The undercut must be between 0 and 50 percent. 0 undercuts by 1 copper.')
                return
            end
        else
            aux.account_data.undercut = not aux.account_data.undercut
            post.update_prices()
        end
	    aux.print('undercutting ' .. undercut_status())
    elseif arguments[1] == 'ignore' and arguments[2] == 'owner' then
	    aux.account_data.ignore_owner = not aux.account_data.ignore_owner
        aux.print('ignore owner ' .. status(aux.account_data.ignore_owner))
	elseif arguments[1] == 'post' and arguments[2] == 'stack' then
        aux.account_data.post_stack = not aux.account_data.post_stack
	    aux.print('post stack ' .. status(aux.account_data.post_stack))
    elseif arguments[1] == 'post' and arguments[2] == 'bid' then
        aux.account_data.post_bid = not aux.account_data.post_bid
	    aux.print('post bid ' .. status(aux.account_data.post_bid))
        warn_reload()
    elseif arguments[1] == 'post' and arguments[2] == 'duration' and  T.map('6', post.DURATION_2, '24', post.DURATION_8, '72', post.DURATION_24)[arguments[3]] then
        aux.account_data.post_duration = T.map('6', post.DURATION_2, '24', post.DURATION_8, '72', post.DURATION_24)[arguments[3]]
        aux.print('post duration ' .. aux.color.blue(aux.account_data.post_duration / 60 * 3 .. 'h'))
    elseif arguments[1] == 'bag' and arguments[2] == 'click' and (arguments[3] == 'auto' or arguments[3] == 'search' or arguments[3] == 'post') then
        aux.account_data.bag_click = arguments[3]
        aux.print('bag click ' .. aux.color.blue(aux.account_data.bag_click))
    elseif arguments[1] == 'crafting' and arguments[2] == 'cost' then
		aux.account_data.crafting_cost = not aux.account_data.crafting_cost
		aux.print('crafting cost ' .. status(aux.account_data.crafting_cost))
    elseif arguments[1] == 'tooltip' and arguments[2] == 'value' then
	    tooltip_settings.value = not tooltip_settings.value
        aux.print('tooltip value ' .. status(tooltip_settings.value))
    elseif arguments[1] == 'tooltip' and arguments[2] == 'daily' then
	    tooltip_settings.daily = not tooltip_settings.daily
        aux.print('tooltip daily ' .. status(tooltip_settings.daily))
    elseif arguments[1] == 'tooltip' and arguments[2] == 'merchant' and arguments[3] == 'buy' then
	    tooltip_settings.merchant_buy = not tooltip_settings.merchant_buy
        aux.print('tooltip merchant buy ' .. status(tooltip_settings.merchant_buy))
    elseif arguments[1] == 'tooltip' and arguments[2] == 'merchant' and arguments[3] == 'sell' then
	    tooltip_settings.merchant_sell = not tooltip_settings.merchant_sell
        aux.print('tooltip merchant sell ' .. status(tooltip_settings.merchant_sell))
    elseif arguments[1] == 'tooltip' and arguments[2] == 'disenchant' and arguments[3] == 'value' then
	    tooltip_settings.disenchant_value = not tooltip_settings.disenchant_value
        aux.print('tooltip disenchant value ' .. status(tooltip_settings.disenchant_value))
    elseif arguments[1] == 'tooltip' and arguments[2] == 'disenchant' and arguments[3] == 'distribution' then
	    tooltip_settings.disenchant_distribution = not tooltip_settings.disenchant_distribution
        aux.print('tooltip disenchant distribution ' .. status(tooltip_settings.disenchant_distribution))
    elseif arguments[1] == 'clear' and arguments[2] == 'item' and arguments[3] == 'cache' then
	    aux.account_data.items = {}
        aux.account_data.item_ids = {}
        aux.account_data.auctionable_items = {}
        aux.print('Item cache cleared.')
    elseif arguments[1] == 'populate' and arguments[2] == 'wdb' then
	    info.populate_wdb()
	elseif arguments[1] == 'sharing' then
		aux.account_data.sharing = not aux.account_data.sharing
		aux.print('sharing ' .. status(aux.account_data.sharing))
    elseif arguments[1] == 'theme' and (arguments[2] == nil or (strlower(arguments[2]) == 'modern' or strlower(arguments[2]) == 'blizzard' or strlower(arguments[2]) == 'pfui' or strlower(arguments[2]) == 'forever' or strlower(arguments[2]) == 'auto')) then
        local next_theme = {auto = 'blizzard', blizzard = 'modern', modern = 'pfui', pfui = 'forever', forever = 'auto'}
        aux.account_data.theme = arguments[2] and strlower(arguments[2]) or next_theme[aux.account_data.theme] or 'auto'
        aux.print('theme ' .. aux.color.blue(aux.account_data.theme) .. (aux.account_data.theme == 'auto' and ': ' .. require('aux.gui').auto_theme() or ''))
        if aux.account_data.theme == 'forever' and not require('aux.gui').forever_available() then
            aux.print('This theme needs the ForeverUI addon. Without it, aux uses the blizzard theme.')
        end
        warn_reload()
	elseif arguments[1] == 'hdb' then
		if arguments[2] == 'clean' then
			history.hdb_clean()
		else
			history.hdb_report()
		end
	elseif arguments[1] == 'show' and arguments[2] == 'hidden' then
		aux.account_data.showhidden = not aux.account_data.showhidden
		aux.print('show hidden ' .. status(aux.account_data.showhidden))
    elseif arguments[1] == 'purchase' and arguments[2] == 'sidebar' then
        aux.account_data.purchase_sidebar = not aux.account_data.purchase_sidebar
        aux.print('Purchase sidebar ' .. status(aux.account_data.purchase_sidebar))
        purchase_summary.refresh_sidebar()
	elseif arguments[1] == 'purchase' and arguments[2] == 'summary' then
		aux.account_data.purchase_summary = not aux.account_data.purchase_summary
		aux.print('purchase summary ' .. status(aux.account_data.purchase_summary))
		-- Hide the frame if disabled
		if not aux.account_data.purchase_summary then
			purchase_summary.hide()
		end
	else
		aux.print('Usage:')
        aux.print('- db stats | preview [days] | apply | cancel | purge | auto [days/off]')
		aux.print('- scale [' .. aux.color.blue(aux.account_data.scale) .. ']')
		aux.print('- ignore owner [' .. status(aux.account_data.ignore_owner) .. ']')
		aux.print('- undercut | undercut [start | buyout] <percent> [' .. undercut_status() .. ']')
		aux.print('- post bid [' .. status(aux.account_data.post_bid) .. ']')
        aux.print('- post duration [' .. aux.color.blue(aux.account_data.post_duration / 60 * 3 .. 'h') .. ']')
		aux.print('- post stack [' .. status(aux.account_data.post_stack) .. ']')
        aux.print('- bag click auto | search | post [' .. aux.color.blue(aux.account_data.bag_click) .. ']')
        aux.print('- crafting cost [' .. status(aux.account_data.crafting_cost) .. ']')
		aux.print('- tooltip value [' .. status(tooltip_settings.value) .. ']')
		aux.print('- tooltip daily [' .. status(tooltip_settings.daily) .. ']')
		aux.print('- tooltip merchant buy [' .. status(tooltip_settings.merchant_buy) .. ']')
		aux.print('- tooltip merchant sell [' .. status(tooltip_settings.merchant_sell) .. ']')
		aux.print('- tooltip disenchant value [' .. status(tooltip_settings.disenchant_value) .. ']')
		aux.print('- tooltip disenchant distribution [' .. status(tooltip_settings.disenchant_distribution) .. ']')
		aux.print('- clear item cache')
		aux.print('- populate wdb')
		aux.print('- sharing [' .. status(aux.account_data.sharing) .. ']')
        aux.print('- theme [' .. aux.color[aux.account_data.theme == 'auto' and 'green' or 'red']('auto') .. ' | ' .. aux.color[aux.account_data.theme == 'blizzard' and 'green' or 'red']('blizzard') .. ' | ' .. 
            aux.color[aux.account_data.theme == 'modern' and 'green' or 'red']('modern') .. ' | ' .. 
            aux.color[aux.account_data.theme == 'pfui' and 'green' or 'red']('pfui') .. ' | ' ..
            aux.color[aux.account_data.theme == 'forever' and 'green' or 'red']('forever') .. ']')
		aux.print('- hdb (HearthDB status) | hdb clean (remove old SavedVariables copy of the price history)')
		aux.print('- show hidden [' .. status(aux.account_data.showhidden) .. ']')
		aux.print('- purchase sidebar [' .. status(aux.account_data.purchase_sidebar) .. ']')
		aux.print('- purchase summary [' .. status(aux.account_data.purchase_summary) .. ']')
    end
end
