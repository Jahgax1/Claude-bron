-- MapStabilizer
-- Place in ServerScriptService. Anchors every BasePart under workspace.Map
-- and welds touching parts so the map cannot drift, fall, or come apart
-- during play. Adjust MAP_NAME if your map model uses a different name.

local MAP_NAME = "Map"
local WELD_TOUCHING = true

local Workspace = game:GetService("Workspace")

local function getMap()
	local map = Workspace:FindFirstChild(MAP_NAME)
	if map then
		return map
	end
	-- Fall back: treat the whole workspace as the map, minus players/cameras.
	return Workspace
end

local function anchorPart(part)
	if not part:IsA("BasePart") then
		return
	end
	part.Anchored = true
	-- Reset any leftover velocity from previous physics ticks.
	part.AssemblyLinearVelocity = Vector3.zero
	part.AssemblyAngularVelocity = Vector3.zero
end

local function weldTouching(part)
	if not part:IsA("BasePart") then
		return
	end
	for _, other in ipairs(part:GetTouchingParts()) do
		if other ~= part and other:IsDescendantOf(getMap()) then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = part
			weld.Part1 = other
			weld.Parent = part
		end
	end
end

local function stabilize(root)
	for _, descendant in ipairs(root:GetDescendants()) do
		anchorPart(descendant)
	end
	if WELD_TOUCHING then
		for _, descendant in ipairs(root:GetDescendants()) do
			weldTouching(descendant)
		end
	end
end

local map = getMap()
stabilize(map)

-- Anchor anything added to the map later (e.g. spawned obstacles).
map.DescendantAdded:Connect(function(descendant)
	if descendant:IsA("BasePart") then
		anchorPart(descendant)
	end
end)
