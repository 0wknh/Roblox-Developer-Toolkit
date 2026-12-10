
local AttachmentUtils = {}

function AttachmentUtils.Create(parent, name, position)
	local attachment = Instance.new("Attachment")

	attachment.Name = name or "VFXAttachment"
	attachment.Position = position or Vector3.zero
	attachment.Parent = parent

	return attachment
end

function AttachmentUtils.Find(parent, name)
	return parent:FindFirstChild(name)
end

function AttachmentUtils.GetOrCreate(parent, name, position)
	local existing = parent:FindFirstChild(name)

	if existing and existing:IsA("Attachment") then
		return existing
	end

	return AttachmentUtils.Create(
		parent,
		name,
		position
	)
end

function AttachmentUtils.SetPosition(attachment, position)
	assert(
		attachment:IsA("Attachment"),
		"Expected an Attachment"
	)

	attachment.Position = position
end

return AttachmentUtils
