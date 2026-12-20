-- ============================================================
--  KEY SYSTEM (your protection block — kept as-is)
-- ============================================================
local ProtectionConfig = {
    SecretKey = "Molol22",
    HubName = "AlmoHub"
}

if not _G[ProtectionConfig.SecretKey] then
    local player = game:GetService("Players").LocalPlayer
    if player then
        player:Kick("\n🛡️ Unauthorized Execution 🛡️\n\nPlease use the official Key System to run " .. ProtectionConfig.HubName)
    end
    return
end

print(ProtectionConfig.HubName .. " Loaded Successfully!")

-- ============================================================
--  Modern Panel UI + Aimbot + ESP (mouse keybinds + tracers)
--  Single LocalScript. Place in StarterPlayer > StarterPlayerScripts
-- ============================================================

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Workspace        = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

-- ============================================================
--  THEME
-- ============================================================
local THEME = {
	background = Color3.fromRGB(22, 22, 27),
	surface    = Color3.fromRGB(31, 31, 38),
	accent     = Color3.fromRGB(88, 101, 242),
	text       = Color3.fromRGB(232, 232, 238),
	textMuted  = Color3.fromRGB(138, 138, 152),
	stroke     = Color3.fromRGB(48, 48, 60),
	toggleOff  = Color3.fromRGB(56, 56, 68),
	danger     = Color3.fromRGB(200, 60, 60),
}

-- ============================================================
--  SETTINGS
-- ============================================================
local Settings = {
	Aimbot = {
		Enabled    = false,
		HoldToAim  = false,
		Keybind    = Enum.KeyCode.E,   -- can be KeyCode OR mouse button (set in UI)
		FOV        = 200,
		Smoothness = 2,
	},
	ESP = {
		Enabled      = false,
		Box          = false,
		Name         = false,
		Health       = false,
		Distance     = false,
		Tracers      = false,
		TracerOrigin = "Bottom",      -- "Bottom" or "Center"
	},
	Misc = {
		ShowFOVCircle = true,
		ToggleKey     = Enum.KeyCode.RightShift,
	},
}

-- ============================================================
--  HELPERS
-- ============================================================
local function make(class, props)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	return inst
end

local function addCorner(inst, radius)
	return make("UICorner", { CornerRadius = radius, Parent = inst })
end

local function addStroke(inst, color, thickness)
	return make("UIStroke", { Color = color, Thickness = thickness, Parent = inst })
end

local function tween(inst, time, goal)
	TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end

-- Binding helpers: support Enum.KeyCode and Enum.UserInputType (mouse buttons)
local function bindingName(b)
	if b == nil then return "?" end
	if b == Enum.UserInputType.MouseButton1 then return "LMB" end
	if b == Enum.UserInputType.MouseButton2 then return "RMB" end
	if b == Enum.UserInputType.MouseButton3 then return "MMB" end
	return b.Name
end

local function isBindingHeld(b)
	if b == nil then return false end
	local ok, res = pcall(function()
		if b.EnumType == Enum.KeyCode then
			return UserInputService:IsKeyDown(b)
		elseif b.EnumType == Enum.UserInputType then
			return UserInputService:IsMouseButtonPressed(b)
		end
		return false
	end)
	return ok and res
end

local function inputMatchesBinding(input, b)
	if b == nil then return false end
	if b.EnumType == Enum.KeyCode then
		return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == b
	elseif b.EnumType == Enum.UserInputType then
		return input.UserInputType == b
	end
	return false
end

-- Simple team check: if you're on a team, teammates are skipped.
-- If you're not on a team (FFA), everyone is fair game.
local function isEnemy(plr)
	if plr == LocalPlayer then return false end
	if LocalPlayer.Team == nil then return true end
	return plr.Team ~= LocalPlayer.Team
end

local function getAliveCharacter(plr)
	local char = plr.Character
	if not char then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	return char, hum
end

-- ============================================================
--  ROOT WINDOW
-- ============================================================
local screenGui = make("ScreenGui", {
	Name = "AlmoHub",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
	DisplayOrder = 10,
	Parent = PlayerGui,
})

local window = make("Frame", {
	Name = "Window",
	Size = UDim2.fromOffset(360, 420),
	Position = UDim2.new(0.5, -180, 0.5, -210),
	BackgroundColor3 = THEME.background,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Parent = screenGui,
})
addCorner(window, UDim.new(0, 10))
addStroke(window, THEME.stroke, 1)

-- ============================================================
--  TITLE BAR
-- ============================================================
local titleBar = make("Frame", {
	Name = "TitleBar",
	Size = UDim2.new(1, 0, 0, 42),
	BackgroundTransparency = 1,
	Parent = window,
})

local dragArea = make("Frame", {
	Name = "DragArea",
	Size = UDim2.new(1, -44, 1, 0),
	BackgroundTransparency = 1,
	Parent = titleBar,
})

make("TextLabel", {
	Size = UDim2.new(1, -16, 1, 0),
	Position = UDim2.new(0, 16, 0, 0),
	BackgroundTransparency = 1,
	Text = "Panel",
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextColor3 = THEME.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = dragArea,
})

local closeButton = make("TextButton", {
	Name = "Close",
	Size = UDim2.fromOffset(28, 28),
	Position = UDim2.new(1, -38, 0.5, -14),
	BackgroundColor3 = THEME.surface,
	Text = "×",
	TextColor3 = THEME.textMuted,
	Font = Enum.Font.GothamBold,
	TextSize = 20,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	Parent = titleBar,
})
addCorner(closeButton, UDim.new(0, 6))

closeButton.MouseEnter:Connect(function()
	tween(closeButton, 0.15, { BackgroundColor3 = THEME.danger, TextColor3 = Color3.new(1, 1, 1) })
end)
closeButton.MouseLeave:Connect(function()
	tween(closeButton, 0.15, { BackgroundColor3 = THEME.surface, TextColor3 = THEME.textMuted })
end)
closeButton.MouseButton1Click:Connect(function()
	screenGui.Enabled = false
end)

-- ============================================================
--  DRAGGING
-- ============================================================
local dragging, dragStart, startPos = false, nil, nil

dragArea.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging  = true
		dragStart = input.Position
		startPos  = window.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - dragStart
		window.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

-- ============================================================
--  TAB BAR + CONTENT
-- ============================================================
local tabBar = make("Frame", {
	Name = "TabBar",
	Size = UDim2.new(1, -20, 0, 34),
	Position = UDim2.new(0, 10, 0, 50),
	BackgroundColor3 = THEME.surface,
	BorderSizePixel = 0,
	Parent = window,
})
addCorner(tabBar, UDim.new(0, 8))
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 4),
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = tabBar,
})
make("UIPadding", { PaddingLeft = UDim.new(0, 4), Parent = tabBar })

local content = make("Frame", {
	Name = "Content",
	Size = UDim2.new(1, -20, 1, -102),
	Position = UDim2.new(0, 10, 0, 92),
	BackgroundTransparency = 1,
	Parent = window,
})

local tabButtons, pages = {}, {}

local function switchTab(name)
	for n, page in pairs(pages) do page.Visible = (n == name) end
	for n, btn in pairs(tabButtons) do
		local active = (n == name)
		btn.BackgroundColor3 = active and THEME.accent or THEME.surface
		btn.TextColor3       = active and Color3.new(1, 1, 1) or THEME.textMuted
	end
end

local function createTab(name, order)
	local btn = make("TextButton", {
		Name = name,
		Size = UDim2.new(0, 105, 1, 0),
		BackgroundColor3 = THEME.surface,
		Text = name,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = THEME.textMuted,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		LayoutOrder = order,
		Parent = tabBar,
	})
	addCorner(btn, UDim.new(0, 6))
	tabButtons[name] = btn

	btn.MouseButton1Click:Connect(function()
		switchTab(name)
	end)

	local page = make("ScrollingFrame", {
		Name = name,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = THEME.accent,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		Parent = content,
	})
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page })
	make("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), Parent = page })
	pages[name] = page
	return page
end

-- ============================================================
--  WIDGETS
-- ============================================================
local function makeAdder()
	local i = 0
	return function(inst) i = i + 1; inst.LayoutOrder = i; return inst end
end

local function createSection(parent, text)
	return make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = text:upper(),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = THEME.textMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

local function createToggle(parent, text, default, callback)
	local row = make("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = THEME.surface,
		BorderSizePixel = 0,
		Parent = parent,
	})
	addCorner(row, UDim.new(0, 6))
	make("TextLabel", {
		Size = UDim2.new(1, -70, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local switch = make("Frame", {
		Size = UDim2.fromOffset(38, 20),
		Position = UDim2.new(1, -50, 0.5, -10),
		BackgroundColor3 = THEME.toggleOff,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(switch, UDim.new(1, 0))
	local knob = make("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(0, 2, 0.5, -8),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = switch,
	})
	addCorner(knob, UDim.new(1, 0))
	local button = make("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	local state = default
	local function apply(animate)
		local goalSwitch = state and THEME.accent or THEME.toggleOff
		local goalPos    = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
		if animate then
			tween(switch, 0.15, { BackgroundColor3 = goalSwitch })
			tween(knob,   0.15, { Position = goalPos })
		else
			switch.BackgroundColor3 = goalSwitch
			knob.Position = goalPos
		end
	end
	apply(false)
	button.MouseButton1Click:Connect(function()
		state = not state
		apply(true)
		if callback then callback(state) end
	end)
	return row
end

local function createSlider(parent, text, min, max, default, decimals, callback)
	local row = make("Frame", {
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundColor3 = THEME.surface,
		BorderSizePixel = 0,
		Parent = parent,
	})
	addCorner(row, UDim.new(0, 6))
	make("TextLabel", {
		Size = UDim2.new(1, -60, 0, 18),
		Position = UDim2.new(0, 12, 0, 4),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local valueLabel = make("TextLabel", {
		Size = UDim2.new(0, 50, 0, 18),
		Position = UDim2.new(1, -62, 0, 4),
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = THEME.textMuted,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
	local track = make("Frame", {
		Size = UDim2.new(1, -24, 0, 6),
		Position = UDim2.new(0, 12, 0, 30),
		BackgroundColor3 = THEME.toggleOff,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(track, UDim.new(1, 0))
	local fill = make("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = THEME.accent,
		BorderSizePixel = 0,
		Parent = track,
	})
	addCorner(fill, UDim.new(1, 0))
	local knob = make("Frame", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.new(0, -6, 0.5, -6),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = track,
	})
	addCorner(knob, UDim.new(1, 0))
	local value = default
	local function fmt(v)
		if decimals then return string.format("%.1f", v) end
		return tostring(math.floor(v + 0.5))
	end
	local function apply()
		local t = (value - min) / (max - min)
		fill.Size = UDim2.new(t, 0, 1, 0)
		knob.Position = UDim2.new(t, -6, 0.5, -6)
		valueLabel.Text = fmt(value)
	end
	apply()

	local draggingSlider = false
	local function updateFromX(absX)
		local absPos, absSize = track.AbsolutePosition.X, track.AbsoluteSize.X
		local t = math.clamp((absX - absPos) / absSize, 0, 1)
		value = min + (max - min) * t
		if not decimals then value = math.floor(value + 0.5) end
		apply()
		if callback then callback(value) end
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = true
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = false
		end
	end)
	return row
end

local function createCycler(parent, text, options, default, callback)
	local row = make("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = THEME.surface,
		BorderSizePixel = 0,
		Parent = parent,
	})
	addCorner(row, UDim.new(0, 6))
	make("TextLabel", {
		Size = UDim2.new(1, -110, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(94, 24),
		Position = UDim2.new(1, -104, 0.5, -12),
		BackgroundColor3 = THEME.toggleOff,
		Text = default,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = THEME.text,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(btn, UDim.new(0, 5))

	local index = 1
	for i, opt in ipairs(options) do
		if opt == default then index = i; break end
	end
	btn.MouseButton1Click:Connect(function()
		index = index % #options + 1
		btn.Text = options[index]
		if callback then callback(options[index]) end
	end)
	return row
end

local capturingKey = false

local function createKeybind(parent, text, defaultKey, callback)
	local row = make("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = THEME.surface,
		BorderSizePixel = 0,
		Parent = parent,
	})
	addCorner(row, UDim.new(0, 6))
	make("TextLabel", {
		Size = UDim2.new(1, -110, 1, 0),
		Position = UDim2.new(0, 12, 0, 0),
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(84, 24),
		Position = UDim2.new(1, -94, 0.5, -12),
		BackgroundColor3 = THEME.toggleOff,
		Text = bindingName(defaultKey),
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = THEME.text,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = row,
	})
	addCorner(btn, UDim.new(0, 5))
	local listening = false
	btn.MouseButton1Click:Connect(function()
		listening = true
		capturingKey = true
		btn.Text = "..."
		btn.BackgroundColor3 = THEME.accent
	end)
	UserInputService.InputBegan:Connect(function(input)
		if not listening then return end
		local captured = nil
		if input.UserInputType == Enum.UserInputType.Keyboard then
			captured = input.KeyCode
		elseif string.sub(input.UserInputType.Name, 1, 11) == "MouseButton" then
			captured = input.UserInputType
		end
		if captured ~= nil then
			listening = false
			capturingKey = false
			btn.Text = bindingName(captured)
			btn.BackgroundColor3 = THEME.toggleOff
			if callback then callback(captured) end
		end
	end)
	return row
end

-- ============================================================
--  PAGES
-- ============================================================
local aimbotPage = createTab("Aimbot", 1)
local espPage    = createTab("ESP",    2)
local miscPage   = createTab("Misc",   3)

-- ---------- AIMBOT ----------
do
	local add = makeAdder()
	add(createSection(aimbotPage, "Aim Assist"))
	add(createToggle(aimbotPage, "Enable Aimbot", Settings.Aimbot.Enabled, function(v) Settings.Aimbot.Enabled = v end))
	add(createToggle(aimbotPage, "Hold Key to Aim", Settings.Aimbot.HoldToAim, function(v) Settings.Aimbot.HoldToAim = v end))
	add(createKeybind(aimbotPage, "Aim Keybind", Settings.Aimbot.Keybind, function(key) Settings.Aimbot.Keybind = key end))
	add(createSection(aimbotPage, "Targeting"))
	add(createSlider(aimbotPage, "FOV Radius", 40, 400, Settings.Aimbot.FOV, false, function(v)
		Settings.Aimbot.FOV = v
		updateFOVCircle()
	end))
	add(createSlider(aimbotPage, "Smoothness", 1, 20, Settings.Aimbot.Smoothness, true, function(v)
		Settings.Aimbot.Smoothness = v
	end))
	add(createSection(aimbotPage, "Team Check"))
	add(make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = THEME.surface,
		BorderSizePixel = 0,
		Text = "  Auto: teammates skipped if you're on a team.",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = THEME.textMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = aimbotPage,
	}))
end

-- ---------- ESP ----------
do
	local add = makeAdder()
	add(createSection(espPage, "Visuals"))
	add(createToggle(espPage, "Enable ESP", Settings.ESP.Enabled, function(v) Settings.ESP.Enabled = v end))
	add(createSection(espPage, "Elements"))
	add(createToggle(espPage, "Box",        Settings.ESP.Box,      function(v) Settings.ESP.Box = v end))
	add(createToggle(espPage, "Name",       Settings.ESP.Name,     function(v) Settings.ESP.Name = v end))
	add(createToggle(espPage, "Health Bar", Settings.ESP.Health,   function(v) Settings.ESP.Health = v end))
	add(createToggle(espPage, "Distance",   Settings.ESP.Distance, function(v) Settings.ESP.Distance = v end))
	add(createToggle(espPage, "Tracers",    Settings.ESP.Tracers,  function(v) Settings.ESP.Tracers = v end))
	add(createCycler(espPage, "Tracer Origin", { "Bottom", "Center" }, Settings.ESP.TracerOrigin, function(v)
		Settings.ESP.TracerOrigin = v
	end))
	add(createSection(espPage, "Team Check"))
	add(make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = THEME.surface,
		BorderSizePixel = 0,
		Text = "  Auto: teammates hidden if you're on a team.",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = THEME.textMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = espPage,
	}))
end

-- ---------- MISC ----------
do
	local add = makeAdder()
	add(createSection(miscPage, "Interface"))
	add(createToggle(miscPage, "Show Aimbot FOV Circle", Settings.Misc.ShowFOVCircle, function(v)
		Settings.Misc.ShowFOVCircle = v
		updateFOVCircle()
	end))
	add(createKeybind(miscPage, "Toggle UI Key", Settings.Misc.ToggleKey, function(key)
		Settings.Misc.ToggleKey = key
	end))
	add(createSection(miscPage, "Info"))
	add(make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = THEME.surface,
		BorderSizePixel = 0,
		Text = "  Aimbot: FOV + smoothness, mouse or key bind.\n  ESP: box, name, health, distance, tracers.",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = THEME.textMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = miscPage,
	}))
end

switchTab("Aimbot")

-- ============================================================
--  FOV CIRCLE
-- ============================================================
local fovGui = make("ScreenGui", {
	Name = "AimbotFOV",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 2,
	Parent = PlayerGui,
})

local fovCircle = make("Frame", {
	Name = "Circle",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	BackgroundTransparency = 1,
	Size = UDim2.fromOffset(Settings.Aimbot.FOV * 2, Settings.Aimbot.FOV * 2),
	Visible = false,
	Parent = fovGui,
})
addCorner(fovCircle, UDim.new(1, 0))
addStroke(fovCircle, THEME.accent, 1.5)

function updateFOVCircle()
	fovCircle.Size = UDim2.fromOffset(Settings.Aimbot.FOV * 2, Settings.Aimbot.FOV * 2)
	fovCircle.Visible = Settings.Misc.ShowFOVCircle
end
updateFOVCircle()

-- ============================================================
--  TARGET INDICATOR
-- ============================================================
local targetGui = make("ScreenGui", {
	Name = "AimbotTarget",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 3,
	Parent = PlayerGui,
})

local targetDot = make("Frame", {
	Size = UDim2.fromOffset(8, 8),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Color3.fromRGB(255, 80, 80),
	BorderSizePixel = 0,
	Visible = false,
	Parent = targetGui,
})
addCorner(targetDot, UDim.new(1, 0))
addStroke(targetDot, Color3.new(1, 1, 1), 1)

-- ============================================================
--  AIMBOT LOGIC
-- ============================================================
local function getAimTarget()
	local cam = Workspace.CurrentCamera
	if not cam then return nil end
	local vp = cam.ViewportSize
	local center = vp / 2
	local best, bestDist = nil, Settings.Aimbot.FOV

	for _, plr in ipairs(Players:GetPlayers()) do
		if isEnemy(plr) then
			local char, hum = getAliveCharacter(plr)
			if char and hum then
				local part = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
				if part then
					local sp = cam:WorldToViewportPoint(part.Position)
					if sp.Z > 0 then
						local dx = sp.X - center.X
						local dy = sp.Y - center.Y
						local dist = math.sqrt(dx * dx + dy * dy)
						if dist < bestDist then
							best = part
							bestDist = dist
						end
					end
				end
			end
		end
	end
	return best
end

local function onAimStep()
	if not Settings.Aimbot.Enabled then
		targetDot.Visible = false
		return
	end
	if Settings.Aimbot.HoldToAim and not isBindingHeld(Settings.Aimbot.Keybind) then
		targetDot.Visible = false
		return
	end

	local cam = Workspace.CurrentCamera
	if not cam then return end

	local target = getAimTarget()
	if not target then
		targetDot.Visible = false
		return
	end

	local sp = cam:WorldToViewportPoint(target.Position)
	if sp.Z > 0 then
		targetDot.Visible  = true
		targetDot.Position = UDim2.fromOffset(sp.X, sp.Y)
	else
		targetDot.Visible = false
	end

	local goal = CFrame.new(cam.CFrame.Position, target.Position)
	local alpha = 1 / math.max(Settings.Aimbot.Smoothness, 1)
	cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(alpha, 0, 1))
end

RunService:BindToRenderStep("AimAssist", Enum.RenderPriority.Last.Value, onAimStep)

-- ============================================================
--  ESP LOGIC
-- ============================================================
local espGui = make("ScreenGui", {
	Name = "ESP",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 1,
	Parent = PlayerGui,
})

local espCache = {}

local function buildESPEntry(plr)
	local container = make("Frame", {
		Name = plr.Name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
		Parent = espGui,
	})
	local stroke = addStroke(container, Color3.fromRGB(255, 90, 90), 1.5)

	local nameLabel = make("TextLabel", {
		Name = "Name",
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.new(0, 0, 0, -16),
		BackgroundTransparency = 1,
		Text = plr.Name,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.6,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = container,
	})

	local healthBg = make("Frame", {
		Name = "HealthBg",
		Size = UDim2.new(0, 3, 1, 0),
		Position = UDim2.new(0, -7, 0, 0),
		BackgroundColor3 = Color3.fromRGB(40, 40, 40),
		BorderSizePixel = 0,
		Parent = container,
	})

	local healthFill = make("Frame", {
		Name = "HealthFill",
		Size = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(80, 220, 110),
		BorderSizePixel = 0,
		Parent = healthBg,
	})

	local distLabel = make("TextLabel", {
		Name = "Distance",
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.new(0, 0, 1, 2),
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(220, 220, 220),
		TextStrokeTransparency = 0.6,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = container,
	})

	local tracer = make("Frame", {
		Name = "Tracer_" .. plr.Name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 90, 90),
		BorderSizePixel = 0,
		Visible = false,
		Active = false,
		Parent = espGui,
	})

	return {
		container = container, stroke = stroke, nameLabel = nameLabel,
		healthBg = healthBg, healthFill = healthFill, distLabel = distLabel,
		tracer = tracer,
	}
end

Players.PlayerRemoving:Connect(function(plr)
	local entry = espCache[plr]
	if entry then
		entry.container:Destroy()
		if entry.tracer then entry.tracer:Destroy() end
		espCache[plr] = nil
	end
end)

local function updateESP()
	for _, entry in pairs(espCache) do
		entry.container.Visible = false
		if entry.tracer then entry.tracer.Visible = false end
	end
	if not Settings.ESP.Enabled then return end

	local cam = Workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize

	for _, plr in ipairs(Players:GetPlayers()) do
		if isEnemy(plr) then
			local char, hum = getAliveCharacter(plr)
			if char and hum then
				local hrp = char:FindFirstChild("HumanoidRootPart")
				if hrp then
					local entry = espCache[plr]
					if not entry then
						entry = buildESPEntry(plr)
						espCache[plr] = entry
					end

					local bbOk, cf, size = pcall(function()
						return char:GetBoundingBox()
					end)
					if bbOk and cf then
						local topScreen    = cam:WorldToViewportPoint(cf.Position + Vector3.new(0, size.Y * 0.5, 0))
						local bottomScreen = cam:WorldToViewportPoint(cf.Position - Vector3.new(0, size.Y * 0.5, 0))

						if topScreen.Z > 0 and bottomScreen.Z > 0 then
							local height = bottomScreen.Y - topScreen.Y
							if height > 6 then
								local width = height * 0.5
								entry.container.Visible  = true
								entry.container.Position = UDim2.fromOffset(topScreen.X - width * 0.5, topScreen.Y)
								entry.container.Size     = UDim2.fromOffset(width, height)
								entry.stroke.Enabled     = Settings.ESP.Box
								entry.nameLabel.Visible  = Settings.ESP.Name
								entry.nameLabel.Text     = plr.Name
								entry.healthBg.Visible   = Settings.ESP.Health
								entry.healthFill.Size    = UDim2.new(1, 0, math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1), 0)
								entry.distLabel.Visible  = Settings.ESP.Distance
								entry.distLabel.Text     = tostring(math.floor((cam.CFrame.Position - hrp.Position).Magnitude)) .. "m"

								-- Tracers
								if Settings.ESP.Tracers and entry.tracer then
									local origin
									if Settings.ESP.TracerOrigin == "Center" then
										origin = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
									else
										origin = Vector2.new(vp.X * 0.5, vp.Y)
									end
									local targetCenter = Vector2.new(topScreen.X, topScreen.Y + height * 0.5)
									local delta = targetCenter - origin
									local length = delta.Magnitude
									if length > 1 then
										entry.tracer.Visible = true
										entry.tracer.Size = UDim2.fromOffset(length, 2)
										entry.tracer.Position = UDim2.fromOffset(
											(origin.X + targetCenter.X) * 0.5,
											(origin.Y + targetCenter.Y) * 0.5
										)
										entry.tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
									end
								end
							end
						end
					end
				end
			end
		end
	end
end

RunService.RenderStepped:Connect(updateESP)

-- ============================================================
--  UI TOGGLE KEY (supports keyboard or mouse binding)
-- ============================================================
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if capturingKey then return end
	if gameProcessed then return end
	if inputMatchesBinding(input, Settings.Misc.ToggleKey) then
		screenGui.Enabled = not screenGui.Enabled
	end
end)
