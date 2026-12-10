
local TableUtils = {}

function TableUtils.DeepCopy(original)
	local copy = {}

	for key, value in pairs(original) do
		if type(value) == "table" then
			copy[key] = TableUtils.DeepCopy(value)
		else
			copy[key] = value
		end
	end

	return copy
end

function TableUtils.Merge(first, second)
	local result = TableUtils.DeepCopy(first)

	for key, value in pairs(second) do
		if type(value) == "table"
			and type(result[key]) == "table" then

			result[key] = TableUtils.Merge(
				result[key],
				value
			)
		else
			result[key] = TableUtils.DeepCopy(value)
		end
	end

	return result
end

function TableUtils.Contains(tbl, target)
	for _, value in pairs(tbl) do
		if value == target then
			return true
		end
	end

	return false
end

function TableUtils.Count(tbl)
	local count = 0

	for _ in pairs(tbl) do
		count += 1
	end

	return count
end

return TableUtils
