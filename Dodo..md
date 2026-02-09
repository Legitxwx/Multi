```lua
local TOBA = loadstring(game:HttpGet("https://raw.githubusercontent.com/Legitxwx/Multi/refs/heads/main/Kp.lua"))()

local Window = TOBA:CreateWindow({
    Title = "TOBA Library"
})

local MainTab = Window:CreateTab("Main", "lucide:home")
local Section = MainTab:CreateSection("Core")

Section:AddLabel("Welcome to TOBA")
Section:AddButton("Print Hello", function()
    print("Hello TOBA")
end)

Section:AddToggle("God Mode", false, function(v)
    print("Toggle:", v)
end)

Section:AddSlider("Speed", 1, 100, 16, function(v)
    print("Speed:", v)
end)

Section:AddDropdown("Weapon", {"Sword","Gun","Bow"}, function(v)
    print("Selected:", v)
end)

Section:AddKeybind("Panic Key", Enum.KeyCode.P, function()
    print("Pressed P")
end)
```
