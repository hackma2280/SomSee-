-- One-line loadstring usage:
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/hackma2280/SomSee-/refs/heads/main/ScriptHub.lua"))()

-- ============================================================================
-- [1] CONFIG (Edit this table to customize your hub — no UI edits required)
-- ============================================================================
local CONFIG = {
	name = "AetherHub",
	version = "1.0.0",
	defaultTheme = "dark", -- "dark" | "light"
	persistFile = "AetherHub_Config.json",
	tabs = {
		{
			name = "Main",
			scripts = {
				{
					name = "Universal Movement",
					description = "Adjustable WalkSpeed, JumpPower, and Infinite Jump controller.",
					tags = { "movement", "speed", "jump", "utility" },
					autoRun = false,
					settings = {
						{ key = "walkSpeed", label = "Walk Speed", type = "slider", min = 16, max = 120, default = 32 },
						{ key = "jumpPower", label = "Jump Power", type = "slider", min = 50, max = 200, default = 75 },
						{ key = "infJump", label = "Infinite Jump", type = "toggle", default = true },
					},
					code = [[
						local env = ...
						local Players = game:GetService("Players")
						local UIS = game:GetService("UserInputService")
						local RunService = game:GetService("RunService")
						local lp = Players.LocalPlayer

						local alive = true
						local jumpConn = UIS.JumpRequest:Connect(function()
							if not alive or not env.values.infJump then return end
							local char = lp.Character
							local hum = char and char:FindFirstChildOfClass("Humanoid")
							if hum then
								hum:ChangeState(Enum.HumanoidStateType.Jumping)
							end
						end)

						local stepConn = RunService.Heartbeat:Connect(function()
							if not alive then return end
							local char = lp.Character
							local hum = char and char:FindFirstChildOfClass("Humanoid")
							if hum then
								hum.WalkSpeed = env.values.walkSpeed or 16
								hum.UseJumpPower = true
								hum.JumpPower = env.values.jumpPower or 50
							end
						end)

						return function()
							alive = false
							jumpConn:Disconnect()
							stepConn:Disconnect()
							local char = lp.Character
							local hum = char and char:FindFirstChildOfClass("Humanoid")
							if hum then
								hum.WalkSpeed = 16
								hum.JumpPower = 50
							end
						end
					]],
				},
				{
					name = "Anti-AFK Guard",
					description = "Prevents idle kick during long sessions via VirtualUser.",
					tags = { "afk", "idle", "utility" },
					autoRun = true,
					code = [[
						local Players = game:GetService("Players")
						local VirtualUser = game:GetService("VirtualUser")
						local lp = Players.LocalPlayer

						local conn = lp.Idled:Connect(function()
							VirtualUser:CaptureController()
							VirtualUser:ClickButton2(Vector2.new())
						end)

						return function()
							conn:Disconnect()
						end
					]],
				},
			},
		},
		{
			name = "Visuals",
			scripts = {
				{
					name = "Fullbright & Clear Fog",
					description = "Removes darkness and atmospheric fog for clear visibility.",
					tags = { "lighting", "esp", "visual", "fog" },
					autoRun = false,
					code = [[
						local Lighting = game:GetService("Lighting")
						local saved = {
							Ambient = Lighting.Ambient,
							OutdoorAmbient = Lighting.OutdoorAmbient,
							Brightness = Lighting.Brightness,
							FogEnd = Lighting.FogEnd,
							GlobalShadows = Lighting.GlobalShadows,
						}

						local active = true
						task.spawn(function()
							while active do
								Lighting.Ambient = Color3.fromRGB(210, 210, 210)
								Lighting.OutdoorAmbient = Color3.fromRGB(210, 210, 210)
								Lighting.Brightness = 2
								Lighting.FogEnd = 100000
								Lighting.GlobalShadows = false
								task.wait(0.5)
							end
						end)

						return function()
							active = false
							for k, v in pairs(saved) do
								Lighting[k] = v
							end
						end
					]],
				},
				{
					name = "Player Highlight ESP",
					description = "Renders clean team-aware outline highlights on characters.",
					tags = { "esp", "highlight", "players" },
					autoRun = false,
					settings = {
						{ key = "teamCheck", label = "Ignore Teammates", type = "toggle", default = true },
					},
					code = [[
						local env = ...
						local Players = game:GetService("Players")
						local lp = Players.LocalPlayer
						local highlights = {}
						local active = true

						local function clearAll()
							for _, h in pairs(highlights) do
								if h and h.Parent then h:Destroy() end
							end
							table.clear(highlights)
						end

						task.spawn(function()
							while active do
								for _, plr in ipairs(Players:GetPlayers()) do
									if plr ~= lp and plr.Character then
										local sameTeam = env.values.teamCheck and plr.Team ~= nil and plr.Team == lp.Team
										local existing = highlights[plr]
										if sameTeam then
											if existing then
												existing:Destroy()
												highlights[plr] = nil
											end
										else
											if not existing or existing.Parent ~= plr.Character then
												if existing then existing:Destroy() end
												local hl = Instance.new("Highlight")
												hl.Name = "AetherESP"
												hl.FillColor = Color3.fromRGB(77, 124, 254)
												hl.OutlineColor = Color3.fromRGB(255, 255, 255)
												hl.FillTransparency = 0.65
												hl.OutlineTransparency = 0.1
												hl.Adornee = plr.Character
												hl.Parent = plr.Character
												highlights[plr] = hl
											end
										end
									end
								end
								task.wait(0.75)
							end
						end)

						return function()
							active = false
							clearAll()
						end
					]],
				},
			},
		},
		{
			name = "Server",
			scripts = {
				{
					name = "Rejoin Current Server",
					description = "Immediately reconnects to the current game instance.",
					tags = { "rejoin", "server", "hop" },
					autoRun = false,
					code = [[
						local TeleportService = game:GetService("TeleportService")
						local Players = game:GetService("Players")
						TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
					]],
				},
				{
					name = "FPS Boost (Low Poly)",
					description = "Strips heavy particle effects and smooths materials for mobile.",
					tags = { "fps", "lag", "performance", "mobile" },
					autoRun = false,
					code = [[
						local Workspace = game:GetService("Workspace")
						local Lighting = game:GetService("Lighting")
						pcall(function()
							Lighting.GlobalShadows = false
							settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
						end)
						for _, inst in ipairs(Workspace:GetDescendants()) do
							if inst:IsA("BasePart") then
								inst.Material = Enum.Material.SmoothPlastic
								inst.Reflectance = 0
							elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") then
								inst.Enabled = false
							end
						end
					]],
				},
			},
		},
	},
}

-- ============================================================================
-- [2] ENV, CLEANUP & PERSISTENCE
-- ============================================================================
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local HUB_TAG = "AetherHub_Instance_V1"

-- Tear down any previous instance of this hub before mounting
pcall(function()
	if type(_G[HUB_TAG .. "_Cleanup"]) == "function" then
		_G[HUB_TAG .. "_Cleanup"]()
	end
end)

local function purgeExistingGuis()
	local roots = {}
	pcall(function()
		if type(gethui) == "function" then
			table.insert(roots, gethui())
		end
	end)
	pcall(function()
		table.insert(roots, game:GetService("CoreGui"))
	end)
	pcall(function()
		if LocalPlayer then
			local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if pg then table.insert(roots, pg) end
		end
	end)
	for _, root in ipairs(roots) do
		for _, child in ipairs(root:GetChildren()) do
			if child.Name == HUB_TAG or child:GetAttribute("HubUID") == HUB_TAG then
				pcall(function() child:Destroy() end)
			end
		end
	end
end
purgeExistingGuis()

-- Connection & resource tracker
local Connections = {}
local ActiveCleanups = {}
local Destroyed = false

local function trackConn(conn)
	if conn then
		table.insert(Connections, conn)
	end
	return conn
end

local function detectExecutor()
	local ok, name = pcall(function()
		if type(identifyexecutor) == "function" then
			local execName, execVer = identifyexecutor()
			if execName then
				return execVer and (tostring(execName) .. " " .. tostring(execVer)) or tostring(execName)
			end
		end
		if type(getexecutorname) == "function" then
			return tostring(getexecutorname())
		end
		if syn then return "Synapse" end
		if KRNL_LOADED then return "Krnl" end
		if Fluxus then return "Fluxus" end
		if Wave then return "Wave" end
		if Delta then return "Delta" end
		return nil
	end)
	if ok and name and name ~= "" then
		return name
	end
	return "External Client"
end

-- Persistence (in-memory backed by executor filesystem if available)
local State = {
	theme = CONFIG.defaultTheme or "dark",
	fabPos = nil,
	autoRun = {},
}

local function loadState()
	local ok, raw = pcall(function()
		if type(isfile) == "function" and type(readfile) == "function" and isfile(CONFIG.persistFile) then
			return readfile(CONFIG.persistFile)
		end
		return nil
	end)
	if ok and type(raw) == "string" and #raw > 0 then
		local decOk, parsed = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if decOk and type(parsed) == "table" then
			if parsed.theme == "dark" or parsed.theme == "light" then
				State.theme = parsed.theme
			end
			if type(parsed.fabPos) == "table" then
				State.fabPos = parsed.fabPos
			end
			if type(parsed.autoRun) == "table" then
				State.autoRun = parsed.autoRun
			end
		end
	end
end

local function saveState()
	pcall(function()
		if type(writefile) == "function" then
			writefile(CONFIG.persistFile, HttpService:JSONEncode(State))
		end
	end)
end

loadState()

-- ============================================================================
-- [3] THEME & DESIGN TOKENS
-- ============================================================================
local THEMES = {
	dark = {
		bg = Color3.fromHex("#12141A"),
		bgTransparency = 0.08,
		surface = Color3.fromHex("#1B1E27"),
		surface2 = Color3.fromHex("#232733"),
		border = Color3.fromHex("#2C3140"),
		text = Color3.fromHex("#E6E9F0"),
		textDim = Color3.fromHex("#8A92A6"),
		accent = Color3.fromHex("#4D7CFE"),
		accentText = Color3.fromHex("#FFFFFF"),
		success = Color3.fromHex("#35C759"),
		warn = Color3.fromHex("#FFB020"),
		error = Color3.fromHex("#FF5A5F"),
		shadow = Color3.fromHex("#050608"),
	},
	light = {
		bg = Color3.fromHex("#F5F7FB"),
		bgTransparency = 0.05,
		surface = Color3.fromHex("#FFFFFF"),
		surface2 = Color3.fromHex("#EAEFF7"),
		border = Color3.fromHex("#D5DCE8"),
		text = Color3.fromHex("#141824"),
		textDim = Color3.fromHex("#5E677D"),
		accent = Color3.fromHex("#3B6EF6"),
		accentText = Color3.fromHex("#FFFFFF"),
		success = Color3.fromHex("#22A947"),
		warn = Color3.fromHex("#D98A00"),
		error = Color3.fromHex("#E04348"),
		shadow = Color3.fromHex("#1B2234"),
	},
}

local TOKENS = {
	fontRegular = Enum.Font.Gotham,
	fontMedium = Enum.Font.GothamMedium,
	fontBold = Enum.Font.GothamBold,
	textXs = 13,
	textSm = 14,
	textMd = 16,
	textLg = 20,
	radiusSm = 8,
	radiusCard = 12,
	radiusPanel = 16,
	radiusPill = 999,
	pad = 12,
	gap = 10,
	hitMin = 44,
	animFast = 0.14,
	animBase = 0.18,
}

local CurrentTheme = THEMES[State.theme] or THEMES.dark
local ThemeListeners = {}

local function onTheme(fn)
	table.insert(ThemeListeners, fn)
	fn(CurrentTheme, false)
end

local function applyTheme(themeName)
	if not THEMES[themeName] then return end
	State.theme = themeName
	CurrentTheme = THEMES[themeName]
	saveState()
	for _, fn in ipairs(ThemeListeners) do
		pcall(fn, CurrentTheme, true)
	end
end

-- ============================================================================
-- [4] UI PRIMITIVES & HELPERS
-- ============================================================================
local function create(className, props, children)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			if k ~= "Parent" then
				inst[k] = v
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			if child then
				child.Parent = inst
			end
		end
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function addCorner(parent, radius)
	return create("UICorner", {
		CornerRadius = UDim.new(0, radius),
		Parent = parent,
	})
end

local function addStroke(parent, thickness, transparency)
	return create("UIStroke", {
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

local function addTextConstraint(label, minSize, maxSize)
	return create("UITextSizeConstraint", {
		MinTextSize = minSize or 12,
		MaxTextSize = maxSize or 20,
		Parent = label,
	})
end

local function tween(obj, duration, props, style, dir)
	local info = TweenInfo.new(
		duration or TOKENS.animBase,
		style or Enum.EasingStyle.Quad,
		dir or Enum.EasingDirection.Out
	)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function getSafeViewport()
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if vp.X <= 0 or vp.Y <= 0 then
		vp = Vector2.new(1280, 720)
	end
	local topLeft, bottomRight = Vector2.zero, Vector2.zero
	pcall(function()
		topLeft, bottomRight = GuiService:GetGuiInset()
	end)
	local minX = math.max(0, topLeft.X)
	local minY = math.max(0, topLeft.Y)
	local maxX = math.max(minX + 200, vp.X - math.max(0, bottomRight.X))
	local maxY = math.max(minY + 200, vp.Y - math.max(0, bottomRight.Y))
	return vp, minX, minY, maxX, maxY
end

local function isPointerDown(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

-- Vector icon builder using pure Frame primitives (zero emoji font dependency)
local function buildVectorIcon(kind, size, color)
	local holder = create("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	})
	local parts = {}
	local function bar(w, h, x, y, rot, radius)
		local f = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(w, h),
			Position = UDim2.fromScale(x, y),
			Rotation = rot or 0,
			BackgroundColor3 = color or Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Parent = holder,
		})
		if radius then addCorner(f, radius) end
		table.insert(parts, f)
		return f
	end

	if kind == "hub" then
		bar(size * 0.62, size * 0.62, 0.5, 0.5, 45, 4)
		local inner = bar(size * 0.28, size * 0.28, 0.5, 0.5, 45, 2)
		inner.BackgroundColor3 = CurrentTheme.bg
		inner:SetAttribute("IsCutout", true)
	elseif kind == "minus" then
		bar(math.floor(size * 0.58), 2, 0.5, 0.5, 0, 999)
	elseif kind == "close" then
		local len = math.floor(size * 0.62)
		bar(len, 2, 0.5, 0.5, 45, 999)
		bar(len, 2, 0.5, 0.5, -45, 999)
	elseif kind == "theme" then
		local ring = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(math.floor(size * 0.54), math.floor(size * 0.54)),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			Parent = holder,
		})
		addCorner(ring, 999)
		local st = addStroke(ring, 2, 0)
		st.Color = color or Color3.new(1, 1, 1)
		holder:SetAttribute("StrokeOnly", true)
		table.insert(parts, st)
		local half = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.new(0.5, 0, 1, 0),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = color or Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Parent = ring,
		})
		addCorner(half, 999)
		table.insert(parts, half)
	elseif kind == "search" then
		local ring = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(math.floor(size * 0.52), math.floor(size * 0.52)),
			Position = UDim2.fromScale(0.43, 0.43),
			BackgroundTransparency = 1,
			Parent = holder,
		})
		addCorner(ring, 999)
		local st = addStroke(ring, 2, 0)
		st.Color = color or Color3.new(1, 1, 1)
		table.insert(parts, st)
		bar(math.floor(size * 0.34), 2, 0.72, 0.72, 45, 999)
	elseif kind == "gear" then
		local ring = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(math.floor(size * 0.46), math.floor(size * 0.46)),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			Parent = holder,
		})
		addCorner(ring, 999)
		local st = addStroke(ring, 2, 0)
		st.Color = color or Color3.new(1, 1, 1)
		table.insert(parts, st)
		for _, deg in ipairs({ 0, 45, 90, 135 }) do
			local tooth = bar(math.floor(size * 0.74), 2, 0.5, 0.5, deg, 1)
			tooth.ZIndex = 0
		end
	elseif kind == "back" then
		local len = math.floor(size * 0.42)
		bar(len, 2, 0.46, 0.36, -45, 999)
		bar(len, 2, 0.46, 0.64, 45, 999)
	elseif kind == "check" then
		bar(math.floor(size * 0.28), 2, 0.34, 0.56, 45, 999)
		bar(math.floor(size * 0.52), 2, 0.58, 0.48, -45, 999)
	elseif kind == "warn" then
		bar(2, math.floor(size * 0.44), 0.5, 0.40, 0, 999)
		bar(3, 3, 0.5, 0.74, 0, 999)
	elseif kind == "info" then
		bar(3, 3, 0.5, 0.28, 0, 999)
		bar(2, math.floor(size * 0.42), 0.5, 0.58, 0, 999)
	elseif kind == "spinner" then
		local ring = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			Parent = holder,
		})
		addCorner(ring, 999)
		local st = addStroke(ring, 2, 0)
		st.Color = color or Color3.new(1, 1, 1)
		local grad = create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.65, 0.85),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = st,
		})
		table.insert(parts, st)
		holder:SetAttribute("IsSpinner", true)
	end

	local function setColor(newColor)
		for _, p in ipairs(parts) do
			if p:IsA("UIStroke") then
				p.Color = newColor
			elseif p:IsA("Frame") then
				if p:GetAttribute("IsCutout") then
					p.BackgroundColor3 = CurrentTheme.bg
				else
					p.BackgroundColor3 = newColor
				end
			end
		end
	end

	return holder, setColor
end

-- ============================================================================
-- [5] ROOT SCREENGUI MOUNTING
-- ============================================================================
local RootGui = create("ScreenGui", {
	Name = HUB_TAG,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
RootGui:SetAttribute("HubUID", HUB_TAG)

local mounted = false
-- 1. gethui()
if not mounted then
	mounted = pcall(function()
		if type(gethui) == "function" then
			RootGui.Parent = gethui()
			if not RootGui.Parent then error("nil gethui") end
		else
			error("no gethui")
		end
	end)
end
-- 2. syn.protect_gui + CoreGui
if not mounted then
	mounted = pcall(function()
		if syn and type(syn.protect_gui) == "function" then
			syn.protect_gui(RootGui)
			RootGui.Parent = game:GetService("CoreGui")
			if not RootGui.Parent then error("nil CoreGui") end
		else
			error("no syn")
		end
	end)
end
-- 3. CoreGui
if not mounted then
	mounted = pcall(function()
		RootGui.Parent = game:GetService("CoreGui")
		if not RootGui.Parent then error("nil CoreGui") end
	end)
end
-- 4. PlayerGui final fallback
if not mounted then
	local lp = LocalPlayer or Players.PlayerAdded:Wait()
	RootGui.Parent = lp:WaitForChild("PlayerGui")
end

-- ============================================================================
-- [6] TOAST NOTIFICATION SYSTEM (Stacked, max 3, auto-dismiss 3s)
-- ============================================================================
local ToastContainer = create("Frame", {
	Name = "ToastContainer",
	AnchorPoint = Vector2.new(0.5, 1),
	Size = UDim2.new(0.92, 0, 0, 180),
	Position = UDim2.new(0.5, 0, 1, -16),
	BackgroundTransparency = 1,
	ZIndex = 50,
	Parent = RootGui,
})
create("UISizeConstraint", {
	MaxSize = Vector2.new(400, 220),
	Parent = ToastContainer,
})
local ToastLayout = create("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
	Parent = ToastContainer,
})

local ActiveToasts = {}
local ToastCounter = 0

local function dismissToast(toastObj)
	if toastObj.dismissed then return end
	toastObj.dismissed = true
	for i, item in ipairs(ActiveToasts) do
		if item == toastObj then
			table.remove(ActiveToasts, i)
			break
		end
	end
	if toastObj.frame and toastObj.frame.Parent then
		tween(toastObj.frame, TOKENS.animFast, {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
		})
		task.delay(TOKENS.animFast + 0.02, function()
			if toastObj.frame then
				toastObj.frame:Destroy()
			end
		end)
	end
end

local function createToast(kind, title, message)
	if Destroyed then return end
	while #ActiveToasts >= 3 do
		dismissToast(ActiveToasts[1])
	end

	ToastCounter += 1
	local accentColor = CurrentTheme[kind] or CurrentTheme.accent
	local iconKind = (kind == "success" and "check")
		or (kind == "warn" and "warn")
		or (kind == "error" and "close")
		or "info"

	local btn = create("TextButton", {
		Name = "Toast_" .. ToastCounter,
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = CurrentTheme.surface,
		BackgroundTransparency = 0.04,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
		LayoutOrder = ToastCounter,
		ZIndex = 51,
		Parent = ToastContainer,
	})
	addCorner(btn, TOKENS.radiusCard)
	local stroke = addStroke(btn, 1, 0.2)
	stroke.Color = CurrentTheme.border

	local strip = create("Frame", {
		Size = UDim2.new(0, 4, 1, 0),
		BackgroundColor3 = accentColor,
		BorderSizePixel = 0,
		ZIndex = 52,
		Parent = btn,
	})

	local iconWrap = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.new(0, 12, 0.5, 0),
		BackgroundColor3 = accentColor,
		BackgroundTransparency = 0.84,
		ZIndex = 52,
		Parent = btn,
	})
	addCorner(iconWrap, 999)
	local icon = buildVectorIcon(iconKind, 14, accentColor)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.ZIndex = 53
	icon.Parent = iconWrap

	local textStack = create("Frame", {
		Size = UDim2.new(1, -52, 1, -10),
		Position = UDim2.fromOffset(44, 5),
		BackgroundTransparency = 1,
		ZIndex = 52,
		Parent = btn,
	})
	local titleLbl = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Font = TOKENS.fontBold,
		Text = title or "Notice",
		TextSize = TOKENS.textXs,
		TextColor3 = CurrentTheme.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 52,
		Parent = textStack,
	})
	addTextConstraint(titleLbl, 12, 16)

	local msgLbl = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.fromOffset(0, 18),
		BackgroundTransparency = 1,
		Font = TOKENS.fontRegular,
		Text = message or "",
		TextSize = TOKENS.textXs,
		TextColor3 = CurrentTheme.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 52,
		Parent = textStack,
	})
	addTextConstraint(msgLbl, 12, 15)

	-- Slide-in motion
	local scale = create("UIScale", { Scale = 0.92, Parent = btn })
	tween(scale, TOKENS.animBase, { Scale = 1 })

	local toastObj = { frame = btn, dismissed = false }
	table.insert(ActiveToasts, toastObj)

	btn.Activated:Connect(function()
		dismissToast(toastObj)
	end)

	task.delay(3.0, function()
		dismissToast(toastObj)
	end)
end

-- ============================================================================
-- [7] MAIN PANEL, TITLE BAR, TABS, SEARCH & STATUS BAR
-- ============================================================================
local PanelOpen = true
local PanicHidden = false
local SelectedTabIndex = 1
local SearchQuery = ""
local ActiveSubPanel = nil -- "settings" | "error" | nil

local function computePanelDimensions()
	local vp, minX, minY, maxX, maxY = getSafeViewport()
	local availW = maxX - minX
	local availH = maxY - minY
	local w = math.min(math.floor(vp.X * 0.92), 420)
	local h = math.min(math.floor(availH * 0.80), 600)
	w = math.clamp(w, 280, math.max(280, availW - 8))
	h = math.clamp(h, 300, math.max(300, availH - 8))
	return w, h, vp.X >= 720
end

local initW, initH, initSidebar = computePanelDimensions()

local MainPanel = create("Frame", {
	Name = "MainPanel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(initW, initH),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = CurrentTheme.bg,
	BackgroundTransparency = CurrentTheme.bgTransparency,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 10,
	Parent = RootGui,
})
addCorner(MainPanel, TOKENS.radiusPanel)
local MainStroke = addStroke(MainPanel, 1.2, 0.25)
local MainScale = create("UIScale", { Scale = 1, Parent = MainPanel })

onTheme(function(t, animate)
	if animate then
		tween(MainPanel, TOKENS.animBase, {
			BackgroundColor3 = t.bg,
			BackgroundTransparency = t.bgTransparency,
		})
		tween(MainStroke, TOKENS.animBase, { Color = t.border })
	else
		MainPanel.BackgroundColor3 = t.bg
		MainPanel.BackgroundTransparency = t.bgTransparency
		MainStroke.Color = t.border
	end
end)

local function clampPanelToSafeBounds(targetPos)
	local _, minX, minY, maxX, maxY = getSafeViewport()
	local size = MainPanel.AbsoluteSize
	local halfW = size.X * 0.5
	local halfH = size.Y * 0.5
	local clampedX = math.clamp(targetPos.X, minX + halfW + 4, math.max(minX + halfW + 4, maxX - halfW - 4))
	local clampedY = math.clamp(targetPos.Y, minY + halfH + 4, math.max(minY + halfH + 4, maxY - halfH - 4))
	return UDim2.fromOffset(clampedX, clampedY)
end

local SavedPanelCenter = nil -- Vector2 when manually dragged

local function centerPanel(animate)
	local _, minX, minY, maxX, maxY = getSafeViewport()
	local cx = (minX + maxX) * 0.5
	local cy = (minY + maxY) * 0.5
	local pos = clampPanelToSafeBounds(Vector2.new(cx, cy))
	if animate then
		tween(MainPanel, TOKENS.animBase, { Position = pos })
	else
		MainPanel.Position = pos
	end
end
centerPanel(false)

-- --------------------
-- Title Bar (48px)
-- --------------------
local TitleBar = create("Frame", {
	Name = "TitleBar",
	Size = UDim2.new(1, 0, 0, 48),
	BackgroundColor3 = CurrentTheme.surface,
	BorderSizePixel = 0,
	ZIndex = 12,
	Parent = MainPanel,
})
local TitleDivider = create("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.fromScale(0, 1),
	BackgroundColor3 = CurrentTheme.border,
	BorderSizePixel = 0,
	ZIndex = 13,
	Parent = TitleBar,
})
onTheme(function(t)
	TitleBar.BackgroundColor3 = t.surface
	TitleDivider.BackgroundColor3 = t.border
end)

-- Right-side title actions (3 x 44px hitboxes = 132px)
local TitleActions = create("Frame", {
	AnchorPoint = Vector2.new(1, 0.5),
	Size = UDim2.fromOffset(132, 44),
	Position = UDim2.new(1, -4, 0.5, 0),
	BackgroundTransparency = 1,
	ZIndex = 14,
	Parent = TitleBar,
})
create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 0),
	Parent = TitleActions,
})

local function createTitleIconButton(name, iconKind, order, isDanger)
	local btn = create("TextButton", {
		Name = name,
		Size = UDim2.fromOffset(44, 44),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = order,
		ZIndex = 15,
		Parent = TitleActions,
	})
	local pill = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(32, 32),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = CurrentTheme.surface2,
		BackgroundTransparency = 1,
		ZIndex = 15,
		Parent = btn,
	})
	addCorner(pill, TOKENS.radiusSm)
	local icon, setIconColor = buildVectorIcon(iconKind, 15, CurrentTheme.textDim)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.ZIndex = 16
	icon.Parent = pill

	onTheme(function(t)
		pill.BackgroundColor3 = isDanger and t.error or t.surface2
		setIconColor(t.textDim)
	end)

	btn.InputBegan:Connect(function(input)
		if isPointerDown(input) then
			tween(pill, 0.12, { BackgroundTransparency = isDanger and 0.15 or 0 })
			setIconColor(isDanger and CurrentTheme.accentText or CurrentTheme.text)
		end
	end)
	btn.InputEnded:Connect(function(input)
		if isPointerDown(input) then
			tween(pill, 0.12, { BackgroundTransparency = 1 })
			setIconColor(CurrentTheme.textDim)
		end
	end)
	return btn
end

local ThemeBtn = createTitleIconButton("ThemeBtn", "theme", 1, false)
local MinBtn = createTitleIconButton("MinBtn", "minus", 2, false)
local CloseBtn = createTitleIconButton("CloseBtn", "close", 3, true)

ThemeBtn.Activated:Connect(function()
	local nextTheme = (State.theme == "dark") and "light" or "dark"
	applyTheme(nextTheme)
	createToast("info", "Theme Updated", "Switched to " .. nextTheme .. " mode.")
end)

-- Left/Center Title Info (Hub Name + Version + Status Pill)
local TitleLeft = create("Frame", {
	Size = UDim2.new(1, -146, 1, 0),
	Position = UDim2.fromOffset(12, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 13,
	Parent = TitleBar,
})
create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 6),
	Parent = TitleLeft,
})

local HubTitleLbl = create("TextLabel", {
	Size = UDim2.new(0, 0, 0, 24),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
	Font = TOKENS.fontBold,
	Text = CONFIG.name,
	TextSize = TOKENS.textMd,
	TextColor3 = CurrentTheme.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	LayoutOrder = 1,
	ZIndex = 14,
	Parent = TitleLeft,
})
addTextConstraint(HubTitleLbl, 13, 18)
create("UIFlexItem", {
	FlexMode = Enum.UIFlexMode.Shrink,
	Parent = HubTitleLbl,
})

local VersionLbl = create("TextLabel", {
	Size = UDim2.new(0, 0, 0, 20),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
	Font = TOKENS.fontRegular,
	Text = "v" .. CONFIG.version,
	TextSize = TOKENS.textXs,
	TextColor3 = CurrentTheme.textDim,
	LayoutOrder = 2,
	ZIndex = 14,
	Parent = TitleLeft,
})
addTextConstraint(VersionLbl, 12, 14)

local StatusPill = create("Frame", {
	Size = UDim2.new(0, 0, 0, 22),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = CurrentTheme.surface2,
	LayoutOrder = 3,
	ZIndex = 14,
	Parent = TitleLeft,
})
addCorner(StatusPill, TOKENS.radiusPill)
create("UIPadding", {
	PaddingLeft = UDim.new(0, 8),
	PaddingRight = UDim.new(0, 8),
	Parent = StatusPill,
})
create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	Padding = UDim.new(0, 5),
	Parent = StatusPill,
})
local StatusDot = create("Frame", {
	Size = UDim2.fromOffset(7, 7),
	BackgroundColor3 = CurrentTheme.success,
	BorderSizePixel = 0,
	ZIndex = 15,
	Parent = StatusPill,
})
addCorner(StatusDot, 999)
local StatusText = create("TextLabel", {
	Size = UDim2.new(0, 0, 0, 18),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundTransparency = 1,
	Font = TOKENS.fontMedium,
	Text = "Idle",
	TextSize = TOKENS.textXs,
	TextColor3 = CurrentTheme.textDim,
	ZIndex = 15,
	Parent = StatusPill,
})
addTextConstraint(StatusText, 12, 13)

local HubStatusState = "Idle" -- "Idle" | "Connected" | "Error"
local function setHubStatus(stateName)
	HubStatusState = stateName
	StatusText.Text = stateName
	local col = CurrentTheme.textDim
	if stateName == "Connected" then
		col = CurrentTheme.success
	elseif stateName == "Error" then
		col = CurrentTheme.error
	end
	StatusDot.BackgroundColor3 = col
	StatusText.TextColor3 = (stateName == "Idle") and CurrentTheme.textDim or col
end

onTheme(function(t)
	HubTitleLbl.TextColor3 = t.text
	VersionLbl.TextColor3 = t.textDim
	StatusPill.BackgroundColor3 = t.surface2
	setHubStatus(HubStatusState)
end)

-- Title Bar Dragging (8px threshold, clamped to safe area)
do
	local dragging = false
	local movedPastThreshold = false
	local dragStart = Vector2.zero
	local panelStartPos = Vector2.zero

	TitleBar.InputBegan:Connect(function(input)
		if not isPointerDown(input) then return end
		-- Ignore if pointer started over right-side action buttons
		local px = input.Position.X
		if px >= TitleActions.AbsolutePosition.X then return end
		dragging = true
		movedPastThreshold = false
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		panelStartPos = Vector2.new(MainPanel.Position.X.Offset, MainPanel.Position.Y.Offset)
	end)

	trackConn(UserInputService.InputChanged:Connect(function(input)
		if not dragging or not isPointerMove(input) then return end
		local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
		if not movedPastThreshold and delta.Magnitude > 8 then
			movedPastThreshold = true
		end
		if movedPastThreshold then
			local newPos = clampPanelToSafeBounds(panelStartPos + delta)
			MainPanel.Position = newPos
			SavedPanelCenter = Vector2.new(newPos.X.Offset, newPos.Y.Offset)
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if isPointerDown(input) then
			dragging = false
		end
	end))
end

-- --------------------
-- Bottom Status Bar (32px)
-- --------------------
local ExecutorLabelName = detectExecutor()

local BottomBar = create("Frame", {
	Name = "BottomBar",
	AnchorPoint = Vector2.new(0, 1),
	Size = UDim2.new(1, 0, 0, 32),
	Position = UDim2.fromScale(0, 1),
	BackgroundColor3 = CurrentTheme.surface,
	BorderSizePixel = 0,
	ZIndex = 12,
	Parent = MainPanel,
})
local BottomDivider = create("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = CurrentTheme.border,
	BorderSizePixel = 0,
	ZIndex = 13,
	Parent = BottomBar,
})
local ExecLbl = create("TextLabel", {
	Size = UDim2.new(0.65, -12, 1, 0),
	Position = UDim2.fromOffset(12, 0),
	BackgroundTransparency = 1,
	Font = TOKENS.fontMedium,
	Text = "Executor: " .. ExecutorLabelName,
	TextSize = TOKENS.textXs,
	TextColor3 = CurrentTheme.textDim,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 13,
	Parent = BottomBar,
})
addTextConstraint(ExecLbl, 12, 13)

local FpsLbl = create("TextLabel", {
	AnchorPoint = Vector2.new(1, 0),
	Size = UDim2.new(0.35, -12, 1, 0),
	Position = UDim2.new(1, -12, 0, 0),
	BackgroundTransparency = 1,
	Font = TOKENS.fontMedium,
	Text = "60 FPS",
	TextSize = TOKENS.textXs,
	TextColor3 = CurrentTheme.textDim,
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 13,
	Parent = BottomBar,
})
addTextConstraint(FpsLbl, 12, 13)

onTheme(function(t)
	BottomBar.BackgroundColor3 = t.surface
	BottomDivider.BackgroundColor3 = t.border
	ExecLbl.TextColor3 = t.textDim
	FpsLbl.TextColor3 = t.textDim
end)

-- --------------------
-- Workspace Body (between TitleBar 48px and BottomBar 32px)
-- --------------------
local BodyFrame = create("Frame", {
	Name = "BodyFrame",
	Size = UDim2.new(1, 0, 1, -80),
	Position = UDim2.fromOffset(0, 48),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	ZIndex = 11,
	Parent = MainPanel,
})

-- Tab Navigation Bar (Horizontal on mobile < 720px, Vertical Sidebar >= 720px)
local TabNavFrame = create("Frame", {
	Name = "TabNavFrame",
	Size = UDim2.new(1, 0, 0, 46),
	BackgroundColor3 = CurrentTheme.surface,
	BorderSizePixel = 0,
	ZIndex = 12,
	Parent = BodyFrame,
})
local TabNavDivider = create("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.fromScale(0, 1),
	BackgroundColor3 = CurrentTheme.border,
	BorderSizePixel = 0,
	ZIndex = 13,
	Parent = TabNavFrame,
})
local TabScroll = create("ScrollingFrame", {
	Name = "TabScroll",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 2,
	ScrollingDirection = Enum.ScrollingDirection.X,
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ZIndex = 13,
	Parent = TabNavFrame,
})
create("UIPadding", {
	PaddingLeft = UDim.new(0, 8),
	PaddingRight = UDim.new(0, 8),
	Parent = TabScroll,
})
local TabListLayout = create("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
	Parent = TabScroll,
})

-- Animated active tab indicator (underline on mobile, left bar on desktop sidebar)
local TabIndicator = create("Frame", {
	Name = "ActiveIndicator",
	Size = UDim2.fromOffset(36, 3),
	Position = UDim2.fromOffset(8, 43),
	BackgroundColor3 = CurrentTheme.accent,
	BorderSizePixel = 0,
	ZIndex = 15,
	Parent = TabScroll,
})
addCorner(TabIndicator, 999)

onTheme(function(t)
	TabNavFrame.BackgroundColor3 = t.surface
	TabNavDivider.BackgroundColor3 = t.border
	TabScroll.ScrollBarImageColor3 = t.border
	TabIndicator.BackgroundColor3 = t.accent
end)

-- Content Pane (Search Bar + Script List ScrollingFrame)
local ContentPane = create("Frame", {
	Name = "ContentPane",
	Size = UDim2.new(1, 0, 1, -46),
	Position = UDim2.fromOffset(0, 46),
	BackgroundTransparency = 1,
	ZIndex = 11,
	Parent = BodyFrame,
})

-- Sticky Search Bar
local SearchWrap = create("Frame", {
	Name = "SearchWrap",
	Size = UDim2.new(1, -24, 0, 44),
	Position = UDim2.fromOffset(12, 10),
	BackgroundColor3 = CurrentTheme.surface,
	ZIndex = 13,
	Parent = ContentPane,
})
addCorner(SearchWrap, TOKENS.radiusCard)
local SearchStroke = addStroke(SearchWrap, 1, 0.2)

local SearchIconHolder, setSearchIconColor = buildVectorIcon("search", 16, CurrentTheme.textDim)
SearchIconHolder.AnchorPoint = Vector2.new(0, 0.5)
SearchIconHolder.Position = UDim2.new(0, 12, 0.5, 0)
SearchIconHolder.ZIndex = 14
SearchIconHolder.Parent = SearchWrap

local ClearSearchBtn = create("TextButton", {
	Name = "ClearSearchBtn",
	AnchorPoint = Vector2.new(1, 0.5),
	Size = UDim2.fromOffset(44, 44),
	Position = UDim2.new(1, 0, 0.5, 0),
	BackgroundTransparency = 1,
	Text = "",
	Visible = false,
	ZIndex = 15,
	Parent = SearchWrap,
})
local ClearSearchIcon, setClearIconColor = buildVectorIcon("close", 14, CurrentTheme.textDim)
ClearSearchIcon.AnchorPoint = Vector2.new(0.5, 0.5)
ClearSearchIcon.Position = UDim2.fromScale(0.5, 0.5)
ClearSearchIcon.ZIndex = 16
ClearSearchIcon.Parent = ClearSearchBtn

local SearchBox = create("TextBox", {
	Name = "SearchBox",
	Size = UDim2.new(1, -80, 1, 0),
	Position = UDim2.fromOffset(36, 0),
	BackgroundTransparency = 1,
	Font = TOKENS.fontRegular,
	PlaceholderText = "Search scripts, tags...",
	Text = "",
	TextSize = TOKENS.textSm,
	TextColor3 = CurrentTheme.text,
	PlaceholderColor3 = CurrentTheme.textDim,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
	ZIndex = 14,
	Parent = SearchWrap,
})
addTextConstraint(SearchBox, 12, 16)

onTheme(function(t)
	SearchWrap.BackgroundColor3 = t.surface
	SearchStroke.Color = SearchBox:IsFocused() and t.accent or t.border
	setSearchIconColor(t.textDim)
	setClearIconColor(t.textDim)
	SearchBox.TextColor3 = t.text
	SearchBox.PlaceholderColor3 = t.textDim
end)

-- Script List ScrollingFrame
local ScriptScroll = create("ScrollingFrame", {
	Name = "ScriptScroll",
	Size = UDim2.new(1, 0, 1, -62),
	Position = UDim2.fromOffset(0, 62),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ZIndex = 12,
	Parent = ContentPane,
})
create("UIPadding", {
	PaddingLeft = UDim.new(0, TOKENS.pad),
	PaddingRight = UDim.new(0, TOKENS.pad),
	PaddingTop = UDim.new(0, 2),
	PaddingBottom = UDim.new(0, TOKENS.pad),
	Parent = ScriptScroll,
})
local ScriptListLayout = create("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, TOKENS.gap),
	Parent = ScriptScroll,
})

local EmptyStateLbl = create("TextLabel", {
	Name = "EmptyState",
	Size = UDim2.new(1, -24, 0, 48),
	BackgroundTransparency = 1,
	Font = TOKENS.fontMedium,
	Text = "No scripts match your search.",
	TextSize = TOKENS.textSm,
	TextColor3 = CurrentTheme.textDim,
	Visible = false,
	ZIndex = 13,
	Parent = ScriptScroll,
})
addTextConstraint(EmptyStateLbl, 12, 16)

onTheme(function(t)
	ScriptScroll.ScrollBarImageColor3 = t.border
	EmptyStateLbl.TextColor3 = t.textDim
end)

local function updateScriptCanvas()
	local contentH = ScriptListLayout.AbsoluteContentSize.Y + TOKENS.pad + 4
	ScriptScroll.CanvasSize = UDim2.fromOffset(0, contentH)
end
ScriptListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateScriptCanvas)

-- ============================================================================
-- [8] NESTED SUB-PANEL (Per-Script Settings & Full Error Traceback Viewer)
-- ============================================================================
local SubPanel = create("Frame", {
	Name = "SubPanel",
	Size = UDim2.fromScale(1, 1),
	Position = UDim2.fromScale(1, 0),
	BackgroundColor3 = CurrentTheme.bg,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 25,
	Parent = BodyFrame,
})
local SubHeader = create("Frame", {
	Size = UDim2.new(1, 0, 0, 46),
	BackgroundColor3 = CurrentTheme.surface,
	BorderSizePixel = 0,
	ZIndex = 26,
	Parent = SubPanel,
})
local SubDivider = create("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.fromScale(0, 1),
	BackgroundColor3 = CurrentTheme.border,
	BorderSizePixel = 0,
	ZIndex = 27,
	Parent = SubHeader,
})
local SubBackBtn = create("TextButton", {
	Name = "SubBackBtn",
	Size = UDim2.fromOffset(44, 44),
	Position = UDim2.fromOffset(4, 1),
	BackgroundTransparency = 1,
	Text = "",
	ZIndex = 27,
	Parent = SubHeader,
})
local SubBackIcon, setSubBackColor = buildVectorIcon("back", 16, CurrentTheme.text)
SubBackIcon.AnchorPoint = Vector2.new(0.5, 0.5)
SubBackIcon.Position = UDim2.fromScale(0.5, 0.5)
SubBackIcon.ZIndex = 28
SubBackIcon.Parent = SubBackBtn

local SubTitleLbl = create("TextLabel", {
	Size = UDim2.new(1, -60, 1, 0),
	Position = UDim2.fromOffset(50, 0),
	BackgroundTransparency = 1,
	Font = TOKENS.fontBold,
	Text = "Settings",
	TextSize = TOKENS.textSm,
	TextColor3 = CurrentTheme.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	ZIndex = 27,
	Parent = SubHeader,
})
addTextConstraint(SubTitleLbl, 12, 16)

local SubScroll = create("ScrollingFrame", {
	Size = UDim2.new(1, 0, 1, -46),
	Position = UDim2.fromOffset(0, 46),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ZIndex = 26,
	Parent = SubPanel,
})
create("UIPadding", {
	PaddingLeft = UDim.new(0, TOKENS.pad),
	PaddingRight = UDim.new(0, TOKENS.pad),
	PaddingTop = UDim.new(0, TOKENS.pad),
	PaddingBottom = UDim.new(0, TOKENS.pad),
	Parent = SubScroll,
})
local SubLayout = create("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, TOKENS.gap),
	Parent = SubScroll,
})
SubLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	SubScroll.CanvasSize = UDim2.fromOffset(0, SubLayout.AbsoluteContentSize.Y + TOKENS.pad * 2)
end)

onTheme(function(t)
	SubPanel.BackgroundColor3 = t.bg
	SubHeader.BackgroundColor3 = t.surface
	SubDivider.BackgroundColor3 = t.border
	setSubBackColor(t.text)
	SubTitleLbl.TextColor3 = t.text
	SubScroll.ScrollBarImageColor3 = t.border
end)

local function closeSubPanel()
	if not ActiveSubPanel then return end
	ActiveSubPanel = nil
	tween(SubPanel, TOKENS.animBase, { Position = UDim2.fromScale(1, 0) })
	task.delay(TOKENS.animBase + 0.02, function()
		if not ActiveSubPanel then
			SubPanel.Visible = false
			for _, child in ipairs(SubScroll:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
		end
	end)
end

SubBackBtn.Activated:Connect(closeSubPanel)

-- ============================================================================
-- [9] SCRIPT EXECUTION ENGINE & CARD WIDGET
-- ============================================================================
local ScriptRecords = {} -- list of all runtime script entries

local function recomputeGlobalStatus()
	local anyError = false
	local anyRunning = false
	for _, rec in ipairs(ScriptRecords) do
		if rec.state == "Error" then
			anyError = true
		elseif rec.state == "Running" then
			anyRunning = true
		end
	end
	if anyError then
		setHubStatus("Error")
	elseif anyRunning then
		setHubStatus("Connected")
	else
		setHubStatus("Idle")
	end
end

local function openErrorViewer(rec)
	for _, child in ipairs(SubScroll:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	SubTitleLbl.Text = rec.data.name .. " — Error Trace"

	local errCard = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = CurrentTheme.surface,
		ZIndex = 27,
		Parent = SubScroll,
	})
	addCorner(errCard, TOKENS.radiusCard)
	local st = addStroke(errCard, 1, 0)
	st.Color = CurrentTheme.error
	create("UIPadding", {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		Parent = errCard,
	})

	local errText = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = TOKENS.fontRegular,
		Text = rec.lastError or "Unknown runtime error.",
		TextSize = TOKENS.textXs,
		TextColor3 = CurrentTheme.error,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 28,
		Parent = errCard,
	})
	addTextConstraint(errText, 12, 14)

	if type(setclipboard) == "function" then
		local copyBtn = create("TextButton", {
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundColor3 = CurrentTheme.accent,
			Font = TOKENS.fontBold,
			Text = "Copy Error Traceback",
			TextSize = TOKENS.textSm,
			TextColor3 = CurrentTheme.accentText,
			ZIndex = 27,
			Parent = SubScroll,
		})
		addCorner(copyBtn, TOKENS.radiusSm)
		addTextConstraint(copyBtn, 12, 16)
		copyBtn.Activated:Connect(function()
			pcall(setclipboard, rec.lastError or "")
			createToast("info", "Copied", "Error traceback copied to clipboard.")
		end)
	end

	ActiveSubPanel = "error"
	SubPanel.Visible = true
	tween(SubPanel, TOKENS.animBase, { Position = UDim2.fromScale(0, 0) })
end

local function openScriptSettings(rec)
	for _, child in ipairs(SubScroll:GetChildren()) do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	SubTitleLbl.Text = rec.data.name .. " — Settings"

	for idx, setting in ipairs(rec.data.settings or {}) do
		local row = create("Frame", {
			Size = UDim2.new(1, 0, 0, setting.type == "slider" and 66 or 48),
			BackgroundColor3 = CurrentTheme.surface,
			LayoutOrder = idx,
			ZIndex = 27,
			Parent = SubScroll,
		})
		addCorner(row, TOKENS.radiusCard)
		local st = addStroke(row, 1, 0.2)
		st.Color = CurrentTheme.border

		if setting.type == "toggle" then
			local lbl = create("TextLabel", {
				Size = UDim2.new(1, -68, 1, 0),
				Position = UDim2.fromOffset(12, 0),
				BackgroundTransparency = 1,
				Font = TOKENS.fontMedium,
				Text = setting.label,
				TextSize = TOKENS.textSm,
				TextColor3 = CurrentTheme.text,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 28,
				Parent = row,
			})
			addTextConstraint(lbl, 12, 16)

			local hit = create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Size = UDim2.fromOffset(48, 44),
				Position = UDim2.new(1, -10, 0.5, 0),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 28,
				Parent = row,
			})
			local track = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(44, 24),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundColor3 = rec.env.values[setting.key] and CurrentTheme.accent or CurrentTheme.surface2,
				ZIndex = 28,
				Parent = hit,
			})
			addCorner(track, 999)
			local knob = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.fromOffset(18, 18),
				Position = rec.env.values[setting.key] and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				ZIndex = 29,
				Parent = track,
			})
			addCorner(knob, 999)

			hit.Activated:Connect(function()
				local nextVal = not rec.env.values[setting.key]
				rec.env.values[setting.key] = nextVal
				tween(track, TOKENS.animFast, {
					BackgroundColor3 = nextVal and CurrentTheme.accent or CurrentTheme.surface2,
				})
				tween(knob, TOKENS.animFast, {
					Position = nextVal and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				})
			end)

		elseif setting.type == "slider" then
			local minV = setting.min or 0
			local maxV = setting.max or 100
			local curV = tonumber(rec.env.values[setting.key]) or minV

			local lbl = create("TextLabel", {
				Size = UDim2.new(0.68, -12, 0, 24),
				Position = UDim2.fromOffset(12, 6),
				BackgroundTransparency = 1,
				Font = TOKENS.fontMedium,
				Text = setting.label,
				TextSize = TOKENS.textXs,
				TextColor3 = CurrentTheme.text,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 28,
				Parent = row,
			})
			addTextConstraint(lbl, 12, 15)

			local valLbl = create("TextLabel", {
				AnchorPoint = Vector2.new(1, 0),
				Size = UDim2.new(0.32, -12, 0, 24),
				Position = UDim2.new(1, -12, 0, 6),
				BackgroundTransparency = 1,
				Font = TOKENS.fontBold,
				Text = tostring(curV),
				TextSize = TOKENS.textXs,
				TextColor3 = CurrentTheme.accent,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 28,
				Parent = row,
			})
			addTextConstraint(valLbl, 12, 15)

			local sliderHit = create("TextButton", {
				Size = UDim2.new(1, -24, 0, 34),
				Position = UDim2.fromOffset(12, 28),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 28,
				Parent = row,
			})
			local barBg = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.new(1, 0, 0, 6),
				Position = UDim2.fromScale(0, 0.5),
				BackgroundColor3 = CurrentTheme.surface2,
				ZIndex = 28,
				Parent = sliderHit,
			})
			addCorner(barBg, 999)
			local pct = math.clamp((curV - minV) / math.max(1, maxV - minV), 0, 1)
			local fill = create("Frame", {
				Size = UDim2.fromScale(pct, 1),
				BackgroundColor3 = CurrentTheme.accent,
				ZIndex = 29,
				Parent = barBg,
			})
			addCorner(fill, 999)

			local sliding = false
			local function applySliderX(absX)
				local rel = math.clamp((absX - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X), 0, 1)
				fill.Size = UDim2.fromScale(rel, 1)
				local val = math.floor(minV + (maxV - minV) * rel + 0.5)
				rec.env.values[setting.key] = val
				valLbl.Text = tostring(val)
			end

			sliderHit.InputBegan:Connect(function(input)
				if isPointerDown(input) then
					sliding = true
					applySliderX(input.Position.X)
				end
			end)
			trackConn(UserInputService.InputChanged:Connect(function(input)
				if sliding and isPointerMove(input) then
					applySliderX(input.Position.X)
				end
			end))
			trackConn(UserInputService.InputEnded:Connect(function(input)
				if isPointerDown(input) then
					sliding = false
				end
			end))
		end
	end

	ActiveSubPanel = "settings"
	SubPanel.Visible = true
	tween(SubPanel, TOKENS.animBase, { Position = UDim2.fromScale(0, 0) })
end

local function stopScript(rec, silent)
	if rec.cleanupFn then
		local ok, err = pcall(rec.cleanupFn)
		rec.cleanupFn = nil
		if not ok then
			rec.lastError = tostring(err)
			rec:setState("Error")
			createToast("error", "Stop Error", rec.data.name .. " threw error on stop.")
			return
		end
	end
	rec:setState("Idle")
	if not silent then
		createToast("info", "Stopped", rec.data.name .. " stopped.")
	end
end

local function executeScript(rec)
	if rec.state == "Loading" then return end
	if rec.state == "Running" then
		stopScript(rec, false)
		return
	end

	rec.lastError = nil
	rec:setState("Loading")

	task.spawn(function()
		task.wait(0.05) -- allow spinner frame to render cleanly
		if Destroyed then return end

		if type(loadstring) ~= "function" then
			rec.lastError = "Executor environment does not expose loadstring()."
			rec:setState("Error")
			createToast("error", "Unsupported Executor", "loadstring() is unavailable.")
			return
		end

		local chunk, compileErr = loadstring(rec.data.code or "")
		if not chunk then
			rec.lastError = tostring(compileErr)
			rec:setState("Error")
			createToast("error", "Compile Error", rec.data.name .. " — tap red badge for trace.")
			return
		end

		local ok, result = xpcall(function()
			return chunk(rec.env)
		end, debug.traceback)

		if Destroyed then return end

		if not ok then
			rec.lastError = tostring(result)
			rec:setState("Error")
			createToast("error", "Runtime Error", rec.data.name .. " — tap red badge for trace.")
			return
		end

		if type(result) == "function" then
			rec.cleanupFn = result
		elseif type(result) == "table" then
			if type(result.Stop) == "function" then
				rec.cleanupFn = function() result:Stop() end
			elseif type(result.Destroy) == "function" then
				rec.cleanupFn = function() result:Destroy() end
			end
		end

		rec:setState("Running")
		createToast("success", "Executed", rec.data.name .. " is active.")
	end)
end

-- Reusable Script Card Builder
local function createCard(tabIndex, scriptData, orderIndex)
	local initAuto = State.autoRun[scriptData.name]
	if initAuto == nil then
		initAuto = scriptData.autoRun == true
	end

	local envValues = {}
	for _, s in ipairs(scriptData.settings or {}) do
		envValues[s.key] = s.default
	end

	local card = create("Frame", {
		Name = "Card_" .. scriptData.name,
		Size = UDim2.new(1, 0, 0, 108),
		BackgroundColor3 = CurrentTheme.surface,
		LayoutOrder = orderIndex,
		ZIndex = 13,
		Parent = ScriptScroll,
	})
	addCorner(card, TOKENS.radiusCard)
	local cardStroke = addStroke(card, 1, 0.2)
	create("UIPadding", {
		PaddingLeft = UDim.new(0, 12),
		PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 10),
		Parent = card,
	})

	-- Top Row: Status indicator + Name + Error badge (if error)
	local topRow = create("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 14,
		Parent = card,
	})

	local stateDot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = CurrentTheme.textDim,
		BorderSizePixel = 0,
		ZIndex = 15,
		Parent = topRow,
	})
	addCorner(stateDot, 999)

	local spinnerIcon, setSpinnerColor = buildVectorIcon("spinner", 14, CurrentTheme.accent)
	spinnerIcon.AnchorPoint = Vector2.new(0, 0.5)
	spinnerIcon.Position = UDim2.new(0, -2, 0.5, 0)
	spinnerIcon.Visible = false
	spinnerIcon.ZIndex = 15
	spinnerIcon.Parent = topRow

	local nameLbl = create("TextLabel", {
		Size = UDim2.new(1, -86, 1, 0),
		Position = UDim2.fromOffset(16, 0),
		BackgroundTransparency = 1,
		Font = TOKENS.fontBold,
		Text = scriptData.name,
		TextSize = TOKENS.textSm,
		TextColor3 = CurrentTheme.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 14,
		Parent = topRow,
	})
	addTextConstraint(nameLbl, 12, 16)

	local errBadgeBtn = create("TextButton", {
		Name = "ErrorBadge",
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(68, 44),
		Position = UDim2.new(1, 0, 0.5, 0),
		BackgroundTransparency = 1,
		Text = "",
		Visible = false,
		ZIndex = 16,
		Parent = topRow,
	})
	local errPill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(64, 22),
		Position = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = CurrentTheme.error,
		BackgroundTransparency = 0.82,
		ZIndex = 16,
		Parent = errBadgeBtn,
	})
	addCorner(errPill, TOKENS.radiusPill)
	local errPillLbl = create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = TOKENS.fontBold,
		Text = "Error",
		TextSize = TOKENS.textXs,
		TextColor3 = CurrentTheme.error,
		ZIndex = 17,
		Parent = errPill,
	})
	addTextConstraint(errPillLbl, 12, 13)

	-- Middle Row: 1-line truncated description
	local descLbl = create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.fromOffset(0, 24),
		BackgroundTransparency = 1,
		Font = TOKENS.fontRegular,
		Text = scriptData.description or "",
		TextSize = TOKENS.textXs,
		TextColor3 = CurrentTheme.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 14,
		Parent = card,
	})
	addTextConstraint(descLbl, 12, 14)

	-- Bottom Row: Auto-Run Toggle (left) + Gear & Run/Stop Button (right)
	local bottomRow = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.new(1, 0, 0, 44),
		Position = UDim2.fromScale(0, 1),
		BackgroundTransparency = 1,
		ZIndex = 14,
		Parent = card,
	})

	-- Touch-flickable Auto-Run Toggle (>= 44x44 hitbox)
	local toggleHit = create("TextButton", {
		Name = "AutoToggle",
		Size = UDim2.fromOffset(88, 44),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 15,
		Parent = bottomRow,
	})
	local track = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(44, 24),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = initAuto and CurrentTheme.accent or CurrentTheme.surface2,
		ZIndex = 15,
		Parent = toggleHit,
	})
	addCorner(track, 999)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(18, 18),
		Position = initAuto and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 16,
		Parent = track,
	})
	addCorner(knob, 999)

	local autoLbl = create("TextLabel", {
		Size = UDim2.fromOffset(38, 44),
		Position = UDim2.fromOffset(50, 0),
		BackgroundTransparency = 1,
		Font = TOKENS.fontMedium,
		Text = "Auto",
		TextSize = TOKENS.textXs,
		TextColor3 = initAuto and CurrentTheme.text or CurrentTheme.textDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 15,
		Parent = toggleHit,
	})
	addTextConstraint(autoLbl, 12, 14)

	local autoEnabled = initAuto
	local function setAutoRun(val)
		autoEnabled = val
		State.autoRun[scriptData.name] = val
		saveState()
		tween(track, TOKENS.animFast, {
			BackgroundColor3 = val and CurrentTheme.accent or CurrentTheme.surface2,
		})
		tween(knob, TOKENS.animFast, {
			Position = val and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		})
		autoLbl.TextColor3 = val and CurrentTheme.text or CurrentTheme.textDim
	end

	-- Touch-flick + tap gesture on toggle without hijacking vertical scroll
	do
		local pressStart = nil
		toggleHit.InputBegan:Connect(function(input)
			if isPointerDown(input) then
				pressStart = Vector2.new(input.Position.X, input.Position.Y)
			end
		end)
		toggleHit.InputEnded:Connect(function(input)
			if not pressStart or not isPointerDown(input) then return end
			local delta = Vector2.new(input.Position.X, input.Position.Y) - pressStart
			pressStart = nil
			if delta.Magnitude <= 8 then
				setAutoRun(not autoEnabled)
			elseif math.abs(delta.X) > 10 and math.abs(delta.X) > math.abs(delta.Y) * 1.5 then
				setAutoRun(delta.X > 0)
			end
		end)
	end

	-- Right actions container
	local hasSettings = type(scriptData.settings) == "table" and #scriptData.settings > 0
	local gearBtn, setGearIconColor
	if hasSettings then
		gearBtn = create("TextButton", {
			Name = "SettingsBtn",
			AnchorPoint = Vector2.new(1, 0.5),
			Size = UDim2.fromOffset(44, 44),
			Position = UDim2.new(1, -92, 0.5, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 15,
			Parent = bottomRow,
		})
		local gearPill = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(36, 36),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = CurrentTheme.surface2,
			ZIndex = 15,
			Parent = gearBtn,
		})
		addCorner(gearPill, TOKENS.radiusSm)
		local gIcon
		gIcon, setGearIconColor = buildVectorIcon("gear", 16, CurrentTheme.textDim)
		gIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		gIcon.Position = UDim2.fromScale(0.5, 0.5)
		gIcon.ZIndex = 16
		gIcon.Parent = gearPill

		onTheme(function(t)
			gearPill.BackgroundColor3 = t.surface2
			setGearIconColor(t.textDim)
		end)
	end

	local runBtn = create("TextButton", {
		Name = "RunBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(86, 44),
		Position = UDim2.new(1, 0, 0.5, 0),
		BackgroundColor3 = CurrentTheme.accent,
		Font = TOKENS.fontBold,
		Text = "Run",
		TextSize = TOKENS.textSm,
		TextColor3 = CurrentTheme.accentText,
		AutoButtonColor = false,
		ZIndex = 15,
		Parent = bottomRow,
	})
	addCorner(runBtn, TOKENS.radiusSm)
	addTextConstraint(runBtn, 12, 16)

	-- Build search haystack
	local tagStr = table.concat(scriptData.tags or {}, " ")
	local haystack = string.lower(
		(scriptData.name or "") .. " " .. (scriptData.description or "") .. " " .. tagStr
	)

	local rec = {
		tabIndex = tabIndex,
		data = scriptData,
		card = card,
		haystack = haystack,
		state = "Idle",
		lastError = nil,
		cleanupFn = nil,
		spinnerIcon = spinnerIcon,
		env = {
			values = envValues,
			notify = createToast,
		},
	}

	function rec:setState(newState)
		self.state = newState
		errBadgeBtn.Visible = (newState == "Error")
		spinnerIcon.Visible = (newState == "Loading")
		stateDot.Visible = (newState ~= "Loading")

		if newState == "Idle" then
			stateDot.BackgroundColor3 = CurrentTheme.textDim
			runBtn.Text = "Run"
			tween(runBtn, TOKENS.animFast, { BackgroundColor3 = CurrentTheme.accent })
			runBtn.TextColor3 = CurrentTheme.accentText
		elseif newState == "Loading" then
			runBtn.Text = "..."
			tween(runBtn, TOKENS.animFast, { BackgroundColor3 = CurrentTheme.surface2 })
			runBtn.TextColor3 = CurrentTheme.textDim
		elseif newState == "Running" then
			stateDot.BackgroundColor3 = CurrentTheme.success
			runBtn.Text = "Stop"
			tween(runBtn, TOKENS.animFast, { BackgroundColor3 = CurrentTheme.surface2 })
			runBtn.TextColor3 = CurrentTheme.success
		elseif newState == "Error" then
			stateDot.BackgroundColor3 = CurrentTheme.error
			runBtn.Text = "Retry"
			tween(runBtn, TOKENS.animFast, { BackgroundColor3 = CurrentTheme.accent })
			runBtn.TextColor3 = CurrentTheme.accentText
		end
		recomputeGlobalStatus()
	end

	onTheme(function(t)
		card.BackgroundColor3 = t.surface
		cardStroke.Color = t.border
		nameLbl.TextColor3 = t.text
		descLbl.TextColor3 = t.textDim
		track.BackgroundColor3 = autoEnabled and t.accent or t.surface2
		autoLbl.TextColor3 = autoEnabled and t.text or t.textDim
		errPill.BackgroundColor3 = t.error
		errPillLbl.TextColor3 = t.error
		setSpinnerColor(t.accent)
		rec:setState(rec.state)
	end)

	runBtn.Activated:Connect(function()
		executeScript(rec)
	end)
	errBadgeBtn.Activated:Connect(function()
		openErrorViewer(rec)
	end)
	if gearBtn then
		gearBtn.Activated:Connect(function()
			openScriptSettings(rec)
		end)
	end

	table.insert(ScriptRecords, rec)
	return rec
end

-- ============================================================================
-- [10] RENDER TABS & CARDS FROM CONFIG
-- ============================================================================
local TabButtons = {}
local IsSidebarLayout = initSidebar

local function updateTabIndicator(animate)
	local activeEntry = TabButtons[SelectedTabIndex]
	if not activeEntry then return end
	local btn = activeEntry.button
	local targetSize, targetPos
	if IsSidebarLayout then
		targetSize = UDim2.fromOffset(3, math.max(24, btn.AbsoluteSize.Y - 14))
		targetPos = UDim2.fromOffset(2, btn.Position.Y.Offset + 7)
	else
		local w = math.max(28, btn.AbsoluteSize.X - 16)
		targetSize = UDim2.fromOffset(w, 3)
		targetPos = UDim2.fromOffset(btn.Position.X.Offset + 8, 43)
	end
	if animate then
		tween(TabIndicator, TOKENS.animBase, { Size = targetSize, Position = targetPos })
	else
		TabIndicator.Size = targetSize
		TabIndicator.Position = targetPos
	end
end

local function refreshVisibleCards()
	local q = string.lower(SearchQuery)
	local visibleCount = 0
	for _, rec in ipairs(ScriptRecords) do
		local tabMatch = (rec.tabIndex == SelectedTabIndex)
		local queryMatch = (q == "") or (string.find(rec.haystack, q, 1, true) ~= nil)
		local show = tabMatch and queryMatch
		rec.card.Visible = show
		if show then
			visibleCount += 1
		end
	end
	EmptyStateLbl.Visible = (visibleCount == 0)
	updateScriptCanvas()
end

local function selectTab(index, animate)
	SelectedTabIndex = index
	closeSubPanel()
	for i, entry in ipairs(TabButtons) do
		local isSel = (i == index)
		entry.label.Font = isSel and TOKENS.fontBold or TOKENS.fontMedium
		entry.label.TextColor3 = isSel and CurrentTheme.text or CurrentTheme.textDim
		if animate then
			tween(entry.button, TOKENS.animFast, {
				BackgroundColor3 = isSel and CurrentTheme.surface2 or CurrentTheme.surface,
			})
		else
			entry.button.BackgroundColor3 = isSel and CurrentTheme.surface2 or CurrentTheme.surface
		end
	end
	refreshVisibleCards()
	task.defer(function()
		updateTabIndicator(animate)
	end)
end

for tabIdx, tabData in ipairs(CONFIG.tabs or {}) do
	local tabBtn = create("TextButton", {
		Name = "Tab_" .. tabData.name,
		Size = UDim2.new(0, 84, 0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = CurrentTheme.surface,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = tabIdx,
		ZIndex = 14,
		Parent = TabScroll,
	})
	addCorner(tabBtn, TOKENS.radiusSm)
	create("UIPadding", {
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
		Parent = tabBtn,
	})

	local tabLbl = create("TextLabel", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = TOKENS.fontMedium,
		Text = tabData.name,
		TextSize = TOKENS.textSm,
		TextColor3 = CurrentTheme.textDim,
		ZIndex = 15,
		Parent = tabBtn,
	})
	addTextConstraint(tabLbl, 12, 16)

	tabBtn.Activated:Connect(function()
		selectTab(tabIdx, true)
	end)

	table.insert(TabButtons, {
		button = tabBtn,
		label = tabLbl,
	})

	for scriptIdx, scriptData in ipairs(tabData.scripts or {}) do
		createCard(tabIdx, scriptData, scriptIdx)
	end
end

onTheme(function(t)
	for i, entry in ipairs(TabButtons) do
		local isSel = (i == SelectedTabIndex)
		entry.button.BackgroundColor3 = isSel and t.surface2 or t.surface
		entry.label.TextColor3 = isSel and t.text or t.textDim
	end
end)

-- Search Box live filtering (zero debounce lag)
SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	SearchQuery = SearchBox.Text
	ClearSearchBtn.Visible = (#SearchQuery > 0)
	refreshVisibleCards()
end)

ClearSearchBtn.Activated:Connect(function()
	SearchBox.Text = ""
	SearchBox:CaptureFocus()
end)

SearchBox.Focused:Connect(function()
	tween(SearchStroke, TOKENS.animFast, { Color = CurrentTheme.accent })
end)
SearchBox.FocusLost:Connect(function()
	tween(SearchStroke, TOKENS.animFast, { Color = CurrentTheme.border })
end)

-- ============================================================================
-- [11] RESPONSIVE LAYOUT (Mobile Tab Strip <-> PC Sidebar >= 720px)
-- ============================================================================
local function applyResponsiveLayout()
	local w, h, sidebar = computePanelDimensions()
	IsSidebarLayout = sidebar
	MainPanel.Size = UDim2.fromOffset(w, h)

	if sidebar then
		local sideW = 112
		TabNavFrame.Size = UDim2.new(0, sideW, 1, 0)
		TabNavDivider.AnchorPoint = Vector2.new(1, 0)
		TabNavDivider.Size = UDim2.new(0, 1, 1, 0)
		TabNavDivider.Position = UDim2.fromScale(1, 0)

		TabScroll.ScrollingDirection = Enum.ScrollingDirection.Y
		TabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		TabListLayout.FillDirection = Enum.FillDirection.Vertical
		TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		TabListLayout.VerticalAlignment = Enum.VerticalAlignment.Top

		for _, entry in ipairs(TabButtons) do
			entry.button.AutomaticSize = Enum.AutomaticSize.None
			entry.button.Size = UDim2.new(1, 0, 0, 44)
			entry.label.AutomaticSize = Enum.AutomaticSize.None
			entry.label.Size = UDim2.fromScale(1, 1)
			entry.label.TextXAlignment = Enum.TextXAlignment.Left
		end

		ContentPane.Size = UDim2.new(1, -sideW, 1, 0)
		ContentPane.Position = UDim2.fromOffset(sideW, 0)
	else
		TabNavFrame.Size = UDim2.new(1, 0, 0, 46)
		TabNavDivider.AnchorPoint = Vector2.new(0, 1)
		TabNavDivider.Size = UDim2.new(1, 0, 0, 1)
		TabNavDivider.Position = UDim2.fromScale(0, 1)

		TabScroll.ScrollingDirection = Enum.ScrollingDirection.X
		TabScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
		TabListLayout.FillDirection = Enum.FillDirection.Horizontal
		TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		TabListLayout.VerticalAlignment = Enum.VerticalAlignment.Center

		for _, entry in ipairs(TabButtons) do
			entry.button.AutomaticSize = Enum.AutomaticSize.X
			entry.button.Size = UDim2.new(0, 80, 0, 44)
			entry.label.AutomaticSize = Enum.AutomaticSize.X
			entry.label.Size = UDim2.new(0, 0, 1, 0)
			entry.label.TextXAlignment = Enum.TextXAlignment.Center
		end

		ContentPane.Size = UDim2.new(1, 0, 1, -46)
		ContentPane.Position = UDim2.fromOffset(0, 46)
	end

	if SavedPanelCenter then
		MainPanel.Position = clampPanelToSafeBounds(SavedPanelCenter)
	else
		centerPanel(false)
	end

	task.defer(function()
		updateTabIndicator(false)
	end)
end

applyResponsiveLayout()
selectTab(1, false)

-- ============================================================================
-- [12] FLOATING TOGGLE BUTTON (FAB: Tap, Double-Tap Panic, Long-Press Reset)
-- ============================================================================
local FAB_SIZE = 56

local function getDefaultFabOffset()
	local _, _, _, maxX, maxY = getSafeViewport()
	return Vector2.new(maxX - (FAB_SIZE * 0.5) - 18, maxY - (FAB_SIZE * 0.5) - 18)
end

local function clampFabOffset(pos)
	local _, minX, minY, maxX, maxY = getSafeViewport()
	local half = FAB_SIZE * 0.5
	return Vector2.new(
		math.clamp(pos.X, minX + half + 6, math.max(minX + half + 6, maxX - half - 6)),
		math.clamp(pos.Y, minY + half + 6, math.max(minY + half + 6, maxY - half - 6))
	)
end

local initFabVec = getDefaultFabOffset()
if State.fabPos and type(State.fabPos.x) == "number" and type(State.fabPos.y) == "number" then
	initFabVec = clampFabOffset(Vector2.new(State.fabPos.x, State.fabPos.y))
end

local FabBtn = create("TextButton", {
	Name = "FloatingToggleFAB",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Size = UDim2.fromOffset(FAB_SIZE, FAB_SIZE),
	Position = UDim2.fromOffset(initFabVec.X, initFabVec.Y),
	BackgroundColor3 = CurrentTheme.surface,
	Text = "",
	AutoButtonColor = false,
	ZIndex = 40,
	Parent = RootGui,
})
addCorner(FabBtn, TOKENS.radiusPanel)
local FabStroke = addStroke(FabBtn, 1.5, 0.15)
local FabScale = create("UIScale", { Scale = 1, Parent = FabBtn })

local FabIcon, setFabIconColor = buildVectorIcon("hub", 26, CurrentTheme.accent)
FabIcon.AnchorPoint = Vector2.new(0.5, 0.5)
FabIcon.Position = UDim2.fromScale(0.5, 0.5)
FabIcon.ZIndex = 41
FabIcon.Parent = FabBtn

onTheme(function(t)
	FabBtn.BackgroundColor3 = t.surface
	FabStroke.Color = t.accent
	setFabIconColor(t.accent)
end)

local function setPanelOpen(openState)
	if PanicHidden then return end
	PanelOpen = openState
	if openState then
		MainPanel.Visible = true
		MainScale.Scale = 0.9
		MainPanel.BackgroundTransparency = 1
		tween(MainScale, TOKENS.animBase, { Scale = 1 })
		tween(MainPanel, TOKENS.animBase, { BackgroundTransparency = CurrentTheme.bgTransparency })
	else
		tween(MainScale, TOKENS.animBase, { Scale = 0.9 })
		tween(MainPanel, TOKENS.animBase, { BackgroundTransparency = 1 })
		task.delay(TOKENS.animBase + 0.02, function()
			if not PanelOpen then
				MainPanel.Visible = false
			end
		end)
	end
end

local function triggerPanicHide()
	PanicHidden = true
	PanelOpen = false
	MainPanel.Visible = false
	FabBtn.Visible = false
	ToastContainer.Visible = false
end

local function restoreFromPanic()
	if not PanicHidden then return end
	PanicHidden = false
	FabBtn.Visible = true
	ToastContainer.Visible = true
	setPanelOpen(true)
	createToast("info", "Restored", "Hub interface restored.")
end

-- FAB Gesture Controller (Drag >8px, Tap toggle, Double-tap panic, Long-press reset)
do
	local holding = false
	local dragged = false
	local longPressTriggered = false
	local pressToken = 0
	local startPointer = Vector2.zero
	local startFabPos = Vector2.zero
	local lastTapTime = 0

	FabBtn.InputBegan:Connect(function(input)
		if not isPointerDown(input) then return end
		holding = true
		dragged = false
		longPressTriggered = false
		pressToken += 1
		local myToken = pressToken

		startPointer = Vector2.new(input.Position.X, input.Position.Y)
		startFabPos = Vector2.new(FabBtn.Position.X.Offset, FabBtn.Position.Y.Offset)
		tween(FabScale, 0.12, { Scale = 0.93 })

		-- Long-press detection (0.55s without dragging -> reset positions)
		task.delay(0.55, function()
			if holding and not dragged and pressToken == myToken and not Destroyed then
				longPressTriggered = true
				local defPos = getDefaultFabOffset()
				State.fabPos = { x = defPos.X, y = defPos.Y }
				saveState()
				SavedPanelCenter = nil
				tween(FabBtn, TOKENS.animBase, { Position = UDim2.fromOffset(defPos.X, defPos.Y) })
				centerPanel(true)
				createToast("info", "Position Reset", "Toggle button and panel restored to default.")
			end
		end)
	end)

	trackConn(UserInputService.InputChanged:Connect(function(input)
		if not holding or not isPointerMove(input) then return end
		local delta = Vector2.new(input.Position.X, input.Position.Y) - startPointer
		if not dragged and delta.Magnitude > 8 then
			dragged = true
		end
		if dragged then
			local clamped = clampFabOffset(startFabPos + delta)
			FabBtn.Position = UDim2.fromOffset(clamped.X, clamped.Y)
		end
	end))

	trackConn(UserInputService.InputEnded:Connect(function(input)
		if not holding or not isPointerDown(input) then return end
		holding = false
		pressToken += 1
		tween(FabScale, 0.12, { Scale = 1 })

		if dragged then
			local pos = FabBtn.Position
			State.fabPos = { x = pos.X.Offset, y = pos.Y.Offset }
			saveState()
			return
		end

		if longPressTriggered then return end

		local now = os.clock()
		if (now - lastTapTime) <= 0.32 then
			lastTapTime = 0
			triggerPanicHide()
		else
			lastTapTime = now
			setPanelOpen(not PanelOpen)
		end
	end))
end

MinBtn.Activated:Connect(function()
	setPanelOpen(false)
end)

-- Full cleanup routine
local function destroyHub()
	if Destroyed then return end
	Destroyed = true
	for _, rec in ipairs(ScriptRecords) do
		if rec.state == "Running" then
			stopScript(rec, true)
		end
	end
	for _, conn in ipairs(Connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(Connections)
	if RootGui then
		pcall(function() RootGui:Destroy() end)
	end
end
_G[HUB_TAG .. "_Cleanup"] = destroyHub

-- Two-step close confirmation on (×) to prevent accidental mobile taps
local CloseConfirmPending = false
CloseBtn.Activated:Connect(function()
	if not CloseConfirmPending then
		CloseConfirmPending = true
		createToast("warn", "Confirm Close", "Tap X again within 3s to unload hub completely.")
		task.delay(3.0, function()
			CloseConfirmPending = false
		end)
	else
		destroyHub()
	end
end)

-- ============================================================================
-- [13] VIRTUAL KEYBOARD AVOIDANCE, VIEWPORT RESIZE & RUNTIME LOOP
-- ============================================================================
local PreKeyboardPos = nil

local function adjustForKeyboard()
	local visible = false
	local kbSize = Vector2.zero
	pcall(function()
		visible = UserInputService.OnScreenKeyboardVisible
		kbSize = UserInputService.OnScreenKeyboardSize
	end)

	if visible and kbSize.Y > 0 then
		local vp = getSafeViewport()
		local kbTopY = vp.Y - kbSize.Y
		local panelBottomY = MainPanel.AbsolutePosition.Y + MainPanel.AbsoluteSize.Y
		if panelBottomY > kbTopY - 12 then
			if not PreKeyboardPos then
				PreKeyboardPos = MainPanel.Position
			end
			local shift = (panelBottomY - kbTopY) + 16
			local targetY = math.max((MainPanel.AbsoluteSize.Y * 0.5) + 8, MainPanel.Position.Y.Offset - shift)
			tween(MainPanel, TOKENS.animFast, {
				Position = UDim2.fromOffset(MainPanel.Position.X.Offset, targetY),
			})
		end
	elseif PreKeyboardPos then
		tween(MainPanel, TOKENS.animBase, { Position = PreKeyboardPos })
		PreKeyboardPos = nil
	end
end

pcall(function()
	trackConn(UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(adjustForKeyboard))
	trackConn(UserInputService:GetPropertyChangedSignal("OnScreenKeyboardSize"):Connect(adjustForKeyboard))
end)

-- Viewport resize listener (handles screen rotation & window resizing)
local function bindCameraViewport()
	local cam = Workspace.CurrentCamera
	if not cam then return end
	trackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		applyResponsiveLayout()
		local clampedFab = clampFabOffset(Vector2.new(FabBtn.Position.X.Offset, FabBtn.Position.Y.Offset))
		FabBtn.Position = UDim2.fromOffset(clampedFab.X, clampedFab.Y)
	end))
end
bindCameraViewport()
trackConn(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraViewport))

-- Keyboard shortcuts (respecting gameProcessedEvent)
trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
	if gameProcessedEvent then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		if PanicHidden then
			restoreFromPanic()
		else
			setPanelOpen(not PanelOpen)
		end
	end
end))

-- 3-finger touch gesture restores from Panic Hide on mobile
trackConn(UserInputService.TouchStarted:Connect(function(_, gameProcessedEvent)
	if gameProcessedEvent or not PanicHidden then return end
	if #UserInputService:GetTouches() >= 3 then
		restoreFromPanic()
	end
end))

-- Heartbeat loop: FPS readout + loading spinner rotation
do
	local frameCount = 0
	local elapsed = 0
	trackConn(RunService.Heartbeat:Connect(function(dt)
		if Destroyed then return end
		frameCount += 1
		elapsed += dt
		if elapsed >= 0.5 then
			local fps = math.floor((frameCount / elapsed) + 0.5)
			FpsLbl.Text = tostring(fps) .. " FPS"
			frameCount = 0
			elapsed = 0
		end

		for _, rec in ipairs(ScriptRecords) do
			if rec.state == "Loading" and rec.spinnerIcon.Visible then
				rec.spinnerIcon.Rotation = (rec.spinnerIcon.Rotation + dt * 360) % 360
			end
		end
	end))
end

-- Trigger auto-run scripts on boot
for _, rec in ipairs(ScriptRecords) do
	local shouldRun = State.autoRun[rec.data.name]
	if shouldRun == nil then
		shouldRun = rec.data.autoRun == true
	end
	if shouldRun then
		executeScript(rec)
	end
end

createToast("info", CONFIG.name .. " Ready", "Double-tap FAB for panic hide, hold to reset.")
