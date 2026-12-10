
local NumberFormatter = {}

local SUFFIXES = {
	"", "K", "M", "B", "T",
	"Qa", "Qi", "Sx", "Sp",
	"Oc", "No", "Dc"
}

function NumberFormatter.Format(number, decimals)
	assert(type(number) == "number", "Expected a number")

	decimals = decimals or 1

	if number ~= number then
		return "NaN"
	end

	if number == math.huge then
		return "Infinity"
	end

	if number == -math.huge then
		return "-Infinity"
	end

	local sign = number < 0 and "-" or ""
	number = math.abs(number)

	if number < 1000 then
		return sign .. tostring(number)
	end

	local tier = math.floor(math.log10(number) / 3)
	tier = math.min(tier, #SUFFIXES - 1)

	local scaled = number / (1000 ^ tier)

	local formatted = string.format(
		"%." .. decimals .. "f",
		scaled
	)

	return sign .. formatted .. SUFFIXES[tier + 1]
end

return NumberFormatter

