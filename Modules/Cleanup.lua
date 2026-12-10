
local Cleanup = {}
Cleanup.__index = Cleanup

function Cleanup.new()
	return setmetatable({
		_items = {},
		_destroyed = false
	}, Cleanup)
end

function Cleanup:Add(item)
	assert(not self._destroyed, "Cleanup already destroyed")

	table.insert(self._items, item)

	return item
end

function Cleanup:Remove(item)
	for index, value in ipairs(self._items) do
		if value == item then
			table.remove(self._items, index)
			return true
		end
	end

	return false
end

local function dispose(item)
	if typeof(item) == "RBXScriptConnection" then
		item:Disconnect()
	elseif typeof(item) == "Instance" then
		item:Destroy()
	elseif type(item) == "function" then
		item()
	elseif type(item) == "table" then
		if type(item.Destroy) == "function" then
			item:Destroy()
		elseif type(item.Disconnect) == "function" then
			item:Disconnect()
		end
	end
end

function Cleanup:Destroy()
	if self._destroyed then
		return
	end

	self._destroyed = true

	for index = #self._items, 1, -1 do
		local item = self._items[index]

		local success, err = pcall(dispose, item)

		if not success then
			warn("Cleanup error:", err)
		end
	end

	table.clear(self._items)
end

return Cleanup
