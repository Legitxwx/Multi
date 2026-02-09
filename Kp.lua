--// TOBA UI Library v1.1
--// Full UI Library • Responsive • Animated

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- ICON MODULE (your lucide script loader)
local IconModule = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/init.lua"
))()

--=====================================================
-- THEME
--=====================================================

local Theme = {
    Background = Color3.fromRGB(18,18,18),
    Secondary = Color3.fromRGB(22,22,22),
    Accent = Color3.fromRGB(90,140,255),
    Text = Color3.fromRGB(255,255,255),
    Muted = Color3.fromRGB(170,170,170)
}

--=====================================================
-- UTILS
--=====================================================

local function New(class, props)
    local inst = Instance.new(class)
    for k,v in pairs(props or {}) do
        inst[k] = v
    end
    return inst
end

local function Tween(obj, t, props)
    TweenService:Create(
        obj,
        TweenInfo.new(t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        props
    ):Play()
end

--=====================================================
-- SCREEN GUI + SCALE
--=====================================================

local ScreenGui = New("ScreenGui", {
    Name = "TOBA_UI",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    Parent = PlayerGui
})

local UIScale = New("UIScale",{Parent=ScreenGui})

RunService.RenderStepped:Connect(function()
    local vp = workspace.CurrentCamera.ViewportSize
    UIScale.Scale = math.clamp(vp.X / 1920, 0.75, 1)
end)

--=====================================================
-- FLOAT BUTTON
--=====================================================

local FloatBtn = New("ImageButton",{
    Size = UDim2.fromOffset(50,50),
    Position = UDim2.new(0,20,0.5,-25),
    BackgroundColor3 = Theme.Secondary,
    AutoButtonColor = false,
    Parent = ScreenGui
})
New("UICorner",{CornerRadius=UDim.new(1,0),Parent=FloatBtn})

IconModule.Image({
    Icon = "lucide:layout",
    Size = UDim2.fromOffset(26,26),
    Colors = {Theme.Text}
}).IconFrame.Parent = FloatBtn

--=====================================================
-- TOBA MAIN
--=====================================================

local TOBA = {}
TOBA.__index = TOBA

function TOBA:CreateWindow(cfg)
    cfg = cfg or {}
    local Window = {}
    local Open = true

    local Main = New("Frame",{
        Size = UDim2.fromOffset(600,400),
        Position = UDim2.fromScale(0.5,0.5),
        AnchorPoint = Vector2.new(0.5,0.5),
        BackgroundColor3 = Theme.Background,
        Parent = ScreenGui
    })
    New("UICorner",{CornerRadius=UDim.new(0,16),Parent=Main})

    -- Drag
    local dragging, dragStart, startPos
    Main.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            startPos = Main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local delta = i.Position - dragStart
            Main.Position = startPos + UDim2.fromOffset(delta.X, delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- Top Bar
    local Top = New("Frame",{
        Size = UDim2.new(1,0,0,48),
        BackgroundTransparency = 1,
        Parent = Main
    })

    New("TextLabel",{
        Text = cfg.Title or "TOBA UI",
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextColor3 = Theme.Text,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16,0),
        Size = UDim2.new(1,-200,1,0),
        TextXAlignment = Left,
        Parent = Top
    })

    -- Tabs
    local TabBar = New("Frame",{
        Size = UDim2.fromOffset(150,0),
        Position = UDim2.new(0,0,0,48),
        BackgroundColor3 = Theme.Secondary,
        Parent = Main
    })
    New("UICorner",{CornerRadius=UDim.new(0,16),Parent=TabBar})

    local TabLayout = New("UIListLayout",{Padding=UDim.new(0,6),Parent=TabBar})

    -- Pages
    local Pages = New("Frame",{
        Size = UDim2.new(1,-160,1,-58),
        Position = UDim2.fromOffset(160,58),
        BackgroundTransparency = 1,
        Parent = Main
    })

    -- Float toggle
    FloatBtn.MouseButton1Click:Connect(function()
        Open = not Open
        Tween(Main,0.35,{
            Size = Open and UDim2.fromOffset(600,400) or UDim2.fromOffset(0,0),
            BackgroundTransparency = Open and 0 or 1
        })
    end)

    -- Keyboard toggle
    UserInputService.InputBegan:Connect(function(i,gp)
        if not gp and i.KeyCode == Enum.KeyCode.RightShift then
            FloatBtn:Activate()
        end
    end)

    --=====================================================
    -- TAB
    --=====================================================

    function Window:CreateTab(name, icon)
        local Tab = {}

        local Page = New("Frame",{
            Size = UDim2.fromScale(1,1),
            BackgroundTransparency = 1,
            Visible = false,
            Parent = Pages
        })

        local PageLayout = New("UIListLayout",{Padding=UDim.new(0,8),Parent=Page})

        local TabBtn = New("TextButton",{
            Size = UDim2.fromOffset(140,36),
            BackgroundColor3 = Theme.Background,
            Text = "",
            Parent = TabBar
        })
        New("UICorner",{CornerRadius=UDim.new(0,10),Parent=TabBtn})

        IconModule.Image({
            Icon = icon or "lucide:box",
            Size = UDim2.fromOffset(18,18),
            Colors = {Theme.Text}
        }).IconFrame.Parent = TabBtn

        TabBtn.MouseButton1Click:Connect(function()
            for _,v in ipairs(Pages:GetChildren()) do
                if v:IsA("Frame") then v.Visible = false end
            end
            Page.Visible = true
        end)

        --=====================================================
        -- SECTION
        --=====================================================

        function Tab:CreateSection(title)
            local Section = {}

            local Holder = New("Frame",{
                Size = UDim2.new(1,0,0,0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Secondary,
                Parent = Page
            })
            New("UICorner",{CornerRadius=UDim.new(0,12),Parent=Holder})

            New("TextLabel",{
                Text = title,
                Font = Enum.Font.GothamBold,
                TextSize = 14,
                TextColor3 = Theme.Text,
                BackgroundTransparency = 1,
                Size = UDim2.new(1,-16,0,30),
                Position = UDim2.fromOffset(8,0),
                TextXAlignment = Left,
                Parent = Holder
            })

            local Content = New("Frame",{
                Position = UDim2.fromOffset(8,34),
                Size = UDim2.new(1,-16,0,0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = Holder
            })
            New("UIListLayout",{Padding=UDim.new(0,6),Parent=Content})

            -- LABEL
            function Section:AddLabel(text)
                New("TextLabel",{
                    Text = text,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextColor3 = Theme.Muted,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1,0,0,20),
                    TextXAlignment = Left,
                    Parent = Content
                })
            end

            -- BUTTON
            function Section:AddButton(text, cb)
                local b = New("TextButton",{
                    Size = UDim2.new(1,0,0,32),
                    BackgroundColor3 = Theme.Background,
                    Text = text,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextColor3 = Theme.Text,
                    Parent = Content
                })
                New("UICorner",{CornerRadius=UDim.new(0,8),Parent=b})
                b.MouseButton1Click:Connect(function()
                    if cb then cb() end
                end)
            end

            -- TOGGLE
            function Section:AddToggle(text, default, cb)
                local state = default
                local t = New("TextButton",{
                    Size = UDim2.new(1,0,0,32),
                    BackgroundColor3 = Theme.Background,
                    Text = text.." : "..(state and "ON" or "OFF"),
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextColor3 = Theme.Text,
                    Parent = Content
                })
                New("UICorner",{CornerRadius=UDim.new(0,8),Parent=t})

                t.MouseButton1Click:Connect(function()
                    state = not state
                    t.Text = text.." : "..(state and "ON" or "OFF")
                    if cb then cb(state) end
                end)
            end

            -- SLIDER
            function Section:AddSlider(text, min, max, default, cb)
                local value = default or min

                local holder = New("Frame",{
                    Size = UDim2.new(1,0,0,42),
                    BackgroundColor3 = Theme.Background,
                    Parent = Content
                })
                New("UICorner",{CornerRadius=UDim.new(0,8),Parent=holder})

                local label = New("TextLabel",{
                    Text = text..": "..value,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextColor3 = Theme.Text,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1,-16,0,20),
                    Position = UDim2.fromOffset(8,4),
                    TextXAlignment = Left,
                    Parent = holder
                })

                local bar = New("Frame",{
                    Size = UDim2.new(1,-16,0,6),
                    Position = UDim2.fromOffset(8,30),
                    BackgroundColor3 = Theme.Secondary,
                    Parent = holder
                })
                New("UICorner",{CornerRadius=UDim.new(1,0),Parent=bar})

                local fill = New("Frame",{
                    Size = UDim2.fromScale((value-min)/(max-min),1),
                    BackgroundColor3 = Theme.Accent,
                    Parent = bar
                })
                New("UICorner",{CornerRadius=UDim.new(1,0),Parent=fill})

                bar.InputBegan:Connect(function(i)
                    if i.UserInputType == Enum.UserInputType.MouseButton1 then
                        local x = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,0,1)
                        value = math.floor(min + (max-min)*x)
                        fill.Size = UDim2.fromScale(x,1)
                        label.Text = text..": "..value
                        if cb then cb(value) end
                    end
                end)
            end

            -- DROPDOWN
            function Section:AddDropdown(text, list, cb)
                local open = false
                local btn = New("TextButton",{
                    Size = UDim2.new(1,0,0,32),
                    BackgroundColor3 = Theme.Background,
                    Text = text,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextColor3 = Theme.Text,
                    Parent = Content
                })
                New("UICorner",{CornerRadius=UDim.new(0,8),Parent=btn})

                btn.MouseButton1Click:Connect(function()
                    open = not open
                    if open then
                        for _,v in ipairs(list) do
                            local opt = New("TextButton",{
                                Size = UDim2.new(1,0,0,28),
                                BackgroundColor3 = Theme.Secondary,
                                Text = v,
                                Font = Enum.Font.Gotham,
                                TextSize = 13,
                                TextColor3 = Theme.Text,
                                Parent = Content
                            })
                            New("UICorner",{CornerRadius=UDim.new(0,8),Parent=opt})
                            opt.MouseButton1Click:Connect(function()
                                btn.Text = text..": "..v
                                if cb then cb(v) end
                            end)
                        end
                    end
                end)
            end

            -- KEYBIND
            function Section:AddKeybind(text, defaultKey, cb)
                local key = defaultKey
                local btn = New("TextButton",{
                    Size = UDim2.new(1,0,0,32),
                    BackgroundColor3 = Theme.Background,
                    Text = text..": "..key.Name,
                    Font = Enum.Font.Gotham,
                    TextSize = 13,
                    TextColor3 = Theme.Text,
                    Parent = Content
                })
                New("UICorner",{CornerRadius=UDim.new(0,8),Parent=btn})

                btn.MouseButton1Click:Connect(function()
                    btn.Text = "Press a key..."
                    local conn
                    conn = UserInputService.InputBegan:Connect(function(i)
                        if i.KeyCode ~= Enum.KeyCode.Unknown then
                            key = i.KeyCode
                            btn.Text = text..": "..key.Name
                            conn:Disconnect()
                        end
                    end)
                end)

                UserInputService.InputBegan:Connect(function(i,gp)
                    if not gp and i.KeyCode == key then
                        if cb then cb() end
                    end
                end)
            end

            return Section
        end

        return Tab
    end

    return Window
end

return TOBA
