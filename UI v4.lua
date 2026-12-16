--UI v4 Developer discord : @nelessk

local session = getgenv()
local sessionKey = "__Ui_v9_active_session"
local previousSession = session[sessionKey]
if type(previousSession) == "table" and type(previousSession.unload) == "function" then
    previousSession.unload()
end

local function createUiV9Library()

	local uis = cloneref(game:GetService("UserInputService"))
	local players = cloneref(game:GetService("Players"))
	local ws = cloneref(game:GetService("Workspace"))
	local http_service = cloneref(game:GetService("HttpService"))
	local gui_service = cloneref(game:GetService("GuiService"))
	local lighting = cloneref(game:GetService("Lighting"))
	local run = cloneref(game:GetService("RunService"))
	local stats = cloneref(game:GetService("Stats"))
	local coregui = cloneref(game:GetService("CoreGui"))
	local debris = cloneref(game:GetService("Debris"))
	local tween_service = cloneref(game:GetService("TweenService"))
	local sound_service = cloneref(game:GetService("SoundService"))
	local starter_gui = cloneref(game:GetService("StarterGui"))
	local rs = cloneref(game:GetService("ReplicatedStorage"))

	local vec2 = Vector2.new
	local vec3 = Vector3.new
	local dim2 = UDim2.new
	local dim = UDim.new
	local rect = Rect.new
	local cfr = CFrame.new
	local empty_cfr = cfr()
	local point_object_space = empty_cfr.PointToObjectSpace
	local angle = CFrame.Angles
	local dim_offset = UDim2.fromOffset

	local color = Color3.new
	local hsv = Color3.fromHSV
	local rgb = Color3.fromRGB
	local hex = Color3.fromHex
	local rgbseq = ColorSequence.new
	local rgbkey = ColorSequenceKeypoint.new
	local numseq = NumberSequence.new
	local numkey = NumberSequenceKeypoint.new

	local camera = ws.CurrentCamera
	local lp = players.LocalPlayer
	local mouse = lp:GetMouse()
	local gui_offset = gui_service:GetGuiInset().Y

	local max = math.max
	local floor = math.floor
	local min = math.min
	local abs = math.abs
	local noise = math.noise
	local rad = math.rad
	local random = math.random
	local pow = math.pow
	local sin = math.sin
	local pi = math.pi
	local tan = math.tan
	local atan2 = math.atan2
	local cos = math.cos
	local round = math.round;
	local clamp = math.clamp;
	local ceil = math.ceil;
	local sqrt = math.sqrt;
	local acos = math.acos;

	local insert = table.insert
	local find = table.find
	local remove = table.remove
	local concat = table.concat

	local library = {
        initializing = true,
		directory = "Atlanta",
		folders = {
			"/fonts",
			"/configs",
			"/images"
		},
		flags = {},
		config_flags = {},
		visible_flags = {},
		guis = {},
		connections = {},
		panels = {},
		motion_tweens = setmetatable({}, {__mode = "k"}),
		popup_layers = setmetatable({}, {__mode = "k"}),
		dropdown_states = setmetatable({}, {__mode = "k"}),
		hover_refreshers = setmetatable({}, {__mode = "k"}),
		notifications = {},
        tab_theme_refreshers = {},
		playerlist_data = {},

		current_tab,
		current_element_open,
		dock_button_holder,
		old_config;
		font,
		keybind_list,
		binds = {},

		instances = {};
		drawings = {};

		display_orders = 0;
	}

    library.unloaded = false
    function library.unload()
        if library.unloaded then return end
        library.unloaded = true
        for _, connection in pairs(library.connections) do
            pcall(function() connection:Disconnect() end)
        end
        for _, animation in pairs(library.motion_tweens) do
            pcall(function() animation:Cancel() end)
        end
        for _, gui in pairs(library.guis) do
            pcall(function() gui.Enabled = false end)
        end
        for _, drawing in pairs(library.drawings) do
            pcall(function() drawing:Remove() end)
        end
        for i = #library.instances, 1, -1 do
            local obj = library.instances[i]
            pcall(function() obj:Destroy() end)
        end
        if session[sessionKey] == library then session[sessionKey] = nil end
        if session.load_config == library.session_load_config then session.load_config = nil end
        table.clear(library.connections)
        table.clear(library.motion_tweens)
        table.clear(library.instances)
        table.clear(library.guis)
        table.clear(library.drawings)
    end
    session[sessionKey] = library

	local flags = library.flags
	local config_flags = library.config_flags

	local themes = {
		preset = {
			["outline"] = hex("#0A0A0A"),
			["inline"] = hex("#2D2D2D"),
			["accent"] = hex("#FFFFFF"),
			["high_contrast"] = hex("#141414"),
			["low_contrast"] = hex("#1E1E1E"),
			["text"] = hex("#DDDDDD"),
			["text_outline"] = rgb(0, 0, 0),
			["glow"] = hex("#FFFFFF"),
		},

		utility = {
			["outline"] = {
				["BackgroundColor3"] = {},
				["Color"] = {},
			},
			["inline"] = {
				["BackgroundColor3"] = {},
				["ImageColor3"] = {},
			},
			["accent"] = {
				["BackgroundColor3"] = {},
				["TextColor3"] = {},
				["ImageColor3"] = {},
				["ScrollBarImageColor3"] = {}
			},
			["contrast"] = {
				["Color"] = {},
			},
			["text"] = {
				["TextColor3"] = {},
			},
			["text_outline"] = {
				["Color"] = {},
			},
			["glow"] = {
				["ImageColor3"] = {},
			},
			["high_contrast"] = {
				["BackgroundColor3"] = {},
			},
			["low_contrast"] = {
				["BackgroundColor3"] = {},
			}
		},

		find = {
			["Frame"] = "BackgroundColor3",
			["TextLabel"] = "TextColor3",
			["UIGradient"] = "Color",
			["UIStroke"] = "Color",
			["ImageLabel"] = "ImageColor3",
			["TextButton"] = "BackgroundColor3",
			["ScrollingFrame"] = "ScrollBarImageColor3"
		}
	}

	local keys = {
		[Enum.KeyCode.LeftShift] = "LShift",
		[Enum.KeyCode.RightShift] = "RShift",
		[Enum.KeyCode.LeftControl] = "LCtrl",
		[Enum.KeyCode.RightControl] = "RCtrl",
		[Enum.KeyCode.Insert] = "Ins",
		[Enum.KeyCode.Backspace] = "Backspace",
		[Enum.KeyCode.Return] = "Enter",
		[Enum.KeyCode.LeftAlt] = "LAlt",
		[Enum.KeyCode.RightAlt] = "RAlt",
		[Enum.KeyCode.CapsLock] = "CapsLock",
		[Enum.KeyCode.One] = "1",
		[Enum.KeyCode.Two] = "2",
		[Enum.KeyCode.Three] = "3",
		[Enum.KeyCode.Four] = "4",
		[Enum.KeyCode.Five] = "5",
		[Enum.KeyCode.Six] = "6",
		[Enum.KeyCode.Seven] = "7",
		[Enum.KeyCode.Eight] = "8",
		[Enum.KeyCode.Nine] = "9",
		[Enum.KeyCode.Zero] = "0",
		[Enum.KeyCode.KeypadOne] = "Num1",
		[Enum.KeyCode.KeypadTwo] = "Num2",
		[Enum.KeyCode.KeypadThree] = "Num3",
		[Enum.KeyCode.KeypadFour] = "Num4",
		[Enum.KeyCode.KeypadFive] = "Num5",
		[Enum.KeyCode.KeypadSix] = "Num6",
		[Enum.KeyCode.KeypadSeven] = "Num7",
		[Enum.KeyCode.KeypadEight] = "Num8",
		[Enum.KeyCode.KeypadNine] = "Num9",
		[Enum.KeyCode.KeypadZero] = "Num0",
		[Enum.KeyCode.Minus] = "-",
		[Enum.KeyCode.Equals] = "=",
		[Enum.KeyCode.Tilde] = "~",
		[Enum.KeyCode.LeftBracket] = "[",
		[Enum.KeyCode.RightBracket] = "]",
		[Enum.KeyCode.RightParenthesis] = ")",
		[Enum.KeyCode.LeftParenthesis] = "(",
		[Enum.KeyCode.Semicolon] = ",",
		[Enum.KeyCode.Quote] = "'",
		[Enum.KeyCode.BackSlash] = "\\",
		[Enum.KeyCode.Comma] = ",",
		[Enum.KeyCode.Period] = ".",
		[Enum.KeyCode.Slash] = "/",
		[Enum.KeyCode.Asterisk] = "*",
		[Enum.KeyCode.Plus] = "+",
		[Enum.KeyCode.Period] = ".",
		[Enum.KeyCode.Backquote] = "`",
		[Enum.UserInputType.MouseButton1] = "MB1",
		[Enum.UserInputType.MouseButton2] = "MB2",
		[Enum.UserInputType.MouseButton3] = "MB3",
		[Enum.KeyCode.Escape] = "Esc",
		[Enum.KeyCode.Space] = "Space",
        [Enum.KeyCode.Delete] = "Del",
        [Enum.KeyCode.PageUp] = "PgUp",
        [Enum.KeyCode.PageDown] = "PgDn",
	}

	library.__index = library

	for _, path in next, library.folders do
		makefolder(library.directory .. path)
	end

	library.font = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)

	local config_holder

		function library:hoverify(hover, parent, allowHover)
			if parent:IsA("GuiButton") then parent.AutoButtonColor = false end
			local stroke = Instance.new("UIStroke")
			stroke.Name = "UiV9HoverInside"
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			local isToggle = parent.Name == "!toggle"
			stroke.Thickness = isToggle and 1 or 0.5
			stroke.Transparency = 1
			stroke.Color = themes.preset.accent
			stroke.LineJoinMode = Enum.LineJoinMode.Miter
			local insetStroke = pcall(function()
				stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
			end)
			local edges, overlay = {}, nil
			if insetStroke then
				stroke.Parent = parent
			else
				stroke:Destroy()
				overlay = Instance.new("Frame")
				overlay.Name = "UiV9HoverInside"
				overlay.BackgroundTransparency = 1
				overlay.BorderSizePixel = 0
				overlay.Active = false
				overlay.Selectable = false
				overlay.Position = dim2(0, 0, 0, 0)
				overlay.Size = dim2(1, 0, 1, 0)
				overlay.ZIndex = max(parent.ZIndex + 8, 10)
				overlay.Parent = parent
				local function edge(pos, size)
					local line = Instance.new("Frame")
					line.Name = "HoverEdge"
					line.Position, line.Size = pos, size
					line.BackgroundColor3 = themes.preset.accent
					line.BackgroundTransparency = 1
					line.BorderSizePixel = 0
					line.Active = false
					line.ZIndex = overlay.ZIndex
					line.Parent = overlay
					insert(edges, line)
				end
				edge(dim2(0,0,0,0), dim2(1,0,0,1))
				edge(dim2(0,0,1,-1), dim2(1,0,0,1))
				edge(dim2(0,0,0,1), dim2(0,1,1,-2))
				edge(dim2(1,-1,0,1), dim2(0,1,1,-2))
			end
			local highlighted = false
			local function refreshHover()
				if not hover.Parent or not parent.Parent then return end
				local point = library:cursor_for(hover, uis:GetMouseLocation())
				local function contains(gui)
					local p, z = gui.AbsolutePosition, gui.AbsoluteSize
					return z.X > 0 and z.Y > 0 and point.X >= p.X and point.X < p.X + z.X
						and point.Y >= p.Y and point.Y < p.Y + z.Y
				end
				local inside = contains(hover)
				local ancestor = parent
				while inside and ancestor do
					if ancestor:IsA("GuiObject") and (not ancestor.Visible or ((ancestor.ClipsDescendants or ancestor:IsA("ScrollingFrame")) and not contains(ancestor))) then
						inside = false
					elseif ancestor:IsA("ScreenGui") and not ancestor.Enabled then
						inside = false
					end
					ancestor = ancestor.Parent
				end
				local nextState = inside and (not allowHover or allowHover(point, contains)) and not library:popup_blocks_hover(hover)
				if highlighted == nextState then return end
				highlighted = nextState
				if insetStroke then
					stroke.Color = themes.preset.accent
					library:motion(stroke, {Transparency = nextState and 0 or 1}, 0.18, Enum.EasingStyle.Sine)
				else
					for _, line in ipairs(edges) do
						line.BackgroundColor3 = themes.preset.accent
						library:motion(line, {BackgroundTransparency = nextState and (isToggle and 0 or 0.5) or 1}, 0.18, Enum.EasingStyle.Sine)
					end
				end
			end
			library.hover_refreshers[hover] = refreshHover
			hover.MouseEnter:Connect(refreshHover)
			hover.MouseLeave:Connect(function() task.defer(refreshHover) end)
			return insetStroke and stroke or overlay
		end

		function library:hovering(Object)
			if type(Object) == "table" then
				local Pass = false;

				for _,obj in Object do
					if library:hovering(obj) then
						Pass = true
						return Pass
					end
				end
			else
				local y_cond = Object.AbsolutePosition.Y <= mouse.Y and mouse.Y <= Object.AbsolutePosition.Y + Object.AbsoluteSize.Y
				local x_cond = Object.AbsolutePosition.X <= mouse.X and mouse.X <= Object.AbsolutePosition.X + Object.AbsoluteSize.X

				return (y_cond and x_cond)
			end
		end

		function library:make_resizable(frame)
			local Frame = Instance.new("TextButton")
			Frame.Position = dim2(1, -10, 1, -10)
			Frame.BorderColor3 = rgb(0, 0, 0)
			Frame.Size = dim2(0, 10, 0, 10)
			Frame.BorderSizePixel = 0
			Frame.BackgroundColor3 = rgb(255, 255, 255)
			Frame.Parent = frame
			Frame.BackgroundTransparency = 1
			Frame.Text = ""

			local resizing = false
			local start_size
			local start
			local og_size = frame.Size

			Frame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					resizing = true
					start = input.Position
					start_size = frame.Size
				end
			end)

			Frame.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					resizing = false
				end
			end)

			library:connection(uis.InputChanged, function(input, game_event)
				if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
					local _, bottomRight = library:screen_drag_area()
					local viewport_x = max(1, bottomRight.X - frame.AbsolutePosition.X)
					local viewport_y = max(1, bottomRight.Y - frame.AbsolutePosition.Y)

					local current_size = dim2(
						start_size.X.Scale,
						math.clamp(
							start_size.X.Offset + (input.Position.X - start.X),
							min(og_size.X.Offset, viewport_x),
							viewport_x
						),
						start_size.Y.Scale,
						math.clamp(
							start_size.Y.Offset + (input.Position.Y - start.Y),
							min(og_size.Y.Offset, viewport_y),
							viewport_y
						)
					)
					frame.Size = current_size
				end
			end)
		end

		function library:close_current_popup()
			local previous = library.current_element_open
			if not previous then return end
			library.current_element_open = nil
			previous.open = false
			if type(previous.set_visible) == "function" then
				previous.set_visible(false)
			end
		end

		function library:screen_drag_area()
			local ok, area = pcall(function()
				return gui_service:GetInsetArea(Enum.ScreenInsets.None)
			end)
			if ok and typeof(area) == "Rect" then return area.Min, area.Max end
			local inset = gui_service:GetGuiInset()
			return -inset, camera.ViewportSize - inset
		end

		function library:drag_bounds(frame)
			local topLeft, bottomRight = library:screen_drag_area()
			local size = frame.AbsoluteSize
			return topLeft.X, max(topLeft.X, bottomRight.X - size.X),
				topLeft.Y, max(topLeft.Y, bottomRight.Y - size.Y)
		end

		local dragTargets = {}
		function library:smooth_drag_position(frame)
			if not library.smooth_drag_connection then
				library.smooth_drag_connection = library:connection(run.RenderStepped, function(dt)
					local alpha = 1 - math.exp(-30 * max(0, dt))
					for gui, state in pairs(dragTargets) do
						local root = gui:FindFirstAncestorWhichIsA("ScreenGui")
						if not gui.Parent or not gui.Visible or (root and not root.Enabled) then
							dragTargets[gui] = nil
						else
							local target = state.target
							state.x = state.x + (target.X.Offset - state.x) * alpha
							state.y = state.y + (target.Y.Offset - state.y) * alpha
							if abs(target.X.Offset - state.x) < 0.25 and abs(target.Y.Offset - state.y) < 0.25 then
								gui.Position = target
								dragTargets[gui] = nil
							else
								gui.Position = dim2(target.X.Scale, round(state.x), target.Y.Scale, round(state.y))
							end
						end
					end
				end)
			end
			return function(position)
				local state = dragTargets[frame]
				if not state then
					state = {x = frame.Position.X.Offset, y = frame.Position.Y.Offset}
					dragTargets[frame] = state
				end
				state.target = position
			end, function() dragTargets[frame] = nil end
		end

		function library:draggify(frame)
			local state = {dragging = false, moved = false, suppressClick = false, token = 0}
			local startCursor, startPosition, startAbsolute
			local mini = frame.Name == "UiV9MiniDock"
			local setDragTarget, stopDragMotion = library:smooth_drag_position(frame)

			local function overClose(cursor)
				local close = frame:FindFirstChild("UiV9Close")
				if not close then return false end
				local pos, size = close.AbsolutePosition, close.AbsoluteSize
				return cursor.X >= pos.X and cursor.X <= pos.X + size.X
					and cursor.Y >= pos.Y and cursor.Y <= pos.Y + size.Y
			end

			local function startDrag(input, source)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 or state.dragging then return end
				if library.active_window_drag and library.active_window_drag ~= frame then return end
				local cursor = library:cursor_for(frame, uis:GetMouseLocation())
				local p, sz = frame.AbsolutePosition, frame.AbsoluteSize
				if cursor.X < p.X or cursor.Y < p.Y or cursor.X > p.X + sz.X or cursor.Y > p.Y + sz.Y then return end
				if overClose(cursor) then return end
				if source == frame then
					local shift = uis:IsKeyDown(Enum.KeyCode.LeftShift) or uis:IsKeyDown(Enum.KeyCode.RightShift)
					if not shift and cursor.Y > p.Y + (mini and 8 or 19) then return end
				end
				stopDragMotion()
				startCursor, startPosition, startAbsolute = cursor, frame.Position, p
				state.dragging, state.moved = true, false
				library.active_window_drag = frame
			end

			local function bind(source)
				library:connection(source.InputBegan, function(input)
					startDrag(input, source)
				end)
			end

			bind(frame)
			local grip = Instance.new("TextButton")
			grip.Name = "UiV9DragGrip"
			grip.Parent = frame
			grip.AutoButtonColor = false
			grip.BackgroundTransparency = 1
			grip.BorderSizePixel = 0
			grip.Text = ""
			grip.Active = true
			grip.ZIndex = 85
			grip.Size = mini and dim2(1, 0, 0, 7) or dim2(1, -43, 0, 19)
			grip.Position = dim2(0, 0, 0, 0)
			bind(grip)

			library:connection(uis.InputChanged, function(input)
				if not state.dragging or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
				local delta = library:cursor_for(frame, uis:GetMouseLocation()) - startCursor
				if not state.moved then
					if delta.Magnitude < 6 then return end
					state.moved = true
					if mini and library.mini_feedback then library.mini_feedback.dragging(true) end
					library:close_current_popup()
					if frame.Parent:IsA("ScreenGui") and frame.Parent.DisplayOrder ~= 999999 then
						library.display_orders += 1
						frame.Parent.DisplayOrder = library.display_orders
					end
				end
				local loX, hiX, loY, hiY = library:drag_bounds(frame)
				local dx = clamp(startAbsolute.X + delta.X, loX, hiX) - startAbsolute.X
				local dy = clamp(startAbsolute.Y + delta.Y, loY, hiY) - startAbsolute.Y
				setDragTarget(dim2(startPosition.X.Scale, startPosition.X.Offset + dx,
					startPosition.Y.Scale, startPosition.Y.Offset + dy))
			end)

			library:connection(uis.InputEnded, function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 or not state.dragging then return end
				state.dragging = false
				if library.active_window_drag == frame then library.active_window_drag = nil end
				if mini and state.moved and library.mini_feedback then library.mini_feedback.dragging(false) end
				if state.moved then
					state.suppressClick = true
					state.token += 1
					local token = state.token
					task.delay(0.16, function()
						if state.token == token then state.suppressClick = false end
					end)
				end
			end)

			return {
				bind = bind,
				allow_click = function() return not state.moved and not state.suppressClick end,
			}
		end

		function library:new_drawing(class, properties)
			local ins = Drawing.new(class)

			for _, v in next, properties do
				ins[_] = v
			end

			insert(library.drawings, ins)

			return ins
		end

		function library:new_item(class, properties)
			local ins = Instance.new(class)

			for _, v in next, properties do
				ins[_] = v
			end

			insert(library.instances, ins)

			return ins
		end

		function library:convert_enum(enum)
			local enum_parts = {}

			for part in string.gmatch(enum, "[%w_]+") do
				insert(enum_parts, part)
			end

			local enum_table = Enum
			for i = 2, #enum_parts do
				local enum_item = enum_table[enum_parts[i]]

				enum_table = enum_item
			end

			return enum_table
		end

		function library:motion(obj, properties, duration, easing, direction)
			if not obj then return nil end
			local previous = library.motion_tweens[obj]
			if previous then previous:Cancel() end
			local animation = tween_service:Create(
				obj,
				TweenInfo.new(duration or 0.20, easing or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out),
				properties
			)
			library.motion_tweens[obj] = animation
			animation.Completed:Connect(function()
				if library.motion_tweens[obj] == animation then
					library.motion_tweens[obj] = nil
				end
			end)
			animation:Play()
			return animation
		end

		function library:tween(obj, properties)
			return library:motion(obj, properties, 0.20, Enum.EasingStyle.Quad)
		end

		function library:animate_visibility(frame, visible, duration)
			if not frame then return end
			local revision = (frame:GetAttribute("UiV9Revision") or 0) + 1
			frame:SetAttribute("UiV9Revision", revision)
			duration = duration or 0.22
			local hasGroupAlpha = frame:IsA("CanvasGroup")
			if visible then
				local wasHidden = not frame.Visible
				frame.Visible = true
				if wasHidden and hasGroupAlpha then

					frame.GroupTransparency = 1
				end
			end

			if hasGroupAlpha then
				local tween = library:motion(frame, {
					GroupTransparency = visible and 0 or 1
				}, duration, Enum.EasingStyle.Sine)
				if not visible then
					tween.Completed:Connect(function(state)
						if state == Enum.PlaybackState.Completed and frame.Parent
							and frame:GetAttribute("UiV9Revision") == revision then
							frame.Visible = false
						end
					end)
				end
			elseif not visible then
				task.delay(duration, function()
					if not library.unloaded and frame.Parent and frame:GetAttribute("UiV9Revision") == revision then
						frame.Visible = false
					end
				end)
			end
		end

		function library:close_active_popup_instant()
			local popup = library.current_element_open
			if not popup then return end
			library.current_element_open = nil
			popup.open = false
			if popup.reset_popup then
				popup.reset_popup()
				return
			end
			if popup.set_visible then popup.set_visible(false) end
			if popup.popup_holder then
				local holder = popup.popup_holder
				local oldTween = library.motion_tweens[holder]
				if oldTween then oldTween:Cancel() end
				holder.Visible = false
				if holder:IsA("CanvasGroup") then holder.GroupTransparency = 1 end
			end
			library.current_element_open = nil
		end

		function library:fade_panel(items, visible, duration, onComplete)
			local root = items.main_holder
			local revision = (root:GetAttribute("UiV9PanelRevision") or 0) + 1
			root:SetAttribute("UiV9PanelRevision", revision)
            if not root:IsA("CanvasGroup") then

                local state = items.directFade
                if not state then state = {base = {}, tweens = {}}; items.directFade = state end
                for _, t in ipairs(state.tweens) do t:Cancel() end
                state.tweens = {}
                local hidden = not root.Visible
                if not state.transition then state.base = {} end
                local function track(obj, prop)
                    local props = state.base[obj]
                    if not props then props = {}; state.base[obj] = props end
                    if props[prop] == nil then props[prop] = obj[prop] end
                    if visible and hidden then obj[prop] = 1 end
                end
                for _, obj in ipairs(root:GetDescendants()) do
                    if obj ~= items.glow then
                        if obj:IsA("GuiObject") then track(obj, "BackgroundTransparency") end
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                            track(obj, "TextTransparency")
                            track(obj, "TextStrokeTransparency")
                        elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") or obj:IsA("ViewportFrame") then
                            track(obj, "ImageTransparency")
                        elseif obj:IsA("ScrollingFrame") then
                            track(obj, "ScrollBarImageTransparency")
                        elseif obj:IsA("UIStroke") then track(obj, "Transparency") end
                    end
                end
                root.Visible = true
                state.transition = true
                if items.glow then
                    items.glow.Visible = true
                    if visible and hidden then items.glow.ImageTransparency = 1 end
                    library:motion(items.glow, {ImageTransparency = visible and 0.8 or 1}, duration, Enum.EasingStyle.Sine)
                end
                for obj, props in pairs(state.base) do
                    if obj.Parent then
                        local goal = {}
                        for prop, original in pairs(props) do goal[prop] = visible and original or 1 end
                        local t = tween_service:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), goal)
                        state.tweens[#state.tweens+1] = t
                        t:Play()
                    end
                end
                task.delay(duration, function()
                    if library.unloaded or not root.Parent or root:GetAttribute("UiV9PanelRevision") ~= revision then return end
                    if not visible then
                        root.Visible = false
                        if items.glow then items.glow.Visible = false end
                    end
                    for obj, props in pairs(state.base) do
                        if obj.Parent then for prop, original in pairs(props) do obj[prop] = original end end
                    end
                    state.base, state.tweens, state.transition = {}, {}, false
                    if onComplete then onComplete() end
                end)
                return
            end
			if visible and not root.Visible then
				root.GroupTransparency = 1
				if items.glow then items.glow.ImageTransparency = 1 end
			end
			root.Visible = true
			if items.glow then
				items.glow.Visible = true
				library:motion(items.glow, {ImageTransparency = visible and 0.8 or 1}, duration, Enum.EasingStyle.Sine)
			end
			local animation = library:motion(root, {GroupTransparency = visible and 0 or 1}, duration, Enum.EasingStyle.Sine)
			animation.Completed:Connect(function(playback)
				if playback ~= Enum.PlaybackState.Completed or not root.Parent
					or root:GetAttribute("UiV9PanelRevision") ~= revision then return end
				if not visible then
					root.Visible = false
					if items.glow then items.glow.Visible = false end
				end
				if onComplete then onComplete() end
			end)
		end

		function library:set_panel_visible(panel, visible)
			local items = panel.items
			visible = not not visible
			if items._uiV9Opened == visible then return end
			items._uiV9Token = (items._uiV9Token or 0) + 1
			items._uiV9Opened = visible
			local token = items._uiV9Token
			local duration = visible and 0.46 or 0.50

			if items.refreshDockIcon then items.refreshDockIcon(true, duration) end
			if visible then
				local wasDisabled = not items.sgui.Enabled
				items.sgui.Enabled = true
                if items.centerMain then items.centerMain() end
				if wasDisabled then items.main_holder.Visible = false end
				library:fade_panel(items, true, duration)
			else
				library:close_active_popup_instant()
				library:fade_panel(items, false, duration, function()
					if items._uiV9Token == token and items.sgui.Parent then
						items.sgui.Enabled = false
					end
				end)
			end
		end

		function library:cursor_for(gui, point)

			local inset = gui_service:GetGuiInset()
			return point - inset
		end

		local function popupContains(gui, point)
			if not gui or not gui.Parent or not gui.Visible then return false end
			point = library:cursor_for(gui, point)
			local p, z = gui.AbsolutePosition, gui.AbsoluteSize
			return z.X > 0 and z.Y > 0 and point.X >= p.X and point.X <= p.X + z.X
				and point.Y >= p.Y and point.Y <= p.Y + z.Y
		end

		function library:popup_blocks_hover(gui)
			local point = uis:GetMouseLocation()
			for holder in pairs(library.popup_layers) do
				if holder.Parent and holder.Visible and popupContains(holder, point)
					and gui ~= holder and not gui:IsDescendantOf(holder) then return true end
			end
			return false
		end

		function library:refresh_popup_hovers()
			for gui, refresh in pairs(library.hover_refreshers) do
				if gui.Parent then refresh() else library.hover_refreshers[gui] = nil end
			end
		end

		function library:install_popup_dismiss()
			if library.popup_dismiss_connection then return end
			library.popup_dismiss_connection = library:connection(uis.InputBegan, function(input)
				local popup = library.current_element_open
				if not popup then return end
				if input.KeyCode == Enum.KeyCode.Escape then
					library:close_current_popup()
					return
				end
				local kind = input.UserInputType
				if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.MouseButton2 and kind ~= Enum.UserInputType.Touch then return end
				local point = kind == Enum.UserInputType.Touch and (vec2(input.Position.X, input.Position.Y) + gui_service:GetGuiInset()) or uis:GetMouseLocation()
				if popupContains(popup.popup_holder, point) or popupContains(popup.popup_trigger, point) then return end

				task.defer(function()
					if not library.unloaded and library.current_element_open == popup then library:close_current_popup() end
				end)
			end)
			library:connection(uis.InputChanged, function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement then library:refresh_popup_hovers() end
			end)
			local hadVisiblePopup = false
			library:connection(run.RenderStepped, function()
				local visiblePopup = false
				for holder in pairs(library.popup_layers) do
					if holder.Parent and holder.Visible then visiblePopup = true; break end
				end
				if visiblePopup or hadVisiblePopup then library:refresh_popup_hovers() end
				hadVisiblePopup = visiblePopup
			end)
		end

		function library:drag_popup(popup, handle)
			local dragging, moved = false, false
			local startCursor, startPosition, startAbsolute
			local setDragTarget, stopDragMotion = library:smooth_drag_position(popup)
			handle.Active = true
			library:connection(handle.InputBegan, function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
				stopDragMotion()
				dragging = true
				moved = false
				startCursor = uis:GetMouseLocation()
				startPosition = popup.Position
				startAbsolute = popup.AbsolutePosition
			end)
			library:connection(uis.InputEnded, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
			end)
			library:connection(uis.InputChanged, function(input)
				if not dragging or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
				local delta = uis:GetMouseLocation() - startCursor
				if not moved and delta.Magnitude < 4 then return end
				if not moved then
					moved = true
					popup:SetAttribute("UiV9WasDragged", true)
				end
				local minX, maxX, minY, maxY = library:drag_bounds(popup)
				local dx = clamp(startAbsolute.X + delta.X, minX, maxX) - startAbsolute.X
				local dy = clamp(startAbsolute.Y + delta.Y, minY, maxY) - startAbsolute.Y
				setDragTarget(dim2(
					startPosition.X.Scale, startPosition.X.Offset + dx,
					startPosition.Y.Scale, startPosition.Y.Offset + dy
				))
			end)
			return function()
				dragging, moved = false, false
				stopDragMotion()
			end
		end

        function library:config_list_update()
            if not config_holder then return end
            local list = {}
            for _, file in ipairs(listfiles(library.directory .. "/configs")) do
                local name = file:match("([^/\\]+)%.cfg$")
                if name then list[#list + 1] = name end
            end
            table.sort(list, function(a, b) return a:lower() < b:lower() end)
            config_holder.refresh_options(list)
        end

		function library:get_config()
			local Config = {}

			for _, v in flags do
                if _ == "config_name_list" or _ == "config_name_text_box" then continue end
				if type(v) == "table" and v.key then
					Config[_] = {active = v.active, mode = v.mode, key = tostring(v.key)}
				elseif type(v) == "table" and v["Transparency"] and v["Color"] then
					Config[_] = {Transparency = v["Transparency"], Color = v["Color"]:ToHex()}
				else
					Config[_] = v
				end
			end

			return http_service:JSONEncode(Config)
		end

		function library:load_config(config_json)
			local config = http_service:JSONDecode(config_json)

			for _, v in next, config do
                if _ == "config_name_list" or _ == "config_name_text_box" then continue end
				local function_set = library.config_flags[_]

				if function_set then
					if type(v) == "table" and v["Transparency"] and v["Color"] then
						function_set(hex(v["Color"]), v["Transparency"])
					elseif type(v) == "table" and v["active"] then
						function_set(v)
					else
						function_set(v)
					end
				end
			end
		end

		function library:round(number, float)
			local multiplier = 1 / (float or 1)

			return floor(number * multiplier + 0.5) / multiplier
		end

		function library:apply_theme(instance, theme, property)
			insert(themes.utility[theme][property], instance)
		end

		function library:update_theme(theme, color)
			for _, property in next, themes.utility[theme] do

				for m, object in next, property do
					if object[_] == themes.preset[theme] or object.ClassName == "UIGradient" then
						object[_] = color
					end
				end
			end

			themes.preset[theme] = color
            if theme == "accent" or theme == "text" or theme == "high_contrast" or theme == "low_contrast" then
                for _, refresh in ipairs(library.tab_theme_refreshers) do refresh() end
            end
		end

		function library:connection(signal, callback)
			local connection = signal:Connect(function(...)
                if not library.unloaded then callback(...) end
            end)

			insert(library.connections, connection)

			return connection
		end

		function library:apply_stroke(parent)
			local stroke = library:create("UIStroke", {
				Parent = parent,
				Name = "UiV9TextOutline",
				Color = themes.preset.text_outline,
				Thickness = 1,
				Transparency = 1,
				LineJoinMode = Enum.LineJoinMode.Round
			})

			library:apply_theme(stroke, "text_outline", "Color")
		end

		function library:create(instance, options)
			if instance == "UIStroke" and options.Parent and options.ApplyStrokeMode ~= Enum.ApplyStrokeMode.Border then
				local existing = options.Parent:FindFirstChild("UiV9TextOutline")
				if existing and existing:IsA("UIStroke") then return existing end
			end
			local ins = Instance.new(instance)
            insert(library.instances, ins)

			local rowParent = options.Parent
			if rowParent and ins:IsA("GuiObject") and options.LayoutOrder == nil then
				local order = rowParent:GetAttribute("UiV9NextSettingsRow")
				if order ~= nil then
					ins.LayoutOrder = order
					rowParent:SetAttribute("UiV9NextSettingsRow", order + 1)
				end
			end

			local strokeParent = instance == "UIStroke" and options.Parent or nil
			local toggleStroke = strokeParent and (strokeParent.Name == "!toggle" or (strokeParent.Name == "text" and strokeParent.Parent and strokeParent.Parent.Name == "left_components" and strokeParent.Parent.Parent and strokeParent.Parent.Parent.Name == "toggle"))
			if instance == "UIStroke" and not toggleStroke then
				ins.Thickness = (options.Thickness or 1) * 0.5
			end
			for prop, value in next, options do
				if not (instance == "UIStroke" and prop == "Thickness" and not toggleStroke) then
					ins[prop] = value
				end
			end

			if instance == "TextLabel" or instance == "TextButton" or instance == "TextBox" then
				ins.TextStrokeTransparency = 1
				library:apply_theme(ins, "text", "TextColor3")
			elseif instance == "ScreenGui" then
				if options.IgnoreGuiInset then
					ins.ScreenInsets = Enum.ScreenInsets.None
					ins.ClipToDeviceSafeArea = false
				end
				ins.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
				insert(library.guis, ins)
			end

			return ins
		end

		local tooltip_sgui = library:create("ScreenGui", {
			Enabled = true,
            IgnoreGuiInset = true,
			Parent = gethui(),
			Name = "",
			DisplayOrder = 1000001,
		})

		function library:tool_tip(options)
			local cfg = {
				name = options.name or "hi",
				path = options.path or nil,
			}

			if cfg.path then
				local watermark_outline = library:create("Frame", {
					BackgroundTransparency = 1,
					Parent = tooltip_sgui,
					Name = "",
					Size = dim2(0, 0, 0, 22),
					Position = dim2(0, 500, 0, 300),
					BorderColor3 = rgb(0, 0, 0),
					BorderSizePixel = 0,
					Visible = false,
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = themes.preset.outline
				})

				local watermark_inline = library:create("Frame", {
					BackgroundTransparency = 1,
					Parent = watermark_outline,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				})

				local watermark_background = library:create("Frame", {
					Parent = watermark_inline,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = watermark_background,
					Name = "",
					Color = rgbseq{rgbkey(0, rgb(41, 41, 55)), rgbkey(1, rgb(35, 35, 47))}
				}); library:apply_theme(UIGradient, "contrast", "Color")

				local text = library:create("TextLabel", {
					Parent = watermark_background,
					Name = "",
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = " " .. cfg.name .. " ",
					Size = dim2(0, 0, 1, 0),
					BackgroundTransparency = 1,
					Position = dim2(0, 0, 0, -1),
					BorderSizePixel = 0,
					AutomaticSize = Enum.AutomaticSize.X,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIStroke = library:create("UIStroke", {
					Parent = text,
					Name = "",
					LineJoinMode = Enum.LineJoinMode.Miter
				})

                local followConnection
                local current
                local function targetPosition()
                    local cursor = uis:GetMouseLocation()
                    local viewport = tooltip_sgui.AbsoluteSize
                    local size = watermark_outline.AbsoluteSize
                    local x, y = cursor.X + 12, cursor.Y + 14
                    if x + size.X > viewport.X then x = cursor.X - size.X - 12 end
                    if y + size.Y > viewport.Y then y = cursor.Y - size.Y - 10 end
                    return vec2(clamp(x, 0, max(0, viewport.X - size.X)), clamp(y, 0, max(0, viewport.Y - size.Y)))
                end
                local function stopFollowing()
                    if followConnection then followConnection:Disconnect(); followConnection = nil end
                    watermark_outline.Visible = false
                end
                library:connection(cfg.path.MouseEnter, function()
                    if library:popup_blocks_hover(cfg.path) then return end
                    stopFollowing()
                    current = targetPosition()
                    watermark_outline.Position = dim_offset(round(current.X), round(current.Y))
                    watermark_outline.Visible = true
                    followConnection = library:connection(run.RenderStepped, function(dt)
                        if not cfg.path.Parent or not watermark_outline.Visible or library:popup_blocks_hover(cfg.path) then
                            stopFollowing(); return
                        end
                        local target = targetPosition()
                        current = current:Lerp(target, 1 - math.exp(-28 * math.min(dt, 0.1)))
                        watermark_outline.Position = dim_offset(round(current.X), round(current.Y))
                    end)
                end)
                library:connection(cfg.path.MouseLeave, stopFollowing)
			end

			return cfg
		end

        function library:aux_header(parent, title, first, rest, height, existingRule)
            local header = library:create("Frame", {
                Parent = parent, Name = "UiV9AuxHeader", BorderSizePixel = 0,
                Size = dim2(1, 0, 0, height), BackgroundColor3 = themes.preset.low_contrast,
                ZIndex = 3,
            })
            library:create("UIGradient", {
                Parent = header, Rotation = 90,
                Color = rgbseq{rgbkey(0, rgb(255,255,255)), rgbkey(1, rgb(205,205,205))},
            })
            local rule = existingRule or library:create("Frame", {BorderSizePixel = 0})
            rule.Parent = header
            rule.Name = "UiV9AuxSeparator"
            rule.Position = dim2(0, 0, 1, -1)
            rule.Size = dim2(1, 0, 0, 1)
            rule.ZIndex = 4
            for _, child in ipairs(rule:GetChildren()) do
                if child:IsA("UIGradient") then child.Enabled = false end
            end
            title.Parent = header
            title.RichText = true
            title.AutomaticSize = Enum.AutomaticSize.None
            title.Position = dim2(0, 5, 0, 0)
            title.Size = dim2(1, -10, 1, -1)
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.TextYAlignment = Enum.TextYAlignment.Center
            title.ZIndex = 5
            local function refresh()
                if not header.Parent then return end
                local muted = themes.preset.text:Lerp(themes.preset.high_contrast, 0.38)
                local bright = themes.preset.accent
                header.BackgroundColor3 = themes.preset.low_contrast
                rule.BackgroundColor3 = themes.preset.text:Lerp(themes.preset.high_contrast, 0.72)
                title.TextColor3 = themes.preset.text
                title.Text = '<font color="#' .. bright:ToHex() .. '">' .. first .. '</font>'
                    .. '<font color="#' .. muted:ToHex() .. '">' .. rest .. '</font>'
            end
            refresh()
            table.insert(library.tab_theme_refreshers, refresh)
            return header
        end

		function library:panel(options)
			local cfg = {
				name = options.text or options.name or "Window",
				size = options.size or dim2(0, 530, 0, 590),
				position = options.position or dim2(0, 500, 0, 500),
				anchor_point = options.anchor_point or vec2(0, 0),

				image = options.image or "rbxassetid://79856374238119",
				open = options.open ~= false,
                dock_order = options.dock_order,
                icon_text = options.icon_text,

				items = {},
			}

			local items = cfg.items do

					items.sgui = library:create("ScreenGui", {
						Enabled = true,
						IgnoreGuiInset = true,
						Parent = gethui(),
						Name = ""
					})

					local holderClass = options.direct_text and "Frame" or "CanvasGroup"
                    local holderProperties = {
						BackgroundTransparency = 1,
						ZIndex = 2,
						Parent = items.sgui,
						Name = "",
						AnchorPoint = vec2(cfg.anchor_point.X, cfg.anchor_point.Y),
						Position = dim_offset(
							clamp(cfg.position.X.Offset, 0, max(0, camera.ViewportSize.X - cfg.size.X.Offset)),
							clamp(cfg.position.Y.Offset, 0, max(0, camera.ViewportSize.Y - cfg.size.Y.Offset))
						),
						Active = true,
						BorderColor3 = rgb(0, 0, 0),
						Size = cfg.size,
						BorderSizePixel = 0,
						BackgroundColor3 = themes.preset.outline
					}
                    if holderClass == "CanvasGroup" then holderProperties.GroupTransparency = 0 end
                    items.main_holder = library:create(holderClass, holderProperties)
					library:draggify(items.main_holder)
					library:make_resizable(items.main_holder)

					items.window_inline = library:create("Frame", {
						BackgroundTransparency = 1,
						Parent = items.main_holder,
						Name = "",
						Position = dim2(0, 1, 0, 1),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(1, -2, 1, -2),
						BorderSizePixel = 0,
						BackgroundColor3 = themes.preset.accent
					})

					library:apply_theme(items.window_inline, "accent", "BackgroundColor3")

					items.window_holder = library:create("Frame", {
						Parent = items.window_inline,
						Name = "",
						Position = dim2(0, 1, 0, 1),
						BorderColor3 = themes.preset.outline,
						Size = dim2(1, -2, 1, -2),
						BorderSizePixel = 0,
						BackgroundColor3 = rgb(255, 255, 255)
					})

					items.UIGradient = library:create("UIGradient", {
						Parent = items.window_holder,
						Name = "",
						Rotation = 90,
						Color = rgbseq{
						rgbkey(0, rgb(41, 41, 55)),
						rgbkey(1, rgb(35, 35, 47))
					}
					})

					library:apply_theme(items.UIGradient, "contrast", "Color")

					items.text = library:create("TextLabel", {
						Parent = items.window_holder,
						Name = "",
						FontFace = library.font,
						TextColor3 = themes.preset.accent,
						BorderColor3 = rgb(0, 0, 0),
						Text = cfg.name,
						BackgroundTransparency = 1,
						Position = dim2(0, 2, 0, 4),
						BorderSizePixel = 0,
						AutomaticSize = Enum.AutomaticSize.XY,
						TextSize = 13,
						BackgroundColor3 = rgb(255, 255, 255)
					}) library:apply_theme(items.text, "accent", "TextColor3")

					items.UIStroke = library:create("UIStroke", {
						Parent = items.text,
						Name = "",
						LineJoinMode = Enum.LineJoinMode.Miter
					})

                    if cfg.name == "Skinchanger" then
                        items.auxHeader = library:aux_header(items.window_holder, items.text, "Skin", "changer", 18)
                    elseif cfg.name == "ESP Preview" then
                        items.auxHeader = library:aux_header(items.window_holder, items.text, "ESP", " Preview", 18)
                    elseif cfg.name == "Playerlist" then
                        items.auxHeader = library:aux_header(items.window_holder, items.text, "Player", "list", 18)
                    end

					items.UIPadding = library:create("UIPadding", {
						Parent = items.window_holder,
						Name = "",
						PaddingBottom = dim(0, 4),
						PaddingRight = dim(0, 4),
						PaddingLeft = dim(0, 4)
					})

					items.outline = library:create("Frame", {
						Parent = items.window_holder,
						Name = "",
						Position = dim2(0, 0, 0, 18),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(1, 0, 1, -18),
						BorderSizePixel = 0,
						BackgroundColor3 = themes.preset.inline
					})

					library:apply_theme(items.outline, "inline", "BackgroundColor3")

					items.inline = library:create("Frame", {
						Parent = items.outline,
						Name = "",
						Position = dim2(0, 1, 0, 1),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(1, -2, 1, -2),
						BorderSizePixel = 0,
						BackgroundColor3 = themes.preset.outline
					})

					library:apply_theme(items.inline, "outline", "BackgroundColor3")

					items.holder = library:create("Frame", {
						Parent = items.inline,
						Name = "",
						Position = dim2(0, 1, 0, 1),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(1, -2, 1, -2),
						BorderSizePixel = 0,
						BackgroundColor3 = rgb(255, 255, 255)
					})

					items.UIGradient = library:create("UIGradient", {
						Parent = items.holder,
						Name = "",
						Rotation = 90,
						Color = rgbseq{
							rgbkey(0, rgb(41, 41, 55)),
							rgbkey(1, rgb(35, 35, 47))
						}
					})

					library:apply_theme(items.UIGradient, "contrast", "Color")

					items.UIPadding = library:create("UIPadding", {
						Parent = items.holder,
						Name = "",
						PaddingTop = dim(0, 5),
						PaddingBottom = dim(0, 5),
						PaddingRight = dim(0, 5),
						PaddingLeft = dim(0, 5)
					})

					items.glow = library:create("ImageLabel", {
						Parent = items.sgui,
						Name = "",
						ImageColor3 = themes.preset.glow,
						ScaleType = Enum.ScaleType.Slice,
						BorderColor3 = rgb(0, 0, 0),
						BackgroundColor3 = rgb(255, 255, 255),
						Visible = true,
						Image = "http://www.roblox.com/asset/?id=18245826428",
						BackgroundTransparency = 1,
						ImageTransparency = 0.8,
						Position = dim2(0, 0, 0, 0),
						Size = dim2(0, 0, 0, 0),
						ZIndex = 1,
						BorderSizePixel = 0,
						SliceCenter = rect(vec2(21, 21), vec2(79, 79))
					}) library:apply_theme(items.glow, "glow", "ImageColor3")
					local function alignGlow()

						local root = items.main_holder
						local pos, size, anchor = root.Position, root.Size, root.AnchorPoint
						local padding = 20
						items.glow.AnchorPoint = anchor
						items.glow.Position = dim2(pos.X.Scale, pos.X.Offset + padding * (2 * anchor.X - 1), pos.Y.Scale, pos.Y.Offset + padding * (2 * anchor.Y - 1))
						items.glow.Size = dim2(size.X.Scale, size.X.Offset + 2 * padding, size.Y.Scale, size.Y.Offset + 2 * padding)
					end
					library:connection(items.main_holder:GetPropertyChangedSignal("Position"), alignGlow)
					library:connection(items.main_holder:GetPropertyChangedSignal("Size"), alignGlow)
					library:connection(items.main_holder:GetPropertyChangedSignal("AnchorPoint"), alignGlow)
					alignGlow()

					items.button = library:create("TextButton", {
						AutoButtonColor = false,
						Parent = library.dock_holder,
						Name = "",
						LayoutOrder = cfg.dock_order or (#library.panels + 1),
						TextColor3 = rgb(0, 0, 0),
						BorderColor3 = rgb(0, 0, 0),
						Text = "",
						Size = dim2(0, 25, 0, 25),
						BorderSizePixel = 0,
						TextSize = 15,
						BackgroundTransparency = 1,
						BackgroundColor3 = themes.preset.inline
					})

					items.tileVisual = library:create("Frame", {
						Parent = items.button,
						Name = "UiV9TileVisual",
						AnchorPoint = vec2(0.5, 0.5),
						Position = dim2(0.5, 0, 0.5, 0),
						Size = dim2(1, 0, 1, 0),
						BorderSizePixel = 0,
						BackgroundColor3 = themes.preset.inline,
					}) library:apply_theme(items.tileVisual, "inline", "BackgroundColor3")
					items.tileScale = library:create("UIScale", {Parent = items.tileVisual, Scale = 1})
					items.tileGlow = library:create("UIStroke", {
						Parent = items.tileVisual,
						Color = themes.preset.accent,
						Thickness = 1,
						Transparency = 1,
					})

					local button_inline = library:create("Frame", {
						Parent = items.tileVisual,
						Name = "",
						Position = dim2(0, 1, 0, 1),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(1, -2, 1, -2),
						BorderSizePixel = 0,
						BackgroundColor3 = themes.preset.outline
					}) library:apply_theme(button_inline, "outline", "BackgroundColor3")

					local button_inline = library:create("Frame", {
						Parent = button_inline,
						Name = "",
						Position = dim2(0, 1, 0, 1),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(1, -2, 1, -2),
						BorderSizePixel = 0,
						BackgroundColor3 = rgb(255, 255, 255)
					}) library:apply_theme(button_inline, "inline", "BackgroundColor3")

					local UIGradient = library:create("UIGradient", {
						Parent = button_inline,
						Name = "",
						Rotation = 90,
						Color = rgbseq{
							rgbkey(0, rgb(35, 35, 47)),
							rgbkey(1, rgb(41, 41, 55))
						}
					}) library:apply_theme(UIGradient, "contrast", "Color")

					items.Icon = library:create("ImageLabel", {
						Parent = button_inline,
						Name = "",
						ImageColor3 = themes.preset.accent,
						Image = cfg.icon_text and "" or cfg.image,
						BackgroundTransparency = 1,
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(1, 0, 1, 0),
						BorderSizePixel = 0,
						BackgroundColor3 = rgb(255, 255, 255)
					})

                    if cfg.icon_text then
                        items.IconLabel = library:create("TextLabel", {
                            Parent = items.Icon, Size = dim2(1, 0, 1, 0),
                            BackgroundTransparency = 1, BorderSizePixel = 0,
                            Text = cfg.icon_text, FontFace = library.font,
                            TextSize = 15, TextColor3 = themes.preset.accent,
                        })

                    end
					local UIPadding = library:create("UIPadding", {
						Parent = button_inline,
						Name = "",
						PaddingTop = dim(0, cfg.name == "Skinchanger" and 1 or 4),
						PaddingBottom = dim(0, cfg.name == "Skinchanger" and 1 or 4),
						PaddingRight = dim(0, cfg.name == "Skinchanger" and 1 or 4),
						PaddingLeft = dim(0, cfg.name == "Skinchanger" and 1 or 4)
					})

				library:tool_tip({name = cfg.name, path = items.button})
			end

			if library.miniDockDrag then library.miniDockDrag.bind(items.button) end
			local tileState = {hovered = false, pressed = false, dragging = false}
			local function animateTile(spring)
				local active = not tileState.dragging
				local press = active and tileState.pressed
				local hover = active and tileState.hovered and not press
				local position = press and dim2(0.5, 0, 0.5, 1)
					or (hover and dim2(0.5, 0, 0.5, -2) or dim2(0.5, 0, 0.5, 0))
				local scale = press and 0.92 or (hover and 1.08 or 1)
				local color = press and rgb(94, 94, 102) or (hover and rgb(67, 67, 76) or themes.preset.inline)
				local style = spring and Enum.EasingStyle.Back or Enum.EasingStyle.Quad
				local duration = spring and 0.35 or (press and 0.105 or 0.21)
				library:motion(items.tileVisual, {Position = position, BackgroundColor3 = color}, duration, style)
				library:motion(items.tileScale, {Scale = scale}, duration, style)
				library:motion(items.tileGlow, {Transparency = press and 0.33 or (hover and 0.56 or 1)}, duration, Enum.EasingStyle.Sine)
			end
			items.button.MouseEnter:Connect(function()
				tileState.hovered = true
				animateTile(false)
			end)
			items.button.MouseLeave:Connect(function()
				tileState.hovered = false
				if not tileState.pressed then animateTile(true) end
			end)
			items.button.MouseButton1Down:Connect(function()
				if tileState.dragging then return end
				tileState.pressed = true
				animateTile(false)
			end)
			local function releaseTile()
				if not tileState.pressed then return end
				tileState.pressed = false
				animateTile(true)
			end
			insert(library.mini_tile_controls, {
				release = releaseTile,
				dragging = function(value)
					if tileState.dragging == value then return end
					tileState.dragging = value
					if value then tileState.pressed = false end
					animateTile(not value)
				end,
			})
			items.button.MouseButton1Click:Connect(function()
				if library.miniDockDrag and not library.miniDockDrag.allow_click() then return end
				library:set_panel_visible(cfg, not items._uiV9Opened)
			end)

			insert(library.panels, cfg)
            items._uiV9Opened = cfg.open
            function items.refreshDockIcon(animate, duration)
                local opened = items._uiV9Opened == true
                local inactive = themes.preset.text:Lerp(themes.preset.high_contrast, 0.45)
                local tint = opened and themes.preset.accent or inactive
                local imageGoal = {ImageColor3 = tint, ImageTransparency = opened and 0 or 0.25}
                local labelGoal = {TextColor3 = tint, TextTransparency = opened and 0 or 0.25}
                local function apply(object, goal)
                    if not object or not object.Parent then return end
                    if animate then
                        library:motion(object, goal, duration or 0.20, Enum.EasingStyle.Sine)
                    else
                        local running = library.motion_tweens[object]
                        if running then running:Cancel() end
                        for property, value in pairs(goal) do object[property] = value end
                    end
                end
                apply(items.Icon, imageGoal)
                apply(items.IconLabel, labelGoal)
            end
            items.refreshDockIcon(false)
            table.insert(library.tab_theme_refreshers, function()
                items.refreshDockIcon(false)
            end)
            items.main_holder.Visible = false
            if cfg.open and not options.defer_open then
                library:fade_panel(items, true, 0.43)
            else
                if items.main_holder:IsA("CanvasGroup") then items.main_holder.GroupTransparency = 1 end
                items.sgui.Enabled = false
                if items.glow then items.glow.Visible = false end

            end
			return setmetatable(cfg, library)
		end

		library:install_popup_dismiss()

		local sgui = library:create("ScreenGui", {
			Enabled = true,
			IgnoreGuiInset = true,
			Parent = gethui(),
			Name = "",
			DisplayOrder = 999999,
		})

		local notif_holder = library:create("ScreenGui", {
			Parent = gethui(),
			Name = "",
			IgnoreGuiInset = true,
			DisplayOrder = 999999,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		})

		function library:fold_elements(origin, elements)
			for _, x in next, elements do
				local flag = library.visible_flags[x]

				if flag then
					flag(flags[origin])
				end
			end
		end

		function library:indicator()
			local cfg = {
				items = {};
			}

			local items = cfg.items; do
				items.Window = library:create( "Frame" , {
					BackgroundTransparency = 1,
					Parent = sgui;
					Name = "\0";
					Position = dim2(0, 400, 0, 500);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(0, 322, 0, 147);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.outline
				});	library:apply_theme(items.Window, "outline", "BackgroundColor3"); library:draggify(items.Window)

				items.InfoTitle = library:create( "TextLabel" , {
					FontFace = library.font;
					TextColor3 = themes.preset.text;
					BorderColor3 = rgb(0, 0, 0);
					Text = "Indicators";
					Parent = items.Window;
					Name = "\0";
					Size = dim2(1, 0, 0, 0);
					Position = dim2(0, 7, 0, 5);
					BackgroundTransparency = 1;
					TextXAlignment = Enum.TextXAlignment.Left;
					BorderSizePixel = 0;
					ZIndex = 5;
					AutomaticSize = Enum.AutomaticSize.Y;
					TextSize = 13;
				});

				items.Accent = library:create( "Frame" , {
					BackgroundTransparency = 1,
					Parent = items.Window;
					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.accent
				});	library:apply_theme(items.Accent, "accent", "BackgroundColor3")

				items.Background = library:create( "Frame" , {
					Parent = items.Accent;

					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.high_contrast
				});	library:apply_theme(items.Background, "high_contrast", "BackgroundColor3")

				items.Inline = library:create( "Frame" , {
					Parent = items.Background;
					Name = "\0";
					Position = dim2(0, 4, 0, 18);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -8, 1, -22);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.outline
				});	library:apply_theme(items.Inline, "outline", "BackgroundColor3")

				items.Outline = library:create( "Frame" , {
					Parent = items.Inline;
					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.inline
				});	library:apply_theme(items.Outline, "inline", "BackgroundColor3")

				items.LowContrast = library:create( "Frame" , {
					Parent = items.Outline;
					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.low_contrast
				});	library:apply_theme(items.LowContrast, "low_contrast", "BackgroundColor3")

				items.Inline = library:create( "Frame" , {
					Parent = items.LowContrast;
					Name = "\0";
					Position = dim2(0, 4, 0, 4);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -8, 1, -8);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.inline
				});	library:apply_theme(items.Inline, "inline", "BackgroundColor3")

				items.Outline = library:create( "Frame" , {
					Parent = items.Inline;
					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.outline
				});	library:apply_theme(items.Outline, "outline", "BackgroundColor3")

				items.LowContrast = library:create( "Frame" , {
					Parent = items.Outline;
					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.low_contrast
				});	library:apply_theme(items.LowContrast, "low_contrast", "BackgroundColor3"); local image_holder = items.LowContrast;

				items.Inline = library:create( "Frame" , {
					Parent = items.LowContrast;
					Name = "\0";
					Position = dim2(0, 4, 0, 4);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -8, 1, -8);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.inline
				});	library:apply_theme(items.Inline, "inline", "BackgroundColor3")

				items.Outline = library:create( "Frame" , {
					Parent = items.Inline;
					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.outline
				});	library:apply_theme(items.Outline, "outline", "BackgroundColor3")

				items.LowContrast = library:create( "Frame" , {
					Parent = items.Outline;
					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.low_contrast
				});	library:apply_theme(items.LowContrast, "low_contrast", "BackgroundColor3")

				items.InfoTitle = library:create( "TextLabel" , {
					FontFace = library.font;
					TextColor3 = themes.preset.text;
					BorderColor3 = rgb(0, 0, 0);
					Text = "Info";
					Parent = items.Outline;
					Name = "\0";
					Size = dim2(1, 0, 0, 0);
					Position = dim2(0, 7, 0, 5);
					BackgroundTransparency = 1;
					TextXAlignment = Enum.TextXAlignment.Left;
					BorderSizePixel = 0;
					ZIndex = 5;
					AutomaticSize = Enum.AutomaticSize.Y;
					TextSize = 13;
				});

				library:create( "UIStroke" , {
					Parent = items.InfoTitle
				});

				items.Accent = library:create( "Frame" , {
					Name = "\0";
					Parent = items.LowContrast;
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, 0, 0, 2);
					BackgroundColor3 = themes.preset.accent;
					BorderSizePixel = 0;
				});	library:apply_theme(items.Accent, "accent", "BackgroundColor3");

				items.Shadow = library:create( "Frame" , {
					AnchorPoint = vec2(0, 1);
					Parent = items.Accent;
					Name = "\0";
					Position = dim2(0, 0, 1, 0);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, 0, 0, 1);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.accent;
				}); library:apply_theme(items.Shadow, "accent", "BackgroundColor3");

				library:create( "UIGradient" , {
					Rotation = 90;
					Parent = items.Shadow;
					Color = rgbseq{rgbkey(0, rgb(150, 150, 150)), rgbkey(1, rgb(150, 150, 150))}
				});

				items.holder = library:create( "Frame" , {
					Parent = items.LowContrast;
					Name = "\0";
					Position = dim2(0, 76, 0, 21);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -80, 0, 0);
					BorderSizePixel = 0;
				});

				library:create("UIListLayout", {
					Parent = items.holder,
					Padding = dim(0, 4),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder
				})

				items.Inline = library:create( "Frame" , {
					Parent = image_holder;
					Name = "\0";
					Position = dim2(0, 10, 0, 28);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(0, 68, 0, 67);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.outline
				});	library:apply_theme(items.Inline, "outline", "BackgroundColor3")

				items.Outline = library:create( "Frame" , {
					Parent = items.Inline;
					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.inline
				});	library:apply_theme(items.Outline, "inline", "BackgroundColor3")

				items.LowContrast = library:create( "Frame" , {
					Parent = items.Outline;
					Name = "\0";
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = themes.preset.low_contrast
				});	library:apply_theme(items.LowContrast, "low_contrast", "BackgroundColor3")

				items.Profile = library:create( "ImageLabel" , {
					BorderColor3 = rgb(0, 0, 0);
					Parent = items.LowContrast;
					Image = "rbxasset://textures/ui/GuiImagePlaceholder.png";
					BackgroundTransparency = 1;
					Name = "\0";
					Size = dim2(1, 0, 1, 0);
					BorderSizePixel = 0;
				});

				local section = setmetatable(items, library)
				items.label = section:label({name = "Player: "})
				items.slider = section:slider({name = "Health", custom = rgb(255, 0, 0), min = 0, max = 100, default = 50, input = true})

				library:create( "UIStroke" , {
					Parent = items.InfoTitle
				});
			end

			function cfg.set_visible(bool)
				items.Window.Visible = bool
			end

			function cfg.change_health(int)
				items.slider.set(int)
			end

			function cfg.change_profile(player)
				items.label.set(string.format("Player: %s (%s)", player.Name, player.DisplayName))
				items.Profile.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=".. player.UserId .."&width=420&height=420&format=png"
			end

			return setmetatable(cfg, library)
		end

		function library:window(properties)
			local window = {opened = true}
			local menu_bind
			local opened = {}
			local dock_outline;

			library.cache = library:create("ScreenGui", {
				Enabled = false,
				Parent = gethui(),
				Name = ""
			})

			function window.set_menu_visibility(bool)
				bool = not not bool
				if window.opened == bool then return end
				window.opened = bool
				if menu_bind then
					menu_bind.active = bool
					if flags[menu_bind.flag] then flags[menu_bind.flag].active = bool end
				end

				if bool then
					for _, panel in opened do
						if panel.items.sgui.Parent then library:set_panel_visible(panel, true) end
					end
					opened = {}
				else
					library:close_active_popup_instant()
					for dropdown in pairs(library.dropdown_states) do
						if dropdown.reset_popup then dropdown.reset_popup() end
					end
					opened = {}
					for _, panel in library.panels do
						if panel.items._uiV9Opened then
							insert(opened, panel)
							library:set_panel_visible(panel, false)
						end
					end
				end

				if dock_outline then
					dock_outline.Visible = true
					library:motion(dock_outline, {GroupTransparency = bool and 0 or 0.14}, 0.40, Enum.EasingStyle.Sine)
				end
				sgui.Enabled = true
				notif_holder.Enabled = true
				tooltip_sgui.Enabled = true
				library.cache.Enabled = false

				for _, tooltip in tooltip_sgui:GetChildren() do tooltip.Visible = false end
				library:close_current_popup()
			end

				dock_outline = library:create("CanvasGroup", {
					BackgroundTransparency = 1,
					GroupTransparency = 1,
					Parent = sgui,
					Name = "UiV9MiniDock",
					Visible = true,
					BorderColor3 = rgb(0, 0, 0),
					AnchorPoint = vec2(0.5, 0.5),
					Position = dim_offset(camera.ViewportSize.X / 2, 39.5),
					Size = dim2(0, 128, 0, 39),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				});

				library:apply_theme(dock_outline, "outline", "BackgroundColor3");

				library.miniDockDrag = library:draggify(dock_outline);
				library.mini_tile_controls = {}
				library.mini_feedback = {
					dragging = function(value)
						for _, tile in library.mini_tile_controls do
							tile.dragging(value)
						end
					end,
				}
				library:connection(uis.InputEnded, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						for _, tile in library.mini_tile_controls do tile.release() end
					end
				end)

				dock_outline.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton2 then
						window.set_menu_visibility(not window.opened)
					end
				end)

				local dock_inline = library:create("Frame", {
					BackgroundTransparency = 1,
					Parent = dock_outline,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(dock_inline, "inline", "BackgroundColor3")

				local dock_holder = library:create("Frame", {
					Parent = dock_inline,
					Name = "",
					Size = dim2(1, -2, 1, -2),
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = themes.preset.outline,
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				}) library:apply_theme(dock_holder, "outline", "BackgroundColor3")

				local accent = library:create("Frame", {
					Parent = dock_holder,
					Name = "",
					Size = dim2(1, 0, 0, 2),
					BorderColor3 = rgb(0, 0, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.accent
				}) library:apply_theme(accent, "accent", "BackgroundColor3")

				local UIGradient = library:create("UIGradient", {
					Parent = accent,
					Name = "",
					Rotation = 90,
					Color = rgbseq{
					rgbkey(0, rgb(255, 255, 255)),
					rgbkey(1, rgb(167, 167, 167))
				}
				})

				local button_holder = library:create("Frame", {
					Parent = dock_holder,
					Name = "",
					BackgroundTransparency = 1,
					Size = dim2(1, 0, 1, 0),
					BorderColor3 = rgb(0, 0, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				}) library.dock_holder = button_holder;

				library:motion(dock_outline, {GroupTransparency = 0}, 0.48, Enum.EasingStyle.Sine)

				local UIListLayout = library:create("UIListLayout", {
					Parent = button_holder,
					Name = "",
					Padding = dim(0, 5),
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder
				})

				local UIPadding = library:create("UIPadding", {
					Parent = button_holder,
					Name = "",
					PaddingTop = dim(0, 6),
					PaddingBottom = dim(0, 4),
					PaddingRight = dim(0, 4),
					PaddingLeft = dim(0, 4)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = dock_holder,
					Name = "",
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(41, 41, 55)),
						rgbkey(1, rgb(35, 35, 47))
					}
				}) library:apply_theme(UIGradient, "contrast", "Color")

				local outline = library:create("Frame", {
					BackgroundTransparency = 1,
					Parent = sgui,
					Name = "",
					Visible = false,
					Active = true,
					Draggable = false,
					Position = dim2(0, 50, 0, 200),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(0, 205, 0, 25),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				})
				library:apply_theme(outline, "outline", "BackgroundColor3")
				library:draggify(outline)
				library:make_resizable(outline)
				library.keybind_list_frame = outline
                local keybindFadeItems = {main_holder = outline}
                local keybindListVisible = false
                function library.set_keybind_list_visible(value)
                    value = not not value
                    if value == keybindListVisible then return end
                    keybindListVisible = value
                    library:fade_panel(keybindFadeItems, value, value and 0.30 or 0.24)
                end

				local inline = library:create("Frame", {
					BackgroundTransparency = 1,
					Parent = outline,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				})
				library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					Parent = inline,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = background,
					Name = "",
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, themes.preset.high_contrast),
						rgbkey(1, themes.preset.low_contrast)
					}
				})
				library:apply_theme(UIGradient, "contrast", "Color")

				local bg = library:create("Frame", {
					Parent = background,
					Name = "a",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 0, 2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.accent
				}); library:apply_theme(bg, "accent", "BackgroundColor3")

				library:create("UIGradient", {
					Parent = bg,
					Name = "",
					Enabled = true,
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(255, 255, 255)),
						rgbkey(1, rgb(167, 167, 167))
					}
				})

				local text = library:create("TextLabel", {
					Parent = background,
					Name = "",
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "Key Bind List",
					BackgroundTransparency = 1,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					TextSize = 13,
					BackgroundColor3 = themes.preset.text
				}, "text")

				local UIStroke = library:create("UIStroke", {
					Parent = text,
					Name = "",
					LineJoinMode = Enum.LineJoinMode.Miter
				})

                local keybindHeader = library:aux_header(background, text, "Key Bind", " List", 21, bg)
                keybindHeader.Size = dim2(1, 0, 1, 0)

				local text_holder = library:create("Frame", {
					BackgroundTransparency = 1,
					Parent = background,
					Name = "",
					Position = dim2(0, -2, 1, 1),
					Size = dim2(1, 4, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					BorderSizePixel = 0,
					AutomaticSize = Enum.AutomaticSize.None,
					BackgroundColor3 = themes.preset.outline
				})
				library:apply_theme(text_holder, "outline", "BackgroundColor3")

				local inline = library:create("Frame", {
					BackgroundTransparency = 1,
					Parent = text_holder,
					Name = "",
					Size = dim2(1, -2, 1, -2),
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					BorderSizePixel = 0,

					BackgroundColor3 = themes.preset.inline
				})
				library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					Parent = inline,
					Name = "",
					Size = dim2(1, -2, 1, -2),
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					BorderSizePixel = 0,

					BackgroundColor3 = rgb(255, 255, 255)
				})
				library.keybind_list = background

				local UIGradient = library:create("UIGradient", {
					Parent = background,
					Name = "",
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, themes.preset.high_contrast),
						rgbkey(1, themes.preset.low_contrast)
					}
				})
				library:apply_theme(UIGradient, "contrast", "Color")

				local keybindLayout = library:create("UIListLayout", {
					Parent = background,
					Name = "",
					Padding = dim(0, 2),
					SortOrder = Enum.SortOrder.LayoutOrder
				})

				library:create("UIPadding", {
					Parent = background,
					Name = "",
					PaddingBottom = dim(0, 4),
					PaddingLeft = dim(0, 5),
					PaddingTop = dim(0, 4),
					PaddingRight = dim(0, 5)
				})
				local function resizeKeybindList()
					text_holder.Size = dim2(1, 4, 0, max(8, keybindLayout.AbsoluteContentSize.Y + 12))
				end
				library:connection(keybindLayout:GetPropertyChangedSignal("AbsoluteContentSize"), resizeKeybindList)
				resizeKeybindList()

				local mainSize = properties and properties.size or dim2(0, 670, 0, 700)
				local main_window = library:panel({
					name = properties and properties.name or "Ui-v9",
					size = mainSize,
					position = dim_offset(max(0, round((camera.ViewportSize.X - mainSize.X.Offset) / 2)), max(0, round((camera.ViewportSize.Y - mainSize.Y.Offset) / 2))),
					image = "rbxassetid://98823308062942",
                    dock_order = 1, defer_open = true,
				})

				local items = main_window.items

                local mainRoot = items.main_holder
                function window.finish_startup()
                    if library.unloaded then return end
                    library.initializing = false
                    if window.opened and items._uiV9Opened then
                        items.sgui.Enabled = true
                        items.centerMain()
                        library:fade_panel(items, true, 0.43)
                    end
                end
                local _, stopMainDrag = library:smooth_drag_position(mainRoot)
                function items.centerMain()
                    if library.unloaded or not mainRoot.Parent then return end
                    stopMainDrag()
                    local viewport = items.sgui.AbsoluteSize
                    if viewport.X <= 0 or viewport.Y <= 0 then viewport = ws.CurrentCamera.ViewportSize end
                    local size = mainRoot.AbsoluteSize
                    if size.X <= 0 or size.Y <= 0 then size = vec2(mainRoot.Size.X.Offset, mainRoot.Size.Y.Offset) end
                    mainRoot.Position = dim_offset(max(0, round((viewport.X - size.X) / 2)), max(0, round((viewport.Y - size.Y) / 2)))
                end
                items.centerMain()
                library:connection(items.sgui:GetPropertyChangedSignal("AbsoluteSize"), function()
                    if library.active_window_drag ~= mainRoot then items.centerMain() end
                end)

				window["tab_holder"] = library:create("Frame", {
					Parent = items.holder,
					Name = " ",
					BackgroundTransparency = 1,
					Size = dim2(1, 0, 0, 19),
					BorderColor3 = rgb(0, 0, 0),
					ZIndex = 5,
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library:create("UIListLayout", {
					Parent = window["tab_holder"],
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
					Padding = dim(0, 6),
					SortOrder = Enum.SortOrder.LayoutOrder
				})

                local tabStrip = window.tab_holder
                local tabOverlay = library:create("Frame", {
                    Parent = items.holder, Name = "UiV9TabOverlay",
                    Position = tabStrip.Position, Size = dim2(1, 0, 0, 21),
                    BackgroundTransparency = 1, BorderSizePixel = 0,
                    ZIndex = 12, Active = false,
                })
                local tabIndicator = library:create("Frame", {
                    Parent = tabOverlay, Name = "UiV9TabIndicator",
                    Size = dim2(0, 0, 0, 2), Position = dim2(0, 0, 0, 0),
                    BackgroundColor3 = themes.preset.accent:Lerp(themes.preset.high_contrast, 0.25),
                    BackgroundTransparency = 0, BorderSizePixel = 0,
                    ZIndex = 13, Active = false, Visible = false,
                })
                library:create("UIGradient", {
                    Parent = tabIndicator, Rotation = 0,
                    Color = rgbseq{rgbkey(0, rgb(145,145,145)), rgbkey(0.5, rgb(255,255,255)), rgbkey(1, rgb(145,145,145))},
                })
                table.insert(library.tab_theme_refreshers, function()

                    tabIndicator.BackgroundColor3 = themes.preset.accent:Lerp(themes.preset.high_contrast, 0.25)
                end)
                function window.move_tab_indicator(background, animate)
                    if not background or not background.Parent or library.unloaded then return end
                    if background.AbsoluteSize.X < 1 then return end
                    local x = background.AbsolutePosition.X - tabStrip.AbsolutePosition.X
                    local goal = {Position = dim2(0, math.round(x), 0, 0),
                        Size = dim2(0, math.round(background.AbsoluteSize.X), 0, 2)}
                    if tabIndicator.Visible and animate then
                        library:motion(tabIndicator, goal, 0.40, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                    else
                        local running = library.motion_tweens[tabIndicator]
                        if running then running:Cancel() end
                        tabIndicator.Position = goal.Position
                        tabIndicator.Size = goal.Size
                        tabIndicator.Visible = true
                    end
                end
                library:connection(tabStrip:GetPropertyChangedSignal("AbsoluteSize"), function()
                    task.defer(function()
                        if not library.unloaded and window.selected_tab_background then
                            window.move_tab_indicator(window.selected_tab_background, false)
                        end
                    end)
                end)

				local section_holder = library:create("Frame", {
					Parent = items.holder,
					Name = " ",
					BackgroundTransparency = 1,
					Position = dim2(0, 0, 0, 19),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, -19),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})
				window["section_holder"] = section_holder

				local outline = library:create("Frame", {
					Parent = section_holder,
					Name = "\0",
					Position = dim2(0, 0, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				})

				library:apply_theme(outline, "outline", "BackgroundColor3")

				local inline = library:create("Frame", {
					Parent = outline,
					Name = "\0",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				})

				library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					Parent = inline,
					Name = "\0",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library.section_holder = background
				background.ClipsDescendants = true

				library:create("UIPadding", {
					Parent = background,
					PaddingTop = dim(0, 4),
					PaddingBottom = dim(0, 4),
					PaddingRight = dim(0, 4),
					PaddingLeft = dim(0, 4)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = background,
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(41, 41, 55)),
						rgbkey(1, rgb(35, 35, 47))
					}
				})

				library:apply_theme(UIGradient, "contrast", "Color")
				library:make_resizable(items.main_holder)

            local skinIconBase64 = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAGYklEQVR42u2aa6hUVRTHf+fMXB9FD3opZZGiRKFkH7IsSMuKSnooPTSKqMikklIhqcgeFBZhBPXB7Et0AyslQqSHPTR7fCgktVBLs8gsAxN7+Lp3zvn3YdbO5eHMeLt35jb33tmwmZkz55x91n+t9V+PfSJJ9OUR08dHE4AmAE0AmgA0AWgC0HtGZJ+nAeuBKfa7YLPPAAAwFJgLHAEISICBQEtvBiA1mb4FPgBOAe6045cAXwKv+AuKvdCtIwNhI7ASmAxcBkyw/9f0JgBiE1im5eDvbcAq4DWTsZ9ZxUzgnd4AQNBykgFDJvwg4CbgMPtvD3AV8J0BlPREDojs4YuO1C4FngNGmQUIuA1YC0wCvgc+MuE32bXpQTftIeVwnHnwE4D7gdn2e5+R3kDz9V+A1cCbwKtAybkKPQkAb+oxcCUwFphqDL8JeAOYBhxv16wGPgRagW8cLyS5K0hq1Flw38dJ+lQHj5ck3ShplaQ/JO2143dl7hFVW6fRSLDg4nkCnAQ8DNxu/ttuVvE3cCKw0Mx6LfA5sN00X13rDegCkc3U+fx0E36wA6SQ4YVtZu6LgHc7s3CxgXxcwIUm7EzgajunzZ7TCx84oRV4BthZITTSUyzgSOBZ4FYXmkvOMv6lLDve3xKdcU6RpZ5kAUFbg4ELgPuAMaa9UoUcJbFCpmDZ3B0OoFKnH+R/sIDIBGkDRgLr7Fi7CaccrSeWzv4FPA7Md+d1SYDutoCQ0LQBw4A5JnjsfDwrfGTCfwzca4wf5SRHnRvdFNMjF9cLku6R9JvF7aTCbLfPvZLmSIpz8oMuz+5wAR+PxwJPmd97hieH6ELcvwJYkRMqazKKdTb3QF7HAg8CM5z/F3LW90SHdXRWmAu011r4epFgqNoCM18HPAmMqJDQZEHbCrwNLLMZ10PwenFA7L6PkLTY5e77za9LOf5eMl9vlXRyd9YctbSAgjPhGcBDwDEuf6/UewhMv8dygQ3AALsu6Y6wVCuzT4DzrQ833wlfOMQ6gdgON9MfafV91B0Nm7hGwgM8ZunpeU57hRxtpxWeIwFOBd4DJhqHpBzo6Ud1ycq66AKBoIZav61YIbThhIkcOGkm80vdtQuBecCPOeVy0igWEB58qN2rVEX4IrAf+MEE2eXMXO55SibgNOvuPG/5Qz87njRSFIhtLjGmb6vA8JK0UdJ4ScMk7bI5T1KayfzCbMt0gNZLWiRplqQBtYoCcQ0sKHUxXzkWsh/4ySq4lcAW4GngM+B94BY7L1vShqgSEqDTKe/1zaO83UUteKErmWCLPdwka2TkkV5qpjvP/rsW2GE8MdWY/yNraCwAhhgIcnwR7hmKph32/X8hwYLTcmpd2sXWoAhdHXFgxyb4/s8m8DkW4lqBPzOaHmLdnSmO6BJ3r3Dur8Bwyxu6XA53NstD0mRJu82H2236Efw/lbRO0g2SRmcqxCinwrtC0oqce+2zNbZIanH36BIHdLSUDQtdI2mppLXu4UpO+K8kzZa0zQTfb8eXZ4CMqhBq+D1e0gITOHHrbXPndRmAYgdJDuBR4JGMf4fEpsU6O5dba3oz8JYz3eHA0Wb2qmC2fnMzNcJcabs9I4EzjQi3u3NVzzBYtM+jJL1u6Le7osaHrq2ShrrrjpO0PWMhoyq4UrWNkUK9i6G4SnQoGeIrgeuNuUO4ijOFzAxLcFqMuHYa8eGSozNyurzVRiDBkCwVO1BXdDkT9LX8RGtGjHbpbZTTvFhk5l5woSq1eO/N9KychmeHjNTlGkmtewNxzmIJMAtYSnmfvb1C2yoGfgceqBCOvnb+ngIXmT8n9SpsagFAf+AFK2eD+RaqFDZzLcvzZBmE2+wsKgbOBsY78BpiZDW7DLjYmXJcwTdbgE+AFx1rZ9l8DbDXtL6V8v79F5lzGg6AQU6LUZXuzT7bzUky2aEXbgNwLuXXVL4zYqRm4atOqfBoI75KxUbQ/hOUd26rbUFnecHX/zQqAAA3U36Xrt35fyCzIuW3LkJOr0MIFGeub7gR57hEK/Cyi+lZ8rv7PxQiaSNqvRoAofqa5Vpcqavqnre+X4fevugJI88FgnATgOUWCvtRfvNyDLC70Zi81j3BwOwfAi+5Xtx0ytvTUW8RvlpDJITBI61ttcTaWL3G9GvVFu+VLtAEoAlAE4AmAE0AmgD0kfEPcwlAZkCvt7sAAAAASUVORK5CYII="
            local skinIcon
            local ok, asset = pcall(function()
                local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
                local bytes, accumulator, bits = {}, 0, 0
                for i = 1, #skinIconBase64 do
                    local c = skinIconBase64:sub(i, i)
                    if c == "=" then break end
                    local digit = alphabet:find(c, 1, true)
                    if digit then
                        accumulator = accumulator * 64 + digit - 1
                        bits += 6
                        if bits >= 8 then
                            bits -= 8
                            local divisor = 2 ^ bits
                            bytes[#bytes + 1] = string.char(math.floor(accumulator / divisor))
                            accumulator %= divisor
                        end
                    end
                end
                local path = library.directory .. "/images/ui-v9-skin-icon.png"
                writefile(path, table.concat(bytes))
                return getcustomasset(path)
            end)
            if ok and type(asset) == "string" and asset ~= "" then skinIcon = asset end
            local skinPanel = library:panel({
                name = "Skinchanger", size = dim2(0, 300, 0, 300),
                position = dim_offset(main_window.items.main_holder.AbsolutePosition.X, main_window.items.main_holder.AbsolutePosition.Y),
                dock_order = 2, image = skinIcon, icon_text = not skinIcon and "S" or nil, open = false,
            })
            local skinColumn = setmetatable(skinPanel.items, library):column()
            local skinSection = skinColumn:section({name = "", no_header = true})
            skinSection:label({name = "Cosmetic preview only"})
            window.skin_panel = skinPanel

            local watermark = library:watermark({default = "Ui-v9 | -- fps | -- ms | --/--"})
            local configDir = library.directory .. "/configs/"
            local autoloadPath = library.directory .. "/autoload.txt"

            local function cleanConfigName(name)
                if type(name) ~= "string" then return nil end
                name = name:match("^%s*(.-)%s*$")
                if #name == 0 or #name > 80 or name == "." or name == ".."
                    or name:find('[<>:"/\\|?*%c]') or name:sub(-1) == "." then return nil end
                return name
            end
            local function configPath(name)
                name = cleanConfigName(name)
                if name then return configDir .. name .. ".cfg", name end
            end
            local function notify(message)
                if not library.unloaded then library:notification({text = message, time = 3}) end
            end
            local function checked(action)
                return function()
                    local ok, err = pcall(action)
                    if not ok then notify("Config: operation failed"); warn("Ui-v9: " .. tostring(err)) end
                end
            end
            local function selectedConfig()
                local path, name = configPath(flags["config_name_list"])
                if not path or not isfile(path) then notify("Select a config first"); return nil end
                return path, name
            end
            local function readAutoload()
                if not isfile(autoloadPath) then return nil end
                local name = cleanConfigName(readfile(autoloadPath))
                local path = configPath(name)
                return path and isfile(path) and name or nil
            end
            local autoLabel
            local function refreshAutoload()
                local name = readAutoload()
                if autoLabel then autoLabel.set("Autoload: " .. (name or "none")) end
                return name
            end
            function library.apply_ui_autoload()
                local ok, err = pcall(function()
                    local name = refreshAutoload()
                    if name then
                        local path = configPath(name)
                        library:load_config(readfile(path))
                        if config_holder then config_holder.set(name) end
                    end
                end)
                if not ok then warn("Ui-v9 autoload: " .. tostring(err)); notify("Autoload failed") end
            end

            function window.add_config_tab()
                local configTab = window:tab({name = "Config"})
                local left = configTab:column(nil, {stacked = true})
                local right = configTab:column(nil, {stacked = true})
                local section = left:section({name = "Config"})
                config_holder = section:list({flag = "config_name_list", items = {}, size = 232, config_colors = true})
                section:textbox({flag = "config_name_text_box", placeholder = "Config name", default = "", animate_input = true})
                section:button_holder({})
                section:button({name = "Create", callback = checked(function()
                    local path, name = configPath(flags["config_name_text_box"])
                    if not path then notify("Enter a valid config name"); return end
                    if isfile(path) then notify("Config already exists"); return end
                    writefile(path, library:get_config())
                    library:config_list_update()
                    config_holder.set(name)
                    notify("Created: " .. name)
                end)})
                section:button({name = "Delete", confirm = true, callback = checked(function()
                    local path, name = selectedConfig()
                    if not path then return end
                    if readAutoload() == name then delfile(autoloadPath) end
                    delfile(path)
                    library:config_list_update()
                    refreshAutoload()
                    notify("Deleted: " .. name)
                end)})
                section:button_holder({})
                section:button({name = "Load", callback = checked(function()
                    local path, name = selectedConfig()
                    if not path then return end
                    library:load_config(readfile(path))
                    config_holder.set(name)
                    notify("Config : Loaded - " .. name)
                end)})
                section:button({name = "Save", callback = checked(function()
                    local path, name = selectedConfig()
                    if not path then return end
                    writefile(path, library:get_config())
                    notify("Config : Saved - " .. name)
                end)})
                section:button_holder({})
                section:button({name = "Set as autoload", callback = checked(function()
                    local path, name = selectedConfig()
                    if not path then return end
                    writefile(autoloadPath, name)
                    refreshAutoload()
                    notify("Autoload: " .. name)
                end)})
                section:button({name = "Refresh autoload", callback = checked(function()
                    local name = refreshAutoload()
                    notify("Autoload: " .. (name or "none"))
                end)})
                section:button_holder({})
                section:button({name = "Unload Config", confirm = true, callback = checked(function()
                    if library.old_config then library:load_config(library.old_config); notify("Config unloaded") end
                end)})
                section:button({name = "Refresh Configs", callback = checked(function()
                    library:config_list_update()
                    refreshAutoload()
                end)})
                autoLabel = section:label({name = "Autoload: none"})
                pcall(refreshAutoload)

                local column = right
				local section = column:section({name = "Style"})
				section:label({name = "Accent"})
				:colorpicker({name = "Accent", color = themes.preset.accent, flag = "accent", callback = function(color, alpha)
					library:update_theme("accent", color)
				end, flag = "Accent"})
				section:label({name = "Contrast"})
				:colorpicker({name = "Low", color = themes.preset.low_contrast, flag = "low_contrast", callback = function(color)
					if (flags["high_contrast"] and flags["low_contrast"]) then
						library:update_theme("contrast", rgbseq{
							rgbkey(0, flags["low_contrast"].Color),
							rgbkey(1, flags["high_contrast"].Color)
						})
					end

					library:update_theme("low_contrast", flags["low_contrast"].Color)
				end})
				:colorpicker({name = "High", color = themes.preset.high_contrast, flag = "high_contrast", callback = function(color)
					library:update_theme("contrast", rgbseq{
						rgbkey(0, flags["low_contrast"].Color),
						rgbkey(1, flags["high_contrast"].Color)
					})

					library:update_theme("high_contrast", flags["high_contrast"].Color)
				end})
				section:label({name = "Inline"})
				:colorpicker({name = "Inline", color = themes.preset.inline, callback = function(color, alpha)
					library:update_theme("inline", color)
				end, flag = "Inline"})
				section:label({name = "Outline"})
				:colorpicker({name = "Outline", color = themes.preset.outline, callback = function(color, alpha)
					library:update_theme("outline", color)
				end, flag = "Outline"})
				section:label({name = "Text Color"})
				:colorpicker({name = "Main", color = themes.preset.text, callback = function(color, alpha)
					library:update_theme("text", color)
				end, flag = "Main"})
				:colorpicker({name = "Outline", color = themes.preset.text_outline, callback = function(color, alpha)
					library:update_theme("text_outline", color)
				end, flag = "Text Outline"})
				section:label({name = "Glow"})
				:colorpicker({name = "Glow", color = themes.preset.glow, callback = function(color, alpha)
					library:update_theme("glow", color)
				end, flag = "Glow"})

                local section = right:section({name = "Other"})
                menu_bind = section:label({name = "UI Bind"})
                    :keybind({callback = window.set_menu_visibility, key = Enum.KeyCode.RightShift, default = true, flag = "Ui-v9 Menu Bind", show_in_list = false})
                section:toggle({name = "Key Bind List", flag = "keybind_list", callback = library.set_keybind_list_visible})
                section:toggle({name = "Watermark", flag = "watermark", default = false, callback = watermark.set_visible})
                section:button_holder({})
                section:button({name = "Rejoin", text_color = rgb(245, 90, 90), confirm = true, callback = function()
                    local ok, err = pcall(function()
                        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
                    end)
                    if not ok then notify("Rejoin failed"); warn(err) end
                end})
                section:button_holder({})
                section:button({name = "Unload Script", text_color = rgb(245, 90, 90), confirm = true, callback = library.unload})

                return configTab
            end

				local holder = library:panel({
					name = "ESP Preview",
					anchor_point = vec2(0, 0),
					size = dim2(0, 240, 0, 250),
					position = dim2(0, main_window.items.main_holder.AbsolutePosition.X + main_window.items.main_holder.AbsoluteSize.X + 8, 0, main_window.items.main_holder.AbsolutePosition.Y),
					image = "rbxassetid://77684377836328",
                    dock_order = 3, direct_text = true, open = false,
				})

				local items = holder.items

				local column = setmetatable(items, library):column()
				window.esp_section = column:section({name = "", no_header = true})
                local previewScroll = window.esp_section.holder.Parent
                previewScroll.Visible = false

                local playerGui = lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
                if playerGui then
                    items.sgui.ResetOnSpawn = false
                    items.sgui.Parent = playerGui
                end
                window.esp_section.previewHost = items.holder

				local holder = library:panel({
					name = "Playerlist",
					anchor_point = vec2(0, 0),
					size = dim2(0, 380, 0, 330),
					position = dim2(0, main_window.items.main_holder.AbsolutePosition.X - 382, 0, main_window.items.main_holder.AbsolutePosition.Y),
					image = "rbxassetid://107070078834415",
                    dock_order = 4, direct_text = true, open = false,
				})

				local items = holder.items

                local listHost = library:create("Frame", {
                    Parent = items.holder, Name = "UiV9PlayerListBody",
                    Size = dim2(1, 0, 1, -110), BackgroundTransparency = 1,
                    BorderSizePixel = 0, ClipsDescendants = true,
                })
                local footer = library:create("Frame", {
                    Parent = items.holder, Name = "UiV9PlayerListFooter",
                    AnchorPoint = vec2(0, 1), Position = dim2(0, 0, 1, 0),
                    Size = dim2(1, 0, 0, 104), BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                })
                library:create("UIListLayout", {
                    Parent = footer, Padding = dim(0, 4),
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                })
                local section = setmetatable({holder = footer}, library)
                local playerlist = section:playerlist({list_parent = listHost})
				section:dropdown({name = "Priority", items = {"Neutral", "Friend", "Target"}, default = "Neutral", flag = "PLAYERLIST_DROPDOWN", item_colors = {Neutral = rgb(155, 155, 155), Friend = rgb(100, 220, 120), Target = rgb(245, 85, 85)}, callback = function(text)
					library.prioritize(text)
				end})
                for _, child in ipairs(footer:GetChildren()) do
                    if child:IsA("GuiObject") then
                        local height = child.Size.Y.Offset
                        child.AutomaticSize = Enum.AutomaticSize.None
                        child.Size = dim2(1, -8, 0, height == 12 and 17 or height)
                        child.LayoutOrder = height == 20 and 1 or (height == 32 and 4 or (child:GetAttribute("UiV9UserLabel") and 3 or 2))
                    end
                end

			return setmetatable(window, library)
		end

        function library:watermark(options)
            local cfg = {}
            local root = library:create("Frame", {
                Parent = sgui, Name = "UiV9Watermark", Active = true,
                Position = dim2(0, 12, 0, 12), Size = dim2(0, 185, 0, 24),
                BackgroundColor3 = themes.preset.outline, BorderSizePixel = 0,
                BackgroundTransparency = 1, Visible = false,
            })
            library:apply_theme(root, "outline", "BackgroundColor3")
            local inner = library:create("Frame", {
                Parent = root, Position = dim2(0, 1, 0, 1), Size = dim2(1, -2, 1, -2),
                BackgroundColor3 = themes.preset.low_contrast, BorderSizePixel = 0,
                BackgroundTransparency = 1,
            })
            library:apply_theme(inner, "low_contrast", "BackgroundColor3")
            local edge = library:create("Frame", {
                Parent = inner, Size = dim2(1, 0, 0, 1), BorderSizePixel = 0,
                BackgroundColor3 = themes.preset.accent, BackgroundTransparency = 1,
            })
            local function watermarkSeparator()
                edge.BackgroundColor3 = themes.preset.text:Lerp(themes.preset.high_contrast, 0.65)
            end
            watermarkSeparator()
            table.insert(library.tab_theme_refreshers, watermarkSeparator)
            library:draggify(root)
            local service = game:GetService("TextService")
            local textSize, rowHeight, rollTime = 13, 21, 0.46
            local function measure(value)
                local params = Instance.new("GetTextBoundsParams")
                params.Text, params.Font, params.Size, params.Width = value, library.font, textSize, 100000
                local ok, bounds = pcall(function() return service:GetTextBoundsAsync(params) end)
                params:Destroy()
                if not ok then bounds = service:GetTextSize(value, textSize, Enum.Font.SourceSans, vec2(100000, 100000)) end
                return math.ceil(bounds.X)
            end
            local digitWidth = 1
            for i = 0, 9 do digitWidth = math.max(digitWidth, measure(tostring(i))) end
            digitWidth = math.max(digitWidth, measure("-"))
            local function label(parent, value, width, alignment)
                return library:create("TextLabel", {
                    Parent = parent, Text = value, FontFace = library.font,
                    TextSize = textSize, TextScaled = false, TextColor3 = themes.preset.text,
                    TextTransparency = 1, BackgroundTransparency = 1, BorderSizePixel = 0,
                    TextXAlignment = alignment or Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    Size = dim2(0, width, 0, rowHeight), ZIndex = 3,
                })
            end
            local pieces, fields = {}, {}
            local function static(value, titlePart)
                local width = measure(value)
                local obj = label(inner, value, width)
                if titlePart then
                    local function tint()
                        obj.TextColor3 = titlePart == "bright" and themes.preset.accent
                            or themes.preset.text:Lerp(themes.preset.high_contrast, 0.38)
                    end
                    tint()
                    table.insert(library.tab_theme_refreshers, tint)
                end
                table.insert(pieces, {obj = obj, width = width})
            end
            local function field()
                local obj = library:create("Frame", {
                    Parent = inner, BackgroundTransparency = 1, BorderSizePixel = 0,
                    Size = dim2(0, digitWidth, 0, rowHeight), ZIndex = 3,
                })
                local part = {obj = obj, width = digitWidth, slots = {}, value = nil, length = 0}
                table.insert(pieces, part)
                table.insert(fields, part)
            end
            static("Ui", "bright"); static("-v9", "muted"); static(" | "); field(); static(" fps | "); field(); static(" ms | "); field(); static("/"); field()
            local wantedVisible, opacity = false, 0
            local function paint(slot, alpha)
                local p = slot.progress or 1
                local eased = 1 - (1 - p) * (1 - p) * (1 - p)
                local travel = rowHeight * (slot.direction or 1)

                slot.front.Position = dim2(0, 0, 0, math.round(travel * (1 - eased)))
                slot.front.TextTransparency = 1 - alpha * eased
                slot.back.Position = dim2(0, 0, 0, math.round(-travel * eased))
                slot.back.TextTransparency = 1 - alpha * (1 - eased)
                slot.back.Visible = p < 1
            end
            local function setField(part, value)
                if part.value == value then return end
                local previous = part.value
                local direction = (tonumber(value) or 0) >= (tonumber(previous) or 0) and 1 or -1
                part.value = value
                part.length = #value
                part.width = math.max(1, #value) * digitWidth
                part.obj.Size = dim2(0, part.width, 0, rowHeight)
                for i = 1, #value do
                    local char = value:sub(#value - i + 1, #value - i + 1)
                    local slot = part.slots[i]
                    if not slot then
                        local clip = library:create("Frame", {
                            Parent = part.obj, BackgroundTransparency = 1, BorderSizePixel = 0,
                            ClipsDescendants = true, Size = dim2(0, digitWidth, 0, rowHeight), ZIndex = 3,
                        })
                        slot = {clip = clip, front = label(clip, char, digitWidth, Enum.TextXAlignment.Center),
                            back = label(clip, "", digitWidth, Enum.TextXAlignment.Center), progress = 1}
                        part.slots[i] = slot
                    end
                    slot.clip.Position = dim2(0, (#value - i) * digitWidth, 0, 0)
                    local wasVisible = slot.clip.Visible and i <= #(previous or "")
                    slot.clip.Visible = true
                    if slot.front.Text ~= char or not wasVisible then
                        slot.back.Text = wasVisible and slot.front.Text or ""
                        slot.front.Text = char
                        slot.direction = direction
                        slot.progress = previous and root.Visible and 0 or 1
                    end
                    paint(slot, opacity)
                end
                for i = #value + 1, #part.slots do part.slots[i].clip.Visible = false end
            end
            local function fit()
                local x = 4
                for _, part in ipairs(pieces) do
                    part.obj.Position = dim2(0, x, 0, 1)
                    x += part.width
                end
                root.Size = dim2(0, x + 5, 0, 24)
            end
            function cfg.change_text(value)
                local fps, ping, count, limit = value:match("^Ui%-v9 | ([%d%-]+) fps | ([%d%-]+) ms | ([%d%-]+)/([%d%-]+)$")
                if not fps then return end
                setField(fields[1], fps); setField(fields[2], ping)
                setField(fields[3], count); setField(fields[4], limit)
                fit()
            end
            local elapsed, frames = 0, 0
            local fps = "--"
            local function update()
                local ping = "--"
                local ok, value = pcall(function()
                    return stats.Network.ServerStatsItem["Data Ping"]:GetValue()
                end)
                if ok and type(value) == "number" and value >= 0 then ping = tostring(math.round(value)) end
                cfg.change_text(string.format("Ui-v9 | %s fps | %s ms | %d/%d", fps, ping, #players:GetPlayers(), players.MaxPlayers))
            end
            function cfg.set_visible(bool)
                wantedVisible = not not bool
                if wantedVisible then
                    if not root.Visible then update() end
                    root.Visible = true
                end
            end
            library:connection(run.RenderStepped, function(dt)
                elapsed += dt; frames += 1
                if elapsed >= 0.5 then
                    fps = tostring(math.round(frames / elapsed))
                    elapsed, frames = 0, 0
                    if wantedVisible then update() end
                end
                if not root.Visible then return end
                local target = wantedVisible and 1 or 0
                local speed = dt / 0.24
                opacity = target > opacity and math.min(target, opacity + speed) or math.max(target, opacity - speed)
                local alpha = opacity * opacity * (3 - 2 * opacity)
                inner.BackgroundTransparency = 1 - alpha
                edge.BackgroundTransparency = 1 - alpha
                for _, part in ipairs(pieces) do
                    if part.slots then
                        for _, slot in ipairs(part.slots) do
                            if slot.clip.Visible then
                                slot.progress = math.min(1, slot.progress + dt / rollTime)
                                paint(slot, alpha)
                            end
                        end
                    else
                        part.obj.TextTransparency = 1 - alpha
                    end
                end
                if not wantedVisible and opacity == 0 then root.Visible = false end
            end)
            update()
            return cfg
        end

		function library:esp_preview(properties)
			local cfg = {items = {}, rotation = 0; objects = {};}

            if library.unloaded then return cfg end
            local items = cfg.items

            items.previewRoot = library:create("Frame", {
                Parent = self.previewHost or self.holder, BackgroundTransparency = 1,
                Name = "UiV9PreviewRoot", ZIndex = 6,
                Size = dim2(1, 0, 1, -20), Position = dim2(0, 0, 0, 12),
                BorderSizePixel = 0, ClipsDescendants = false,
            })
            items.viewportframe = library:create("ViewportFrame", {
                Parent = items.previewRoot,
                BackgroundTransparency = 1,
                AnchorPoint = vec2(0.5, 0.5),
                Size = dim2(1, -56, 1, -48),
                Position = dim2(0.5, 0, 0.5, -4),
                BorderSizePixel = 0,
                ZIndex = 7, Visible = true,
                ImageTransparency = 0, ImageColor3 = rgb(255, 255, 255),
                Active = true,
                Ambient = rgb(180, 180, 180),
                LightColor = rgb(255, 255, 255),
                LightDirection = vec3(-1, -1, -1),
            })
            items.world = library:create("WorldModel", {Name = "LocalAvatarWorld", Parent = items.viewportframe})
            items.camera = library:create("Camera", {
                FieldOfView = 46, CameraType = Enum.CameraType.Scriptable,
                Parent = items.viewportframe,
            })
            items.viewportframe.CurrentCamera = items.camera
            local character, pivotOffset, modelSize
            local previewBoundsParts = {}
            local bodyNames = {
                Head = true, Torso = true, UpperTorso = true, LowerTorso = true,
                ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
                LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
                RightUpperArm = true, RightLowerArm = true, RightHand = true,
                LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
                RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
            }
            local modelTransparency = {}
            local previewGui = items.previewRoot:FindFirstAncestorWhichIsA("ScreenGui")
            local playerVisible = flags["Preview_Player"] ~= false
            local function setPlayerVisible(visible)
                visible = not not visible
                if playerVisible == visible then return end
                playerVisible = visible
                for object, base in pairs(modelTransparency) do
                    if object.Parent then
                        library:motion(object, {Transparency = visible and base or 1}, 0.28, Enum.EasingStyle.Sine)
                    end
                end
            end
            local yaw, targetYaw = math.pi, math.pi
            local draggingModel, lastMouseX, resumeAt = false, 0, 0

            local function copyLocalCharacter(source)
                if not source or not source:IsA("Model") then return nil end
                local changed = {}
                local function allowClone(node)
                    if not node.Archivable then
                        local ok = pcall(function() node.Archivable = true end)
                        if ok then changed[#changed + 1] = node end
                    end
                end
                allowClone(source)
                for _, node in ipairs(source:GetDescendants()) do allowClone(node) end
                local ok, copy = pcall(function() return source:Clone() end)
                for _, node in ipairs(changed) do
                    pcall(function() if node.Parent then node.Archivable = false end end)
                end
                if ok and copy and copy:IsA("Model") then
                    local hasGeometry = false
                    for _, node in ipairs(copy:GetDescendants()) do
                        if node:IsA("BasePart") and node.Name ~= "HumanoidRootPart" then
                            hasGeometry = true
                            break
                        end
                    end
                    if hasGeometry then
                        copy.Name = "LocalPlayerPreview"
                        return copy
                    end
                    copy:Destroy()
                end

                local manual = Instance.new("Model")
                manual.Name = "LocalPlayerPreview"
                local count = 0
                for _, original in ipairs(source:GetChildren()) do
                    local isBody = original:IsA("BasePart") and (bodyNames[original.Name] or original.Name == "HumanoidRootPart")
                    if isBody or original:IsA("Accessory") or original:IsA("Shirt") or original:IsA("Pants")
                        or original:IsA("ShirtGraphic") or original:IsA("BodyColors") or original:IsA("CharacterMesh") then
                        local archivable = original.Archivable
                        pcall(function() original.Archivable = true end)
                        local worked, part = pcall(function() return original:Clone() end)
                        pcall(function() original.Archivable = archivable end)
                        if worked and part then
                            part.Parent = manual
                            if isBody then count += 1 end
                        end
                    end
                end
                if count > 0 then return manual end
                manual:Destroy()
                return nil
            end
            local function setModel(source)
                if library.unloaded or not source or not items.world.Parent then return false end
                local copy = copyLocalCharacter(source)
                if not copy then return false end

                local body, originalBody = {}, {}
                for _, node in ipairs(copy:GetChildren()) do
                    if node:IsA("BasePart") and (bodyNames[node.Name] or node.Name == "HumanoidRootPart") then
                        body[node.Name] = node
                    end
                end
                for _, node in ipairs(source:GetChildren()) do
                    if node:IsA("BasePart") and (bodyNames[node.Name] or node.Name == "HumanoidRootPart") then
                        originalBody[node.Name] = node
                    end
                end
                local accessoryOffsets = {}
                for _, accessory in ipairs(copy:GetChildren()) do
                    if accessory:IsA("Accessory") then
                        local handle = accessory:FindFirstChild("Handle")
                        local originalAccessory = source:FindFirstChild(accessory.Name)
                        local originalHandle = originalAccessory and originalAccessory:FindFirstChild("Handle")
                        if handle and handle:IsA("BasePart") and originalHandle and originalHandle:IsA("BasePart") then
                            local attachmentBody, relative
                            for _, weld in ipairs(originalHandle:GetChildren()) do
                                if weld:IsA("JointInstance") and weld.Part0 and weld.Part1 then
                                    local other = weld.Part0 == originalHandle and weld.Part1 or (weld.Part1 == originalHandle and weld.Part0)
                                    if other and originalBody[other.Name] == other then
                                        attachmentBody = other.Name
                                        relative = other.CFrame:ToObjectSpace(originalHandle.CFrame)
                                        break
                                    end
                                end
                            end
                            if not attachmentBody then
                                for _, attachment in ipairs(originalHandle:GetChildren()) do
                                    if attachment:IsA("Attachment") then
                                        for name, part in pairs(originalBody) do
                                            local match = part:FindFirstChild(attachment.Name)
                                            if match and match:IsA("Attachment") then
                                                attachmentBody, relative = name, match.CFrame * attachment.CFrame:Inverse()
                                                break
                                            end
                                        end
                                    end
                                    if attachmentBody then break end
                                end
                            end

                            local grip = originalHandle:FindFirstChild("RightGripAttachment") or originalHandle:FindFirstChild("LeftGripAttachment")
                            if attachmentBody and relative and not grip then
                                for _, piece in ipairs(accessory:GetDescendants()) do
                                    if piece:IsA("BasePart") then
                                        accessoryOffsets[piece] = {name = attachmentBody, offset = relative * handle.CFrame:ToObjectSpace(piece.CFrame)}
                                    end
                                end
                            else
                                accessory:Destroy()
                            end
                        else
                            accessory:Destroy()
                        end
                    end
                end
                local parts, newTransparency = {}, {}
                for _, object in ipairs(copy:GetDescendants()) do
                    if not object:IsDescendantOf(copy) then continue end
                    if object:IsA("LuaSourceContainer") or object:IsA("Tool") or object:IsA("BillboardGui")
                        or object:IsA("SurfaceGui") or object:IsA("Highlight") or object:IsA("ParticleEmitter")
                        or object:IsA("Trail") or object:IsA("Beam") or object:IsA("JointInstance")
                        or object:IsA("Constraint") or object:IsA("Animator") or object:IsA("Sound") then
                        object:Destroy()
                    elseif object:IsA("BasePart") then
                        local isBody = body[object.Name] == object
                        if not isBody and not accessoryOffsets[object] then
                            object:Destroy()
                        else
                            object.Anchored = true
                            object.CanCollide = false
                            object.CanTouch = false
                            object.CanQuery = false
                            object.LocalTransparencyModifier = 0
                            if object.Name == "HumanoidRootPart" then
                                object.Transparency = 1
                            else
                                if isBody then object.Transparency = 0 end
                                if object.Transparency < 0.99 then parts[#parts + 1] = object end
                            end
                        end
                    elseif object:IsA("Humanoid") then
                        object.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                    end
                end
                if #parts < 2 then copy:Destroy(); return false end
                local rootName = body.HumanoidRootPart and "HumanoidRootPart" or (body.Torso and "Torso" or "LowerTorso")
                if not body[rootName] then copy:Destroy(); return false end
                local rest = {[rootName] = CFrame.new()}
                local joints = {}
                for _, joint in ipairs(source:GetDescendants()) do
                    if joint:IsA("Motor6D") and joint.Part0 and joint.Part1
                        and originalBody[joint.Part0.Name] == joint.Part0 and originalBody[joint.Part1.Name] == joint.Part1 then
                        joints[#joints + 1] = {a = joint.Part0.Name, b = joint.Part1.Name, c0 = joint.C0, c1 = joint.C1}
                    end
                end
                for _ = 1, #joints + 1 do
                    local changed = false
                    for _, joint in ipairs(joints) do
                        if rest[joint.a] and not rest[joint.b] then
                            rest[joint.b] = rest[joint.a] * joint.c0 * joint.c1:Inverse()
                            changed = true
                        elseif rest[joint.b] and not rest[joint.a] then
                            rest[joint.a] = rest[joint.b] * joint.c1 * joint.c0:Inverse()
                            changed = true
                        end
                    end
                    if not changed then break end
                end

                if body.Torso then
                    rest.Torso = rest.Torso or CFrame.new()
                    local torso = body.Torso.Size
                    for name, part in pairs(body) do
                        if not rest[name] then
                            local x = name:find("Left", 1, true) and -1 or 1
                            local relative
                            if name == "Head" then relative = vec3(0, (torso.Y + part.Size.Y) / 2, 0)
                            elseif name:find("Arm", 1, true) then relative = vec3(x * (torso.X + part.Size.X) / 2, 0, 0)
                            elseif name:find("Leg", 1, true) then relative = vec3(x * torso.X / 4, -(torso.Y + part.Size.Y) / 2, 0) end
                            if relative then rest[name] = rest.Torso * CFrame.new(relative) end
                        end
                    end
                end
                local originalRoot = originalBody[rootName]
                for name, part in pairs(body) do
                    if part.Parent then
                        part.CFrame = rest[name] or (originalRoot and originalBody[name] and originalRoot.CFrame:ToObjectSpace(originalBody[name].CFrame)) or CFrame.new()
                    end
                end
                for piece, data in pairs(accessoryOffsets) do
                    if piece.Parent and body[data.name] then piece.CFrame = body[data.name].CFrame * data.offset end
                end

                local minY, maxY = math.huge, -math.huge
                for name, part in pairs(body) do
                    if bodyNames[name] and part.Parent then
                        local half = part.Size * 0.5
                        for x = -1, 1, 2 do for y = -1, 1, 2 do for z = -1, 1, 2 do
                            local point = part.CFrame:PointToWorldSpace(vec3(half.X*x, half.Y*y, half.Z*z))
                            minY, maxY = math.min(minY, point.Y), math.max(maxY, point.Y)
                        end end end
                    end
                end
                if maxY - minY < 0.1 then copy:Destroy(); return false end
                local center = vec3(0, (minY + maxY) * 0.5, 0)
                local radius, halfHeight = 0, 0
                for _, part in ipairs(parts) do
                    local half = part.Size * 0.5
                    for x = -1, 1, 2 do for y = -1, 1, 2 do for z = -1, 1, 2 do
                        local point = part.CFrame:PointToWorldSpace(vec3(half.X*x, half.Y*y, half.Z*z)) - center
                        radius = math.max(radius, math.sqrt(point.X^2 + point.Z^2))
                        halfHeight = math.max(halfHeight, math.abs(point.Y))
                    end end end
                end
                local size = vec3(radius * 2, halfHeight * 2, 0)
                copy.PrimaryPart = nil
                copy.WorldPivot = CFrame.new(center)
                local offset = CFrame.new()
                copy:PivotTo(angle(0, yaw, 0))
                for _, object in ipairs(copy:GetDescendants()) do
                    if object:IsA("BasePart") or object:IsA("Decal") or object:IsA("Texture") then
                        newTransparency[object] = object.Transparency
                        if not playerVisible then object.Transparency = 1 end
                    end
                end
                copy.Parent = items.world
                if character then character:Destroy() end
                modelTransparency = newTransparency
                character, pivotOffset, modelSize = copy, offset, size
                previewBoundsParts = parts
                return true
            end
            local function fitPreviewCamera()
                if not modelSize then return end
                local view = items.viewportframe.AbsoluteSize
                local aspect = (view.X > 1 and view.Y > 1) and view.X / view.Y or (150 / 170)
                local tanHalf = math.tan(math.rad(items.camera.FieldOfView / 2))
                local radial = math.sqrt(modelSize.X^2 + modelSize.Z^2) / 2
                local distance = math.max(modelSize.Y / (2 * tanHalf * 0.93), radial / (tanHalf * aspect * 0.93)) + radial
                items.camera.CFrame = CFrame.lookAt(vec3(0, 0, distance), vec3(0, 0, 0))
                items.camera.Focus = CFrame.new(0, 0, 0)
                items.viewportframe.CurrentCamera = items.camera
            end

            local avatarStatus = library:create("TextLabel", {
                Parent = items.previewRoot, Name = "UiV9AvatarStatus",
                Size = dim2(1, -20, 0, 16), Position = dim2(0, 10, 0.50, -8),
                BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 9,
                FontFace = library.font, TextSize = 12, TextScaled = false,
                TextColor3 = themes.preset.text, TextTransparency = 0.35,
                TextXAlignment = Enum.TextXAlignment.Center,
                Text = "Loading player...", Visible = true,
            })
            local modelRevision, loadingAvatar = 0, false
            local lastPreviewError
            local function tryModel(source)
                if not source then return false end
                local ok, result = pcall(setModel, source)
                if ok and result then
                    lastPreviewError = nil
                    avatarStatus.Visible = false
                    fitPreviewCamera()
                    return true
                end
                if not ok and lastPreviewError ~= tostring(result) then
                    lastPreviewError = tostring(result)
                    warn("[Ui-v9] Local avatar preview: " .. lastPreviewError)
                end
                return false
            end
            local function refreshAvatar(source)
                modelRevision += 1
                local revision = modelRevision
                loadingAvatar = false
                if tryModel(source) then return end
                loadingAvatar = true
                avatarStatus.Text = "Loading player..."
                avatarStatus.Visible = playerVisible

                task.spawn(function()
                    local ok, avatar = pcall(function()
                        return players:CreateHumanoidModelFromUserIdAsync(lp.UserId)
                    end)
                    if not ok or not avatar then
                        ok, avatar = pcall(function()
                            return players:CreateHumanoidModelFromUserId(lp.UserId)
                        end)
                    end
                    if not ok or not avatar then
                        ok, avatar = pcall(function()
                            local description = players:GetHumanoidDescriptionFromUserId(lp.UserId)
                            return players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
                        end)
                    end
                    if not library.unloaded and revision == modelRevision and items.world.Parent then
                        loadingAvatar = false
                        if ok and avatar then tryModel(avatar) end
                        if not character or not character.Parent then tryModel(lp.Character) end
                        if not character or not character.Parent then
                            avatarStatus.Text = "Player model unavailable"
                            avatarStatus.Visible = playerVisible
                        end
                    end
                    if ok and avatar then avatar:Destroy() end
                end)
            end
            refreshAvatar(lp.Character)
            local retryElapsed = 0
            library:connection(run.Heartbeat, function(dt)
                if not playerVisible or not previewGui or not previewGui.Enabled then return end
                if character and character.Parent then return end
                retryElapsed += dt
                if retryElapsed >= 1.5 and not loadingAvatar then
                    retryElapsed = 0
                    refreshAvatar(lp.Character)
                end
            end)
            library:connection(items.viewportframe:GetPropertyChangedSignal("AbsoluteSize"), fitPreviewCamera)
            if previewGui then
                library:connection(previewGui:GetPropertyChangedSignal("Enabled"), function()
                    if previewGui.Enabled then
                        items.viewportframe.Visible = true
                        items.viewportframe.CurrentCamera = items.camera
                        fitPreviewCamera()
                        if playerVisible and not loadingAvatar and (not character or not character.Parent) then
                            refreshAvatar(lp.Character)
                        end
                    end
                end)
            end
            library:connection(lp.CharacterAdded, function(source)
                task.defer(function()
                    if library.unloaded then return end
                    source:WaitForChild("HumanoidRootPart", 5)
                    if not library.unloaded and lp.Character == source then refreshAvatar(source) end
                end)
            end)
            library:connection(lp.CharacterAppearanceLoaded, function(source)
                if lp.Character == source then refreshAvatar(source) end
            end)

            local rotateGrip = library:create("TextButton", {
                Parent = items.previewRoot, Name = "UiV9AvatarRotateGrip",
                Size = dim2(1, 0, 1, 0), Position = dim2(0, 0, 0, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0,
                Text = "", AutoButtonColor = false, Active = true, ZIndex = 20,
            })
            library:connection(rotateGrip.InputBegan, function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 or library.active_window_drag then return end
                draggingModel = true
                lastMouseX = uis:GetMouseLocation().X
                targetYaw = yaw
            end)
            library:connection(uis.InputChanged, function(input)
                if not draggingModel or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
                local x = uis:GetMouseLocation().X
                targetYaw = targetYaw + (x - lastMouseX) * 0.012
                lastMouseX = x
            end)
            library:connection(uis.InputEnded, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 and draggingModel then
                    draggingModel = false
                    resumeAt = os.clock() + 1.25
                end
            end)
            library:connection(run.RenderStepped, function(dt)
                if not character or not character.Parent or not pivotOffset then return end
                local root = items.viewportframe:FindFirstAncestorWhichIsA("ScreenGui")
                if not root or not root.Enabled then
                    draggingModel = false
                    return
                end
                if not draggingModel and os.clock() >= resumeAt then

                    targetYaw = targetYaw + math.rad(32) * dt
                end
                yaw = yaw + (targetYaw - yaw) * (1 - math.exp(-20 * math.max(0, dt)))

                if math.abs(yaw) > 2 * math.pi then
                    local turns = math.floor(yaw / (2 * math.pi)) * 2 * math.pi
                    yaw, targetYaw = yaw - turns, targetYaw - turns
                end
                cfg.rotation = math.deg(yaw) % 360
                character:PivotTo(angle(0, yaw, 0) * pivotOffset:Inverse())
            end)

			local objects = cfg.objects; do
				objects[ "holder" ] = library:create( "Frame" , {
					Parent = items.previewRoot;
                    ZIndex = 8;
					Name = "\0";
					BackgroundTransparency = 1;
					Position = dim2(0.5, 0, 0.5, -4);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(0, 110, 0, 140);
					BorderSizePixel = 0;
					AnchorPoint = vec2(0.5, 0.5);
					BackgroundColor3 = rgb(255, 255, 255)
				});

				objects[ "box_outline" ] = library:create( "UIStroke" , {
					Parent = library.cache;
					Thickness = 1;
					LineJoinMode = Enum.LineJoinMode.Miter
				});

				objects[ "name" ] = library:create( "TextLabel" , {
					FontFace = library.font;
					Parent = library.cache;
					TextColor3 = flags["Name_Color"].Color;
					BorderColor3 = rgb(0, 0, 0);
					Text = string.format("%s (@%s)", lp.DisplayName, lp.Name);
					Name = "\0";
					TextStrokeTransparency = 0;

					AnchorPoint = vec2(0, 1);
					Size = dim2(1, 0, 0, 0);
					BackgroundTransparency = 1;
					Position = dim2(0, 0, 0, -5);
					BorderSizePixel = 0;
					AutomaticSize = Enum.AutomaticSize.Y;
					TextSize = 13;
				});

				objects[ "box_handler" ] = library:create( "Frame" , {
					Parent = library.cache;
					Name = "\0";
					BackgroundTransparency = 1;
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = rgb(255, 255, 255)
				});

				objects[ "box_color" ] = library:create( "UIStroke" , {
					Color = rgb(255, 255, 255);
					Thickness = 1;
					LineJoinMode = Enum.LineJoinMode.Miter;
					Name = "\0";
					Parent = objects[ "box_handler" ]
				});

				objects[ "outline" ] = library:create( "Frame" , {
					Parent = objects[ "box_handler" ];
					Name = "\0";
					BackgroundTransparency = 1;
					Position = dim2(0, 1, 0, 1);
					BorderColor3 = rgb(0, 0, 0);
					Size = dim2(1, -2, 1, -2);
					BorderSizePixel = 0;
					BackgroundColor3 = rgb(255, 255, 255)
				});

				library:create( "UIStroke" , {
					Parent = objects[ "outline" ];
					Thickness = 1;
					LineJoinMode = Enum.LineJoinMode.Miter
				});

					objects["corners"] = library:create("Frame", {
						Parent = library.cache,
						BackgroundTransparency = 1,
						Position = dim2(0, 0, 0, 0),
						Size = dim2(1, 0, 1, 0),
						BorderSizePixel = 0,
					})
					for _, x in {0, 1} do
						for _, y in {0, 1} do
							local horizontal = library:create("Frame", {
								Parent = objects.corners, Name = "line",
								AnchorPoint = vec2(x, y), Position = dim2(x, 0, y, 0),
								Size = dim2(0.4, 0, 0, 3), BorderSizePixel = 0,
								BackgroundColor3 = rgb(0, 0, 0), ZIndex = 2,
							})
							library:create("Frame", {
								Parent = horizontal, Name = "Frame", Position = dim2(0, 1, 0, 1),
								Size = dim2(1, -2, 1, -2), BorderSizePixel = 0,
								BackgroundColor3 = flags["Box_Color"].Color,
							})
							local vertical = library:create("Frame", {
								Parent = objects.corners, Name = "line",
								AnchorPoint = vec2(x, y), Position = dim2(x, 0, y, y == 0 and 2 or -2),
								Size = dim2(0, 3, 0.25, -2), BorderSizePixel = 0,
								BackgroundColor3 = rgb(0, 0, 0), ZIndex = 3,
							})
							library:create("Frame", {
								Parent = vertical, Name = "Frame", Position = dim2(0, 1, 0, y == 0 and 0 or 1),
								Size = dim2(1, -2, 1, -1), BorderSizePixel = 0,
								BackgroundColor3 = flags["Box_Color"].Color,
							})
						end
					end

					objects[ "healthbar_holder" ] = library:create( "Frame" , {
						AnchorPoint = vec2(1, 0);
						Parent = library.cache;
						Name = "\0";
						Position = dim2(0, -5, 0, 0);
						BorderColor3 = rgb(0, 0, 0);
						Size = dim2(0, 4, 1, 0);
						BorderSizePixel = 0;
						BackgroundTransparency = 1;
						BackgroundColor3 = rgb(0, 0, 0)
					});

                    local track = library:create("Frame", {
                        Parent = objects.healthbar_holder,
                        BackgroundTransparency = 1,
                        Position = dim2(0, 1, 0, 1),
                        Size = dim2(1, -2, 1, -2),
                        BorderSizePixel = 0,
                    })
                    objects.health_track = track
                    objects.healthbar = library:create("Frame", {
                        Parent = track,
                        AnchorPoint = vec2(0, 1),
                        Position = dim2(0, 0, 1, 0),
                        Size = dim2(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        ClipsDescendants = true,
                    })
                    objects.health_fill = library:create("Frame", {
                        Parent = objects.healthbar,
                        AnchorPoint = vec2(0, 1),
                        Position = dim2(0, 0, 1, 0),
                        Size = dim2(1, 0, 0, 188),
                        BackgroundColor3 = rgb(255, 255, 255),
                        BorderSizePixel = 0,
                    })
                    objects.health_gradient = library:create("UIGradient", {
                        Parent = objects.health_fill,
                        Rotation = 90,
                        Color = rgbseq(rgb(83, 229, 120), rgb(255, 69, 69)),
                    })
                    objects.health_text = library:create("TextLabel", {
                        Parent = objects.holder,
                        FontFace = library.font,
                        AnchorPoint = vec2(1, 0.5),
                        Position = dim2(0, -11, 0, 1),
                        Size = dim2(0, 32, 0, 14),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Text = "100",
                        TextColor3 = rgb(255, 255, 255),
                        TextXAlignment = Enum.TextXAlignment.Right,
                        TextSize = 13,
                        ZIndex = 5,
                    })

					objects[ "distance" ] = library:create( "TextLabel" , {
						FontFace = library.font;
						TextColor3 = flags["Distance_Color"].Color;
						BorderColor3 = rgb(0, 0, 0);
						Text = "127st";
						Parent = library.cache;
						TextStrokeTransparency = 0;
						Name = "\0";
						Size = dim2(1, 0, 0, 0);
						BackgroundTransparency = 1;
						Position = dim2(0, 0, 1, 5);
						BorderSizePixel = 0;
						AutomaticSize = Enum.AutomaticSize.Y;
						TextSize = 13;
					});

					objects[ "weapon" ] = library:create( "TextLabel" , {
						FontFace = library.font;
						TextColor3 = flags["Weapon_Color"].Color;
						BorderColor3 = rgb(0, 0, 0);
						Text = "[ Weapon ]";
						Parent = library.cache;
						TextStrokeTransparency = 0;
						Name = "\0";
						Size = dim2(1, 0, 0, 0);
						BackgroundTransparency = 1;
						Position = dim2(0, 0, 1, 19);
						BorderSizePixel = 0;
						AutomaticSize = Enum.AutomaticSize.Y;
						TextSize = 13;
					});

			end

            local healthPhase = 0
            local healthRunning = false
            local lastHigh, lastLow
            local lastHeight = 188
            local lastNumber = nil

            local healthNumberBlend = 0
            local fastSpeed = 0.95
            local peakStart = 0.60
            local fastDuration = peakStart / fastSpeed
            local peakDuration = 3 * (1 - peakStart) / fastSpeed
            local halfCycle = fastDuration + peakDuration
            local fullCycle = 2 * halfCycle

            local function rise(t)
                t = math.clamp(t, 0, halfCycle)
                if t <= fastDuration then return fastSpeed * t end
                local x = (t - fastDuration) / peakDuration
                return 1 - (1 - peakStart) * (1 - x)^3
            end
            cfg.change_health = function(dt)
                if not objects.healthbar or not objects.healthbar.Parent then return end
                healthPhase = (healthPhase + math.clamp(dt or 0, 0, 0.05)) % fullCycle
                local health = rise(healthPhase <= halfCycle and healthPhase or fullCycle - healthPhase)
                health = math.clamp(health, 0, 1)
                objects.healthbar.Size = dim2(1, 0, health, 0)
                local followBar = flags["Enabled"] and flags["Healthbar"] and 1 or 0
                local blendAlpha = 1 - math.exp(-12 * math.clamp(dt or 0, 0, 0.1))
                healthNumberBlend = healthNumberBlend + (followBar - healthNumberBlend) * blendAlpha
                if math.abs(healthNumberBlend - followBar) < 0.001 then healthNumberBlend = followBar end
                local boxLabelPosition = dim2(0, -3, 0, 1)
                local barLabelPosition = dim2(0, -11, 1 - health, 2 * health - 1)
                objects.health_text.Position = boxLabelPosition:Lerp(barLabelPosition, healthNumberBlend)
                local number = health >= 0.9995 and 100 or math.floor(health * 100)
                if number ~= lastNumber then
                    objects.health_text.Text = tostring(number)
                    lastNumber = number
                end
                local height = objects.health_track.AbsoluteSize.Y
                if height > 0 and height ~= lastHeight then
                    objects.health_fill.Size = dim2(1, 0, 0, height)
                    lastHeight = height
                end
                local high = flags["Health_High"].Color
                local low = flags["Health_Low"].Color
                objects.health_text.TextColor3 = low:Lerp(high, health)
                if high ~= lastHigh or low ~= lastLow then
                    objects.health_gradient.Color = rgbseq(high, low)
                    lastHigh, lastLow = high, low
                end
            end

            local previewGroups = {}
            objects.holder.Parent = items.previewRoot

            local boundsModel, boundsView, boundsDistance
            local function updatePreviewBounds()
                if not character or not character.Parent or #previewBoundsParts == 0 then return end
                local viewport = items.viewportframe
                local view = viewport.AbsoluteSize
                if view.X <= 1 or view.Y <= 1 then return end
                local distance = items.camera.CFrame.Position.Magnitude
                if boundsModel == character and boundsView == view and boundsDistance == distance then return end
                if distance <= 0.01 then return end
                local focal = view.Y / (2 * math.tan(math.rad(items.camera.FieldOfView / 2)))
                local halfWidth, halfHeight = 0, 0
                for _, part in ipairs(previewBoundsParts) do
                    if part.Parent then
                        local half = part.Size * 0.5
                        for x = -1, 1, 2 do
                            for y = -1, 1, 2 do
                                for z = -1, 1, 2 do
                                    local point = part.CFrame:PointToWorldSpace(vec3(half.X*x, half.Y*y, half.Z*z))
                                    local radius = math.sqrt(point.X^2 + point.Z^2)

                                    local depth = math.max(0.01, distance - radius)
                                    local horizontal = focal * radius / math.sqrt(math.max(0.0001, distance^2 - radius^2))
                                    local vertical = focal * math.abs(point.Y) / depth
                                    halfWidth = math.max(halfWidth, horizontal)
                                    halfHeight = math.max(halfHeight, vertical)
                                end
                            end
                        end
                    end
                end
                if halfWidth <= 0 or halfHeight <= 0 then return end

                objects.holder.AnchorPoint = vec2(0.5, 0.5)
                objects.holder.Position = viewport.Position
                objects.holder.Size = dim_offset(2 * math.ceil(halfWidth + 2), 2 * math.ceil(halfHeight + 2))
                boundsModel, boundsView, boundsDistance = character, view, distance
            end
            local function registerPreview(name, root)
                root.Parent = objects.holder
                local group = {target = false, entries = {}}
                local function register(node)
                    local base = {}
                    if node:IsA("GuiObject") then
                        base.BackgroundTransparency = node.BackgroundTransparency
                        if node:IsA("TextLabel") or node:IsA("TextButton") or node:IsA("TextBox") then
                            base.TextTransparency = node.TextTransparency
                            base.TextStrokeTransparency = node.TextStrokeTransparency
                        elseif node:IsA("ImageLabel") or node:IsA("ImageButton") then
                            base.ImageTransparency = node.ImageTransparency
                        end
                    elseif node:IsA("UIStroke") then
                        base.Transparency = node.Transparency
                    end
                    if next(base) then
                        table.insert(group.entries, {node = node, base = base})
                        for property in pairs(base) do node[property] = 1 end
                    end
                end
                register(root)
                for _, node in ipairs(root:GetDescendants()) do register(node) end
                previewGroups[name] = group
            end
            registerPreview("name", objects.name)
            registerPreview("health", objects.healthbar_holder)
            registerPreview("healthNumber", objects.health_text)
            registerPreview("distance", objects.distance)
            registerPreview("weapon", objects.weapon)
            registerPreview("corners", objects.corners)
            registerPreview("full", objects.box_handler)
            registerPreview("fullOutline", objects.box_outline)

            local function setPreview(name, visible)
                local group = previewGroups[name]
                visible = not not visible
                if group.target == visible then return end
                group.target = visible
                for _, entry in ipairs(group.entries) do
                    local goals = {}
                    for property, base in pairs(entry.base) do
                        goals[property] = visible and base or 1
                    end
                    library:motion(entry.node, goals, 0.30, Enum.EasingStyle.Sine)
                end
            end

            function cfg.refresh_elements()
                local showPlayer = flags["Preview_Player"] ~= false
                local retryAvatar = showPlayer and not loadingAvatar and (not character or not character.Parent)
                setPlayerVisible(showPlayer)
                avatarStatus.Visible = showPlayer and (not character or not character.Parent)
                if retryAvatar then refreshAvatar(lp.Character) end
                local enabled = flags["Enabled"]
                local boxes = enabled and flags["Boxes"]
                local corner = flags["Box_Type"] == "Corner"
                setPreview("name", enabled and flags["Names"])
                local showHealth = enabled and flags["Healthbar"]

                local showNumber = not not flags["Preview_Health_Number"]

                local shouldRun = not not (showHealth or showNumber)
                if shouldRun and not healthRunning then
                    healthPhase = 0
                    cfg.change_health(0)
                end
                healthRunning = shouldRun
                setPreview("health", showHealth)
                setPreview("healthNumber", showNumber)
                setPreview("distance", enabled and flags["Distance"])
                setPreview("weapon", enabled and flags["Weapon"])
                setPreview("corners", boxes and corner)
                setPreview("full", boxes and not corner)
                setPreview("fullOutline", boxes and not corner)

                objects.name.TextColor3 = flags["Name_Color"].Color
                objects.distance.TextColor3 = flags["Distance_Color"].Color
                objects.weapon.TextColor3 = flags["Weapon_Color"].Color
                objects.box_color.Color = flags["Box_Color"].Color
                for _, edge in ipairs(objects.corners:GetChildren()) do
                    edge.Frame.BackgroundColor3 = flags["Box_Color"].Color
                end
            end
            cfg.refresh_elements()

			library:connection(run.RenderStepped, function(dt)
                local root = items.previewRoot:FindFirstAncestorWhichIsA("ScreenGui")
                if root and root.Enabled then
                    updatePreviewBounds()
                    if healthRunning then cfg.change_health(dt) end
                end
			end)

			return setmetatable(cfg, library)
		end

        do
            local TextService = game:GetService("TextService")
            local function make(class, parent, props)
                local obj = Instance.new(class)
                for key, value in pairs(props) do obj[key] = value end
                obj.Parent = parent
                return obj
            end
            local FONT = Enum.Font.SourceSans
            local TEXT_SIZE = 14
            local HEIGHT, GAP, MARGIN, LIMIT = 23, 5, 12, 25
            local logs = library.notifications
            local function viewport()
                local size = notif_holder.AbsoluteSize
                if size.X < 1 or size.Y < 1 then
                    return ws.CurrentCamera and ws.CurrentCamera.ViewportSize or Vector2.new(800, 600)
                end
                return size
            end
            local function smooth(t)
                t = math.clamp(t, 0, 1)
                return t * t * (3 - 2 * t)
            end
            local function remove(index)
                logs[index].root:Destroy()
                table.remove(logs, index)
            end
            function library:notification(properties)
                if library.unloaded then return end
                properties = properties or {}
                local message = tostring(properties.text or properties.name or "Notification")
                local duration = math.clamp(tonumber(properties.time) or 5, 1, 60)
                if #logs >= LIMIT then remove(1) end
                local bounds = TextService:GetTextSize(message, TEXT_SIZE, FONT, Vector2.new(10000, 1000))
                local width = math.clamp(math.ceil(bounds.X) + 22, 65, math.max(65, viewport().X - 24))
                local root = make("Frame", notif_holder, {
                    Name = "Notification", AnchorPoint = Vector2.new(1, 0),
                    Size = UDim2.fromOffset(width, HEIGHT), Position = UDim2.new(1, width + 16, 0, MARGIN),
                    BackgroundColor3 = Color3.fromRGB(20, 20, 20), BackgroundTransparency = 1,
                    BorderSizePixel = 0, ClipsDescendants = true, Visible = false,
                })
                local text = make("TextLabel", root, {
                    Size = UDim2.new(1, -22, 1, -2), Position = UDim2.fromOffset(11, 0),
                    BackgroundTransparency = 1, Text = message, TextSize = TEXT_SIZE, Font = FONT,
                    TextColor3 = Color3.fromRGB(237, 237, 237), TextTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                })
                local track = make("Frame", root, {
                    Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(1, 0, 0, 2),
                    BackgroundColor3 = Color3.fromRGB(44, 44, 44), BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                })
                local bar = make("Frame", track, {
                    Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(240, 240, 240),
                    BackgroundTransparency = 1, BorderSizePixel = 0,
                })
                make("UIGradient", bar, {Color = ColorSequence.new(Color3.fromRGB(155,155,155), Color3.fromRGB(255,255,255))})
                local entry = {root = root, text = text, track = track, bar = bar,
                    width = width, age = 0, duration = duration, x = nil, y = nil}
                table.insert(logs, entry)
                return entry
            end

            library:connection(run.RenderStepped, function(dt)
                local rows = math.max(1, math.floor((viewport().Y - 2 * MARGIN + GAP) / (HEIGHT + GAP)))
                for i = #logs, 1, -1 do
                    local item = logs[i]
                    item.age += dt
                    if item.age >= item.duration + 0.26 then remove(i) end
                end
                local columns = {}
                for i, item in ipairs(logs) do
                    local col = math.floor((i - 1) / rows) + 1
                    columns[col] = math.max(columns[col] or 0, item.width)
                end
                local offsets = {MARGIN}
                for i = 2, #columns do offsets[i] = offsets[i-1] + columns[i-1] + 8 end
                for i, item in ipairs(logs) do
                    local col = math.floor((i - 1) / rows) + 1
                    local row = (i - 1) % rows
                    local targetY = MARGIN + row * (HEIGHT + GAP)
                    local targetX = -offsets[col]
                    local a = smooth(item.age / 0.24)
                    local b = smooth((item.age - item.duration) / 0.26)
                    local opacity = a * (1 - b)
                    if item.x == nil then item.x, item.y = targetX, targetY end
                    local blend = 1 - math.exp(-17 * dt)
                    item.x += (targetX - item.x) * blend
                    item.y += (targetY - item.y) * blend
                    local travel = item.width + offsets[col] + 8
                    local slide = (1 - a) * travel + b * travel
                    item.root.Position = UDim2.new(1, item.x + slide, 0, item.y)
                    item.root.BackgroundTransparency = 1 - opacity * 0.97
                    item.text.TextTransparency = 1 - opacity
                    item.track.BackgroundTransparency = 1 - opacity
                    item.bar.BackgroundTransparency = 1 - opacity

                    local t = math.clamp(item.age / item.duration, 0, 1)
                    item.bar.Size = UDim2.fromScale((1.45 * t - 0.45 * t * t), 1)
                    item.root.Visible = true
                end
            end)
        end

		function library:tab(options)
			local cfg = {
				name = options.name or "tab",
				enabled = false,
			}

                self.tab_order = (self.tab_order or 0) + 1
				local tab_holder = library:create("TextButton", {
					Parent = self.tab_holder,
                    LayoutOrder = self.tab_order,
					FontFace = library.font,
					TextColor3 = rgb(165, 165, 165),
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					Name = "\0",
					BorderSizePixel = 0,
					Size = dim2(0, 0, 1, 0),
					ZIndex = 5,
					TextSize = 13,
					BackgroundColor3 = themes.preset.outline,
					AutoButtonColor = false
				}) library:apply_theme(tab_holder, "outline", "BackgroundColor3")

				local inline = library:create("Frame", {
					Parent = tab_holder,
					Size = dim2(1, -2, 1, -1),
					Name = "\0",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					ZIndex = 5,
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					Parent = inline,
					Size = dim2(1, -2, 1, -1),
					Name = "\0",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					ZIndex = 5,
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.low_contrast
				})

				local UIGradient = library:create("UIGradient", {
					Parent = background,
					Rotation = 90,
					Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(108, 108, 108))}
				})

                local selection = library:create("Frame", {
                    Parent = background, Name = "UiV9SelectedTint",
                    Size = dim2(1, 0, 1, 0), BorderSizePixel = 0,
                    BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 1,
                    ZIndex = 6, Active = false,
                })
                library:connection(background:GetPropertyChangedSignal("AbsoluteSize"), function()
                    if self.selected_tab_background == background then
                        self.move_tab_indicator(background, false)
                    end
                end)
				local text = library:create("TextLabel", {
					Parent = background,
					FontFace = library.font,
					TextColor3 = rgb(165, 165, 165),
					BorderColor3 = rgb(0, 0, 0),
					Text = cfg.name,
					Name = "\0",
					BackgroundTransparency = 1,
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					AutomaticSize = Enum.AutomaticSize.None,
					TextSize = 13,
					ZIndex = 8,
					BackgroundColor3 = rgb(255, 255, 255)
				}, "text")
                local selected, hovered = false, false
                local function refreshTab()
                    local target = selected and themes.preset.accent
                        or (hovered and themes.preset.text or themes.preset.text:Lerp(Color3.new(0, 0, 0), 0.45))
                    local tint = hovered and not selected and 0.94 or 1
                    local bg = selected and themes.preset.high_contrast or themes.preset.low_contrast
                    if library.initializing then
                        text.TextColor3 = target
                        selection.BackgroundTransparency = tint
                        background.BackgroundColor3 = bg
                    else
                        library:motion(text, {TextColor3 = target}, 0.24, Enum.EasingStyle.Quart)
                        library:motion(selection, {BackgroundTransparency = tint}, 0.24, Enum.EasingStyle.Quart)
                        library:motion(background, {BackgroundColor3 = bg}, 0.24, Enum.EasingStyle.Quart)
                    end
                end
                table.insert(library.tab_theme_refreshers, refreshTab)
                local function highlightTab(active)
                    selected = active
                    refreshTab()
                end
                library:connection(tab_holder.MouseEnter, function() hovered = true; refreshTab() end)
                library:connection(tab_holder.MouseLeave, function() hovered = false; refreshTab() end)
                text.TextColor3 = themes.preset.text:Lerp(Color3.new(0, 0, 0), 0.45)

				local section_holder = library:create("Frame", {
					Parent = library.section_holder,
					BackgroundTransparency = 1,
					Name = "\0",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					Visible = false,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				cfg["holder"] = section_holder
                self.tab_pages = self.tab_pages or {}
                table.insert(self.tab_pages, section_holder)
                local pageOrder = self.tab_order

				library:create("UIListLayout", {
					Parent = section_holder,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
					Padding = dim(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder
				})

			function cfg.open_tab()
                local previous = library.current_tab
                if previous and previous[2] == section_holder then return end
                library:close_active_popup_instant()
                self.tab_transition_revision = (self.tab_transition_revision or 0) + 1
                local revision = self.tab_transition_revision
                local oldHolder = previous and previous[2]
                local direction = previous and pageOrder < (previous[4] or pageOrder) and -1 or 1
                local duration = 0.30

                for _, page in ipairs(self.tab_pages) do
                    local running = library.motion_tweens[page]
                    if running then running:Cancel() end
                    page.Visible = page == oldHolder
                    page.Position = dim2(0, 0, 0, 0)
                end
                if previous then
                    if previous[3] then previous[3](false) end
                end
                library.current_tab = {background, section_holder, highlightTab, pageOrder}
                highlightTab(true)
                self.selected_tab_background = background
                self.move_tab_indicator(background, true)
                if background.AbsoluteSize.X < 1 then
                    task.defer(function()
                        if not library.unloaded and self.selected_tab_background == background then
                            self.move_tab_indicator(background, false)
                        end
                    end)
                end
                section_holder.ZIndex = 5
                if oldHolder then

                    section_holder.Position = dim2(direction, 0, 0, 0)
                    section_holder.Visible = true
                    local out = library:motion(oldHolder, {Position = dim2(-direction, 0, 0, 0)}, duration, Enum.EasingStyle.Quart)
                    library:motion(section_holder, {Position = dim2(0, 0, 0, 0)}, duration, Enum.EasingStyle.Quart)
                    out.Completed:Connect(function(state)
                        if state == Enum.PlaybackState.Completed and not library.unloaded
                            and self.tab_transition_revision == revision and oldHolder.Parent then
                            oldHolder.Visible = false
                            oldHolder.Position = dim2(0, 0, 0, 0)
                        end
                    end)
                else
                    section_holder.Position = dim2(0, 0, 0, 0)
                    section_holder.Visible = true
                end
            end

			tab_holder.MouseButton1Click:Connect(cfg.open_tab)

			return setmetatable(cfg, library)
		end

		function library:column(path, options)
			local cfg = {stacked = options and options.stacked or false}

			local holder = path or self.holder

			local column = library:create(cfg.stacked and "ScrollingFrame" or "Frame", {
				Parent = holder,
				BackgroundTransparency = 1,
				Name = "\0",
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.inline
			}) library:apply_theme(column, "inline", "BackgroundColor3")

			if cfg.stacked then
				column.AutomaticCanvasSize = Enum.AutomaticSize.Y
				column.CanvasSize = dim2(0, 0, 0, 0)
				column.ScrollingDirection = Enum.ScrollingDirection.Y
				column.ScrollBarThickness = 2
				column.ScrollBarImageColor3 = themes.preset.accent
				column.ClipsDescendants = true
				column:GetPropertyChangedSignal("CanvasPosition"):Connect(function() library:close_current_popup() end)
			end
			library:create("UIListLayout", {
				Parent = column,
				Padding = dim(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalFlex = cfg.stacked and Enum.UIFlexAlignment.None or Enum.UIFlexAlignment.Fill
			})

			cfg["holder"] = column

			return setmetatable(cfg, library)
		end

		function library:multi_section(options)
			local cfg = {
				names = options.names or {"First", "Second", "Third"},
				sections = {},
			}

			local section = library:create("Frame", {
				Parent = self.holder,
				Name = "",
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.inline
			}) library:apply_theme(section, "inline", "BackgroundColor3")

			local inline = library:create("Frame", {
				Parent = section,
				Name = "",
				Position = dim2(0, 1, 0, 1),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, -2, 1, -2),
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.outline
			}) library:apply_theme(inline, "outline", "BackgroundColor3")

			local __background = library:create("Frame", {
				Parent = inline,
				Name = "",
				ClipsDescendants = true,
				Position = dim2(0, 1, 0, 1),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, -2, 1, -2),
				BorderSizePixel = 0,
				ZIndex = 1,
				BackgroundColor3 = rgb(255, 255, 255)
			})

			local accent = library:create("Frame", {
				Parent = __background,
				Name = "",
				Size = dim2(1, 0, 0, 2),
				BorderColor3 = rgb(0, 0, 0),
				ZIndex = 3,
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.accent
			}) library:apply_theme(accent, "accent", "BackgroundColor3")

			local UIGradient = library:create("UIGradient", {
				Parent = accent,
				Name = "",
				Rotation = 90,
				Color = rgbseq{rgbkey(0, rgb(255, 255, 255)), rgbkey(1, rgb(167, 167, 167))}
			})

			local UIGradient = library:create("UIGradient", {
				Parent = __background,
				Name = "",
				Rotation = 90,
				Color = rgbseq{rgbkey(0, rgb(41, 41, 55)), rgbkey(1, rgb(35, 35, 47))}
			}) library:apply_theme(UIGradient, "contrast", "Color")

			local tab_holder = library:create("Frame", {
				Parent = __background,
				Name = "",
				ClipsDescendants = true,
				BackgroundTransparency = 1,
				Position = dim2(0, -1, 0, 0),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, 2, 0, 21),
				BorderSizePixel = 0,
				BackgroundColor3 = rgb(255, 255, 255)
			})

			library:create("UIListLayout", {
				Parent = tab_holder,
				Name = "",
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
				Padding = dim(0, -3),
				SortOrder = Enum.SortOrder.LayoutOrder
			})

			for _, tab in next, cfg.names do
				local multi = {
					open = false,
				}

					local tabb = library:create("TextButton", {
						Parent = tab_holder,
						Name = "",
						AutoButtonColor = false,
						FontFace = library.font,
						TextColor3 = themes.preset.text,
						BorderColor3 = rgb(0, 0, 0),
						Text = "",
						BorderSizePixel = 0,
						Size = dim2(0, 0, 1, 0),
						ZIndex = 1,
						TextSize = 13,
						BackgroundColor3 = themes.preset.outline
					}) library:apply_theme(tabb, "outline", "BackgroundColor3")

					local background = library:create("Frame", {
						Parent = tabb,
						Name = "",
						Size = dim2(1, 0, 1, -2),
						Position = dim2(0, 1, 0, 1),
						BorderColor3 = rgb(0, 0, 0),
						ZIndex = 1,
						BorderSizePixel = 0,
						BackgroundColor3 = rgb(255, 255, 255)
					})

					local UIGradient = library:create("UIGradient", {
						Parent = background,
						Name = "",
						Rotation = 90,
						Color = rgbseq{rgbkey(0, rgb(41, 41, 55)), rgbkey(1, rgb(35, 35, 47))}
					}) library:apply_theme(UIGradient, "contrast", "Color")

					local text = library:create("TextLabel", {
						Parent = background,
						Name = "",
						FontFace = library.font,
						TextColor3 = themes.preset.text,
						BorderColor3 = rgb(0, 0, 0),
						Text = tab,
						BackgroundTransparency = 1,
						Size = dim2(1, 0, 1, 0),
						BorderSizePixel = 0,
						AutomaticSize = Enum.AutomaticSize.X,
						TextSize = 13,
						BackgroundColor3 = rgb(255, 255, 255)
					})
                    local function refreshMultiTint(animate)
                        local target = multi.open and themes.preset.accent or themes.preset.text:Lerp(themes.preset.high_contrast, 0.38)
                        if animate then
                            library:motion(text, {TextColor3 = target}, 0.18)
                        else
                            local running = library.motion_tweens[text]
                            if running then running:Cancel() end
                            text.TextColor3 = target
                        end
                    end
                    refreshMultiTint(false)
                    table.insert(library.tab_theme_refreshers, function() refreshMultiTint(false) end)

					local UIStroke = library:create("UIStroke", {
						Parent = text,
						Name = "",
						LineJoinMode = Enum.LineJoinMode.Miter
					})

					local page = library:create("Frame", {
						Parent = __background,
						Name = "UiV9MultiPage",
						Size = dim2(1, 0, 1, -24),
						Position = dim2(0, 0, 0, 24),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ClipsDescendants = true,
						Visible = false,
					})
					local ScrollingFrame = library:create("ScrollingFrame", {
						Parent = page,
						Name = "",
						ScrollBarImageColor3 = themes.preset.accent,
						Active = true,
						MidImage = "rbxassetid://103468666327206",
						TopImage = "rbxassetid://103468666327206",
						BottomImage = "rbxassetid://103468666327206",
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						ScrollBarThickness = 2,
						Size = dim2(1, 0, 1, 0),
						Visible = true,
						BackgroundTransparency = 1,
						Position = dim2(0, 0, 0, 0),
						BackgroundColor3 = rgb(255, 255, 255),
						BorderColor3 = rgb(0, 0, 0),
						BorderSizePixel = 0,
						ScrollBarThickness = 2,
						CanvasSize = dim2(0, 0, 0, 0)
					}) library:apply_theme(ScrollingFrame, "accent", "ScrollBarImageColor3")

					local elements = library:create("Frame", {
						Parent = ScrollingFrame,
						Name = "",
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(1, 0, 0, 0),
						BorderSizePixel = 0,
						BackgroundColor3 = rgb(255, 255, 255)
					}) multi.holder = elements

					local UIListLayout = library:create("UIListLayout", {
						Parent = elements,
						Name = "",
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = dim(0, 4)
					})

					local UIPadding = library:create("UIPadding", {
						Parent = ScrollingFrame,
						Name = "",
						PaddingBottom = dim(0, 60)
					})

				function multi:open_tab(bool)
                    self.open = not not bool
					if bool then

						page.Visible = true
						page.Position = dim2(0, 0, 0, 29)
						library:motion(page, {Position = dim2(0, 0, 0, 24)}, 0.25, Enum.EasingStyle.Quart)
					else
						local animation = library.motion_tweens[page]
						if animation then animation:Cancel() end
						page.Visible = false
						page.Position = dim2(0, 0, 0, 24)
					end
					library:motion(UIGradient, {Rotation = bool and -90 or 90}, 0.20)
                    refreshMultiTint(true)
				end

				library:connection(tabb.MouseButton1Click, function()
					if cfg.active_multi == multi then return end
					cfg.active_multi = multi
					for _, multi_s in next, cfg.sections do
						multi_s:open_tab(false)
					end

					library:close_current_popup()

					multi:open_tab(true)
				end)

				cfg.sections[#cfg.sections + 1] = setmetatable(multi, library)
			end

			cfg.active_multi = cfg.sections[1]
			cfg.sections[1]:open_tab(true)

			return unpack(cfg.sections)
		end

		function library:section(options)
			local cfg = {
				name = options.name or "Section",
                no_header = options.no_header == true,
				stacked = self.stacked == true,
			}

			local section = library:create("Frame", {
				Parent = self.holder,
				Name = "\0",
				BorderColor3 = rgb(0, 0, 0),
				Size = cfg.stacked and dim2(1, -3, 0, 40) or dim2(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.inline
			}) library:apply_theme(section, "inline", "BackgroundColor3")

			local inline = library:create("Frame", {
				Parent = section,
				Name = "\0",
				Position = dim2(0, 1, 0, 1),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, -2, 1, -2),
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.outline
			}) library:apply_theme(inline, "outline", "BackgroundColor3")

			local background = library:create("Frame", {
				Parent = inline,
				Name = "\0",
				Position = dim2(0, 1, 0, 1),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, -2, 1, -2),
				BorderSizePixel = 0,
				BackgroundColor3 = rgb(255, 255, 255)
			})

			if cfg.stacked and not cfg.no_header then
				local header = library:create("Frame", {
					Parent = background, Size = dim2(1, 0, 0, 19), BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.low_contrast, ZIndex = 2,
				})
				library:apply_theme(header, "low_contrast", "BackgroundColor3")
				library:create("UIGradient", {
					Parent = header, Rotation = 90,
					Color = rgbseq{rgbkey(0, rgb(255,255,255)), rgbkey(1, rgb(190,190,190))},
				})
				local rule = library:create("Frame", {
					Parent = header, Position = dim2(0, 0, 1, -1), Size = dim2(1, 0, 0, 1),
					BorderSizePixel = 0, BackgroundColor3 = themes.preset.inline, ZIndex = 3,
				})
				library:apply_theme(rule, "inline", "BackgroundColor3")
			end

			local text = library:create("TextLabel", {
				Parent = background,
				FontFace = library.font,
				TextColor3 = themes.preset.text,
				BorderColor3 = rgb(0, 0, 0),
				Text = cfg.name,
                Visible = not cfg.no_header,
				ZIndex = 4,
				Name = "\0",
				BackgroundTransparency = 1,
				Position = dim2(0, 6, 0, 4),
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.XY,
				TextSize = 13,
				BackgroundColor3 = rgb(255, 255, 255)
			})

			library:create("UIStroke", {
				Parent = text,
				LineJoinMode = Enum.LineJoinMode.Miter
			})

			local accent = library:create("Frame", {
				Parent = background,
				Name = "\0",
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, 0, 0, 2),
				Visible = not cfg.stacked and not cfg.no_header,
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.accent
			}) library:apply_theme(accent, "accent", "BackgroundColor3")

			local UIGradient = library:create("UIGradient", {
				Parent = accent,
				Rotation = 90,
				Color = rgbseq{
					rgbkey(0, rgb(255, 255, 255)),
					rgbkey(1, rgb(167, 167, 167))
				}
			})

			local UIGradient = library:create("UIGradient", {
				Parent = background,
				Rotation = 90,
				Color = rgbseq{
					rgbkey(0, rgb(41, 41, 55)),
					rgbkey(1, rgb(35, 35, 47))
				}
			}) library:apply_theme(UIGradient, "contrast", "Color")
			if cfg.stacked then
				UIGradient.Enabled = false
				background.BackgroundColor3 = themes.preset.high_contrast
				library:apply_theme(background, "high_contrast", "BackgroundColor3")
			end

			local ScrollingFrame = library:create("ScrollingFrame", {
				Parent = background,
				ScrollBarImageColor3 = themes.preset.accent,
				Active = true,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = cfg.stacked and 0 or 2,
				ScrollingEnabled = not cfg.stacked,
				MidImage = "rbxassetid://103468666327206",
				TopImage = "rbxassetid://103468666327206",
				BottomImage = "rbxassetid://103468666327206",
				Size = dim2(1, 0, 1, cfg.no_header and -5 or -20),
				BackgroundTransparency = 1,
				Position = dim2(0, 0, 0, cfg.no_header and 5 or 20),
				BackgroundColor3 = rgb(255, 255, 255),
				BorderColor3 = rgb(0, 0, 0),
				BorderSizePixel = 0,
				CanvasSize = dim2(0, 0, 0, 0)
			}) library:apply_theme(ScrollingFrame, "accent", "ScrollBarImageColor3")

			ScrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				library:close_current_popup()
			end)

			local elements = library:create("Frame", {
				Parent = ScrollingFrame,
				Name = "\0",
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, 0, 0, 0),
				AutomaticSize = cfg.stacked and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
				BackgroundTransparency = cfg.stacked and 1 or 0,
				BorderSizePixel = 0,
				BackgroundColor3 = rgb(255, 255, 255)
			})
			cfg.holder = elements
			if cfg.stacked then elements:SetAttribute("UiV9NextSettingsRow", 1) end

			local rows = library:create("UIListLayout", {
				Parent = elements,
				Padding = dim(0, cfg.stacked and 2 or 4),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder
			})

			library:create("UIPadding", {
				Parent = ScrollingFrame,
				PaddingBottom = dim(0, cfg.stacked and 5 or 10),
				PaddingTop = dim(0, cfg.stacked and 3 or 0),
			})

			if cfg.stacked then
				local function resizeSection()
					section.Size = dim2(1, -3, 0, math.max(34, math.ceil(rows.AbsoluteContentSize.Y) + 32))
				end
				rows:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeSection)
				task.defer(function() if not library.unloaded then resizeSection() end end)
			end

			return setmetatable(cfg, library)
		end

		function library:settings(build)
			assert(self.settings_parent, "settings must be called on a toggle")
			assert(type(build) == "function", "settings expects a builder")
			local owner = self
			if not owner.settings_wrapper then
				local header = owner.settings_row
				local wrapper = library:create("Frame", {
					Parent = owner.settings_parent,
					Name = "UiV9SettingsBlock",
					Size = dim2(1, 0, 0, header.Size.Y.Offset),
					LayoutOrder = header.LayoutOrder,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Visible = header.Visible,
				})
				local layout = library:create("UIListLayout", {
					Parent = wrapper, Padding = dim(0, 0),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				})
				header.Parent = wrapper
				header.LayoutOrder = 0
				owner.settings_wrapper = wrapper
				local function resizeBlock()
					if wrapper.Parent then
						local total = 0
						for _, row in ipairs(wrapper:GetChildren()) do
							if row:IsA("GuiObject") and row.Visible then
								total += row.Size.Y.Offset
							end
						end
						wrapper.Size = dim2(1, 0, 0, total)
					end
				end
				owner.settings_resize = resizeBlock
				library:connection(layout:GetPropertyChangedSignal("AbsoluteContentSize"), resizeBlock)
				task.defer(function() if not library.unloaded then resizeBlock() end end)
			end
			local outer = library:create("Frame", {
				Parent = owner.settings_wrapper,
				Name = "UiV9ExpandableSettings",
				LayoutOrder = #owner.settings_groups + 1,
				Size = dim2(1, 0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Visible = true,
			})
			local content = library:create("Frame", {
				Parent = outer, Name = "SettingsContent",
				Position = dim2(0, 7, 0, 0), Size = dim2(1, -7, 0, 0),
				BackgroundTransparency = 1, BorderSizePixel = 0,
			})
			content:SetAttribute("UiV9NextSettingsRow", 1)
			local rows = library:create("UIListLayout", {
				Parent = content, Padding = dim(0, 3),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			})
			local progress = library:create("NumberValue", {Value = 0})
			local group = setmetatable({holder = content}, library)
			local opened, initialized = false, false
			local height = 0
			local function render()
				if library.unloaded or not outer.Parent then return end
				local fraction = math.clamp(progress.Value, 0, 1)
				local gap = height > 0 and 3 or 0
				local visibleHeight = math.floor((height + gap) * fraction + 0.5)
				content.Position = dim2(0, 7, 0, visibleHeight - height)
				outer.Size = dim2(1, 0, 0, visibleHeight)
				if owner.settings_resize then owner.settings_resize() end
			end
			local function measure()
				height = rows.AbsoluteContentSize.Y
				content.Size = dim2(1, -7, 0, height)
				render()
			end
			local function show(value, instant)
				if library.unloaded or not outer.Parent then return end
				value = not not value
				if initialized and opened == value and not instant then return end
				initialized, opened = true, value
				if not value and not instant then library:close_current_popup() end
				measure()
				local target = value and 1 or 0
				if instant then
					local previous = library.motion_tweens[progress]
					if previous then previous:Cancel() end
					progress.Value = target
					render()
					return
				end
				local duration = (value and 0.36 or 0.52) * math.max(0.35, math.abs(target - progress.Value))
				library:motion(progress, {Value = target}, duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			end
			library:connection(progress:GetPropertyChangedSignal("Value"), render)
			library:connection(rows:GetPropertyChangedSignal("AbsoluteContentSize"), measure)
			build(group)
			table.insert(owner.settings_groups, show)
			show(owner.enabled and owner.settings_row.Visible, true)
			task.defer(function()
				if not library.unloaded and outer.Parent then measure() end
			end)
			return owner
		end

		function library:setting(kind, options, children)
			local supported = {toggle = true, slider = true, dropdown = true, textbox = true, label = true, keybind = true, colorpicker = true}
			assert(supported[kind], "unknown setting type")
			assert(type(options) == "table", "setting expects options")
			assert(children == nil or (kind == "toggle" and type(children) == "function"), "nested settings require a toggle")
			return self:settings(function(group)
				local control
				if kind == "keybind" or kind == "colorpicker" then
					local row = group:label({name = options.label or options.name or (kind == "keybind" and "Key Bind" or "Color")})
					control = row[kind](row, options)
				else
					control = group[kind](group, options)
				end
				if children then control:settings(children) end
			end)
		end

		function library:slider(options)

			local cfg = {
				name = options.name or nil,
				suffix = options.suffix or "",
				flag = options.flag or tostring(2^789),
				callback = options.callback or function() end,
				visible = options.visible or true,
				input_disabled = options.input or false,
				custom_color = options.custom or nil;

				min = options.min or options.minimum or 0,
				max = options.max or options.maximum or 100,
				intervals = options.interval or options.decimal or 1,
				default = options.default or 10,

				dragging = false,
				value = options.default or 10,
			}

				local slider_REAL = library:create("TextLabel", {
					Parent = self.holder,
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					Name = "slider",
					ZIndex = 1,
					Size = dim2(1, -8, 0, cfg.name and 38 or 22),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.None,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local TEXT_LABEL;
				if cfg.name then
					local left_components = library:create("Frame", {
						Parent = slider_REAL,
						Name = "left_components",
						BackgroundTransparency = 1,
						Position = dim2(0, 2, 0, -1),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(0, 0, 0, 14),
						BorderSizePixel = 0,
						BackgroundColor3 = rgb(255, 255, 255)
					})

					TEXT_LABEL = library:create("TextLabel", {
						Parent = left_components,
						FontFace = library.font,
						TextColor3 = themes.preset.text,
						BorderColor3 = rgb(0, 0, 0),
						Text = cfg.name,
						Name = "text",
						BackgroundTransparency = 1,
						Size = dim2(0, 0, 1, -1),
						BorderSizePixel = 0,
						AutomaticSize = Enum.AutomaticSize.X,
						TextSize = 13,
						BackgroundColor3 = rgb(255, 255, 255)
					}, "text")

					library:create("UIListLayout", {
						Parent = left_components,
						Padding = dim(0, 5),
						Name = "_",
						FillDirection = Enum.FillDirection.Horizontal
					})
				end

				local bottom_components = library:create("Frame", {
					Parent = slider_REAL,
					Name = "bottom_components",
					BackgroundTransparency = 1,
					Position = dim2(0, 0, 0, cfg.name and 15 or 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 0, 23),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local slider = library:create("TextButton", {
					Parent = bottom_components,
					Name = "slider",
					Position = dim2(0, 0, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 0, 8),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline,
					Text = "",
					AutoButtonColor = false,
				}) library:apply_theme(slider, "outline", "BackgroundColor3")

				if not cfg.input_disabled then
					library:hoverify(slider, slider)
				end

				local inline = library:create("Frame", {
					Parent = slider,
					Name = "inline",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					ZIndex = 1;
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					BackgroundColor3 = themes.preset.high_contrast,
					Parent = inline,
					Name = "background",
					Position = dim2(0, 0, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
				})

				local contrast = library:create("Frame", {
					Parent = background,
					Name = "contrast",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local slidertext = library:create("TextLabel", {
					Parent = bottom_components,
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "12.50/100.00",
					Name = "text",
					BackgroundTransparency = 1,
					AnchorPoint = vec2(0.5, 0),
					Position = dim2(0, 8, 0, 10),
					Size = dim2(0, 64, 0, 13),
					BorderSizePixel = 0,
					TextSize = 13,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = 5,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local fill = library:create("Frame", {
					Parent = contrast,
					Name = "fill",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = cfg.custom_color or themes.preset.accent
				}) if not cfg.custom_color then library:apply_theme(fill, "accent", "BackgroundColor3") end;

				local UIGradient = library:create("UIGradient", {
					Parent = fill,
					Name = "UiV9SliderGradient",
					Rotation = 0,
					Color = rgbseq{
						rgbkey(0, rgb(118, 118, 118)),
						rgbkey(0.5, rgb(194, 194, 194)),
						rgbkey(1, rgb(255, 255, 255))
					}
				})

				local UIGradient = library:create("UIGradient", {
					Parent = contrast,
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(41, 41, 55)),
						rgbkey(1, rgb(35, 35, 47))
					}
				}); library:apply_theme(UIGradient, "contrast", "Color")

				local UIGradient = library:create("UIGradient", {
					Parent = background,
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(255, 255, 255)),
						rgbkey(1, rgb(167, 167, 167))
					}
				})

			local displayedRatio, targetRatio, sliderMotion
            local function renderValue(ratio)
                local shown = clamp(library:round(cfg.min + (cfg.max - cfg.min) * ratio, cfg.intervals), cfg.min, cfg.max)
                local label = tostring(shown) .. cfg.suffix .. "/" .. tostring(cfg.max) .. cfg.suffix
                if slidertext.Text ~= label then slidertext.Text = label end
                local barWidth = max(1, slider.AbsoluteSize.X)
                local pad = math.max(18, math.floor(slidertext.TextBounds.X * 0.5) + 4)
                local x = clamp(math.floor(barWidth * ratio + 0.5), pad, max(pad, barWidth - pad))
                slidertext.Position = dim2(0, x, 0, 10)
            end
			local function moveFill(ratio)
				targetRatio = ratio
				if displayedRatio == nil then
					displayedRatio = ratio
					fill.Size = dim2(ratio, 0, 1, 0)
                    renderValue(ratio)
					return
				end
				if sliderMotion then return end
				sliderMotion = library:connection(run.RenderStepped, function(dt)
					if not fill.Parent then
						sliderMotion:Disconnect(); sliderMotion = nil
						return
					end
					local smoothing = 1 - math.exp(-17 * math.min(dt, 0.1))
					displayedRatio = displayedRatio + (targetRatio - displayedRatio) * smoothing
					if math.abs(targetRatio - displayedRatio) < 0.0005 then
						displayedRatio = targetRatio
						sliderMotion:Disconnect(); sliderMotion = nil
					end
					fill.Size = dim2(displayedRatio, 0, 1, 0)
                    renderValue(displayedRatio)
				end)
			end

			function cfg.set(value)
				if type(value) == "userdata" then
					return
				end

				cfg.value = math.clamp(library:round(value, cfg.intervals), cfg.min, cfg.max)

				local ratio = (cfg.value - cfg.min) / max(0.001, cfg.max - cfg.min)
				moveFill(ratio)
				flags[cfg.flag] = cfg.value

				cfg.callback(flags[cfg.flag])
			end

			function cfg.set_element_visible(bool)
				slider_REAL.Visible = bool

				if TEXT_LABEL then
					TEXT_LABEL.Visible = bool
				end
			end

			if not cfg.input_disabled then
				library:connection(uis.InputChanged, function(input)
					if cfg.dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
						local size_x = (input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X
						local value = ((cfg.max - cfg.min) * size_x) + cfg.min
						cfg.set(value)
					end
				end)

				library:connection(uis.InputEnded, function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						cfg.dragging = false
					end
				end)

				slider.MouseButton1Down:Connect(function()
					cfg.dragging = true
					local mx = library:cursor_for(slider, uis:GetMouseLocation()).X
					local ratio = clamp((mx - slider.AbsolutePosition.X) / max(1, slider.AbsoluteSize.X), 0, 1)
					cfg.set(cfg.min + (cfg.max - cfg.min) * ratio)
				end)
			end

			if cfg.tooltip then
				library:tool_tip({name = cfg.tooltip, path = slider_REAL})
			end

			cfg.set(cfg.default)
			cfg.set_element_visible(cfg.visible)

			config_flags[cfg.flag] = cfg.set

			library.config_flags[cfg.flag] = cfg.set
			library.visible_flags[cfg.flag] = cfg.set_element_visible

			return setmetatable(cfg, library)
		end

		function library:toggle(options)
			local cfg = {
				settings_parent = self.holder,
				settings_groups = {},
				enabled = options.enabled or nil,
				name = options.name or "Toggle",
				flag = options.flag or tostring(random(1,9999999)),
				callback = options.callback or function() end,
				default = options.default or false,
				colorpicker = options.color or nil,
				visible = options.visible or true,
				tooltip = options.tooltip or nil,
			}

				local toggle_holder = library:create("TextButton", {
					Parent = self.holder,
					FontFace = library.font,
					TextColor3 = rgb(151, 151, 151),
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					Name = "toggle",
					ZIndex = 1,
					Size = dim2(1, -8, 0, 16),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.None,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				cfg.settings_row = toggle_holder

				local right_components = library:create("Frame", {
					Parent = toggle_holder,
					Name = "right_components",
					Position = dim2(1, -1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(0, 0, 0, 14),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})
				cfg["right_holder"] = right_components

				local list = library:create("UIListLayout", {
					Parent = right_components,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					Padding = dim(0, 4),
					Name = "list",
					SortOrder = Enum.SortOrder.LayoutOrder
				})

				library:create("UIPadding", {
					Parent = toggle_holder
				})

				local left_components = library:create("Frame", {
					Parent = toggle_holder,
					Name = "left_components",
					BackgroundTransparency = 1,
					Position = dim2(0, 0, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(0, 0, 0, 14),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local text = library:create("TextLabel", {
					Parent = left_components,
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = cfg.name,
					LayoutOrder = 1,
					Name = "text",
					BackgroundTransparency = 1,
					Size = dim2(0, 0, 1, 0),
					TextYAlignment = Enum.TextYAlignment.Center,
					BorderSizePixel = 0,
					AutomaticSize = Enum.AutomaticSize.X,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library:create("UIStroke", {
					Parent = text,
					LineJoinMode = Enum.LineJoinMode.Miter
				})

				library:create("UIListLayout", {
					Parent = left_components,
					Padding = dim(0, 5),
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Name = "_",
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal
				})

				local toggle = library:create("TextButton", {
					Parent = left_components,
					Name = "!toggle",
					LayoutOrder = 0,
					Text = "",
					AutoButtonColor = false,
					Size = dim2(0, 13, 0, 13),
					BorderSizePixel = 0,
					ZIndex = 1,
					BackgroundColor3 = themes.preset.inline,
				}) library:apply_theme(toggle, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					Parent = toggle,
					Name = "background",
					Position = dim2(0, 1, 0, 1),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					ZIndex = 2,
					BackgroundColor3 = themes.preset.low_contrast,
				}) library:apply_theme(background, "low_contrast", "BackgroundColor3")

				local accent = library:create("Frame", {
					Parent = background,
					Name = "fill",
					BackgroundTransparency = 1,
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					ZIndex = 3,
					BackgroundColor3 = themes.preset.accent,
				}) library:apply_theme(accent, "accent", "BackgroundColor3")

				library:create("UIGradient", {
					Parent = accent,
					Name = "UiV9ToggleGradient",
					Rotation = 0,
					Color = rgbseq{
						rgbkey(0, rgb(118,118,118)),
						rgbkey(0.5, rgb(194,194,194)),
						rgbkey(1, rgb(255,255,255))
					},
				})

			library:hoverify(toggle_holder, toggle, function(point, contains)
				for _, accessory in ipairs(right_components:GetChildren()) do
					if accessory:IsA("GuiButton") and accessory.Visible and contains(accessory) then
						return false
					end
				end
				return contains(toggle) or contains(text)
			end)

			function cfg.set(bool)
				bool = not not bool
				cfg.enabled = bool
				library:motion(accent, {BackgroundTransparency = bool and 0 or 1}, 0.29, Enum.EasingStyle.Sine)
				library:motion(text, {TextColor3 = bool and rgb(255, 255, 255) or themes.preset.text}, 0.29, Enum.EasingStyle.Sine)
                flags[cfg.flag] = bool
                for _, showSettings in ipairs(cfg.settings_groups) do
                    showSettings(bool)
                end
                cfg.callback(bool)
            end

            function cfg.set_element_visible(bool)
                toggle_holder.Visible = bool
                if cfg.settings_wrapper then cfg.settings_wrapper.Visible = bool end
                for _, showSettings in ipairs(cfg.settings_groups) do
                    showSettings(bool and cfg.enabled, true)
                end
			end

			library:connection(toggle_holder.MouseButton1Click, function()
				cfg.enabled = not cfg.enabled

				cfg.set(cfg.enabled)
			end)

			library:connection(toggle.MouseButton1Click, function()
				cfg.enabled = not cfg.enabled

				cfg.set(cfg.enabled)
			end)

			if cfg.tooltip then
				library:tool_tip({name = cfg.tooltip, path = toggle_holder})
			end

			cfg.set(cfg.default)

			cfg.set_element_visible(cfg.visible)

			library.config_flags[cfg.flag] = cfg.set
            library.visible_flags[cfg.flag] = cfg.set_element_visible
            return setmetatable(cfg, library)
        end

        function library:colorpicker(options)
			local parent = self.right_holder

			local cfg = {
				name = options.name or "Color",
				flag = options.flag or tostring(2^789),
				color = options.color or color(1, 1, 1),
				alpha = 1,
				callback = options.callback or function() end,
				right_holder = self.right_holder,
			}

			local dragging_sat = false
			local dragging_hue = false

			local h, s, v = cfg.color:ToHSV()
			local a = 1

				local colorpicker_button = library:create("TextButton", {
					Parent = parent,
					Name = "outline",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(0, 18, 0, 11),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline,
					BackgroundTransparency = 1,
					Text = "",
					AutoButtonColor = false,
				}) library:apply_theme(colorpicker_button, "outline", "BackgroundColor3")

				local inline = library:create("Frame", {
					Parent = colorpicker_button,
					Name = "inline",
					ZIndex = 2;
					Position = dim2(0, 0, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(inline, "inline", "BackgroundColor3")

				local handler = library:create("Frame", {
					Parent = inline,
					Name = "handler",
					ZIndex = 2;
					Position = dim2(0, 0, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(250, 165, 27)
				})

				colorpicker_button:SetAttribute("UiV9ColorSwatch", true)
				library:hoverify(colorpicker_button, colorpicker_button)

				local UIGradient = library:create("UIGradient", {
					Parent = handler,
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(255, 255, 255)),
						rgbkey(1, rgb(167, 167, 167))
					}
				})

				local colorpicker_holder = library:create("CanvasGroup", {
					BackgroundTransparency = 1,
					Parent = sgui,
					Name = "colorpicker",
					Position = dim2(0, colorpicker_button.AbsolutePosition.X + 1, 0, colorpicker_button.AbsolutePosition.Y + 17),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(0, 198, 0, 175),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline,
					Visible = false,
					GroupTransparency = 1,
					ZIndex = 50,
					Active = true
				}) library:apply_theme(colorpicker_holder, "outline", "BackgroundColor3")

				cfg.popup_holder = colorpicker_holder
				cfg.popup_trigger = colorpicker_button
				library.popup_layers[colorpicker_holder] = true
				library:make_resizable(colorpicker_holder)

				local window_inline = library:create("Frame", {
					Parent = colorpicker_holder,
					Name = "window_inline",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					BackgroundColor3 = themes.preset.outline
				})

				local window_holder = library:create("Frame", {
					Parent = window_inline,
					Name = "window_holder",
					Position = dim2(0, 0, 0, 0),
					BorderColor3 = themes.preset.outline,
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = window_holder,
					Rotation = 90,
					Name = "_",
					Color = rgbseq{
					rgbkey(0, rgb(41, 41, 55)),
					rgbkey(1, rgb(35, 35, 47))
				}
				}) library:apply_theme(UIGradient, "contrast", "Color")

				local text = library:create("TextLabel", {
					Parent = window_holder,
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = cfg.name,
					Name = "text",
					BackgroundTransparency = 1,
					Position = dim2(0, 2, 0, 4),
					BorderSizePixel = 0,
					AutomaticSize = Enum.AutomaticSize.XY,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library:create("UIStroke", {
					Parent = text,
					LineJoinMode = Enum.LineJoinMode.Miter
				})

				library:create("UIPadding", {
					Parent = window_holder,
					Name = "_",
					PaddingBottom = dim(0, 4),
					PaddingRight = dim(0, 4),
					PaddingLeft = dim(0, 4)
				})

				local main_holder = library:create("Frame", {
					Parent = window_holder,
					Name = "main_holder",
					Position = dim2(0, 0, 0, 20),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, -25),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(main_holder, "inline", "BackgroundColor3")

				local dragHandle = library:create("TextButton", {
					Parent = window_holder,
					Name = "UiV9DragHandle",
					Position = dim2(0, 0, 0, 0),
					Size = dim2(1, 0, 0, 19),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = 6,
					AutoButtonColor = false,
				})
				local resetPickerDrag = library:drag_popup(colorpicker_holder, dragHandle)

				local main_holder_inline = library:create("Frame", {
					Parent = main_holder,
					Name = "main_holder_inline",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				}) library:apply_theme(main_holder_inline, "outline", "BackgroundColor3")

				local main_holder_background = library:create("Frame", {
					Parent = main_holder_inline,
					Name = "main_holder_background",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = main_holder_background,
					Rotation = 90,
					Name = "_",
					Color = rgbseq{
						rgbkey(0, rgb(41, 41, 55)),
						rgbkey(1, rgb(35, 35, 47))
					}
				}) library:apply_theme(UIGradient, "contrast", "Color")

				library:create("UIPadding", {
					Parent = main_holder_background,
					PaddingTop = dim(0, 4),
					Name = "_",
					PaddingBottom = dim(0, 4),
					PaddingRight = dim(0, 4),
					PaddingLeft = dim(0, 4)
				})

				local hue = library:create("TextButton", {
					Parent = main_holder_background,
					AnchorPoint = vec2(1, 0),
					Name = "hue",
					Position = dim2(1, -1, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(0, 14, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline,
					Text = "",
					AutoButtonColor = false
				})

				local outline = library:create("Frame", {
					Parent = hue,
					Name = "outline",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				})

				local Frame = library:create("Frame", {
					Parent = outline,
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = Frame,
					Rotation = 270,
					Color = rgbseq{
						rgbkey(0, rgb(255, 0, 0)),
						rgbkey(0.17000000178813934, rgb(255, 255, 0)),
						rgbkey(0.33000001311302185, rgb(0, 255, 0)),
						rgbkey(0.5, rgb(0, 255, 255)),
						rgbkey(0.6700000166893005, rgb(0, 0, 255)),
						rgbkey(0.8299999833106995, rgb(255, 0, 255)),
						rgbkey(1, rgb(255, 0, 0))
					}
				})

				local hue_picker = library:create("Frame", {
					Parent = Frame,
					Name = "hue_picker",
					BorderMode = Enum.BorderMode.Inset,
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 0, 4),
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local satval_picker = library:create("Frame", {
					Parent = main_holder_background,
					Name = "satval_picker",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -20, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(satval_picker, "inline", "BackgroundColor3")

				local outline = library:create("Frame", {
					Parent = satval_picker,
					Name = "outline",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				}) library:apply_theme(outline, "outline", "BackgroundColor3")

				local colorpicker = library:create("Frame", {
					Parent = outline,
					Name = "colorpicker",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(0, 221, 255)
				})

				local sat = library:create("TextButton", {
					Parent = colorpicker,
					Name = "sat",
					Size = dim2(1, 0, 1, 0),
					BorderColor3 = rgb(0, 0, 0),
					ZIndex = 2,
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255),
					Text = "",
					AutoButtonColor = false,
				})

				local UIGradient = library:create("UIGradient", {
					Parent = sat,
					Rotation = 270,
					Transparency = numseq{
						numkey(0, 0),
						numkey(1, 1)
					},
					Color = rgbseq{
						rgbkey(0, rgb(0, 0, 0)),
						rgbkey(1, rgb(0, 0, 0))
					}
				})

				local val = library:create("TextButton", {
					Parent = colorpicker,
					Name = "val",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255),
					Text = "",
					AutoButtonColor = false,
				})

				local UIGradient = library:create("UIGradient", {
					Parent = val,
					Transparency = numseq{
						numkey(0, 0),
						numkey(1, 1)
					}
				})

				local satval_picker_REAL = library:create("Frame", {
					Parent = colorpicker,
					Name = "satval_picker_REAL",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(0, 2, 0, 2),
					BorderSizePixel = 1,
					BackgroundColor3 = rgb(255, 255, 255),
					ZIndex = 3,
				})

			local function placePickerUnderSwatch()
				if not colorpicker_holder.Parent then return end
				local viewport = sgui.AbsoluteSize
				local actualW = max(198, colorpicker_holder.AbsoluteSize.X)
				local actualH = max(175, colorpicker_holder.AbsoluteSize.Y)
				local swatchPos, swatchSize = colorpicker_button.AbsolutePosition - sgui.AbsolutePosition, colorpicker_button.AbsoluteSize
				local targetX = clamp(swatchPos.X, 0, max(0, viewport.X - actualW))
				local targetY = swatchPos.Y + swatchSize.Y + 5

				if targetY + actualH > viewport.Y then
					targetY = swatchPos.Y - actualH - 5
				end
				colorpicker_holder.Position = dim_offset(targetX, clamp(targetY, 0, max(0, viewport.Y - actualH)))
			end

			colorpicker_button:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
				if cfg.open and not colorpicker_holder:GetAttribute("UiV9WasDragged") then
					placePickerUnderSwatch()
				end
			end)

			function cfg.set_visible(bool)
				bool = not not bool
				resetPickerDrag()
				if bool then
					if library.current_element_open and library.current_element_open ~= cfg then
						library:close_current_popup()
					end
					library.current_element_open = cfg
					colorpicker_holder:SetAttribute("UiV9WasDragged", false)
					placePickerUnderSwatch()
				elseif library.current_element_open == cfg then
					library.current_element_open = nil
				end
				cfg.open = bool
				if not bool then dragging_sat = false; dragging_hue = false end
				library:animate_visibility(colorpicker_holder, bool, bool and 0.38 or 0.30)
			end

			colorpicker_button.MouseButton1Click:Connect(function()
				cfg.open = not cfg.open

				cfg.set_visible(cfg.open)
			end)

			function cfg.set(color, alpha)
				if color then
					h, s, v = color:ToHSV()
				end

				local hsv_position = Color3.fromHSV(h, s, v)
				local Color = Color3.fromHSV(h, s, v)

				local value = 1 - h
				local offset = -4 * value
				library:motion(hue_picker, {Position = dim2(0, 0, value, offset)}, 0.12)

				handler.BackgroundColor3 = Color

				colorpicker.BackgroundColor3 = Color3.fromHSV(h, 1, 1)

				cfg.color = Color
				cfg.alpha = 1

				local s_offset = (s < 1) and 0 or -3
				local v_offset = (1 - v < 1) and 0 or -3
				library:motion(satval_picker_REAL, {Position = dim2(s, s_offset, 1 - v, v_offset)}, 0.12)

				flags[cfg.flag] = {}
				flags[cfg.flag]["Color"] = Color
				flags[cfg.flag]["Transparency"] = 1

				cfg.callback(Color, 1)
			end

			function cfg.update_color()
				local mouse = library:cursor_for(colorpicker_holder, uis:GetMouseLocation())

				if dragging_sat then
					s = math.clamp((vec2(mouse.X, mouse.Y) - val.AbsolutePosition).X / val.AbsoluteSize.X, 0, 1)
					v = 1 - math.clamp((vec2(mouse.X, mouse.Y) - sat.AbsolutePosition).Y / sat.AbsoluteSize.Y, 0, 1)
				elseif dragging_hue then
					local hueTrack = hue_picker.Parent
					h = 1 - math.clamp((mouse.Y - hueTrack.AbsolutePosition.Y) / math.max(1, hueTrack.AbsoluteSize.Y), 0, 1)
				end

				cfg.set(nil, nil)
			end

			hue.MouseButton1Down:Connect(function()
				dragging_hue = true
				cfg.update_color()
			end)

			sat.MouseButton1Down:Connect(function()
				dragging_sat = true
				cfg.update_color()
			end)
			val.MouseButton1Down:Connect(function()
				dragging_sat = true
				cfg.update_color()
			end)

			library:connection(uis.InputEnded, function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					dragging_sat = false
					dragging_hue = false
				end
			end)

			library:connection(uis.InputChanged, function(input)
				if cfg.open and (dragging_sat or dragging_hue) and input.UserInputType == Enum.UserInputType.MouseMovement then
					cfg.update_color()

				end
			end)

			cfg.set(cfg.color, cfg.alpha)

			library.config_flags[cfg.flag] = cfg.set

			return setmetatable(cfg, library)
		end

		function library:keybind(options)
			local parent = self.right_holder

			local cfg = {
				flag = options.flag or "SET ME A FLAG NOWWW!!!!",
				callback = options.callback or function() end,
				open = false,
				binding = nil,
				name = options.name or nil,
				ignore_key = options.ignore or false,

				key = options.key or nil,
				mode = options.mode or "toggle",
				active = options.default or false,
				show_in_list = options.show_in_list ~= false,

				hold_instances = {},
			}

            flags[cfg.flag] = {}

            local listName = options.name or self.name or options.flag or "Bind"
			local KEYBIND_ELEMENT;
			do
				KEYBIND_ELEMENT = library:create("TextLabel", {
					Parent = library.keybind_list,
					Name = "",
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "[ none ] " .. listName .. " ( Toggle )",
					Size = dim2(1, 0, 0, 17),
					Visible = cfg.show_in_list,
					Position = dim2(0, 5, 0, -1),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					AutomaticSize = Enum.AutomaticSize.None,
					TextSize = 13,
					BackgroundColor3 = themes.preset.text
				}, "text")
			end

			local modeNames = {hold = "Hold", toggle = "Toggle", always = "Always on"}
			local function refreshListRow()
				if not KEYBIND_ELEMENT or not KEYBIND_ELEMENT.Parent then return end
				local bind = cfg.key
				local caption = (bind == nil or bind == "none") and "none" or (keys[bind] or tostring(bind):gsub("Enum%.", ""):gsub("KeyCode%.", ""):gsub("UserInputType%.", ""))
				KEYBIND_ELEMENT.Text = "[ " .. caption .. " ] " .. listName .. " ( " .. (modeNames[cfg.mode] or "Toggle") .. " )"
                KEYBIND_ELEMENT.Visible = cfg.show_in_list
                library:motion(KEYBIND_ELEMENT, {TextColor3 = cfg.active and rgb(255,255,255) or rgb(126,126,126)}, 0.24, Enum.EasingStyle.Sine)
            end
            refreshListRow()

			local element_outline = library:create("TextButton", {
				Parent = parent,
				Name = "bind",
				FontFace = library.font,
				TextColor3 = themes.preset.text,
				Text = "[ none ]",
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Size = dim2(0, 0, 0, 14),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				ZIndex = 3,
			})
			local key_text = element_outline
			local textStroke = key_text:FindFirstChildOfClass("UIStroke")
			if textStroke then textStroke.Transparency = 1 end
			library:create("UIPadding", {
				Parent = element_outline,
				PaddingLeft = dim(0, 2),
				PaddingRight = dim(0, 2),
			})
			local function bind_caption(value)
				return "[ " .. tostring(value or "none") .. " ]"
			end

            local captionTween, captionRevision, desiredCaption = nil, 0, key_text.Text
            local function changeBindCaption(value)
                if desiredCaption == value then return end
                desiredCaption = value
                captionRevision += 1
                local revision = captionRevision
                if captionTween then captionTween:Cancel() end
                local fade = tween_service:Create(key_text, TweenInfo.new(0.11, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextTransparency = 1})
                captionTween = fade
                fade.Completed:Once(function(state)
                    if state ~= Enum.PlaybackState.Completed or library.unloaded or revision ~= captionRevision or not key_text.Parent then return end
                    key_text.Text = value
                    captionTween = tween_service:Create(key_text, TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {TextTransparency = 0})
                    captionTween:Play()
                end)
                fade:Play()
            end
			local bindHovered = false
			local function refreshBindHover()
				if not element_outline.Parent then return end
				local point = library:cursor_for(element_outline, uis:GetMouseLocation())
				local pos, size = element_outline.AbsolutePosition, element_outline.AbsoluteSize
				local hovered = point.X >= pos.X and point.X < pos.X + size.X
					and point.Y >= pos.Y and point.Y < pos.Y + size.Y
					and not library:popup_blocks_hover(element_outline)
				local ancestor = element_outline
				while hovered and ancestor do
					if ancestor:IsA("GuiObject") and not ancestor.Visible then hovered = false end
					if ancestor:IsA("ScreenGui") and not ancestor.Enabled then hovered = false end
					ancestor = ancestor.Parent
				end
				if hovered == bindHovered then return end
				bindHovered = hovered
				library:motion(key_text, {TextColor3 = hovered and rgb(255,255,255) or themes.preset.text}, 0.18, Enum.EasingStyle.Sine)
			end
			library.hover_refreshers[element_outline] = refreshBindHover
			library:connection(element_outline.MouseEnter, refreshBindHover)
			library:connection(element_outline.MouseLeave, refreshBindHover)

			local modeWidth, modeHeight, modeRowHeight = 88, 59, 17
			local keybind_selector = library:create("Frame", {
				Parent = sgui,
				Name = "UiV9BindMode",
				Size = dim_offset(modeWidth, modeHeight),
				BackgroundColor3 = themes.preset.high_contrast,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
				Active = true,
				ZIndex = 65,
			})
			library:apply_theme(keybind_selector, "high_contrast", "BackgroundColor3")
			local modeBorder = library:create("UIStroke", {
				Parent = keybind_selector, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Thickness = 1, Color = themes.preset.inline, Transparency = 1,
			})
			local modeRows = {}
			local modeRevision = 0
			local function paintModeRow(row, hovered, shown, animate)
				local selected = cfg.mode == row.mode
				local color = themes.preset.low_contrast:Lerp(themes.preset.accent, hovered and 0.16 or 0.10)
				row.hovered = hovered
				local props = {
					BackgroundColor3 = color,
					BackgroundTransparency = shown and (hovered and 0.04 or selected and 0.12 or 1) or 1,
				}
				local labelProps = {
					TextColor3 = selected and themes.preset.text:Lerp(themes.preset.accent, 0.65) or hovered and themes.preset.text or themes.preset.text:Lerp(themes.preset.high_contrast, 0.35),
					TextTransparency = shown and 0 or 1,
				}
				local function apply(obj, goal)
					if animate then
						library:motion(obj, goal, shown and 0.20 or 0.16, Enum.EasingStyle.Sine)
					else
						local previous = library.motion_tweens[obj]
						if previous then previous:Cancel() end
						for property, value in pairs(goal) do obj[property] = value end
					end
				end
				apply(row.button, props)
				apply(row.label, labelProps)
			end
			local function makeModeRow(caption, mode, index)
				local button = library:create("TextButton", {
					Parent = keybind_selector,
					Name = caption,
					Text = "",
					BackgroundColor3 = themes.preset.low_contrast,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Position = dim_offset(3, 3 + (index - 1) * 18),
					Size = dim2(1, -6, 0, modeRowHeight),
					ZIndex = 66,
				})
				local label = library:create("TextLabel", {
					Parent = button, Text = caption, FontFace = library.font,
					TextSize = 12, TextScaled = false,
					TextColor3 = themes.preset.text, TextTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					BackgroundTransparency = 1, BorderSizePixel = 0,
					Position = dim_offset(6, 0), Size = dim2(1, -12, 1, 0),
					ZIndex = 67,
				})
				library:create("UIGradient", {
					Parent = button, Rotation = 0,
					Color = rgbseq(rgb(255,255,255), rgb(175,175,175)),
				})
				local row = {button = button, label = label, mode = mode, hovered = false}
				modeRows[mode] = row
				library:connection(button.MouseEnter, function()
					if cfg.open then paintModeRow(row, true, true, true) end
				end)
				library:connection(button.MouseLeave, function()
					if cfg.open then paintModeRow(row, false, true, true) end
				end)
				return button
			end
			local hold_button = makeModeRow("Hold", "hold", 1)
			local toggle_button = makeModeRow("Toggle", "toggle", 2)
			local always_button = makeModeRow("Always on", "always", 3)

			table.insert(library.tab_theme_refreshers, function()
				if not keybind_selector.Parent then return end
				modeBorder.Color = themes.preset.low_contrast:Lerp(themes.preset.accent, 0.18)
				for _, row in pairs(modeRows) do
					paintModeRow(row, cfg.open and row.hovered or false, cfg.open, false)
				end
			end)

			cfg.popup_holder = keybind_selector
			cfg.popup_trigger = element_outline
			library.popup_layers[keybind_selector] = true
			function cfg.set_visible(bool)
				bool = not not bool
				modeRevision += 1
				local revision = modeRevision
				if bool then
					if library.current_element_open and library.current_element_open ~= cfg then
						library:close_current_popup()
					end
					local origin = sgui.AbsolutePosition
					local pos, size = element_outline.AbsolutePosition, element_outline.AbsoluteSize
					local viewport = sgui.AbsoluteSize
					local x = clamp(pos.X + size.X - origin.X - modeWidth, 0, max(0, viewport.X - modeWidth))
					local y = pos.Y - origin.Y + size.Y + 3
					if y + modeHeight > viewport.Y then y = pos.Y - origin.Y - modeHeight - 3 end
					keybind_selector.Position = dim_offset(math.round(x), math.round(clamp(y, 0, max(0, viewport.Y - modeHeight))))
					if not keybind_selector.Visible then
						keybind_selector.BackgroundTransparency = 1
						for _, row in pairs(modeRows) do paintModeRow(row, false, false, false) end
					end
					library.current_element_open = cfg
					keybind_selector.Visible = true
				elseif library.current_element_open == cfg then
					library.current_element_open = nil
				end
				cfg.open = bool
				for _, row in pairs(modeRows) do paintModeRow(row, false, bool, true) end
				modeBorder.Color = themes.preset.low_contrast:Lerp(themes.preset.accent, 0.18)
				library:motion(modeBorder, {Transparency = bool and 0.15 or 1}, bool and 0.20 or 0.16, Enum.EasingStyle.Sine)
				local animation = library:motion(keybind_selector, {BackgroundTransparency = bool and 0 or 1}, bool and 0.20 or 0.16, Enum.EasingStyle.Sine)
				if not bool then
					animation.Completed:Once(function(state)
						if state == Enum.PlaybackState.Completed and not library.unloaded and keybind_selector.Parent
							and revision == modeRevision and not cfg.open then
							keybind_selector.Visible = false
						end
					end)
				end
			end

				function cfg.set_mode(mode)
					cfg.mode = mode

					if mode == "always" then
						cfg.set(true)
					elseif mode == "hold" then
						cfg.set(false)
					end

					flags[cfg.flag]["mode"] = mode
					refreshListRow()
				end

				function cfg.set(input)
					if type(input) == "boolean" then
						local __cached = input

						if cfg.mode == "always" then
							__cached = true
						end

						cfg.active = __cached
						flags[cfg.flag]["active"] = __cached
						cfg.callback(__cached)
					elseif tostring(input):find("Enum") then
						input = input.Name == "Escape" and "none" or input

						cfg.key = input or "none"

						local _text = keys[cfg.key] or tostring(cfg.key):gsub("Enum.", "")
						local _text2 = (tostring(_text):gsub("KeyCode.", ""):gsub("UserInputType.", "")) or "none"
						cfg.key_name = _text2

						flags[cfg.flag]["mode"] = cfg.mode
						flags[cfg.flag]["key"] = cfg.key

						changeBindCaption(bind_caption(_text2))

						cfg.callback(cfg.active or false)
					elseif find({"toggle", "hold", "always"}, input) then
						cfg.set_mode(input)

						if input == "always" then
							cfg.active = true
						end

						cfg.callback(cfg.active or false)
					elseif type(input) == "table" then
						input.key = type(input.key) == "string" and input.key ~= "none" and library:convert_enum(input.key) or input.key

						input.key = input.key == Enum.KeyCode.Escape and "none" or input.key
						cfg.key = input.key or "none"

						cfg.mode = input.mode or "toggle"

						if input.active then
							cfg.active = input.active
						end

						local text = tostring(cfg.key) ~= "Enums" and (keys[cfg.key] or tostring(cfg.key):gsub("Enum.", "")) or nil
						local __text = text and (tostring(text):gsub("KeyCode.", ""):gsub("UserInputType.", ""))

						changeBindCaption(bind_caption(__text))
						cfg.key_name = __text
					end

					flags[cfg.flag] = {
						mode = cfg.mode,
						key = cfg.key,
						active = cfg.active
					}

					refreshListRow()
				end

				hold_button.MouseButton1Click:Connect(function()
					cfg.set_mode("hold")
					cfg.set_visible(false)
					cfg.open = false
				end)

				toggle_button.MouseButton1Click:Connect(function()
					cfg.set_mode("toggle")
					cfg.set_visible(false)
					cfg.open = false
				end)

				always_button.MouseButton1Click:Connect(function()
					cfg.set_mode("always")
					cfg.set_visible(false)
					cfg.open = false
				end)

				library:connection(element_outline.MouseButton2Click, function()
					cfg.set_visible(not cfg.open)
				end)

				element_outline.MouseButton1Down:Connect(function()
					task.wait()
                    if library.unloaded then return end
					changeBindCaption("[ . . . ]")

					if cfg.binding then return end

					cfg.binding = library:connection(uis.InputBegan, function(input, game_event)
						local selected_key = input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode or input.UserInputType

						cfg.set(selected_key)

						cfg.binding:Disconnect()
						cfg.binding = nil
					end)
				end)

				library:connection(uis.InputBegan, function(input, game_event)
					local selected_key = input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode or input.UserInputType

					if not game_event then
						if selected_key == cfg.key then
							if cfg.mode == "toggle" then
								cfg.active = not cfg.active
								cfg.set(cfg.active)
							elseif cfg.mode == "hold" then
								cfg.set(true)
							end
						end
					end
				end)

				library:connection(uis.InputEnded, function(input, game_event)
					if game_event then
						return
					end

					local selected_key = input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode or input.UserInputType

					if selected_key == cfg.key then
						if cfg.mode == "hold" then
							cfg.set(false)
						end
					end
				end)

				cfg.set({mode = cfg.mode, active = cfg.active, key = cfg.key})

				library.config_flags[cfg.flag] = cfg.set

			library.config_flags[cfg.flag] = cfg.set

			return setmetatable(cfg, library)
		end

		function library:dropdown(options)
			local parent = self.holder

			local cfg = {
				name = options.name or nil,
				flag = options.flag or tostring(random(1,9999999)),

				items = options.items or {"1", "2", "3"},
				callback = options.callback or function() end,
				multi = options.multi or false,
				visible = options.visible or true,

				open = false,
				option_instances = {},
				multi_items = {},
				scrolling = options.scrolling or false,
				ignore = options.ignore or nil,
			}

			cfg.default = options.default or (cfg.multi and {cfg.items[1]}) or cfg.items[1] or nil

				local dropdown_REAL = library:create("TextLabel", {
					Parent = parent,
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					Name = "dropdown",
					ZIndex = 2,
					Size = dim2(1, -8, 0, cfg.name and 32 or 18),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.None,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local main_text
				if cfg.name then
					local left_components = library:create("Frame", {
						Parent = dropdown_REAL,
						Name = "left_components",
						BackgroundTransparency = 1,
						Position = dim2(0, 2, 0, -1),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(0, 0, 0, 14),
						BorderSizePixel = 0,
						BackgroundColor3 = rgb(255, 255, 255)
					})

					main_text = library:create("TextLabel", {
						Parent = left_components,
						FontFace = library.font,
						TextColor3 = themes.preset.text,
						BorderColor3 = rgb(0, 0, 0),
						Text = cfg.name,
						Name = "text",
						BackgroundTransparency = 1,
						Size = dim2(0, 0, 1, -1),
						BorderSizePixel = 0,
						AutomaticSize = Enum.AutomaticSize.X,
						TextSize = 13,
						BackgroundColor3 = rgb(255, 255, 255)
					})

					library:create("UIStroke", {
						Parent = main_text,
						LineJoinMode = Enum.LineJoinMode.Miter
					})

					library:create("UIListLayout", {
						Parent = left_components,
						Padding = dim(0, 5),
						Name = "_",
						FillDirection = Enum.FillDirection.Horizontal
					})

					local right_components = library:create("Frame", {
						Parent = dropdown_REAL,
						Name = "right_components",
						Position = dim2(1, -1, 0, 1),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(0, 0, 0, 12),
						BorderSizePixel = 0,
						BackgroundColor3 = rgb(255, 255, 255)
					})
					cfg["right_holder"] = right_components

					local list = library:create("UIListLayout", {
						Parent = right_components,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						Padding = dim(0, 4),
						Name = "list",
						SortOrder = Enum.SortOrder.LayoutOrder
					})
				end

				local bottom_components = library:create("Frame", {
					Parent = dropdown_REAL,
					Name = "bottom_components",
					Position = dim2(0, 0, 0, cfg.name and 14 or 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 0, 18),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local dropdown = library:create("TextButton", {
					Parent = bottom_components,
					Name = "dropdown",
					Position = dim2(0, 0, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline,
					Text = "",
					AutoButtonColor = false,
				}) library:apply_theme(dropdown, "outline", "BackgroundColor3")

				library:hoverify(dropdown, dropdown)

				local inline = library:create("Frame", {
					Parent = dropdown,
					Name = "inline",
					ZIndex = 2;
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					Parent = inline,
					Name = "background",
					Position = dim2(0, 0, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					ZIndex = 2;
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.accent
				}) library:apply_theme(background, "accent", "BackgroundColor3")

				local contrast = library:create("Frame", {
					Parent = background,
					Name = "contrast",
					ZIndex = 2;
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local plus = library:create("TextLabel", {
					Parent = contrast,
					TextWrapped = false,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					ZIndex = 4;
					Text = "-",
					Name = "plus",
					Size = dim2(0, 16, 1, 0),
					Position = dim2(1, -19, 0, 0),
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextSize = 13,
					FontFace = library.font,
					TextTruncate = Enum.TextTruncate.None,
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library:create("UIStroke", {
					Parent = plus,
					LineJoinMode = Enum.LineJoinMode.Miter
				})

				local text = library:create("TextLabel", {
					Parent = contrast,
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					ZIndex = 3;
					BorderColor3 = rgb(0, 0, 0),
					Text = "aa",
					Name = "text",
					Size = dim2(1, -24, 1, 0),
					Position = dim2(0, 4, 0, -1),
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					BorderSizePixel = 0,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library:create("UIStroke", {
					Parent = text,
					LineJoinMode = Enum.LineJoinMode.Miter
				})

				local UIGradient = library:create("UIGradient", {
					Parent = contrast,
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(41, 41, 55)),
						rgbkey(1, rgb(35, 35, 47))
					}
				}) library:apply_theme(UIGradient, "contrast", "Color")

				local UIGradient = library:create("UIGradient", {
					Parent = background,
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(255, 255, 255)),
						rgbkey(1, rgb(167, 167, 167))
					}
				}) library:apply_theme(UIGradient, "contrast", "Color")

				library:create("UIListLayout", {
					Parent = bottom_components,
					Padding = dim(0, 10),
					Name = "_",
					SortOrder = Enum.SortOrder.LayoutOrder
				})

				local dropdown_holder = library:create("Frame", {
					Parent = sgui,
					BorderColor3 = rgb(0, 0, 0),
					Name = "dropdown_holder",
					AnchorPoint = vec2(0, 0),
					ZIndex = 40,
					Active = true,
					BackgroundTransparency = 0,
					Position = dim2(0, dropdown.AbsolutePosition.X + 1, 0, dropdown.AbsolutePosition.Y + 22),
					Size = dim2(0, dropdown.AbsoluteSize.X, 0, 0),
					BorderSizePixel = 0,
					ClipsDescendants = true,
					AutomaticSize = Enum.AutomaticSize.None,
					BackgroundColor3 = themes.preset.outline,
					Visible = false
				})

				local inline = library:create("Frame", {
					Parent = dropdown_holder,
					Size = dim2(1, -2, 0, 0),
					Name = "inline",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					ZIndex = 2,
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("ScrollingFrame", {
					Parent = inline,
					BorderColor3 = rgb(0, 0, 0),
					Name = "background",
					BackgroundTransparency = 1,
					MidImage = "rbxassetid://103468666327206",
					TopImage = "rbxassetid://103468666327206",
					BottomImage = "rbxassetid://103468666327206",
					Position = dim2(0, 1, 0, 1),
					Size = dim2(1, -2, 1, -2),
					ZIndex = 2,
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.accent,
					CanvasSize = dim2(0, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.None,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ScrollBarThickness = 2,
					ScrollBarImageColor3 = themes.preset.accent
				})
				library:apply_theme(background, "accent", "BackgroundColor3")
				library:apply_theme(background, "accent", "ScrollBarImageColor3")

				local contrast = library:create("Frame", {
					Parent = background,
					Name = "contrast",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, -3),
					BorderSizePixel = 0,
					ZIndex = 2,
					BackgroundColor3 = rgb(255, 255, 255),
					AutomaticSize = Enum.AutomaticSize.None,
				});

				library:create("UIPadding", {
					Parent = contrast,
					PaddingTop = dim(0, 2),
					PaddingBottom = dim(0, 2),
					PaddingRight = dim(0, 0),
					PaddingLeft = dim(0, 4)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = contrast,
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(41, 41, 55)),
						rgbkey(1, rgb(35, 35, 47))
					}
				}) library:apply_theme(UIGradient, "contrast", "Color")

				library:create("UIListLayout", {
					Parent = contrast,
					Padding = dim(0, 5),
					SortOrder = Enum.SortOrder.LayoutOrder
				}) library:apply_theme(UIGradient, "contrast", "Color")

				local UIGradient = library:create("UIGradient", {
					Parent = background,
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(255, 255, 255)),
						rgbkey(1, rgb(167, 167, 167))
					}
				}) library:apply_theme(UIGradient, "contrast", "Color")

				local stroke = library:create("UIStroke", {
					Parent = inline,
					Color = themes.preset.outline,
					LineJoinMode = Enum.LineJoinMode.Miter
				}) library:apply_theme(stroke, "outline", "Color")

			function cfg.set_element_visible(bool)
				dropdown_REAL.Visible = bool

				if main_text then
					main_text.Visible = bool
				end
			end

			cfg.popup_holder = dropdown_holder
			cfg.popup_trigger = dropdown
			library.popup_layers[dropdown_holder] = true
			library.dropdown_states[cfg] = true
			local rowHeight, rowGap = 16, 5
			local optionHovered, optionSelected = {}, {}
			local function optionColor(option)
				local color = optionSelected[option] and rgb(255,255,255) or (optionHovered[option] and rgb(225,225,225) or rgb(155,155,155))
				local statusColor = options.item_colors and options.item_colors[option.Text]
				if statusColor then
					color = optionSelected[option] and statusColor or (optionHovered[option] and statusColor:Lerp(rgb(255,255,255), 0.12) or statusColor:Lerp(rgb(25,25,25), 0.12))
				end
				library:motion(option, {TextColor3 = color}, 0.16, Enum.EasingStyle.Sine)
			end
			local function contentHeight()
				local n = #cfg.option_instances
				return max(20, n * rowHeight + max(0, n - 1) * rowGap + 12)
			end

			local function placeDropdown()
				local origin = sgui.AbsolutePosition
				local p, z = dropdown.AbsolutePosition, dropdown.AbsoluteSize
				local viewport = sgui.AbsoluteSize
				local width = max(1, min(z.X, viewport.X))
				local x = clamp(p.X - origin.X, 0, max(0, viewport.X - width))
				local y = p.Y - origin.Y + z.Y + 3
				local natural = contentHeight()
				local height = max(0, min(cfg.scrolling and min(180, natural) or natural, viewport.Y - y - 2))
				dropdown_holder.Position = dim_offset(x, y)

				inline.Size = dim2(1, -2, 0, max(0, height - 2))
				local contentPixels = max(0, natural - 4)
				contrast.Size = dim2(1, 0, 0, contentPixels)
				background.CanvasSize = dim2(0, 0, 0, contentPixels)
				background.ScrollingEnabled = natural > height
				background.ScrollBarThickness = natural > height and 2 or 0
				return width, height
			end

			function cfg.reset_popup()
				cfg.open = false
				if library.current_element_open == cfg then library.current_element_open = nil end
				dropdown_holder:SetAttribute("UiV9DropRev", (dropdown_holder:GetAttribute("UiV9DropRev") or 0) + 1)
				local previous = library.motion_tweens[dropdown_holder]
				if previous then previous:Cancel() end
				dropdown_holder.Visible = false
				dropdown_holder.Size = dim2(0, dropdown.AbsoluteSize.X, 0, 0)
				background.CanvasPosition = vec2(0, 0)
				for option in pairs(optionHovered) do optionHovered[option] = nil; optionColor(option) end
				plus.Text = "-"
			end

			function cfg.set_visible(bool)
				bool = not not bool
				if bool then
					if library.current_element_open and library.current_element_open ~= cfg then
						library:close_current_popup()
					end
					library.current_element_open = cfg
				elseif library.current_element_open == cfg then
					library.current_element_open = nil
				end
				cfg.open = bool
				local rev = (dropdown_holder:GetAttribute("UiV9DropRev") or 0) + 1
				dropdown_holder:SetAttribute("UiV9DropRev", rev)
				local previous = library.motion_tweens[dropdown_holder]
				if previous then previous:Cancel() end
				plus.Text = bool and "+" or "-"
				if bool then
					local width, height = placeDropdown()
					if height < 1 then cfg.reset_popup(); return end
					if not dropdown_holder.Visible then
						dropdown_holder.Size = dim2(0, width, 0, 0)
					end
					background.CanvasPosition = vec2(0, 0)
					dropdown_holder.Visible = true
					local targetSize = dim2(0, width, 0, height)
					local animation = library:motion(dropdown_holder, {Size = targetSize}, 0.32, Enum.EasingStyle.Quart)
					animation.Completed:Connect(function(state)
						if state == Enum.PlaybackState.Completed and cfg.open and dropdown_holder.Parent
							and dropdown_holder:GetAttribute("UiV9DropRev") == rev then
							dropdown_holder.Size = targetSize
						end
					end)
				else
					for option in pairs(optionHovered) do optionHovered[option] = nil; optionColor(option) end
					local animation = library:motion(dropdown_holder, {
						Size = dim2(0, dropdown_holder.Size.X.Offset, 0, 0),
					}, 0.24, Enum.EasingStyle.Sine)
					animation.Completed:Connect(function(state)
						if state == Enum.PlaybackState.Completed and dropdown_holder.Parent
							and dropdown_holder:GetAttribute("UiV9DropRev") == rev then
							dropdown_holder.Visible = false
							background.CanvasPosition = vec2(0, 0)
						end
					end)
				end
			end

            local textRevision = 0
            local initializedText = false
            local textStroke = text:FindFirstChild("UiV9TextOutline")
            local normalStroke = textStroke and textStroke.Transparency or 1
            local function changeSelectedText(value)
                local statusColor = options.item_colors and options.item_colors[value]
                if statusColor then
                    library:motion(text, {TextColor3 = statusColor}, 0.16, Enum.EasingStyle.Sine)
                end
                textRevision += 1
                local revision = textRevision
                if not initializedText then
                    initializedText = true
                    text.Text = value
                    return
                end
                if textStroke then library:motion(textStroke, {Transparency = 1}, 0.075, Enum.EasingStyle.Sine) end
                local fade = library:motion(text, {TextTransparency = 1}, 0.10, Enum.EasingStyle.Sine)
                library:connection(fade.Completed, function(state)
                    if library.unloaded or state ~= Enum.PlaybackState.Completed or revision ~= textRevision or not text.Parent then return end
                    text.Text = value
                    library:motion(text, {TextTransparency = 0}, 0.24, Enum.EasingStyle.Sine)
                    if textStroke then library:motion(textStroke, {Transparency = normalStroke}, 0.14, Enum.EasingStyle.Sine) end
                end)
            end

			function cfg.set(value)
				local selected = {}

				local is_table = type(value) == "table"

				for _,v in next, cfg.option_instances do
					if v.Text == value or (is_table and find(value, v.Text)) then
						insert(selected, v.Text)
						optionSelected[v] = true
						optionColor(v)
					else
						optionSelected[v] = nil
						optionColor(v)
					end
				end

				cfg.multi_items = selected
				changeSelectedText(is_table and concat(selected, ", ") or selected[1] or "nun")
				flags[cfg.flag] = is_table and selected or selected[1]
				cfg.callback(flags[cfg.flag])
			end

			function cfg:refresh_options(refreshed_list)
				for _, v in next, cfg.option_instances do
					v:Destroy()
				end

				cfg.option_instances = {}
				optionHovered, optionSelected = {}, {}

				for i,v in next, refreshed_list do
					local TextButton = library:create("TextButton", {
						Parent = contrast,
						FontFace = library.font,
						TextColor3 = rgb(155, 155, 155),
						BorderColor3 = rgb(0, 0, 0),
						Size = dim2(1, -2, 0, rowHeight),
						LayoutOrder = #cfg.option_instances + 1,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						TextWrapped = false,
						TextTruncate = Enum.TextTruncate.AtEnd,
						AutomaticSize = Enum.AutomaticSize.None,
						TextSize = 13,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 2,
						Text = v,
						AutoButtonColor = false,
						BackgroundColor3 = rgb(255, 255, 255)
					})

					library:create("UIStroke", {
						Parent = TextButton,
						LineJoinMode = Enum.LineJoinMode.Miter
					})

					insert(cfg.option_instances, TextButton)
					if options.item_colors then optionColor(TextButton) end
					TextButton.MouseEnter:Connect(function()
						if not cfg.open then return end
						optionHovered[TextButton] = true
						optionColor(TextButton)
					end)
					TextButton.MouseLeave:Connect(function()
						optionHovered[TextButton] = nil
						optionColor(TextButton)
					end)

					TextButton.MouseButton1Down:Connect(function()
						if not cfg.open then return end
						if cfg.multi then
							local selected_index = find(cfg.multi_items, TextButton.Text)

							if selected_index then
								remove(cfg.multi_items, selected_index)
							else
								insert(cfg.multi_items, TextButton.Text)
							end

							cfg.set(cfg.multi_items)
						else
							cfg.set_visible(false)
							cfg.open = false

							cfg.set(TextButton.Text)
						end
					end)
				end
			end

			dropdown.MouseButton1Click:Connect(function()
				cfg.open = not cfg.open

				cfg.set_visible(cfg.open)
			end)

			cfg:refresh_options(cfg.items)

			cfg.set(cfg.default)

			library.config_flags[cfg.flag] = cfg.set
			library.visible_flags[cfg.flag] = cfg.set_element_visible

			cfg.set_element_visible(cfg.visible)

			return setmetatable(cfg, library)
		end

		function library:list(options)
			local cfg = {
				callback = options and options.callback or function() end,

				scale = options.size or 232,
				items = options.items or {"1", "2", "3"},

				placeholdertext = options.placeholder or options.placeholdertext or "search here...",
				visible = options.visible or true,

				option_instances = {},
				current_instance = nil,
				flag = options.flag or "flag",

			}

				local list_holder = library:create("TextLabel", {
					Parent = self.holder,
					Name = "",
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					ZIndex = 2,
					Size = dim2(1, -8, 0, 12),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.Y,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIPadding = library:create("UIPadding", {
					Parent = list_holder,
					Name = "",
					PaddingLeft = dim(0, 1)
				})

				local UIStroke = library:create("UIStroke", {
					Parent = list_holder,
					Name = ""
				})

				local bottom_components = library:create("Frame", {
					Parent = list_holder,
					Name = "",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -1, 0, cfg.scale),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library:create("UIListLayout", {
					Parent = bottom_components,
					Name = "",
					Padding = dim(0, 10),
					SortOrder = Enum.SortOrder.LayoutOrder
				})

				local list = library:create("Frame", {
					Parent = bottom_components,
					Name = "",
					Position = dim2(0, 0, 0, 2),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				}) library:apply_theme(list, "outline", "BackgroundColor3")

				local inline = library:create("Frame", {
					Parent = list,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					Parent = inline,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.accent
				}) library:apply_theme(background, "accent", "BackgroundColor3")

				local UIGradient = library:create("UIGradient", {
					Parent = background,
					Name = "",
					Rotation = 90,

					Color = rgbseq{
					rgbkey(0, rgb(255, 255, 255)),
					rgbkey(1, rgb(167, 167, 167))
				}
				}) library:apply_theme(UIGradient, "contrast", "Color")

				local contrast = library:create("Frame", {
					Parent = background,
					Name = "",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = contrast,
					Name = "",
					Rotation = 90,
					Color = rgbseq{
					rgbkey(0, rgb(41, 41, 55)),
					rgbkey(1, rgb(35, 35, 47))
				}
				}) library:apply_theme(UIGradient, "contrast", "Color")

				local ScrollingFrame = library:create("ScrollingFrame", {
					Parent = contrast,
					Name = "",
					ScrollBarImageColor3 = themes.preset.accent,
					Active = true,
					MidImage = "rbxassetid://103468666327206",
					TopImage = "rbxassetid://103468666327206",
					BottomImage = "rbxassetid://103468666327206",
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollBarThickness = 2,
					BackgroundTransparency = 1,
					Size = dim2(1, 0, 1, 0),
					BackgroundColor3 = rgb(255, 255, 255),
					BorderColor3 = rgb(0, 0, 0),
					BorderSizePixel = 0,
					CanvasSize = dim2(0, 0, 0, 0)
				}) library:apply_theme(ScrollingFrame, "accent", "ScrollBarImageColor3")

				local UIPadding = library:create("UIPadding", {
					Parent = ScrollingFrame,
					Name = "",
					PaddingBottom = dim(0, 4),
					PaddingTop = dim(0, 4)
				})

				local UIListLayout = library:create("UIListLayout", {
					Parent = ScrollingFrame,
					Name = "",
					Padding = dim(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder
				})

			function cfg.render_option(text)
				local TextButton = library:create("TextButton", {
					Parent = ScrollingFrame,
					Name = "",
					Text = tostring(text),
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					BackgroundTransparency = 1,
					Size = dim2(1, 0, 0, 0),
					BorderSizePixel = 0,
					AutomaticSize = Enum.AutomaticSize.Y,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				if not options.config_colors then library:apply_theme(TextButton, "accent", "TextColor3") end

				local UIStroke = library:create("UIStroke", {
					Parent = TextButton,
					Name = ""
				})

				return TextButton
			end

			function cfg.set_element_visible(bool)
				list_holder.Visible = bool
			end

            local function paintOption(button, selected, animated)
                local color = options.config_colors and (selected and rgb(255,255,255) or rgb(140,140,140))
                    or (selected and themes.preset.accent or themes.preset.text)
                if animated then library:motion(button, {TextColor3 = color}, 0.16, Enum.EasingStyle.Sine)
                else button.TextColor3 = color end
            end
            function cfg.refresh_options(values)
                if type(values) ~= "table" then return end
                local previous = flags[cfg.flag]
                for _, button in ipairs(cfg.option_instances) do button:Destroy() end
                cfg.option_instances = {}
                cfg.current_instance = nil
                for _, value in ipairs(values) do
                    local button = cfg.render_option(value)
                    insert(cfg.option_instances, button)
                    local selected = button.Text == previous
                    paintOption(button, selected, false)
                    if selected then cfg.current_instance = button end
                    button.MouseButton1Click:Connect(function()
                        cfg.set(button.Text, true)
                    end)
                end
                if not cfg.current_instance then flags[cfg.flag] = nil end
            end

			function cfg.filter_options(text)
				for _, v in next, cfg.option_instances do
					if string.find(v.Text, text) then
						v.Visible = true
					else
						v.Visible = false
					end
				end
			end

            function cfg.set(value, animated)
                cfg.current_instance = nil
                for _, button in ipairs(cfg.option_instances) do
                    local selected = button.Text == value
                    paintOption(button, selected, animated)
                    if selected then cfg.current_instance = button end
                end
                flags[cfg.flag] = cfg.current_instance and value or nil
                cfg.callback(flags[cfg.flag])
            end

			cfg.refresh_options(cfg.items)
			cfg.set_element_visible(cfg.visible)

			library.visible_flags[cfg.flag] = cfg.set_element_visible
			library.config_flags[cfg.flag] = cfg.set

			return setmetatable(cfg, library)
		end

		function library:textbox(options)
			local cfg = {
				placeholder = options.placeholder or options.placeholdertext or options.holder or options.holdertext or "type here...",
				default = options.default,
				flag = options.flag or "flag",
				callback = options.callback or function() end,
				visible = options.visible or true,
			}

				local textbox_holder = library:create("TextLabel", {
					Parent = self.holder,
					Name = "",
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					ZIndex = 2,
					Size = dim2(1, -8, 0, 20),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.None,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library:create("UIPadding", {
					Parent = textbox_holder,
					Name = "",
					PaddingLeft = dim(0, 1)
				})

				library:create("UIStroke", {
					Parent = textbox_holder,
					Name = ""
				})

				local button = library:create("Frame", {
					Parent = textbox_holder,
					Name = "",
					Position = dim2(0, 0, 0, 2),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -27, 0, 18),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				})
				library:hoverify(textbox_holder, button)

				library:apply_theme(button, "outline", "BackgroundColor3")

				local inline = library:create("Frame", {
					Parent = button,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					ZIndex = 2;
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				})

				library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					Parent = inline,
					Name = "",
					Position = dim2(0, 0, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					ZIndex = 2;
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.accent
				})

				library:apply_theme(background, "accent", "BackgroundColor3")

				local TextBox = library:create("TextBox", {
					Parent = background,
					Name = "",
					CursorPosition = -1,
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					TextWrapped = true,
					BackgroundTransparency = 1,
					TextTruncate = Enum.TextTruncate.SplitWord,
					PlaceholderText = cfg.placeholder,
					ClearTextOnFocus = false,
					ZIndex = 3;
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library:create("UIStroke", {
					Parent = TextBox,
					Name = ""
				})

				local TextButton = library:create("TextButton", {
					Parent = background,
					Name = "",
					FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
					TextColor3 = rgb(0, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					AutoButtonColor = false,
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					TextSize = 15,
					ZIndex = 2;
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = TextButton,
					Name = "",
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(41, 41, 55)),
						rgbkey(1, rgb(35, 35, 47))
					}
				})

				library:apply_theme(UIGradient, "contrast", "Color")

				library:create("UIListLayout", {
					Parent = textbox_holder,
					Name = "",
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
					Padding = dim(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder
				})

                local typingLayer = library:create("TextLabel", {
                    Parent = background, Name = "UiV9TypingGlyphs",
                    Size = TextBox.Size, Position = TextBox.Position,
                    FontFace = TextBox.FontFace, TextSize = TextBox.TextSize,
                    TextColor3 = TextBox.TextColor3, TextXAlignment = TextBox.TextXAlignment,
                    TextYAlignment = TextBox.TextYAlignment, TextWrapped = TextBox.TextWrapped,
                    TextTruncate = TextBox.TextTruncate, RichText = true,
                    BackgroundTransparency = 1, BorderSizePixel = 0,
                    ZIndex = TextBox.ZIndex + 1, Active = false, Visible = false, Text = "",
                })
                local glyphs, births = {}, {}
                local fadeDuration = 0.24
                local function splitGlyphs(value)
                    local result = {}
                    for first, last in utf8.graphemes(value) do
                        result[#result + 1] = string.sub(value, first, last)
                    end
                    return result
                end
                local function escapeGlyph(value)
                    return (value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
                end
                local function stopTypingFade()
                    typingLayer.Visible = false
                    TextBox.TextTransparency = 0
                    glyphs, births = splitGlyphs(TextBox.Text), {}
                end
                local function drawGlyphs(now)
                    if not TextBox:IsFocused() or #glyphs == 0 then stopTypingFade(); return end
                    local parts, pending = {}, false
                    for i, glyph in ipairs(glyphs) do
                        local born = births[i]
                        local alpha = born and math.clamp((now - born) / fadeDuration, 0, 1) or 1
                        local escaped = escapeGlyph(glyph)
                        if alpha < 1 then
                            pending = true
                            local opacity = 1 - math.sin(alpha * math.pi * 0.5)
                            parts[i] = string.format('<font transparency="%.3f">%s</font>', opacity, escaped)
                        else
                            births[i] = nil
                            parts[i] = escaped
                        end
                    end
                    if not pending then stopTypingFade(); return end
                    typingLayer.TextColor3 = TextBox.TextColor3
                    typingLayer.Text = table.concat(parts)
                    typingLayer.Visible = true
                    TextBox.TextTransparency = 1
                end
                local function animateNewGlyphs()
                    if options.animate_input == false or not TextBox:IsFocused() then stopTypingFade(); return end
                    local nextGlyphs = splitGlyphs(TextBox.Text)
                    local prefix, suffix = 0, 0
                    while prefix < #glyphs and prefix < #nextGlyphs and glyphs[prefix + 1] == nextGlyphs[prefix + 1] do prefix += 1 end
                    while suffix < #glyphs - prefix and suffix < #nextGlyphs - prefix and glyphs[#glyphs - suffix] == nextGlyphs[#nextGlyphs - suffix] do suffix += 1 end
                    local nextBirths, now = {}, os.clock()
                    for i = 1, #nextGlyphs do
                        if i <= prefix then nextBirths[i] = births[i]
                        elseif i > #nextGlyphs - suffix then nextBirths[i] = births[#glyphs - (#nextGlyphs - i)]
                        else nextBirths[i] = now end
                    end
                    glyphs, births = nextGlyphs, nextBirths
                    drawGlyphs(now)
                end
                library:connection(run.RenderStepped, function()
                    if typingLayer.Visible then drawGlyphs(os.clock()) end
                end)
                TextBox.Focused:Connect(function()
                    stopTypingFade()
					local highlight = themes.preset.accent:Lerp(rgb(255, 255, 255), 0.13)
					library:motion(background, {BackgroundColor3 = highlight}, 0.17)
				end)
				TextBox.FocusLost:Connect(function()
                    stopTypingFade()
					library:motion(background, {BackgroundColor3 = themes.preset.accent}, 0.20)
				end)
				TextBox:GetPropertyChangedSignal("Text"):Connect(function()
					flags[cfg.flag] = TextBox.Text
                    animateNewGlyphs()
                    cfg.callback(TextBox.Text)
				end)

			function cfg.set_element_visible(bool)
				textbox_holder.Visible = bool
			end

			function cfg.set(text)
				flags[cfg.flag] = text
				TextBox.Text = text
				cfg.callback(text)
			end

			if cfg.default then
				cfg.set(cfg.default)
			end

			cfg.set_element_visible(cfg.visible)

			library.config_flags[cfg.flag] = cfg.set
			library.visible_flags[cfg.flag] = cfg.set_element_visible

			return setmetatable(cfg, library)
		end

		function library:button_holder(options)
			local cfg = {
				flag = options.flag or "hi",
				visible = options.visible or true,
			}

			local button_holder = library:create("TextLabel", {
				Parent = self.holder,
				Name = "",
				FontFace = library.font,
				TextColor3 = themes.preset.text,
				BorderColor3 = rgb(0, 0, 0),
				Text = "",
				ZIndex = 2,
				Size = dim2(1, -8, 0, 12),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.Y,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextSize = 13,
				BackgroundColor3 = rgb(255, 255, 255),
			})

			self.current_holder = button_holder

				library:create("UIStroke", {
					Parent = button_holder,
					Name = ""
				})

				library:create("UIListLayout", {
					Parent = button_holder,
					Name = "",
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
					Padding = dim(0, 5),
					SortOrder = Enum.SortOrder.LayoutOrder
				})

			function cfg.set_element_visible(bool)
				button_holder.Visible = bool
			end

			cfg.set_element_visible(cfg.visible)

			library.visible_flags[cfg.flag] = cfg.set_element_visible

			return setmetatable(cfg, library)
		end

		function library:button(options)
			local cfg = {
				callback = options.callback or function() end,
				name = options.text or options.name or "Button",
			}

			local button = library:create("TextButton", {
				Parent = self.current_holder,
				Name = "",
				Position = dim2(0, 0, 0, 2),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, -27, 0, 18),
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.outline,
				Text = ""
			})

			library:hoverify(button, button)
			library:apply_theme(button, "outline", "BackgroundColor3")

			local inline = library:create("Frame", {
				Parent = button,
				Name = "",
				ZIndex = 2;
				Position = dim2(0, 1, 0, 1),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, -2, 1, -2),
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.inline
			})

			library:apply_theme(inline, "inline", "BackgroundColor3")

			local background = library:create("Frame", {
				Parent = inline,
				Name = "",
				ZIndex = 2;
				Position = dim2(0, 0, 0, 0),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = themes.preset.accent
			})

			library:apply_theme(background, "accent", "BackgroundColor3")

			local _UIGradient = library:create("UIGradient", {
				Parent = background,
				Name = "",
				Rotation = 90,
				Color = rgbseq{
					rgbkey(0, rgb(255, 255, 255)),
					rgbkey(1, rgb(167, 167, 167))
				}
			})

			library:apply_theme(_UIGradient, "contrast", "Color")

			local contrast = library:create("Frame", {
				Parent = background,
				Name = "",
				ZIndex = 2;
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(1, 0, 1, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = rgb(255, 255, 255)
			})

			local UIGradient = library:create("UIGradient", {
				Parent = contrast,
				Name = "",
				Rotation = 90,
				Color = rgbseq{
					rgbkey(0, rgb(41, 41, 55)),
					rgbkey(1, rgb(35, 35, 47))
				}
			})

			library:apply_theme(UIGradient, "contrast", "Color")

			local text = library:create("TextLabel", {
				Parent = contrast,
				Name = "",
				TextWrapped = true,
				ZIndex = 2;
				TextColor3 = options.text_color or themes.preset.text,
				BorderColor3 = rgb(0, 0, 0),
				Text = cfg.name,
				Size = dim2(1, -4, 1, 0),
				Position = dim2(0, 4, 0, -1),
				BackgroundTransparency = 1,
				TextTruncate = Enum.TextTruncate.AtEnd,
				BorderSizePixel = 0,
				FontFace = library.font,
				TextSize = 13,
				BackgroundColor3 = rgb(255, 255, 255)
			})

			local UIStroke = library:create("UIStroke", {
				Parent = text,
				Name = "",
				LineJoinMode = Enum.LineJoinMode.Miter
			})

            button.AutoButtonColor = false
            local armed, revision = false, 0
            local confirmation = options.confirm or options.confirmation
            local prompt = type(confirmation) == "string" and confirmation or "You Sure?"
            local timeout = math.clamp(tonumber(options.confirm_time) or 3, 0.5, 15)
            local countdown, countdownTween
            if confirmation then
                countdown = library:create("Frame", {
                    Parent = contrast, Name = "UiV9ConfirmTimer", AnchorPoint = vec2(0, 1),
                    Position = dim2(0, 0, 1, 0), Size = dim2(1, 0, 0, 1),
                    BorderSizePixel = 0, BackgroundColor3 = options.text_color or themes.preset.accent,
                    BackgroundTransparency = 1, ZIndex = 4,
                })
            end
            local function changeButtonText(value)
                revision += 1
                text.Text = value
                text.TextTransparency = 0.75
                library:motion(text, {TextTransparency = 0}, 0.19, Enum.EasingStyle.Sine)
            end
            local function resetConfirmation()
                if not armed then return end
                armed = false
                if countdownTween then countdownTween:Cancel(); countdownTween = nil end
                if countdown then countdown.BackgroundTransparency = 1 end
                changeButtonText(cfg.name)
            end
            library:connection(button.MouseButton1Click, function()
                if library.unloaded then return end
                if confirmation and not armed then
                    armed = true
                    changeButtonText(prompt)
                    local token = revision
                    countdown.Size = dim2(1, 0, 0, 1)
                    countdown.BackgroundTransparency = 0.18
                    countdownTween = tween_service:Create(countdown, TweenInfo.new(timeout, Enum.EasingStyle.Linear), {Size = dim2(0, 0, 0, 1)})
                    countdownTween:Play()
                    task.delay(timeout, function()
                        if not library.unloaded and button.Parent and armed and revision == token then
                            resetConfirmation()
                        end
                    end)
                    return
                end
                resetConfirmation()
                cfg.callback()
            end)

			return setmetatable(cfg, library)
		end

		function library:label(options)
			local cfg = {name = options.text or options.name or "Label"}

			local dropdown = library:create("TextLabel", {
				Parent = self.holder,
				Name = "",
				FontFace = library.font,
				TextColor3 = themes.preset.text,
				BorderColor3 = rgb(0, 0, 0),
				Text = "",
				ZIndex = 2,
				Size = dim2(1, -8, 0, 12),
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.Y,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextSize = 13,
				BackgroundColor3 = rgb(255, 255, 255)
			})

			local UIStroke = library:create("UIStroke", {
				Parent = dropdown,
				Name = ""
			})

			local left_components = library:create("Frame", {
				Parent = dropdown,
				Name = "",
				BackgroundTransparency = 1,
				Position = dim2(0, 2, 0, -1),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(0, 0, 0, 14),
				BorderSizePixel = 0,
				BackgroundColor3 = rgb(255, 255, 255)
			})

			local TextLabel = library:create("TextLabel", {
				Parent = left_components,
				Name = "",
				FontFace = library.font,
				TextColor3 = themes.preset.text,
				BorderColor3 = rgb(0, 0, 0),
				Text = cfg.name,
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.Y,
				TextSize = 13,
				BackgroundColor3 = rgb(255, 255, 255)
			})

			local right_components = library:create("Frame", {
				Parent = dropdown,
				Name = "right_components",
				Position = dim2(1, -1, 0, 1),
				BorderColor3 = rgb(0, 0, 0),
				Size = dim2(0, 0, 0, 12),
				BorderSizePixel = 0,
				BackgroundColor3 = rgb(255, 255, 255)
			}) cfg.right_holder = right_components

			local list = library:create("UIListLayout", {
				Parent = right_components,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				Padding = dim(0, 4),
				Name = "list",
				SortOrder = Enum.SortOrder.LayoutOrder
			})

			local UIStroke = library:create("UIStroke", {
				Parent = TextLabel,
				Name = ""
			})

			function cfg.set(text)
				TextLabel.Text = text
			end

			return setmetatable(cfg, library)
		end

		function library:playerlist(options)
			local cfg = {
				callback = options.callback or function() end,

				labels = {
					name,
					display,
					uid,
				}
			}

			local selected_button;
            local selected_row
            local searchText = ""

			local patterns = {
				["Neutral"] = rgb(155, 155, 155),
				["Friend"] = rgb(100, 220, 120),
				["Target"] = rgb(245, 85, 85)
			}

				local playerlist_holder = library:create("TextLabel", {
					Parent = options.list_parent or self.holder,
					Name = "",
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					ZIndex = 2,
					Size = options.list_parent and dim2(1, 0, 1, 0) or dim2(1, -8, 0, 168),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.None,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIPadding = library:create("UIPadding", {
					Parent = playerlist_holder,
					Name = "",
					PaddingBottom = dim(0, 0),
					PaddingLeft = dim(0, 1)
				})

				local UIStroke = library:create("UIStroke", {
					Parent = playerlist_holder,
					Name = ""
				})

				local bottom_components = library:create("Frame", {
					Parent = playerlist_holder,
					Name = "",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
                    BackgroundTransparency = 1,
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				library:create("UIListLayout", {
					Parent = bottom_components,
					Name = "",
					Padding = dim(0, 10),
					SortOrder = Enum.SortOrder.LayoutOrder
				})

				local list = library:create("Frame", {
					Parent = bottom_components,
					Name = "",
					Position = dim2(0, 0, 0, 2),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				}) library:apply_theme(list, "outline", "BackgroundColor3")

				local inline = library:create("Frame", {
					Parent = list,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.inline
				}) library:apply_theme(inline, "inline", "BackgroundColor3")

				local background = library:create("Frame", {
					Parent = inline,
					Name = "",
					Position = dim2(0, 1, 0, 1),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, -2, 1, -2),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.accent
				})

				local UIGradient = library:create("UIGradient", {
					Parent = background,
					Name = "",
					Rotation = 90,
					Color = rgbseq{
						rgbkey(0, rgb(255, 255, 255)),
						rgbkey(1, rgb(167, 167, 167))
					}
				}); library:apply_theme(UIGradient, "contrast", "Color")

				local contrast = library:create("Frame", {
					Parent = background,
					Name = "",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 1, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local UIGradient = library:create("UIGradient", {
					Parent = contrast,
					Name = "",
					Rotation = 90,
					Color = rgbseq{
					rgbkey(0, rgb(41, 41, 55)),
					rgbkey(1, rgb(35, 35, 47))
				}
				}); library:apply_theme(UIGradient, "contrast", "Color")

				local ScrollingFrame = library:create("ScrollingFrame", {
					Parent = contrast,
					Name = "",
					ScrollBarImageColor3 = themes.preset.accent,
					Active = true,
					MidImage = "rbxassetid://103468666327206",
					TopImage = "rbxassetid://103468666327206",
					BottomImage = "rbxassetid://103468666327206",
					AutomaticCanvasSize = Enum.AutomaticSize.None,
                    ScrollingDirection = Enum.ScrollingDirection.Y,
                    ElasticBehavior = Enum.ElasticBehavior.Never,
                    VerticalScrollBarInset = Enum.ScrollBarInset.Always,
                    ScrollBarImageTransparency = 0.48,
                    ScrollingEnabled = false,
                    ScrollBarThickness = 0,
					BackgroundTransparency = 1,
					Size = dim2(1, 0, 1, 0),
					BackgroundColor3 = rgb(255, 255, 255),
					BorderColor3 = rgb(0, 0, 0),
					BorderSizePixel = 0,
					CanvasSize = dim2(0, 0, 0, 0)
				}) library:apply_theme(ScrollingFrame, "accent", "ScrollBarImageColor3")

				local UIPadding = library:create("UIPadding", {
					Parent = ScrollingFrame,
					Name = "",
					PaddingTop = dim(0, 4),
					PaddingBottom = dim(0, 4),
					PaddingRight = dim(0, 5),
					PaddingLeft = dim(0, 5)
				})

				local UIListLayout = library:create("UIListLayout", {
					Parent = ScrollingFrame,
					Name = "",
					Padding = dim(0, 2),
					SortOrder = Enum.SortOrder.LayoutOrder
				})

            local function updatePlayerCanvas()
                if library.unloaded or not ScrollingFrame.Parent then return end
                local contentHeight = math.ceil(UIListLayout.AbsoluteContentSize.Y) + 8
                local viewportHeight = ScrollingFrame.AbsoluteSize.Y
                if viewportHeight < 1 then return end
                local overflow = contentHeight > viewportHeight
                local previousY = ScrollingFrame.CanvasPosition.Y
                ScrollingFrame.CanvasSize = dim2(0, 0, 0, contentHeight)
                ScrollingFrame.ScrollBarThickness = overflow and 2 or 0
                ScrollingFrame.ScrollingEnabled = overflow
                local clampedY = math.clamp(previousY, 0, math.max(0, contentHeight - viewportHeight))
                if ScrollingFrame.CanvasPosition.Y ~= clampedY then
                    ScrollingFrame.CanvasPosition = vec2(0, clampedY)
                end
            end
            library:connection(UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), updatePlayerCanvas)
            library:connection(ScrollingFrame:GetPropertyChangedSignal("AbsoluteSize"), updatePlayerCanvas)
            task.defer(updatePlayerCanvas)
            local rowOrder = 0

			function cfg.create_player(player)
				library.playerlist_data[tostring(player)] = {}
				local path = library.playerlist_data[tostring(player)]
                rowOrder += 2
                local isLocal = tostring(player) == lp.Name
                local matchesSearch = not isLocal and string.find(string.lower(tostring(player)), searchText, 1, true) ~= nil

				local TextButton = library:create("TextButton", {
					Parent = ScrollingFrame,
					Name = "",
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = "",
					BackgroundTransparency = 1,
					Size = dim2(1, 0, 0, 20),
                    LayoutOrder = rowOrder,
					BorderSizePixel = 0,
                    Visible = matchesSearch,
                    AutoButtonColor = false, ClipsDescendants = true,
					AutomaticSize = Enum.AutomaticSize.None,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local player_name = library:create("TextLabel", {
					Parent = TextButton,
					FontFace = library.font,
					TextColor3 = themes.preset.text,
					BorderColor3 = rgb(0, 0, 0),
					Text = tostring(player),
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
                    Size = dim2(0.5, 0, 0, 20),
                    TextScaled = false,
                    TextStrokeTransparency = 1,
                    TextTransparency = 0,
					AutomaticSize = Enum.AutomaticSize.None,
					TextSize = 13,
					LayoutOrder = -100,
					BackgroundColor3 = rgb(255, 255, 255)
				})
				library:apply_theme(player_name, "text", "TextColor3")
				library:apply_theme(player_name, "accent", "TextColor3")

				local priority_text = library:create("TextLabel", {
					Parent = TextButton,
					Name = "",
					FontFace = library.font,
					TextColor3 = patterns.Neutral,
					BorderColor3 = rgb(0, 0, 0),
					Text = tostring(player) ~= lp.Name and "Neutral" or "LocalPlayer",
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					BorderSizePixel = 0,
                    Size = dim2(0.5, 0, 0, 20),
                    TextScaled = false,
                    TextStrokeTransparency = 1,
                    TextTransparency = 0,
					AutomaticSize = Enum.AutomaticSize.None,
					TextSize = 13,
					BackgroundColor3 = rgb(255, 255, 255)
				})

				local Frame = library:create("Frame", {
					Parent = priority_text,
					Name = "",
					Position = dim2(0, -10, 0, 0),
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(0, 1, 0, 12),
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				}) library:apply_theme(Frame, "outline", "BackgroundColor3")

				local UIListLayout = library:create("UIListLayout", {
					Parent = TextButton,
					Name = "",
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalFlex = Enum.UIFlexAlignment.Fill,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalFlex = Enum.UIFlexAlignment.Fill
				})

				local UIPadding = library:create("UIPadding", {
					Parent = TextButton,
					Name = "",
					PaddingRight = dim(0, 2),
					PaddingLeft = dim(0, 2)
				})

				local line = library:create("Frame", {
					Parent = ScrollingFrame,
					Name = "",
					BorderColor3 = rgb(0, 0, 0),
					Size = dim2(1, 0, 0, 1),
                    LayoutOrder = rowOrder + 1,
                    Visible = matchesSearch,
                    BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					BackgroundColor3 = themes.preset.outline
				}) library:apply_theme(line, "outline", "BackgroundColor3")

                for _, label in ipairs({player_name, priority_text}) do
                    for _, child in ipairs(label:GetChildren()) do
                        if child:IsA("UIStroke") and child.ApplyStrokeMode ~= Enum.ApplyStrokeMode.Border then child.Transparency = 1 end
                    end
                end
				path.instance = TextButton
                path.wantedVisible = matchesSearch
                if not matchesSearch then TextButton.Size = dim2(1, 0, 0, 0); line.Size = dim2(1, 0, 0, 0) end
				path.line = line
				path.priority = "Neutral"
				path.priority_text = priority_text
                path.name_text = player_name
                local hovered = false
                local function refreshRow()
                    library:motion(TextButton, {BackgroundTransparency = selected_row == TextButton and 0.86 or (hovered and 0.94 or 1)}, 0.18, Enum.EasingStyle.Sine)
                    library:motion(player_name, {TextColor3 = selected_row == TextButton and rgb(255,255,255) or (hovered and themes.preset.text:Lerp(rgb(255,255,255), 0.35) or themes.preset.text)}, 0.18, Enum.EasingStyle.Sine)
                end
                path.refreshRow = refreshRow
                TextButton.MouseEnter:Connect(function() hovered = true; refreshRow() end)
                TextButton.MouseLeave:Connect(function() hovered = false; refreshRow() end)

				TextButton.MouseButton1Click:Connect(function()
					if isLocal then
						return
					end

                    local previous = library.selected_player and library.playerlist_data[library.selected_player]
                    selected_button = player_name
                    selected_row = TextButton
                    if previous and previous.refreshRow then previous.refreshRow() end
                    refreshRow()

					library.selected_player = player_name.Text
					library.config_flags["PLAYERLIST_DROPDOWN"](path.priority_text.Text)

					if cfg.labels.name then
						local selected = players:FindFirstChild(player_name.Text)
						if selected then
							cfg.labels.display.set("DisplayName: " .. selected.DisplayName)
							cfg.labels.name.set("User: @" .. selected.Name)
						end
					end
				end)

				return path
			end

			function cfg.search(text)
                searchText = string.lower(text or "")
				for _, player in next, players:GetPlayers() do
					local name = tostring(player)
					local path = library.playerlist_data[name]

					if path then
						local sanity = player ~= lp and string.find(string.lower(name), searchText, 1, true) ~= nil
                        if path.wantedVisible ~= sanity then
                            path.wantedVisible = sanity
                            path.searchRevision = (path.searchRevision or 0) + 1
                            local revision = path.searchRevision
                            if sanity then
                                path.instance.Visible = true
                                path.line.Visible = true
                            end
                            library:motion(path.instance, {Size = dim2(1, 0, 0, sanity and 20 or 0)}, 0.20, Enum.EasingStyle.Sine)
                            library:motion(path.line, {Size = dim2(1, 0, 0, sanity and 1 or 0)}, 0.20, Enum.EasingStyle.Sine)
                            if not sanity then task.delay(0.21, function()
                                if not library.unloaded and path.instance.Parent and path.searchRevision == revision then
                                    path.instance.Visible = false
                                    path.line.Visible = false
                                end
                            end) end
                        end
					end
				end
			end

			function cfg.remove_player(player)
				local path = library.playerlist_data[tostring(player)]
                if not path then return end
                if library.selected_player == tostring(player) then
                    library.selected_player, selected_button, selected_row = nil, nil, nil
                    if cfg.labels.display then cfg.labels.display.set("DisplayName: —") end
                    if cfg.labels.name then cfg.labels.name.set("User: @—") end
                end
                library.playerlist_data[tostring(player)] = nil
                path.searchRevision = (path.searchRevision or 0) + 1
                path.instance:Destroy()
                path.line:Destroy()
			end

			function library.prioritize(text)
				if not library.selected_player then
					return
				end

				local path = library.playerlist_data[library.selected_player]
				if not path or not patterns[text] then return end
				path.priority_text.Text = text
				library:motion(path.priority_text, {TextColor3 = patterns[text]}, 0.18, Enum.EasingStyle.Sine)

				path.priority = ({Neutral = "Neutral", Friend = "Friendly", Target = "Enemy"})[text]
			end

			function library.get_priority(player)
				local path = library.playerlist_data[tostring(player)]

				if path then
					return path.priority
				end
			end

			library:connection(players.PlayerAdded, cfg.create_player)
			library:connection(players.PlayerRemoving, cfg.remove_player)

			for _, player in players:GetPlayers() do
				local player_object = cfg.create_player(player.Name)
				insert(library.playerlist_data, player_object)
			end

			self:textbox({name = "Search", flag = "PLAYERLIST_SEARCH", placeholder = "Search players...", callback = function(txt)
				cfg.search(txt)
			end})
			cfg.labels.display = self:label({name = "DisplayName: —"})
            cfg.labels.name = self:label({name = "User: @—"})
            if options.list_parent then
                for _, child in ipairs(self.holder:GetChildren()) do
                    if child:IsA("GuiObject") then
                        for _, label in ipairs(child:GetDescendants()) do
                            if label:IsA("TextLabel") and label.Text == "User: @—" then child:SetAttribute("UiV9UserLabel", true) end
                        end
                    end
                end
            end

			return setmetatable(cfg, library)
		end

return library, themes;
end

local library, themes = createUiV9Library()

local dim2 = UDim2.new
local hex = Color3.fromHex

local window = library:window({
    name = "Ui-v9",
    size = dim2(0, 570, 0, 660),
})

local Aiming = window:tab({name = "Combat"})
local Visuals = window:tab({name = "Visual"})
local Character = window:tab({name = "Character"})
local Movement = window:tab({name = "Movement"})
local Misc = window:tab({name = "World"})
local Config = window.add_config_tab()

local left = Aiming:column(nil, {stacked = true})
local selection = left:section({name = "Selection"})
local lock = left:section({name = "Lock"})

selection:toggle({name = "Enabled", flag = "target_selected", tooltip = "Manages selection of the target"})
    :keybind({name = "Aiming", flag = "target_selected_bind"})
selection:toggle({name = "Auto Select", flag = "auto_select"})
    :settings(function(group)
        group:toggle({name = "Only Select Enemies", flag = "enemy_priority"})
        group:dropdown({name = "Origin", flag = "distance_priority", items = {"Mouse", "Distance"}, default = "Mouse"})
        group:slider({name = "Delay", min = 0, max = 1000, default = 40, interval = 1, suffix = "ms", flag = "target_selector_refresh_time"})
    end)
selection:toggle({name = "Wall Check", flag = "wall_check"})
selection:toggle({name = "Knocked Check", flag = "knocked_check"})
selection:toggle({name = "ForceField Check", flag = "forcefield_check"})
selection:toggle({name = "Distance Check", flag = "distance_check"})

lock:toggle({name = "Enabled", flag = "silent_aim"})
    :settings(function(group)
        group:toggle({name = "Auto Shoot", flag = "auto_shoot"})
        group:dropdown({name = "Aim Bone", flag = "silent_aim_bone", items = {"Hrp", "Head"}, default = "Head"})
        group:toggle({name = "Invisible Bullets", flag = "invis_bullet"})
    end)

local right = Aiming:column(nil, {stacked = true})
local aimVisuals = right:section({name = "Visuals"})
local other = right:section({name = "Other"})
other:toggle({name = "Look At", flag = "look_at"})
other:toggle({name = "Spectate", flag = "spectate"})

aimVisuals:toggle({name = "Tracer", flag = "snap_line"})
    :settings(function(group)
        group:label({name = "Tracer Inline"}):colorpicker({name = "Tracer Inline", flag = "snap_line_color", color = hex("#7D0DC3")})
        group:label({name = "Tracer Outline"}):colorpicker({name = "Tracer Outline", flag = "Tracer Outline", color = hex("#000000")})
        group:slider({name = "Thickness", min = 1, max = 5, default = 1, interval = 1, flag = "target_snap_line_thickness"})
    end)
aimVisuals:toggle({name = "Highlight", flag = "target_highlight"})
    :settings(function(group)
        group:label({name = "Outline"}):colorpicker({name = "Outline", flag = "target_highlight_settings", color = hex("#000000")})
        group:label({name = "Fill"}):colorpicker({name = "Fill", flag = "target_highlight_settings_fill", color = hex("#000000")})
    end)
aimVisuals:toggle({name = "Field Of View", flag = "fov"})
    :settings(function(group)
        group:label({name = "1st Color (Gradient)"}):colorpicker({name = "1st Color (Gradient)", flag = "fov_1_settings", color = hex("#7D0DC3"), alpha = 0.5})
        group:label({name = "2nd Color (Gradient)"}):colorpicker({name = "2nd Color (Gradient)", flag = "fov_2_settings", color = hex("#7D0DC3"), alpha = 0.5})
        group:slider({name = "Radius", min = 0, max = 1000, default = 100, interval = 1, flag = "fov_radius"})
        group:slider({name = "Custom Rotation", min = -180, max = 180, default = 0, interval = 1, flag = "custom_rotation_fov"})
        group:toggle({name = "Outline", flag = "outline_fov"})
            :settings(function(outline)
                outline:label({name = "1st Color (Gradient)"}):colorpicker({name = "1st Color (Gradient)", flag = "outline_fov_settings_1", color = hex("#000000")})
                outline:label({name = "2nd Color (Gradient)"}):colorpicker({name = "2nd Color (Gradient)", flag = "outline_fov_settings_2", color = hex("#000000")})
                outline:slider({name = "Thickness", min = 0, max = 5, default = 1, interval = 1, flag = "outline_thickness_fov"})
            end)
        group:toggle({name = "Spin", flag = "spin_fov"})
            :settings(function(spin)
                spin:slider({name = "Rotation Speed", min = 0, max = 100, default = 100, interval = 1, flag = "spin_speed_fov"})
            end)
    end)
if library.config_flags["fov"] then library.config_flags["fov"](false) end

local miscColumn = Misc:column(nil, {stacked = true})
local miscSection = miscColumn:section({name = "Ui-v9 Controls"})
miscSection:toggle({name = "Smooth Toggle", flag = "uiv9_demo_toggle", default = true})
    :settings(function(group)
        group:slider({name = "Click to Jump", flag = "uiv9_demo_slider", min = 0, max = 100, default = 60, interval = 1})
        group:dropdown({name = "Animated Dropdown", flag = "uiv9_demo_dropdown", items = {"Smooth", "Faster", "Soft"}, default = "Smooth"})
        group:label({name = "Key Bind"}):keybind({name = "Preview Bind", flag = "uiv9_demo_bind", show_in_list = false})
        group:toggle({name = "Color Picker", flag = "uiv9_demo_color_toggle"})
            :setting("colorpicker", {label = "Color", name = "Draggable Picker", flag = "uiv9_demo_color", color = hex("#9165FF")})
    end)

local logSection = miscColumn:section({name = "Logs"})
logSection:button_holder({})
local logSamples = {"Function : Activated", "Function : Deactivated", "Config : Loaded", "Config : Saved", "Settings : Updated"}
local nextLogSample = 1
logSection:button({name = "Test Log", callback = function()
    library:notification({text = logSamples[nextLogSample], time = 5})
    nextLogSample = nextLogSample % #logSamples + 1
end})
logSection:button_holder({})
logSection:button({name = "Test Confirmation", confirm = true, callback = function()
    library:notification({text = "Confirmed", time = 5})
end})

local esp
local function update_elements()
    if esp and esp.refresh_elements then esp.refresh_elements() end
end

local visualsColumn = Visuals:column(nil, {stacked = true})
local section = visualsColumn:section({name = "General", toggle = false})
section:toggle({name = "Enabled", flag = "Enabled", callback = update_elements})
section:toggle({name = "Player", flag = "Preview_Player", default = true, callback = update_elements})
section:toggle({name = "Names", flag = "Names", callback = update_elements})
    :settings(function(group)
        group:label({name = "Name Color"}):colorpicker({flag = "Name_Color", callback = update_elements})
    end)
section:toggle({name = "Boxes", flag = "Boxes", callback = update_elements})
    :settings(function(group)
        group:dropdown({name = "Box Type", flag = "Box_Type", items = {"Corner", "Full"}, default = "Corner", callback = update_elements})
        group:label({name = "Box Color"}):colorpicker({name = "Box Color", flag = "Box_Color", callback = update_elements})
    end)
section:toggle({name = "Healthbar", flag = "Healthbar", callback = update_elements})
    :settings(function(group)
        group:label({name = "High HP Color"}):colorpicker({name = "High HP Color", flag = "Health_High", color = hex("#53E578"), callback = update_elements})
        group:label({name = "Low HP Color"}):colorpicker({name = "Low HP Color", flag = "Health_Low", color = hex("#FF4545"), callback = update_elements})
    end)
section:toggle({name = "Health Number", flag = "Preview_Health_Number", default = false, callback = update_elements})
section:toggle({name = "Distance", flag = "Distance", callback = update_elements})
    :settings(function(group)
        group:label({name = "Distance Color"}):colorpicker({flag = "Distance_Color", callback = update_elements})
    end)
section:toggle({name = "Weapon", flag = "Weapon", callback = update_elements})
    :settings(function(group)
        group:label({name = "Weapon Color"}):colorpicker({flag = "Weapon_Color", callback = update_elements})
    end)

esp = window.esp_section:esp_preview({})
if library.unloaded then return end

Aiming.open_tab()
library:config_list_update()
for index, value in themes.preset do
    pcall(function() library:update_theme(index, value) end)
end

task.wait()
if not library.unloaded then
    library.old_config = library:get_config()
    if library.apply_ui_autoload then library.apply_ui_autoload() end

    if library.config_flags["Preview_Player"] then library.config_flags["Preview_Player"](true) end
    window.finish_startup()
end
