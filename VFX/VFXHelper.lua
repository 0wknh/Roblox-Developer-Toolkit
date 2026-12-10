
local VFXHelper = {}

function VFXHelper.SetEnabled(object, enabled)
	for _, descendant in ipairs(object:GetDescendants()) do
		if descendant:IsA("ParticleEmitter")
			or descendant:IsA("Trail")
			or descendant:IsA("Beam") then

			descendant.Enabled = enabled
		end
	end
end

function VFXHelper.Emit(object, amount)
	amount = amount or 1

	for _, descendant in ipairs(object:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			descendant:Emit(amount)
		end
	end
end

function VFXHelper.SetRate(object, rate)
	for _, descendant in ipairs(object:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			descendant.Rate = rate
		end
	end
end

function VFXHelper.GetEmitters(object)
	local emitters = {}

	for _, descendant in ipairs(object:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			table.insert(emitters, descendant)
		end
	end

	return emitters
end

function VFXHelper.Clear(object)
	for _, descendant in ipairs(object:GetDescendants()) do
		if descendant:IsA("ParticleEmitter") then
			descendant:Clear()
		end
	end
end

return VFXHelper
