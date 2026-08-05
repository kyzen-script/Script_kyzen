------ scrip gg3 full của kyzen
local TS = game:GetService("TweenService")
local Plrs = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LP = Plrs.LocalPlayer

print("Anti AFK đã lên")
-- AntiAFK.lua (LocalScript)
-- Đặt trong StarterPlayer > StarterPlayerScripts
-- Mô phỏng input định kỳ để tránh bị kick do AFK trong game của bạn

local VirtualUser = game:GetService("VirtualUser")
local Players = game:GetService("Players")

local player = Players.LocalPlayer

Players.LocalPlayer.Idled:Connect(function()
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())
print("[AntiAFK] Đã gửi input giả lúc " .. os.date("%H:%M:%S"))
end)

print("đã chạy xong phần Anti AFK của gg2")

local Net = require(
    game:GetService("ReplicatedStorage")
        :WaitForChild("SharedModules")
        :WaitForChild("Networking")
)

local oldFire
oldFire = hookfunction(Net.AntiAfk.RequestHop.Fire, function(self, ...)
    -- Kiểm tra: Nếu lệnh Fire này xuất phát từ đúng thằng AntiAfk thì mới chặn
    if self == Net.AntiAfk.RequestHop then
        return -- Chặn im lặng
    end
    
    -- Nếu là các hành động khác (như trồng cây, thu hoạch, mua đồ...), nhả lại cho game chạy bình thường
    return oldFire(self, ...)
end)

print("Bot Kyzen👑: Đã chặn AFK thông minh, không còn lỗi trồng cây!")


local function safeRequire(module)
    if not module then return nil end
    local success, result = pcall(function() return require(module) end)
    if not success then
        warn("Error requiring module: "..tostring(module).. " got error: "..tostring(result))
        return nil
    end
    return result
end

local SharedModules = RS:WaitForChild("SharedModules", 10)
local NetworkingModuleObj = SharedModules and SharedModules:FindFirstChild("Networking")
local Flags = SharedModules and SharedModules:FindFirstChild("Flags")
local StealFlagsObj = Flags and Flags:FindFirstChild("StealFlags")
local FruitValueCalcObj = SharedModules and SharedModules:FindFirstChild("FruitValueCalc")

local NetworkModule = safeRequire(NetworkingModuleObj)
local StealFlagsModule = safeRequire(StealFlagsObj)
local FruitValueCalcModule = safeRequire(FruitValueCalcObj)

local Gardens = workspace:WaitForChild("Gardens", 10)
local PlayerScripts = LP:WaitForChild("PlayerScripts", 10)
local Controllers = PlayerScripts and PlayerScripts:WaitForChild("Controllers", 10)
local PlantLifecycleHandler = Controllers and Controllers:WaitForChild("PlantLifecycleHandler", 10)
local PlantCycleModule = safeRequire(PlantLifecycleHandler)
local Night = RS:WaitForChild("Night", 10)

local PurchaseSeeds = NetworkModule and NetworkModule.SeedShop and NetworkModule.SeedShop.PurchaseSeed
local SeedsStock = RS:FindFirstChild("StockValues") and RS.StockValues:FindFirstChild("SeedShop") and RS.StockValues.SeedShop:FindFirstChild("Items")

local PurchaseGears = NetworkModule and NetworkModule.GearShop and NetworkModule.GearShop.PurchaseGear
local GearsStock = RS:FindFirstChild("StockValues") and RS.StockValues:FindFirstChild("GearShop") and RS.StockValues.GearShop:FindFirstChild("Items")

local PurchaseCrates = NetworkModule and NetworkModule.CrateShop and NetworkModule.CrateShop.PurchaseCrate
local CratesStock = RS:FindFirstChild("StockValues") and RS.StockValues:FindFirstChild("CrateShop") and RS.StockValues.CrateShop:FindFirstChild("Items")

local prices = {}
local playerdata = nil
for i, v in pairs(getgc()) do
    if type(v) == "function" then
        local success, matchStr = pcall(function() return debug.info(v, "s") end)
        if success and matchStr and matchStr:match("RestockStoreController") then
            pcall(function()
                local up3 = debug.getupvalue(v, 3)
                local up9 = debug.getupvalue(v, 9)
                if type(up3) == "table" then table.insert(prices, up3) end
                if type(up9) == "table" and up9.Data then playerdata = up9 end
            end)
        end
    end
end

local CurrentTween = nil
local SelectedCrops = {}
local SelectedShopItems = { ["Seed"] = {}, ["Gear"] = {}, ["Crate"] = {}, ["Pet"] = {} }
local SelSeeds = {}

local function TeleportTo(cframe, speed)
    local char = LP.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    local dist = (hrp.Position - cframe.Position).Magnitude
    local time = dist / (speed or 50)
    local tw = TS:Create(hrp, TweenInfo.new(time, Enum.EasingStyle.Linear), {CFrame = cframe})
    CurrentTween = tw
    tw:Play()
    tw.Completed:Wait()
    CurrentTween = nil
end

local function GetMyPlots()
    local plots = {}
    if workspace:FindFirstChild("Gardens") then
        for i=1,8 do
            local p = workspace.Gardens:FindFirstChild("Plot"..i)
            if p and p:GetAttribute("OwnerUserId") == LP.UserId then
                table.insert(plots, p)
            end
        end
    end
    return plots
end

local function getOwnerPlot()
    if not Gardens then return nil end
    for _, plot in pairs(Gardens:GetChildren()) do
        if plot and (plot:GetAttribute("Owner") == LP.Name or plot:GetAttribute("OwnerUserId") == LP.UserId) then
            return plot
        end
    end
    return nil
end

local function canSteal(player)
    if not player then return false end
    local suc, result = pcall(function() return player:GetAttribute("IsInOwnGarden") end)
    if not suc then return false end
    return result or false
end

local function LerpTeleportTo(hrp, startCFrame, targetCFrame, speed)
    if not targetCFrame or not startCFrame or not hrp then return end
    local distance = (targetCFrame.Position - startCFrame.Position).Magnitude
    local duration = distance / (speed or 33.8)
    local con
    local elp = 0

    pcall(function()
        con = RunService.RenderStepped:Connect(function(dt)
            pcall(function()
                elp = elp + dt
                if elp >= duration then
                    if hrp and hrp.Parent ~= nil then hrp.CFrame = targetCFrame end
                    if con then con:Disconnect() end
                    return
                end
                local alpha = elp / duration
                if hrp and hrp.Parent ~= nil then
                    hrp.CFrame = startCFrame:Lerp(targetCFrame, alpha)
                else
                    if con then con:Disconnect() end
                    return
                end
            end)
        end)
    end)
    local waitStart = tick()
    while con and con.Connected and tick() - waitStart < duration + 2 do task.wait() end
    if con and con.Connected then pcall(function() con:Disconnect() end) end
end

local function isNightTime()
    if not Night or not Night:IsA("BoolValue") then return false end
    return Night.Value == true
end

local function getDecay(model)
    if not PlantCycleModule then return 0 end
    local success, Entries = pcall(function() return PlantCycleModule:GetActiveEntries() end)
    if not success or type(Entries) ~= "table" then return 0 end

    for plantid, planttable in pairs(Entries) do
        local found = false
        local decayValue = 0
        pcall(function()
            if planttable and planttable.Model == model then
                local a, b = string.match(plantid, "^(%d+)_(.+)$")
                if a and b then
                    local decaySuccess, decay = pcall(function()
                        return PlantCycleModule:GetDecayAlpha(tonumber(a), b)
                    end)
                    if decaySuccess then
                        decayValue = decay or 0
                        found = true
                    end
                end
            end
        end)
        if found then return decayValue end
    end
    return 0
end

local function getBestPlant(targetUserId)
    local best
    local bestnumber = -1
    if not Gardens then return best, bestnumber end

    for _, plot in pairs(Gardens:GetChildren()) do
        if plot and plot:IsA("Model") then
            local Plants = plot:FindFirstChild("Plants")
            if Plants then
                for _, model in pairs(Plants:GetChildren()) do
                    if model and model:IsA("Model") then
                        local Fruits = model:FindFirstChild("Fruits")
                        if Fruits then
                            for _, fruit in pairs(Fruits:GetChildren()) do
                                if fruit and fruit:IsA("Model") then
                                    local seedName = model:GetAttribute("SeedName") or model:GetAttribute("CorePartName")
                                    local plantid = model:GetAttribute("PlantId")
                                    local ownerUserId = model:GetAttribute("UserId")
                                    
                                    if tonumber(ownerUserId) == LP.UserId then continue end
                                    if targetUserId and tonumber(ownerUserId) ~= tonumber(targetUserId) then continue end
                                    
                                    if seedName and plantid and StealFlagsModule and StealFlagsModule.IsPlantStealable then
                                        if StealFlagsModule.IsPlantStealable(seedName) then
                                            local targetplayer = Plrs:GetPlayerByUserId(tonumber(ownerUserId))
                                            if targetplayer and not canSteal(targetplayer) then
                                                local mutation = fruit:GetAttribute("Mutation") or ""
                                                local sizeMultiplier = fruit:GetAttribute("SizeMulti") or 1
                                                local decayAlpha = getDecay(model)
                                                
                                                if FruitValueCalcModule then
                                                    local calcSuccess, value = pcall(function()
                                                        return FruitValueCalcModule(seedName, sizeMultiplier, mutation, LP, decayAlpha)
                                                    end)
                                                    
                                                    if calcSuccess and value and value > bestnumber then
                                                        bestnumber = value
                                                        best = model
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
            end
        end
    end
    return best, bestnumber
end

local function performSteal(model)
    local ownerId = tonumber(model:GetAttribute("UserId"))
    local plantId = model:GetAttribute("PlantId")
    local fruitId = model:GetAttribute("FruitId") or ""
    
    if not ownerId or type(plantId) ~= "string" or type(fruitId) ~= "string" then return end
    
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local ownerPlot = getOwnerPlot()
    local plotsizeref = ownerPlot and ownerPlot:FindFirstChild("PlotSizeReference")
    if not plotsizeref then return end
    
    local oldPos = plotsizeref.CFrame
    local basePart = model:FindFirstChildWhichIsA("BasePart")
    if not basePart then return end
    
    local target = basePart.CFrame + Vector3.new(0, 3, 0)
    LerpTeleportTo(hrp, oldPos, target, 33.8)
    task.wait(1)

    if NetworkModule and NetworkModule.Steal then
        pcall(function() NetworkModule.Steal.BeginSteal:Fire(ownerId, plantId, fruitId) end)
        pcall(function() NetworkModule.Steal.CompleteSteal:Fire() end)
    end

    task.wait(1)
    LerpTeleportTo(hrp, target, oldPos, 33.8)
end

local redzlib = loadstring(game:HttpGet("https://raw.githubusercontent.com/daucobonhi/UiRedzV5/refs/heads/main/DemoUi.lua"))()
local Windows = redzlib:MakeWindow({
    Title = "Kyzen Hub",  
    SubTitle = "By Team Nyx",  
    SaveFolder = "KyzenConfig"
})

-- ==========================================
-- 🌸 TẠO NÚT THU NHỎ (LOGO REDZ HUB)
-- ==========================================
-- 1. Gọi API của Redz Hub để tạo nút cơ bản (Size 50, Tròn xoe)
Windows:AddMinimizeButton({
    Button = { 
        Image = "rbxassetid://105468345186897", 
        BackgroundTransparency = 0,
        Size = UDim2.new(0, 50, 0, 50) 
    },  
    Corner = { 
        CornerRadius = UDim.new(1, 0) 
    }
})

-- 2. ĐOẠN CODE "HACK" ĐỂ CHÈN VIỀN HỒNG NEON
task.spawn(function()
    local CoreGui = game:GetService("CoreGui")
    local targetImage = "rbxassetid://105468345186897"
    local logoBtn = nil

    -- Quét tìm cái Logo vừa được Redz Hub tạo ra (quét tối đa 2 giây để tránh lag)
    for i = 1, 20 do
        for _, obj in ipairs(CoreGui:GetDescendants()) do
            -- Tìm đúng cái ImageButton có chứa ID ảnh của bạn
            if obj:IsA("ImageButton") and obj.Image == targetImage then
                logoBtn = obj
                break
            end
        end
        
        if logoBtn then break end
        task.wait(0.1) -- Nếu chưa thấy thì đợi 0.1s rồi tìm lại
    end

    -- Nếu tìm thấy, lập tức nhét cái viền hồng vào
    if logoBtn then
        -- Chống trùng lặp (lỡ nó chạy 2 lần)
        if not logoBtn:FindFirstChild("PinkStroke") then
            local Stroke = Instance.new("UIStroke")
            Stroke.Name = "PinkStroke"
            Stroke.Color = Color3.fromRGB(255, 105, 180) -- Hot Pink
            Stroke.Thickness = 2.5
            Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            Stroke.Parent = logoBtn
            print("🌸 Đã hack viền hồng thành công vào Logo Redz Hub!")
        end
    else
        warn("❌ Không tìm thấy Logo để chèn viền hồng!")
    end
end)


local Tabs = {}

local TabIcons = {
    ["Info"] = "rbxassetid://124560466474914",
    ["Main"] = "rbxassetid://98755624629571",
    ["Steal"] = "rbxassetid://137726256442333",
    ["Player"] = "rbxassetid://81589895647169",
    ["Shop"] = "rbxassetid://128420521375441",
    ["Misc"] = "rbxassetid://135684703553372",
    ["Server"] = "rbxassetid://92188766517878",
    ["Create And Egg"] = "rbxassetid://117851493400222"
}

local Tabs = {}
for _, name in ipairs({"Info", "Main", "Steal", "Player", "Shop", "Misc", "Server", "Create And Egg"}) do 
    Tabs[name] = Windows:MakeTab({
        name,
        TabIcons[name] ~= "" and TabIcons[name] or nil
    }) 
end

Tabs["Setting"] = Windows:MakeTab({
    "Setting",
    "rbxassetid://80758916183665"
})

Tabs.Info:AddSection("Social Info")
Tabs.Info:AddButton({Name = "Discord", Callback = function() setclipboard("https://discord.gg/4ZCcaArzR") end}) 
Tabs.Info:AddButton({Name = "TikTok", Callback = function() setclipboard("tiktok.com/@kyzen.script") end})

local Crops = {
    "Carrot",
    "Strawberry",
    "Blueberry",
    "Tulip",
    "Tomato",
    "Apple",
    "Bamboo",
    "Corn",
    "Cactus",
    "Pineapple",
    "Mushroom",
    "Green Bean",
    "Banana",
    "Grape",
    "Coconut",
    "Mango",
    "Acorn",
    "Cherry",
    "Dragon Fruit",
    "Dragon's Breath",
    "Moon Bloom",
    "Poison Apple",
    "Pomegranate",
    "Sunflower",
    "Venus Fly Trap",
    "Hypno Bloom",

    -- Update mới
    "Fire Fern",
    "Rocket Pop",
    "Star Fruit",
    "Sun Bloom"
}

Tabs.Main:AddSection("Harvest")
getgenv().HarvestDelay = 1
Tabs.Main:AddSlider({Name = "Delay Harvest & Sell (s)", Min = 0.1, Max = 5, Increase = 0.1, Default = 1, Callback = function(v) getgenv().HarvestDelay = v end})
Tabs.Main:AddDropdown({Name = "Select Fruit", Default = {}, Options = Crops, MultiSelect = true, Callback = function(v) SelectedCrops = v end})

Tabs.Main:AddToggle({Name = "Auto Harvest Selected", Default = false, Callback = function(v)
    getgenv().AH = v
    if v then
        task.spawn(function()
            while getgenv().AH do
                local plots = GetMyPlots()
                for _, plot in ipairs(plots) do
                    if not getgenv().AH then break end
                    for _, obj in ipairs(plot:GetDescendants()) do
                        if not getgenv().AH then break end
                        if obj.Name == "HarvestPart" and table.find(SelectedCrops, obj.Parent.Name) then
                            local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                            if prompt and prompt.Enabled then
                                local plant = obj.Parent
                                local id = plant:GetAttribute("PlantId")
                                local fruitid = plant:GetAttribute("FruitId") or ""
                                if id and NetworkModule and NetworkModule.Garden and NetworkModule.Garden.CollectFruit then
                                    NetworkModule.Garden.CollectFruit:Fire(id, fruitid)
                                    task.wait(0.05)
                                end
                            end
                        end
                    end
                end
               task.wait(getgenv().HarvestDelay) 
            end
        end)
    end
end})

Tabs.Main:AddToggle({Name = "Auto Harvest All", Default = false, Callback = function(v)
    getgenv().AHA = v
    if v then
        task.spawn(function()
            while getgenv().AHA do
                local plots = GetMyPlots()
                for _, plot in ipairs(plots) do
                    if not getgenv().AHA then break end
                    for _, obj in ipairs(plot:GetDescendants()) do
                        if not getgenv().AHA then break end
                        if obj.Name == "HarvestPart" then
                            local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                            if prompt and prompt.Enabled then
                                local plant = obj.Parent
                                local id = plant:GetAttribute("PlantId")
                                local fruitid = plant:GetAttribute("FruitId") or ""
                                if id and NetworkModule and NetworkModule.Garden and NetworkModule.Garden.CollectFruit then
                                    NetworkModule.Garden.CollectFruit:Fire(id, fruitid)
                                    task.wait(0.05)
                                end
                            end
                        end
                    end
                end
                task.wait(getgenv().HarvestDelay)
            end
        end)
    end
end})

Tabs.Main:AddSection("Sell")
Tabs.Main:AddButton({Name = "Sell All", Callback = function()
    pcall(function() 
        if NetworkModule and NetworkModule.NPCS and NetworkModule.NPCS.SellAll then NetworkModule.NPCS.SellAll:Fire()
        elseif NetworkModule and NetworkModule.NPCs and NetworkModule.NPCs.SellAll then NetworkModule.NPCs.SellAll:Fire() end
    end)
end})

Tabs.Main:AddToggle({Name = "Auto Sell All", Default = false, Callback = function(v)
    getgenv().AS = v
    if v then
        task.spawn(function()
            while getgenv().AS do
                pcall(function()
                    if NetworkModule and NetworkModule.NPCS and NetworkModule.NPCS.SellAll then NetworkModule.NPCS.SellAll:Fire()
                    elseif NetworkModule and NetworkModule.NPCs and NetworkModule.NPCs.SellAll then NetworkModule.NPCs.SellAll:Fire() end
                end)
                task.wait(getgenv().HarvestDelay)                                
            end
        end)
    end
end})

local function GetP() 
    local n={} for _,p in ipairs(Plrs:GetPlayers()) do if p~=LP then table.insert(n,p.Name) end end return n 
end

Tabs.Steal:AddSection("Steal Actions")
getgenv().StealDelay = 3
Tabs.Steal:AddSlider({Name = "Delay Steal (s)", Min = 0.1, Max = 5, Increase = 0.1, Default = 3, Callback = function(v) getgenv().StealDelay = v end})
local DropP1 = Tabs.Steal:AddDropdown({Name = "Choose Player to Steal", Default = {}, Options = GetP(), MultiSelect = false, Callback = function(v) getgenv().TStl = v end})

Tabs.Steal:AddToggle({Name = "Auto Steal (Target)", Default = false, Callback = function(v)
    getgenv().AStl = v
    if v then
        task.spawn(function()
            while getgenv().AStl do
                if isNightTime() then
                    local targetPlayer = Plrs:FindFirstChild(getgenv().TStl or "")
                    if targetPlayer then
                        local best, val = getBestPlant(targetPlayer.UserId)
                        if best then performSteal(best) end
                    end
                end
                task.wait(getgenv().StealDelay)                                
            end
        end)
    end
end})

Tabs.Steal:AddToggle({Name = "Auto Steal Best (All)", Default = false, Callback = function(v)
    getgenv().StlAll = v
    if v then
        task.spawn(function()
            while getgenv().StlAll do
                if isNightTime() then
                    local best, val = getBestPlant()
                    if best then performSteal(best) end
                end
                task.wait(getgenv().StealDelay)
            end
        end)
    end
end})

Tabs.Steal:AddSection("Protect Garden")
Tabs.Steal:AddToggle({Name = "Auto Fling Player", Default = false, Callback = function(v) getgenv().AFling = v end})

Tabs.Steal:AddToggle({Name = "Auto Fling Player Near", Default = false, Callback = function(v) getgenv().AFlingN = v end})
local DropP2 = Tabs.Steal:AddDropdown({Name = "Select Player to Fling", Default = {}, Options = GetP(), MultiSelect = false, Callback = function(v) getgenv().TPro = v end})

task.spawn(function() 
    while task.wait(30) do pcall(function() 
        local p = GetP()
        if DropP1 and DropP1.SetOptions then DropP1:SetOptions(p) DropP2:SetOptions(p) end 
    end) end 
end)

Tabs.Player:AddSection("Player Stats")
Tabs.Player:AddSlider({Name = "Speed Up", Min = 16, Max = 30, Increase = 1, Default = 16, Callback = function(v) if LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid.WalkSpeed = v end end})
Tabs.Player:AddSlider({Name = "Jumpower Up", Min = 50, Max = 75, Increase = 1, Default = 2, Callback = function(v) if LP.Character and LP.Character:FindFirstChild("Humanoid") then LP.Character.Humanoid.UseJumpPower, LP.Character.Humanoid.JumpPower = true, v end end})

Tabs.Player:AddSection("Event Actions")
Tabs.Player:AddDropdown({Name = "Select Event Items", Default = {}, Options = {"Gold Seed", "Rainbow Seed", "Mega Seed"}, MultiSelect = true, Callback = function(v) SelSeeds = v end})
Tabs.Player:AddToggle({Name = "Auto Collect Event", Default = false, Callback = function(v)
    getgenv().ACS = v
    if not v and CurrentTween then CurrentTween:Cancel() end
    if v then task.spawn(function()
        while getgenv().ACS do
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, o in ipairs(workspace:GetDescendants()) do
                    if not getgenv().ACS then break end
                    if table.find(SelSeeds, o.Name) or SelSeeds[o.Name] then
                        local tCF = o:IsA("BasePart") and o.CFrame or (o:IsA("Model") and o.PrimaryPart and o:GetPivot())
                        if tCF then
                            TeleportTo(tCF, 50)
                            if getgenv().ACS then
                                local prompt = o:FindFirstChildOfClass("ProximityPrompt")
                                if prompt then fireproximityprompt(prompt) end
                                task.wait(0.2)
                            end
                        end
                    end
                end
            end
            task.wait(7)
        end
    end) end
end})

Tabs.Shop:AddSection("Seeds") 
getgenv().ShopDelay = 0.05
Tabs.Shop:AddSlider({Name = "Delay Auto Buy (s)", Min = 0.1, Max = 5, Increase = 0.1, Default = 0.1, Callback = function(v) getgenv().ShopDelay = v end})
Tabs.Shop:AddDropdown({Name = "Select Seed", Default = {}, Options = Crops, MultiSelect = true, Callback = function(v) SelectedShopItems["Seed"] = v end})
Tabs.Shop:AddToggle({Name = "Toggle Auto Buy Seed", Default = false, Callback = function(v) getgenv().ABSeed = v end})

Tabs.Shop:AddSection("Gears") 
Tabs.Shop:AddDropdown({Name = "Select Gear", Default = {}, Options = {"Common Watering Can", "Hello Sign", "Basic Pot", "Trowel", "Uncommon Sprinkler", "Rare Sprinkler", "Legendary Sprinkler", "Super Sprinkler", "Jump Mushroom", "Speed Mushroom", "Lantern", "Supersize Mushroom", "Gnome", "Flashbang", "Invisibility Mushroom", "Teleporter", "Wheelbarrow", "Super Watering Can"}, MultiSelect = true, Callback = function(v) SelectedShopItems["Gear"] = v end})
Tabs.Shop:AddToggle({Name = "Toggle Auto Buy Gear", Default = false, Callback = function(v) getgenv().ABGear = v end})

Tabs.Shop:AddSection("Crates")
Tabs.Shop:AddDropdown({Name = "Select Crate", Default = {}, Options = {"Common Crate", "Uncommon Crate", "Rare Crate", "Epic Crate", "Legendary Crate"}, MultiSelect = true, Callback = function(v) SelectedShopItems["Crate"] = v end})
Tabs.Shop:AddToggle({Name = "Toggle Auto Buy Crate", Default = false, Callback = function(v) getgenv().ABCrate = v end})

Tabs.Shop:AddSection("Pets")

Tabs.Shop:AddDropdown({
    Name = "Select Pet",
    Default = {},
    Options = {
        "Dog",
        "Golden Lab",
        "Bunny",
        "Black Bunny",
        "Chicken",
        "Rooster",
        "Cat",
        "Orange Tabby",
        "Deer",
        "Pig",
        "Cow",
        "Monkey",
        "Robin",
        "Bee",
        "Honey Bee",
        "Queen Bee",
        "Dragonfly",
        "Butterfly",
        "Frog",
        "Snail",
        "Turtle",
        "Duck",
        "Kiwi",
        "Owl",
        "Crow",
        "Raccoon",
        "Bear",
        "Red Fox",
        "Unicorn",
        "Gold",
        "Firefly"
    },
    MultiSelect = true,
    Callback = function(v)
        SelectedShopItems["Pet"] = v
    end
})
Tabs.Shop:AddToggle({Name = "Toggle Auto Buy Pet", Default = false, Callback = function(v)
    getgenv().ABPet = v
    if not v and CurrentTween then CurrentTween:Cancel() end
    if v then
        task.spawn(function()
            while getgenv().ABPet do
                if workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("WildPetSpawns") then
                    for _, petModel in ipairs(workspace.Map.WildPetSpawns:GetChildren()) do
                        if not getgenv().ABPet then break end
                        local pName = petModel:GetAttribute("PetName")
                        if pName and (table.find(SelectedShopItems["Pet"], pName) or SelectedShopItems["Pet"][pName]) then
                            local root = petModel:FindFirstChild("RootPart")
                            if root then
                                local prompt = root:FindFirstChild("BuyPrompt") or root:FindFirstChildOfClass("ProximityPrompt")
                                if prompt and prompt.Enabled then
                                    TeleportTo(root.CFrame, 50)
                                    if getgenv().ABPet then fireproximityprompt(prompt) task.wait(0.1) end
                                end
                            end
                        end
                    end
                end
                task.wait(3)
            end
        end)
    end
end})

task.spawn(function()
    while task.wait(getgenv().ShopDelay) do
            if getgenv().ABSeed and SeedsStock and PurchaseSeeds then
            for _, seed in pairs(SeedsStock:GetChildren()) do
                if seed and seed:IsA("ValueBase") and seed.Value > 0 then
                    if table.find(SelectedShopItems["Seed"], seed.Name) or SelectedShopItems["Seed"][seed.Name] then
                        pcall(function() PurchaseSeeds:Fire(seed.Name) end)
                    end
                end
            end
        end
        if getgenv().ABGear and GearsStock and PurchaseGears then
            for _, gear in pairs(GearsStock:GetChildren()) do
                if gear and gear:IsA("ValueBase") and gear.Value > 0 then
                    if table.find(SelectedShopItems["Gear"], gear.Name) or SelectedShopItems["Gear"][gear.Name] then
                        pcall(function() PurchaseGears:Fire(gear.Name) end)
                    end
                end
            end
        end
        if getgenv().ABCrate and CratesStock and PurchaseCrates then
            for _, crate in pairs(CratesStock:GetChildren()) do
                if crate and crate:IsA("ValueBase") and crate.Value > 0 then
                    if table.find(SelectedShopItems["Crate"], crate.Name) or SelectedShopItems["Crate"][crate.Name] then
                        pcall(function() PurchaseCrates:Fire(crate.Name) end)
                    end
                end
            end
        end
    end
end)

Tabs.Misc:AddSection("Miscellaneous")

-- 1. NÚT CHỈNH ĐỒ HỌA THÀNH ĐẤT SÉT (Mức cơ bản)
Tabs.Misc:AddButton({Name = "Anti Lag (Đồ họa Plastic)", Callback = function()
    pcall(function()
        settings().Rendering.QualityLevel = 1
        game.Lighting.GlobalShadows = false
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.Material = Enum.Material.Plastic; v.Reflectance = 0
            elseif v:IsA("Decal") or v:IsA("Texture") then v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled = false end
        end
    end)
end})

-- 2. TÍNH NĂNG MỚI: ẨN VƯỜN HÀNG XÓM (Tối ưu Max FPS)
getgenv().HiddenPlots = getgenv().HiddenPlots or {} 

Tabs.Misc:AddToggle({Name = "Hide Other Gardens (Anti Lag Pro)", Default = false, Callback = function(v)
    local lp = game:GetService("Players").LocalPlayer
    local Lighting = game:GetService("Lighting")
    local gardens = workspace:FindFirstChild("Gardens")

    if not gardens then 
        print("❌ Lỗi: Không tìm thấy thư mục 'Gardens'!")
        return 
    end

    if v then
        -- TRẠNG THÁI BẬT: Đem vườn người khác giấu vào Lighting
        local myPlotId = tostring(lp:GetAttribute("PlotId"))
        
        for _, plot in ipairs(gardens:GetChildren()) do
            local plotId = plot.Name:match("Plot(.+)")
            
            if plotId and plotId ~= myPlotId then
                getgenv().HiddenPlots[plot] = plot.Parent -- Lưu lại vị trí cũ
                plot.Parent = Lighting -- Đưa vào kho
            end
        end
        print("✅ Đã cất giấu vườn hàng xóm để giảm lag!")
    else
        -- TRẠNG THÁI TẮT: Lấy từ Lighting trả về Workspace
        for plot, originalParent in pairs(getgenv().HiddenPlots) do
            if plot and originalParent then
                plot.Parent = originalParent
            end
        end
        table.clear(getgenv().HiddenPlots) -- Dọn sạch túi nhớ
        print("✅ Đã khôi phục vườn hàng xóm!")
    end
end})

-- 3. CHẾ ĐỘ TREO MÁY MÀN HÌNH ĐEN (Tiết kiệm Pin)
local BSGui
Tabs.Misc:AddToggle({Name = "Black Screen", Default = false, Callback = function(v)
    if not BSGui then 
        BSGui = Instance.new("ScreenGui")
        BSGui.Name = "Kyzen_BlackScreen"
        BSGui.DisplayOrder = 9999 -- Chỉnh lên 9999 để chắc chắn nó che hết mọi thứ
        BSGui.IgnoreGuiInset = true 
        BSGui.Parent = game:GetService("CoreGui")
        
        local f = Instance.new("Frame", BSGui) 
        f.Size = UDim2.new(1, 0, 1, 0)
        f.BackgroundColor3 = Color3.new(0, 0, 0) 
        f.BorderSizePixel = 0
    end
    BSGui.Enabled = v
end})

Tabs.Misc:AddToggle({Name = "Auto Executor (Auto Load)", Default = false, Callback = function(v)
    local path = "autoexec/KyzenHub_AutoLoad.lua"
    local scriptToExecute = 'loadstring(game:HttpGet("https://api.luacrack.site/files/v4/loaders/f25b62e4211d0052cb2c1c00f5c8d87b.lua"))()' 
    if v then pcall(function() writefile(path, scriptToExecute) end)
    else pcall(function() if isfile(path) then delfile(path) end end) end
end})

Tabs.Misc:AddButton({Name = "Delete All Tree / Plant", Callback = function()
    for _, v in pairs(workspace:GetDescendants()) do
        if v.Name:match("Tree") or v.Name:match("Plant") then pcall(function() v:Destroy() end) end
    end
end})

Tabs.Setting:AddSection("Moon Tracker")
local MoonParagraph = Tabs.Setting:AddParagraph({Title = "Thời Gian Xuất Hiện Mặt Trăng", Content = "Đang tính toán chu kỳ..."})

local sum = 600 
local moonChances = {
    {Name = "Rainbow Moon", Chance = 6},
    {Name = "Gold Moon", Chance = 13},
    {Name = "Blood Moon", Chance = 2},
    {Name = "Moon", Chance = 79}
}

local function getMoonType(cycleID, order)
    local rng = Random.new(cycleID * 1000 + order)
    local roll = rng:NextNumber() * 100
    local sum2 = 0
    for _, moon in ipairs(moonChances) do
        sum2 = sum2 + moon.Chance
        if roll <= sum2 then return moon.Name end
    end
    return "Moon" 
end

local function formatCountdown(seconds)
    if seconds <= 0 then return "Đang hoạt động!" end
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = math.floor(seconds % 60)
    if h > 0 then return string.format("%dH %dm %ds", h, m, s)
    elseif m > 0 then return string.format("%dm %ds", m, s)
    else return string.format("%ds", s) end
end

task.spawn(function()
    while task.wait(1) do
        local now = os.time()
        local currentCycle = math.floor(now / sum)
        local nextMoons = { ["Moon"] = nil, ["Gold Moon"] = nil, ["Rainbow Moon"] = nil, ["Blood Moon"] = nil }
        
        for c = currentCycle, currentCycle + 2000 do
            local mType = getMoonType(c, 3)
            if nextMoons[mType] == nil then nextMoons[mType] = c end
            local foundAll = true
            for _, v in pairs(nextMoons) do if v == nil then foundAll = false; break end end
            if foundAll then break end
        end
        
        local resultText = ""
        local displayOrder = {"Moon", "Gold Moon", "Rainbow Moon", "Blood Moon"}
        for _, name in ipairs(displayOrder) do
            local targetCycle = nextMoons[name]
            local timeString = "Không rõ"
            if targetCycle then
                if targetCycle == currentCycle then
                    local timeRemaining = ((targetCycle + 1) * sum) - now
                    timeString = "Active (" .. formatCountdown(timeRemaining) .. ")"
                else
                    local timeUntil = (targetCycle * sum) - now
                    timeString = formatCountdown(timeUntil)
                end
            end
            resultText = resultText .. string.format("%s: %s\n", name, timeString)
        end
        resultText = resultText:sub(1, -2)
        
        pcall(function() MoonParagraph:SetParagraph({Title = "Thời Gian Xuất Hiện Mặt Trăng", Content = resultText}) end)
    end
end)

task.spawn(function()    
    while not Windows do task.wait(0.5) end

    local TeleportService = game:GetService("TeleportService")
    local HttpService = game:GetService("HttpService")
  
    local SelectedHopPet = ""
    local PetList = {"Firefly", "Dragonfly", "Raccoon", "Unicorn"}
    
    local ServerTab = Tabs.Server
            
    ServerTab:AddSection("Server Options")

    ServerTab:AddButton({
        Name = "Rejoin Server",
        Callback = function()
            task.spawn(function()
                pcall(function()
                    if #Plrs:GetPlayers() <= 1 then
                        TeleportService:Teleport(game.PlaceId, LP)
                    else
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
                    end
                end)
            end)
        end
    })

    ServerTab:AddButton({
        Name = "Hop New Server",
        Callback = function()
            task.spawn(function()
                pcall(function()
                    local req = request or http_request or (syn and syn.request)
                    if not req then 
                        TeleportService:Teleport(game.PlaceId, LP)
                        return 
                    end
                    
                    local res = req({Url = string.format("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Desc&limit=100", game.PlaceId)})
                    if not res or not res.Body then return end
                    
                    local body = HttpService:JSONDecode(res.Body)
                    local servers = {}
                    if body and body.data then
                        for _, v in pairs(body.data) do
                            if type(v) == "table" and v.playing and v.maxPlayers and v.playing < v.maxPlayers and v.id ~= game.JobId then
                                table.insert(servers, v.id)
                            end
                        end
                    end
                    
                    if #servers > 0 then
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LP)
                    else                 
                        TeleportService:Teleport(game.PlaceId, LP)
                    end
                end)
            end)
        end
    })
   
    ServerTab:AddSection("Server Hop Pet")
  
    ServerTab:AddDropdown({
        Name = "Select Target Pet",
        Default = "",
        Options = PetList,
        MultiSelect = false,
        Callback = function(v)
            SelectedHopPet = v
        end
    })

    ServerTab:AddButton({
        Name = "Hop Server Pet",
        Callback = function()
            if SelectedHopPet == "" then return end
            
            task.spawn(function()
                pcall(function()
                    local req = request or http_request or (syn and syn.request)
                    if not req then return end
                    
                    local res = req({Url = string.format("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Desc&limit=100", game.PlaceId)})
                    if not res or not res.Body then return end
                    
                    local body = HttpService:JSONDecode(res.Body)
                    if body and body.data then
                        local validServers = {}
                        for _, v in pairs(body.data) do
                            if v.playing and v.maxPlayers and v.playing < v.maxPlayers and v.id ~= game.JobId then
                                table.insert(validServers, v.id)
                            end
                        end
                        if #validServers > 0 then
                            TeleportService:TeleportToPlaceInstance(game.PlaceId, validServers[math.random(1, #validServers)], LP)
                        end
                    end
                end)
            end)
        end
    })
end)

local HttpService = game:GetService("HttpService")

Networking = Networking or {}
Networking._cache = Networking._cache or {}
Networking._connections = Networking._connections or {}

Networking._resolve = function()
    return NetworkModule
end

local ConfigFileName = "KyzenConfig/UserConfig.json"

local ConfigFlags = {
    "AH", "AHA", "AS", "HarvestDelay",
    "AStl", "StlAll", "AFling", "AFlingN", "StealDelay",
    "ACS",
    "ShopDelay", "ABSeed", "ABGear", "ABCrate", "ABPet",
    "TStl", "TPro", "SelSeeds" 
}

local function SaveKyzenConfig()
    pcall(function()
        local dataToSave = {}
        for _, flag in ipairs(ConfigFlags) do
            dataToSave[flag] = getgenv()[flag]
        end
        
        if not isfolder("KyzenConfig") then makefolder("KyzenConfig") end
        writefile(ConfigFileName, HttpService:JSONEncode(dataToSave))
        print("[Kyzen Hub] Đã lưu cài đặt của ông thành công!")
    end)
end

local function LoadKyzenConfig()
    pcall(function()
        if isfile(ConfigFileName) then
            local decodedData = HttpService:JSONDecode(readfile(ConfigFileName))
            if decodedData and type(decodedData) == "table" then
                for flag, value in pairs(decodedData) do
                    getgenv()[flag] = value
                end
                print("[Kyzen Hub] Đã tự động áp dụng lại cấu hình cũ!")
            end
        end
    end)
end

-- Tự động tải lại cấu hình cũ khi vừa mở Hub lên
LoadKyzenConfig()

if Tabs and Tabs.Setting then
    Tabs.Setting:AddSection("Configuration Manager")

    -- 1. Bấm nút này thì nó mới lưu (Chỉ lưu khi ông muốn)
    Tabs.Setting:AddButton({
        Name = "Save Current Settings",
        Callback = function()
            SaveKyzenConfig()
        end
    })

    -- 2. Tải lại cấu hình
    Tabs.Setting:AddButton({
        Name = "Load Previous Settings",
        Callback = function()
            LoadKyzenConfig()
        end
    })

    -- 3. Xóa cấu hình gốc
    Tabs.Setting:AddButton({
        Name = "Reset Default Config",
        Callback = function()
            pcall(function()
                if isfile(ConfigFileName) then 
                    delfile(ConfigFileName) 
                    print("[Kyzen Hub] Đã xóa file Config cũ. Hãy chạy lại script!")
                end
            end)
        end
    })
end
---- hết 
Networking = Networking or {}
Networking._cache = Networking._cache or {}
Networking._connections = Networking._connections or {}
Networking._resolve = function() return NetworkModule end

function Networking._resolveRemote(path)
    if Networking._cache[path] then return Networking._cache[path] end

    local net = Networking._resolve and Networking._resolve()
    if not net then return nil end

    local current = net
    for segment in string.gmatch(path, "[^%.]+") do
        if type(current) ~= "table" then
            warn("[GAG Hub] Remote path broken at segment:", segment, "in", path)
            return nil
        end
        local next_node = current[segment]
        if next_node == nil then
            for k, v in pairs(current) do
                if string.lower(k) == string.lower(segment) then
                    next_node = v
                    break
                end
            end
        end
        current = next_node
        if current == nil then
            warn("[GAG Hub] Remote not found:", segment, "in path", path)
            return nil
        end
    end

    Networking._cache[path] = current
    return current
end

function Networking.fire(path, ...)
    local remote = Networking._resolveRemote(path)
    if not remote then
        warn("[GAG Hub] Cannot fire - remote not found:", path)
        return false
    end

    local args = {...}
    local argc = select("#", ...)
    local ok, err = pcall(function()
        if remote.Fire then
            remote:Fire(unpack(args, 1, argc))
        elseif type(remote) == "table" and remote.fire then
            remote:fire(unpack(args, 1, argc))
        else
            error("Remote has no :Fire method - type: " .. typeof(remote))
        end
    end)

    if not ok then
        warn("[GAG Hub] Fire error on", path, ":", err)
        return false
    end

    if Networking._log then
        print("[GAG Hub] Fired:", path)
    end
    return true
end

function Networking.invoke(path, ...)
    local remote = Networking._resolveRemote(path)
    if not remote then
        warn("[GAG Hub] Cannot invoke - remote not found:", path)
        return nil
    end

    local args = {...}
    local argc = select("#", ...)
    local ok, result = pcall(function()
        if remote.Invoke then
            return remote:Invoke(unpack(args, 1, argc))
        else
            error("Remote has no :Invoke method")
        end
    end)

    if not ok then
        warn("[GAG Hub] Invoke error on", path, ":", result)
        return nil
    end

    return result
end

function Networking.on(path, callback)
    local remote = Networking._resolveRemote(path)
    if not remote then
        warn("[GAG Hub] Cannot listen - remote not found:", path)
        return nil
    end

    local ok, connection = pcall(function()
        if remote.OnClientEvent then
            return remote.OnClientEvent:Connect(callback)
        elseif remote.Connect then
            return remote:Connect(callback)
        else
            warn("[GAG Hub] Remote has no OnClientEvent:", path)
            return nil
        end
    end)

    if ok and connection then
        table.insert(Networking._connections, connection)
        return connection
    end
    return nil
end

function Networking.onMany(map)
    local connections = {}
    for path, callback in pairs(map) do
        local conn = Networking.on(path, callback)
        if conn then connections[path] = conn end
    end
    return connections
end

function Networking.get(path) return Networking._resolveRemote(path) end
function Networking.exists(path) return Networking._resolveRemote(path) ~= nil end
function Networking.setLogging(enabled) Networking._log = enabled end

local CollectionService = game:GetService("CollectionService")
local SelectedPlantCrops = {}
local SelectedPlantPos = "Under Player"

local function getEquippedSeed()
    local char = LP.Character
    if not char then return nil, nil end
    local tool = char:FindFirstChildWhichIsA("Tool")
    if not tool then return nil, nil end
    if tool:GetAttribute("MainCategory") ~= "Seed" then return nil, nil end
    return tool:GetAttribute("SeedTool"), tool
end

local function findSeedsInBackpack(preferSeed)
    local bp = LP and LP:FindFirstChild("Backpack")
    if not bp then return {} end
    local seeds = {}
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") and tool:GetAttribute("MainCategory") == "Seed" then
            local sn = tool:GetAttribute("SeedTool")
            if sn then table.insert(seeds, { tool = tool, seedName = sn }) end
        end
    end
    table.sort(seeds, function(a, b)
        if preferSeed then
            local aMatch = (a.seedName == preferSeed) and 1 or 0
            local bMatch = (b.seedName == preferSeed) and 1 or 0
            if aMatch ~= bMatch then return aMatch > bMatch end
        end
        return a.seedName < b.seedName
    end)
    return seeds
end

local function equipSeed(preferSeed)
    local char = LP.Character
    if not char then return nil, nil end
    local humanoid = char:FindFirstChildWhichIsA("Humanoid")
    if not humanoid then return nil, nil end

    local sn, tool = getEquippedSeed()
    if sn and (not preferSeed or sn == preferSeed) then return sn, tool end

    local seeds = findSeedsInBackpack(preferSeed)
    if #seeds == 0 then return nil, nil end

    local target = seeds[1]
    pcall(function() humanoid:EquipTool(target.tool) end)

    local waited = 0
    while waited < 2 do
        task.wait(0.1)
        waited = waited + 0.1
        local equipped = char:FindFirstChild(target.tool.Name)
        if equipped and equipped:IsA("Tool") and equipped:GetAttribute("SeedTool") then
            return target.seedName, target.tool
        end
    end
    return nil, nil
end

local function unequipTool()
    local char = LP.Character
    if not char then return end
    local tool = char:FindFirstChildWhichIsA("Tool")
    if not tool then return end
    pcall(function() tool.Parent = LP:FindFirstChild("Backpack") end)
end

local function getMyPlot()
    local plotId = LP:GetAttribute("PlotId")
    if not plotId then return nil end
    return workspace:FindFirstChild("Gardens") and workspace.Gardens:FindFirstChild("Plot" .. tostring(plotId))
end

local function isPosEmpty(pos, myPlot)
    local plantsFolder = myPlot:FindFirstChild("Plants")
    if not plantsFolder then return true end
    for _, plantModel in ipairs(plantsFolder:GetChildren()) do
        if plantModel:GetAttribute("PlantId") then
            local root = plantModel.PrimaryPart or plantModel:FindFirstChildWhichIsA("BasePart")
            if root then
                local dist = (Vector2.new(root.Position.X, root.Position.Z) - Vector2.new(pos.X, pos.Z)).Magnitude
                if dist < 2.5 then return false end
            end
        end
    end
    return true
end

local function generateGridFromPart(part, spacing)
    spacing = spacing or 3
    local positions = {}
    local size, cf = part.Size, part.CFrame
    
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances = {part} -- Chỉ quét trên bề mặt mảnh đất này
    
    local topY = (cf * CFrame.new(0, size.Y/2, 0)).Position.Y
    local halfX, halfZ = size.X / 2, size.Z / 2
   
    for dx = -halfX + spacing/2, halfX - spacing/2, spacing do
        for dz = -halfZ + spacing/2, halfZ - spacing/2, spacing do
            local w = (cf * CFrame.new(dx, 0, dz)).Position
            local hit = workspace:Raycast(Vector3.new(w.X, topY + 10, w.Z), Vector3.new(0, -40, 0), params)
            if hit then 
                table.insert(positions, hit.Position) 
            end
        end
    end
    
    return positions
end


local function findEmptySpots(myPlot, spacing, sortMode)
    local plantAreaParts = {}
    for _, part in ipairs(CollectionService:GetTagged("PlantArea")) do
        if part:IsA("BasePart") and part:IsDescendantOf(myPlot) then table.insert(plantAreaParts, part) end
    end
    if #plantAreaParts == 0 then
        for _, part in ipairs(CollectionService:GetTagged("GardenTotalArea")) do
            if part:IsA("BasePart") and part:IsDescendantOf(myPlot) then table.insert(plantAreaParts, part) end
        end
    end

    local allPositions = {}
    for _, part in ipairs(plantAreaParts) do
        local grid = generateGridFromPart(part, spacing)
        for _, pos in ipairs(grid) do table.insert(allPositions, pos) end
    end

    local emptySpots = {}
    for _, pos in ipairs(allPositions) do
        if isPosEmpty(pos, myPlot) then table.insert(emptySpots, pos) end
    end

    if sortMode == "Random" then
        for i = #emptySpots, 2, -1 do
            local j = math.random(1, i)
            emptySpots[i], emptySpots[j] = emptySpots[j], emptySpots[i]
        end
    end
    return emptySpots
end

local function runPlantCycle(isAllMode)
    local myPlot = getMyPlot()
    if not myPlot then return end

    local targetSeedName = nil
    if not isAllMode then
        local bpSeeds = findSeedsInBackpack()
        for _, s in ipairs(bpSeeds) do
            if table.find(SelectedPlantCrops, s.seedName) or SelectedPlantCrops[s.seedName] then
                targetSeedName = s.seedName
                break
            end
        end
        if not targetSeedName then return end
    end

    local seedName, toolInstance = equipSeed(targetSeedName)
    if not seedName then return end

    if not isAllMode and not (table.find(SelectedPlantCrops, seedName) or SelectedPlantCrops[seedName]) then
        unequipTool()
        return
    end

    local sortMode = (SelectedPlantPos == "Random Garden") and "Random" or "Top"
    local spots = findEmptySpots(myPlot, 3, sortMode)
    if #spots == 0 then unequipTool() return end

    if SelectedPlantPos == "Under Player" and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        local pPos = LP.Character.HumanoidRootPart.Position
        table.sort(spots, function(a, b)
            return (a - pPos).Magnitude < (b - pPos).Magnitude
        end)
    end

    for _, pos in ipairs(spots) do
        if isAllMode and not getgenv().AutoPlantAll then break end
        if not isAllMode and not getgenv().AutoPlantSel then break end

        local curSn, curTool = getEquippedSeed()
        if not curSn then
            seedName, toolInstance = equipSeed(seedName)
            if not seedName then break end
        end
        
        Networking.fire("Plant.PlantSeed", pos, seedName, toolInstance)
        task.wait(0.3)
    end
    unequipTool()
end

Tabs.Main:AddSection("Plant")

Tabs.Main:AddDropdown({
    Name = "Select Crops to Plant",
    Default = {},
    Options = Crops,
    MultiSelect = true,
    Callback = function(v) SelectedPlantCrops = v end
})

Tabs.Main:AddDropdown({
    Name = "Select Plant Position",
    Default = "Under Player",
    Options = {"Under Player", "Random Garden"},
    MultiSelect = false,
    Callback = function(v) SelectedPlantPos = v end
})

Tabs.Main:AddToggle({
    Name = "Auto Plant Selected",
    Default = false,
    Callback = function(v)
        getgenv().AutoPlantSel = v
        if v then
            task.spawn(function()
                while getgenv().AutoPlantSel do
                    runPlantCycle(false)
                    task.wait(2)
                end
            end)
        end
    end
})

Tabs.Main:AddToggle({
    Name = "Auto Plant All",
    Default = false,
    Callback = function(v)
        getgenv().AutoPlantAll = v
        if v then
            task.spawn(function()
                while getgenv().AutoPlantAll do
                    runPlantCycle(true)
                    task.wait(2)
                end
            end)
        end
    end
})

local CreateEggTab = Tabs["Create And Egg"]

CreateEggTab:AddSection("Auto-Open Actions")

getgenv().OpenInterval = 4
CreateEggTab:AddSlider({
    Name = "Open Interval (s)",
    Min = 1, 
    Max = 30, 
    Increase = 1, 
    Default = 4, 
    Callback = function(v) 
        getgenv().OpenInterval = v 
    end
})

-- Hàm lấy danh sách tên vật phẩm trong Inventory an toàn thông qua playerdata của Zypher Hub
local function GetInvItems(category)
    local items = {}
    pcall(function()
        if type(playerdata) == "table" and type(playerdata.Data) == "table" and type(playerdata.Data.Inventory) == "table" then
            local catData = playerdata.Data.Inventory[category]
            if type(catData) == "table" then
                for k, v in pairs(catData) do
                    local name
                    if type(v) == "table" then
                        name = v.Name or v.ItemName or v.Type or (type(k) == "string" and not v.Name and k) or tostring(k)
                    elseif type(v) == "number" then
                        name = tostring(k)
                    else
                        name = tostring(k)
                    end
                    if name then 
                        table.insert(items, name) 
                    end
                end
            end
        end
    end)
    return items
end

local function AutoOpenLoop(toggleVar, category, remotePath)
    task.spawn(function()
        while getgenv()[toggleVar] do
            local items = GetInvItems(category)
            for _, itemName in ipairs(items) do
                if not getgenv()[toggleVar] then break end                              
                
                if Networking and Networking.fire then
                    Networking.fire(remotePath, itemName)
                end
                           
                task.wait(0.25)
            end            
            task.wait(getgenv().OpenInterval)
        end
    end)
end

CreateEggTab:AddToggle({
    Name = "Auto-Open Eggs",
    Default = false,
    Callback = function(v)
        getgenv().AutoEgg = v
        if v then 
            AutoOpenLoop("AutoEgg", "Eggs", "Egg.OpenEgg") 
        end
    end
})

CreateEggTab:AddToggle({
    Name = "Auto-Open Crates",
    Default = false,
    Callback = function(v)
        getgenv().AutoCrate = v
        if v then 
            AutoOpenLoop("AutoCrate", "Crates", "Crate.OpenCrate") 
        end
    end
})

CreateEggTab:AddToggle({
    Name = "Auto-Open Seed Packs",
    Default = false,
    Callback = function(v)
        getgenv().AutoPack = v
        if v then 
            AutoOpenLoop("AutoPack", "SeedPacks", "SeedPack.OpenSeedPack") 
        end
    end
})

CreateEggTab:AddSection("Info")
CreateEggTab:AddParagraph({
    Title = "Information",
    Content = "Opens everything you own in each category.\nConfirm is automatic."
})

Tabs.Player:AddToggle({
    Name = "Auto Place Sprinkler (Đặt Máy Phun)",
    Default = false,
    Callback = function(Value)
        getgenv().AutoSprinkler = Value
        task.spawn(function()            
            local function getToolByAttribute(attr)
                for _, tool in ipairs(LP.Backpack:GetChildren()) do
                    if tool:GetAttribute(attr) or tool.Name:find(attr) then
                        return tool
                    end
                end
                if LP.Character then
                    for _, tool in ipairs(LP.Character:GetChildren()) do
                        if tool:IsA("Tool") and (tool:GetAttribute(attr) or tool.Name:find(attr)) then
                            return tool
                        end
                    end
                end
                return nil
            end

            -- Tích hợp hàm tự động cầm dụng cụ an toàn
            local function equipToolSafe(tool)
                if tool and tool.Parent == LP.Backpack then
                    local humanoid = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        humanoid:EquipTool(tool)
                    end
                end
            end
            
            while getgenv().AutoSprinkler do
                task.wait(2)
                pcall(function()
                    local tool = getToolByAttribute("Sprinkler")                    
                    local plot = getOwnerPlot and getOwnerPlot() 
                    if tool and plot then
                        equipToolSafe(tool)
                        local plantAreas = {}
                        for _, p in ipairs(CollectionService:GetTagged("PlantArea")) do
                            if p:IsDescendantOf(plot) then table.insert(plantAreas, p) end
                        end
                        if #plantAreas > 0 then
                            local area = plantAreas[math.random(1, #plantAreas)]
                            local pos = area.Position + Vector3.new(math.random(-5, 5), area.Size.Y/2, math.random(-5, 5))
                            if Networking and Networking.fire then
                                Networking.fire("Place.PlaceSprinkler", pos, tool:GetAttribute("Sprinkler"), tool, LP:GetAttribute("PlotId"))
                            end
                            task.wait(0.5)
                        end
                    end
                end)
            end
        end)
    end    
})
