-- Mesh Tri Count
-- Local Studio plugin: displays the triangle count for selected MeshParts.
-- Install: Plugins > Save as Local Plugin (select this Script in Explorer).

assert(plugin, "Mesh Tri Count must run as a Studio plugin")

local Selection = game:GetService("Selection")
local AssetService = game:GetService("AssetService")

local toolbar = plugin:CreateToolbar("Mesh Stats")
local toggleButton = toolbar:CreateButton(
	"MeshTriCount",
	"Show triangle count for the selected mesh",
	""
)
toggleButton.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(
	Enum.InitialDockState.Right,
	false,
	false,
	280,
	150,
	220,
	120
)

local widget = plugin:CreateDockWidgetPluginGuiAsync("MeshTriCountWidget", widgetInfo)
widget.Title = "Mesh Tri Count"
toggleButton:SetActive(widget.Enabled)

local background = Color3.fromRGB(35, 37, 40)
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.BackgroundColor3 = background
panel.BorderSizePixel = 0
panel.Size = UDim2.fromScale(1, 1)
panel.Parent = widget

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 14)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 16)
padding.PaddingRight = UDim.new(0, 16)
padding.Parent = panel

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Vertical
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)
layout.Parent = panel

local heading = Instance.new("TextLabel")
heading.Name = "Heading"
heading.BackgroundTransparency = 1
heading.Size = UDim2.new(1, 0, 0, 18)
heading.Font = Enum.Font.GothamMedium
heading.Text = "SELECTED MESH"
heading.TextColor3 = Color3.fromRGB(170, 175, 182)
heading.TextSize = 11
heading.TextXAlignment = Enum.TextXAlignment.Left
heading.LayoutOrder = 1
heading.Parent = panel

local countLabel = Instance.new("TextLabel")
countLabel.Name = "TriangleCount"
countLabel.BackgroundTransparency = 1
countLabel.Size = UDim2.new(1, 0, 0, 40)
countLabel.Font = Enum.Font.GothamBold
countLabel.Text = "—"
countLabel.TextColor3 = Color3.fromRGB(242, 145, 48)
countLabel.TextSize = 30
countLabel.TextXAlignment = Enum.TextXAlignment.Left
countLabel.LayoutOrder = 2
countLabel.Parent = panel

local detailLabel = Instance.new("TextLabel")
detailLabel.Name = "Details"
detailLabel.BackgroundTransparency = 1
detailLabel.Size = UDim2.new(1, 0, 0, 34)
detailLabel.Font = Enum.Font.Gotham
detailLabel.Text = "Select a MeshPart to inspect"
detailLabel.TextColor3 = Color3.fromRGB(195, 198, 204)
detailLabel.TextSize = 12
detailLabel.TextWrapped = true
detailLabel.TextXAlignment = Enum.TextXAlignment.Left
detailLabel.TextYAlignment = Enum.TextYAlignment.Top
detailLabel.LayoutOrder = 3
detailLabel.Parent = panel

local refreshId = 0

local function collectMeshes()
	local found = {}
	local seen = {}

	local function add(instance)
		if instance:IsA("MeshPart") and not seen[instance] then
			seen[instance] = true
			table.insert(found, instance)
		end
	end

	for _, selected in ipairs(Selection:Get()) do
		add(selected)
		for _, descendant in ipairs(selected:GetDescendants()) do
			add(descendant)
		end
	end

	return found
end

local function countTriangles(meshPart)
	-- EditableMesh gives access to the source mesh faces. Triangulate first
	-- because imported meshes may contain quads.
	local editableMesh = AssetService:CreateEditableMeshAsync(meshPart.MeshContent)
	if not editableMesh then
		return nil, "Studio could not load this mesh"
	end

	local ok, result = pcall(function()
		editableMesh:Triangulate()
		return #editableMesh:GetFaces()
	end)

	editableMesh:Destroy()

	if not ok then
		return nil, tostring(result)
	end

	return result
end

local function formatNumber(value)
	local digits = tostring(value)
	local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if grouped:sub(1, 1) == "," then
		grouped = grouped:sub(2)
	end
	return grouped
end
local function updateDisplay()
	refreshId += 1
	local thisRefresh = refreshId
	local meshes = collectMeshes()

	if #meshes == 0 then
		countLabel.Text = "—"
		detailLabel.Text = "Select a MeshPart or a Model containing MeshParts"
		return
	end

	countLabel.Text = "…"
	detailLabel.Text = "Counting " .. tostring(#meshes) .. " mesh" .. (#meshes == 1 and "" or "es")

	task.spawn(function()
		local total = 0

		for _, meshPart in ipairs(meshes) do
			if thisRefresh ~= refreshId then
				return
			end

			local ok, count, err = pcall(countTriangles, meshPart)
			if thisRefresh ~= refreshId then
				return
			end

			if not ok then
				countLabel.Text = "—"
				detailLabel.Text = "Could not read mesh: " .. tostring(count)
				return
			elseif count == nil then
				countLabel.Text = "—"
				detailLabel.Text = err or "Could not read this mesh"
				return
			end

			total += count
		end

		countLabel.Text = formatNumber(total)
		detailLabel.Text = #meshes == 1 and meshes[1].Name or (tostring(#meshes) .. " MeshParts selected")
	end)
end

Selection.SelectionChanged:Connect(updateDisplay)

widget:GetPropertyChangedSignal("Enabled"):Connect(function()
	toggleButton:SetActive(widget.Enabled)
	if widget.Enabled then
		updateDisplay()
	end
end)

toggleButton.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)

updateDisplay()



