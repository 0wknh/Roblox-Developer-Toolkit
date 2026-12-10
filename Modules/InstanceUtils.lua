
local InstanceUtils = {}

function InstanceUtils.Find(parent, name, recursive)
	return parent:FindFirstChild(name, recursive or false)
end

function InstanceUtils.FindClass(parent, className)
	for _, child in ipairs(parent:GetDescendants()) do
		if child.ClassName == className then
			return child
		end
	end

	return nil
end

function InstanceUtils.GetOrCreate(parent, className, name)
	local existing = parent:FindFirstChild(name)

	if existing then
		assert(
			existing.ClassName == className,
			"Existing instance has the wrong class"
		)

		return existing
	end

	local instance = Instance.new(className)
	instance.Name = name
	instance.Parent = parent

	return instance
end

function InstanceUtils.SafeDestroy(instance)
	if instance and instance.Parent then
		instance:Destroy()
	end
end

return InstanceUtils
