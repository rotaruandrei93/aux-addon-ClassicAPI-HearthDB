module 'aux.util.purchase_summary'

local T = require 'T'
local aux = require 'aux'
local gui = require 'aux.gui'
local money = require 'aux.util.money'

-- Purchase summary data storage
local purchase_summaries, purchase_order = {}, {}
local total_spent, follow_purchase = 0, false
local MIN_HEIGHT, MAX_HEIGHT, SIDEBAR_HEIGHT = 136, 340, 480
local HEADER, FOOTER = 38, 18

-- Purchase summary display frame
local purchase_summary_frame

function M.get_summaries()
	return purchase_summaries
end

function M.clear_summaries()
	T.wipe(purchase_summaries)
	T.wipe(purchase_order)
	total_spent, follow_purchase = 0, false
	if purchase_summary_frame then
		purchase_summary_frame.viewport:SetVerticalScroll(0)
		purchase_summary_frame:Hide()
	end
end

function M.add_purchase(name, texture, quantity, cost)
	if not name then return end

	local summary = purchase_summaries[name]
	if not summary then
		summary = {
			item_name = name, texture = texture or '',
			total_quantity = 0, total_cost = 0, purchase_count = 0
		}
		purchase_summaries[name] = summary
		tinsert(purchase_order, summary)
	elseif purchase_order[table.getn(purchase_order)] ~= summary then
		-- Keep one row per item with the most recent purchase at the bottom.
		for i, entry in ipairs(purchase_order) do
			if entry == summary then
				table.remove(purchase_order, i)
				tinsert(purchase_order, summary)
				break
			end
		end
	end
	summary.total_quantity = summary.total_quantity + (quantity or 0)
	summary.total_cost = summary.total_cost + (cost or 0)
	summary.purchase_count = summary.purchase_count + 1
	total_spent = total_spent + (cost or 0)
	follow_purchase = true
end

function create_purchase_summary_frame()
	if purchase_summary_frame then return purchase_summary_frame end

	purchase_summary_frame = CreateFrame('Frame', 'AuxPurchaseSummary', UIParent)
	purchase_summary_frame:SetWidth(300)
	purchase_summary_frame:SetHeight(100)
	purchase_summary_frame:SetClampedToScreen(true)
	purchase_summary_frame:SetFrameLevel(aux.frame:GetFrameLevel())

	-- Use aux's standard panel styling
	gui.set_panel_style(purchase_summary_frame, 2, 2, 2, 2)
	purchase_summary_frame:Hide()

	-- Title text using aux color scheme
	local title = purchase_summary_frame:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
	title:SetPoint('TOPLEFT', 8, -8)
	title:SetText('Purchase Summary')
	title:SetTextColor(aux.color.label.enabled())
	purchase_summary_frame.title = title

	-- Total spent amount aligned with cost column
	local total_spent_text = purchase_summary_frame:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
	total_spent_text:SetPoint('TOPLEFT', 208, -8)  -- Same x as cost column (200 + 8 offset)
	total_spent_text:SetWidth(80)
	total_spent_text:SetJustifyH('RIGHT')
	total_spent_text:SetTextColor(aux.color.label.enabled())
	purchase_summary_frame.total_spent_text = total_spent_text

	-- Column headers
	local header_item = purchase_summary_frame:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
	header_item:SetPoint('TOPLEFT', title, 'BOTTOMLEFT', 0, -4)
	header_item:SetWidth(150)
	header_item:SetJustifyH('LEFT')
	header_item:SetText('Item')
	header_item:SetTextColor(aux.color.label.enabled())
	purchase_summary_frame.header_item = header_item

	local header_count = purchase_summary_frame:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
	header_count:SetPoint('LEFT', header_item, 'RIGHT', 5, 0)
	header_count:SetWidth(40)
	header_count:SetJustifyH('RIGHT')
	header_count:SetText('Count')
	header_count:SetTextColor(aux.color.label.enabled())
	purchase_summary_frame.header_count = header_count

	local header_cost = purchase_summary_frame:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
	header_cost:SetPoint('LEFT', header_count, 'RIGHT', 5, 0)
	header_cost:SetWidth(80)
	header_cost:SetJustifyH('RIGHT')
	header_cost:SetText('Gold Spent')
	header_cost:SetTextColor(aux.color.label.enabled())
	purchase_summary_frame.header_cost = header_cost

    local frame = purchase_summary_frame
    local viewport = CreateFrame('ScrollFrame', nil, frame)
    viewport:SetPoint('TOPLEFT', 8, -HEADER)
    viewport:SetPoint('BOTTOMRIGHT', -8, FOOTER)
    local body = CreateFrame('Frame', nil, viewport)
    body:SetWidth(280)
    body:SetHeight(1)
    viewport:SetScrollChild(body)
    viewport:EnableMouseWheel(true)
    viewport:SetScript('OnMouseWheel', function()
        this:SetVerticalScroll(math.max(0, math.min(frame.scroll_limit, this:GetVerticalScroll() - arg1 * 32)))
    end)
    frame.viewport, frame.body = viewport, body
    local hint = frame:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
    hint:SetPoint('BOTTOM', 0, 2)
    hint:SetText('Scroll for more')
    frame.scroll_hint = hint

	-- Storage for row frames
	purchase_summary_frame.rows = {}
	return purchase_summary_frame
end

function M.update_display()
	if not aux.account_data.purchase_summary or not purchase_order[1] then
		if purchase_summary_frame then purchase_summary_frame:Hide() end
		return
	end
	local frame = create_purchase_summary_frame()
	-- Update total spent display aligned with cost column
	if total_spent > 0 then
		-- Drop copper when displaying gold amounts (same logic as cost column)
		local total_string
		if total_spent >= 10000 then  -- 1 gold = 10000 copper
			-- For gold amounts, round to silver and hide copper
			local rounded_total = aux.round(total_spent / 100) * 100  -- Round to nearest silver
			total_string = money.to_string(rounded_total, nil, true)
		else
			total_string = money.to_string(total_spent, nil, true)  -- Show full amount for smaller values
		end
		frame.total_spent_text:SetText(total_string)
		frame.total_spent_text:Show()
	else
		frame.total_spent_text:Hide()
	end

	-- Clear existing row frames
	for _, row in frame.rows do
		row:Hide()
	end

	local content_height = 0
	for row_count, summary in ipairs(purchase_order) do
		local item_name = summary.item_name

		-- Create new row frame if needed
		if not frame.rows[row_count] then
			local row = CreateFrame('Frame', nil, frame.body)
			row:SetHeight(14)
			row:SetWidth(280)  -- Reduced width

			-- Item name column
			local item_text = row:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
			item_text:SetPoint('TOPLEFT', row, 'TOPLEFT', 0, 0)
			item_text:SetWidth(150)
			item_text:SetJustifyH('LEFT')
			item_text:SetTextColor(aux.color.text.enabled())
			row.item_text = item_text

			-- Count column
			local count_text = row:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
			count_text:SetPoint('TOPLEFT', row, 'TOPLEFT', 155, 0)  -- 150 + 5 spacing
			count_text:SetWidth(40)
			count_text:SetJustifyH('RIGHT')
			count_text:SetTextColor(aux.color.text.enabled())
			row.count_text = count_text

			-- Cost column
			local cost_text = row:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
			cost_text:SetPoint('TOPLEFT', row, 'TOPLEFT', 200, 0)  -- 155 + 40 + 5 spacing
			cost_text:SetWidth(80)
			cost_text:SetJustifyH('RIGHT')
			cost_text:SetTextColor(aux.color.text.enabled())
			row.cost_text = cost_text

			frame.rows[row_count] = row
		end

		local row = frame.rows[row_count]

		row:ClearAllPoints()
		-- Position each row inside the scroll child.
		if row_count == 1 then
			row:SetPoint('TOPLEFT', frame.body, 'TOPLEFT', 0, 0)
		else
			row:SetPoint('TOPLEFT', frame.rows[row_count - 1], 'BOTTOMLEFT', 0, 0)
		end

		-- Set the text content
		row.item_text:SetText(item_name)
		row.count_text:SetText(summary.total_quantity .. 'x')

		-- Drop copper when displaying gold amounts
		local cost = summary.total_cost or 0
		local cost_string
		if cost >= 10000 then  -- 1 gold = 10000 copper
			-- For gold amounts, round to silver and hide copper
			local rounded_cost = aux.round(cost / 100) * 100  -- Round to nearest silver
			cost_string = money.to_string(rounded_cost, nil, true)
		else
			cost_string = money.to_string(cost, nil, true)  -- Show full amount for smaller values
		end
		row.cost_text:SetText(cost_string)

		-- Wrapped names need their full height before the next row is anchored.
		local row_height = math.max(14, row.item_text:GetHeight(), row.count_text:GetHeight(), row.cost_text:GetHeight()) + 2
		row:SetHeight(row_height)
		content_height = content_height + row_height

		row:Show()
	end

    local anchor = aux.frame
    local root_scale = UIParent:GetEffectiveScale()
    local scale = anchor:GetEffectiveScale() / root_scale
    local left = (anchor:GetLeft() or 0) * scale
    local right = (anchor:GetRight() or 0) * scale
    local top = (anchor:GetTop() or 0) * scale
    local screen_width, screen_height = UIParent:GetWidth(), UIParent:GetHeight()
    local gap = gui.blizzard_skin() and 9 or gui.is_forever() and gui.FOREVER_TITLE + 6 or 2
    local above = screen_height - top - gap - 4
    local max_height = math.min(MAX_HEIGHT, above)
    local side = aux.account_data.purchase_sidebar or above < MIN_HEIGHT
    frame:ClearAllPoints()
    if side and right + 316 <= screen_width then
        frame:SetPoint('TOPLEFT', anchor, 'TOPRIGHT', 16, 0)
        max_height = math.min(SIDEBAR_HEIGHT, screen_height - 24)
    elseif side and left >= 316 then
        frame:SetPoint('TOPRIGHT', anchor, 'TOPLEFT', -16, 0)
        max_height = math.min(SIDEBAR_HEIGHT, screen_height - 24)
    else
        local below = (anchor:GetBottom() or 0) * scale - 36
        if above < MIN_HEIGHT and below > above then
            frame:SetPoint('TOP', anchor, 'BOTTOM', 0, -32)
            max_height = math.min(MAX_HEIGHT, below)
        else
            frame:SetPoint('BOTTOM', anchor, 'TOP', 0, gap)
        end
    end

    local full_height = HEADER + content_height + FOOTER
    local height = math.max(84, math.min(max_height, math.max(MIN_HEIGHT, full_height)))
    frame:SetHeight(height)
    frame.body:SetHeight(content_height)
    frame.scroll_limit = math.max(0, full_height - height)
    if frame.scroll_limit > 0 then frame.scroll_hint:Show() else frame.scroll_hint:Hide() end
    frame:Show()

    -- Recalculate the scroll range after resizing, before following a new row.
    local viewport = frame.viewport
    viewport:UpdateScrollChildRect()
    local offset = follow_purchase and frame.scroll_limit or math.min(viewport:GetVerticalScroll(), frame.scroll_limit)
    viewport:SetVerticalScroll(offset)
    follow_purchase = false
end

function M.refresh_sidebar()
    if aux.frame and aux.frame:IsVisible() then
        update_display()
    end
end

function M.hide()
	if purchase_summary_frame then
		purchase_summary_frame:Hide()
	end
end

-- Set up handlers - use direct function references instead of M.
function aux.handle.CLOSE()
	clear_summaries()
end
