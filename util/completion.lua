module 'aux.util.completion'

local aux = require 'aux'
local filter_util = require 'aux.util.filter'

function M:complete_filter()
	if IsControlKeyDown() then -- TODO problem is ctrl-v, maybe find a better solution
		return
	end

	local filter_string = this:GetText()

	local completed_filter_string = aux.select(3, strfind(filter_string, '([^;]*)/[^/;]*$'))
	local _, suggestions = filter_util.query(completed_filter_string)

	local start_index, _, current_modifier = strfind(filter_string, '([^/;]*)$')
	current_modifier = current_modifier or ''

	for _, suggestion in ipairs(suggestions) do
		if strsub(strupper(suggestion), 1, strlen(current_modifier)) == strupper(current_modifier) then
			this:SetText(strlower(strsub(filter_string, 1, start_index - 1) ..  suggestion))
			this:HighlightText(strlen(filter_string), -1)
			return
		end
	end
end

function M.complete(candidates, lowercase_names)
	return function(self)
		if IsControlKeyDown() then -- TODO problem is ctrl-v, maybe find a better solution
			return
		end

		local text = self:GetText()

		local t = candidates()
		local length = strlen(text)
		local needle = lowercase_names and strlower(text) or strupper(text)
		for i = 1, getn(t) do
			local candidate = lowercase_names and t[i] or strupper(t[i])
			if strfind(candidate, needle, 1, true) == 1 then
				self:SetText(strlower(t[i]))
				self:HighlightText(length, -1)
				return
			end
		end
	end
end