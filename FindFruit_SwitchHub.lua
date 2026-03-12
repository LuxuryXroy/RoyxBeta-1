--[[
╔══════════════════════════════════════════════════════╗
║         Switch Hub ( Find Fruit )                    ║
║         Blox Fruits - Auto Find & Store Fruit        ║
╚══════════════════════════════════════════════════════╝

── SCRIPT NGOÀI ──────────────────────────────────────
getgenv().Config_SwitchHub = {
    ["Team"] = "Pirates",        -- "Pirates" hoặc "Marines"
    ["Auto Random Fruit"] = true, -- true = tự mua random fruit | false = tắt
    ["Auto Store Fruit"]  = true, -- true = tự lưu trữ fruit    | false = tắt
    ["Random Interval"]   = 3600, -- Khoảng thời gian check random fruit (giây), mặc định 1h = 3600
    ["Webhook"] = {
        ["Enabled"]   = true,    -- true = gửi Discord | false = tắt
        ["Url"]       = "",      -- Dán link Discord Webhook vào đây
        ["Delay hop"] = 1,       -- Giây delay trước khi hop (1, 2, 3...)
    },
}
loadstring(game:HttpGet("URL_SCRIPT"))()
──────────────────────────────────────────────────────
]]

-- ════════════════════════════════════════════════════
-- SERVICES
-- ════════════════════════════════════════════════════
local Players          = game:GetService("Players")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
local HttpService      = game:GetService("HttpService")
local TeleportService  = game:GetService("TeleportService")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser      = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlaceId     = game.PlaceId
local JobId       = game.JobId

-- ════════════════════════════════════════════════════
-- CONFIG
-- ════════════════════════════════════════════════════
getgenv().Config_SwitchHub = getgenv().Config_SwitchHub or {}
local Cfg = getgenv().Config_SwitchHub

local CFG_TEAM            = Cfg["Team"]               or "Pirates"
local CFG_AUTO_RANDOM     = Cfg["Auto Random Fruit"]  ~= true   -- default true
local CFG_AUTO_STORE      = Cfg["Auto Store Fruit"]   ~= true   -- default true
local CFG_RANDOM_INTERVAL = Cfg["Random Interval"]    or 3600    -- 1 giờ
local CFG_WH_ON           = (Cfg["Webhook"] and Cfg["Webhook"]["Enabled"] == true)
local CFG_WH_URL          = (Cfg["Webhook"] and Cfg["Webhook"]["Url"])     or ""
local CFG_DELAY_HOP       = (Cfg["Webhook"] and Cfg["Webhook"]["Delay hop"]) or 1

-- ════════════════════════════════════════════════════
-- AUTO JOIN TEAM
-- ════════════════════════════════════════════════════
local function JoinTeam()
    if LocalPlayer.Team and
       (LocalPlayer.Team.Name == "Marines" or LocalPlayer.Team.Name == "Pirates") then
        return
    end
    pcall(function()
        ReplicatedStorage:WaitForChild("Remotes")
            :WaitForChild("CommF_"):InvokeServer("SetTeam", CFG_TEAM)
    end)
end
task.spawn(JoinTeam)

-- ════════════════════════════════════════════════════
-- FRUIT DATA
-- ════════════════════════════════════════════════════
local FruitRarity = {
    ["Rocket Fruit"]        = "Common",
    ["Spin Fruit"]          = "Common",
    ["Blade Fruit"]         = "Common",
    ["Spring Fruit"]        = "Common",
    ["Bomb Fruit"]          = "Common",
    ["Smoke Fruit"]         = "Common",
    ["Spike Fruit"]         = "Common",
    ["Flame Fruit"]         = "Uncommon",
    ["Ice Fruit"]           = "Uncommon",
    ["Sand Fruit"]          = "Uncommon",
    ["Dark Fruit"]          = "Uncommon",
    ["Eagle Fruit"]         = "Uncommon",
    ["Diamond Fruit"]       = "Uncommon",
    ["Light Fruit"]         = "Rare",
    ["Rubber Fruit"]        = "Rare",
    ["Ghost Fruit"]         = "Rare",
    ["Magma Fruit"]         = "Rare",
    ["Quake Fruit"]         = "Legendary",
    ["Buddha Fruit"]        = "Legendary",
    ["Love Fruit"]          = "Legendary",
    ["Creation Fruit"]      = "Legendary",
    ["Spider Fruit"]        = "Legendary",
    ["Sound Fruit"]         = "Legendary",
    ["Phoenix Fruit"]       = "Legendary",
    ["Portal Fruit"]        = "Legendary",
    ["Lightning Fruit"]     = "Legendary",
    ["Pain Fruit"]          = "Legendary",
    ["Blizzard Fruit"]      = "Legendary",
    ["Gravity Fruit"]       = "Mythical",
    ["Mammoth Fruit"]       = "Mythical",
    ["T-Rex Fruit"]         = "Mythical",
    ["Dough Fruit"]         = "Mythical",
    ["Shadow Fruit"]        = "Mythical",
    ["Venom Fruit"]         = "Mythical",
    ["Gas Fruit"]           = "Mythical",
    ["Spirit Fruit"]        = "Mythical",
    ["Tiger Fruit"]         = "Mythical",
    ["Yeti Fruit"]          = "Mythical",
    ["Kitsune Fruit"]       = "Mythical",
    ["Control Fruit"]       = "Mythical",
    ["Dragon Fruit (West)"] = "Mythical",
    ["Dragon Fruit (East)"] = "Mythical",
    ["Dragon Fruit"]        = "Mythical",
}

local FruitStoreList = {
    {"Rocket Fruit",        "Rocket-Rocket"},
    {"Spin Fruit",          "Spin-Spin"},
    {"Blade Fruit",         "Blade-Blade"},
    {"Spring Fruit",        "Spring-Spring"},
    {"Bomb Fruit",          "Bomb-Bomb"},
    {"Smoke Fruit",         "Smoke-Smoke"},
    {"Spike Fruit",         "Spike-Spike"},
    {"Flame Fruit",         "Flame-Flame"},
    {"Ice Fruit",           "Ice-Ice"},
    {"Sand Fruit",          "Sand-Sand"},
    {"Dark Fruit",          "Dark-Dark"},
    {"Eagle Fruit",         "Eagle-Eagle"},
    {"Diamond Fruit",       "Diamond-Diamond"},
    {"Light Fruit",         "Light-Light"},
    {"Rubber Fruit",        "Rubber-Rubber"},
    {"Ghost Fruit",         "Ghost-Ghost"},
    {"Magma Fruit",         "Magma-Magma"},
    {"Quake Fruit",         "Quake-Quake"},
    {"Buddha Fruit",        "Buddha-Buddha"},
    {"Love Fruit",          "Love-Love"},
    {"Creation Fruit",      "Creation-Creation"},
    {"Spider Fruit",        "Spider-Spider"},
    {"Sound Fruit",         "Sound-Sound"},
    {"Phoenix Fruit",       "Phoenix-Phoenix"},
    {"Portal Fruit",        "Portal-Portal"},
    {"Lightning Fruit",     "Lightning-Lightning"},
    {"Pain Fruit",          "Pain-Pain"},
    {"Blizzard Fruit",      "Blizzard-Blizzard"},
    {"Gravity Fruit",       "Gravity-Gravity"},
    {"Mammoth Fruit",       "Mammoth-Mammoth"},
    {"T-Rex Fruit",         "T-Rex-T-Rex"},
    {"Dough Fruit",         "Dough-Dough"},
    {"Shadow Fruit",        "Shadow-Shadow"},
    {"Venom Fruit",         "Venom-Venom"},
    {"Gas Fruit",           "Gas-Gas"},
    {"Spirit Fruit",        "Spirit-Spirit"},
    {"Tiger Fruit",         "Tiger-Tiger"},
    {"Yeti Fruit",          "Yeti-Yeti"},
    {"Kitsune Fruit",       "Kitsune-Kitsune"},
    {"Control Fruit",       "Control-Control"},
    {"Dragon Fruit (West)", "Dragon-Dragon"},
    {"Dragon Fruit (East)", "DragonEast-DragonEast"},
    {"Dragon Fruit",        "Dragon-Dragon"},
}

local StoredThisSession = {}

-- ════════════════════════════════════════════════════
-- WEBHOOK
-- ════════════════════════════════════════════════════
local RarityColors = {
    Mythical  = 16711680,
    Legendary = 16753920,
    Rare      = 10170623,
    Uncommon  = 43775,
    Common    = 9868950,
}

local function SendWebhook(fruitName, rarity)
    if not CFG_WH_ON or CFG_WH_URL == "" then return end
    local payload = HttpService:JSONEncode({
        username = "Switch Hub • Find Fruit",
        embeds = {{
            title       = "🍎 Đã lưu trữ Trái!",
            description = string.format(
                "**Trái:** `%s`\n**Rarity:** `%s`\n**Server:** `%s`\n**Player:** `%s`",
                fruitName, rarity, tostring(JobId), tostring(LocalPlayer.Name)
            ),
            color  = RarityColors[rarity] or 16777215,
            footer = { text = "Switch Hub ( Find Fruit ) • BloxFruits" },
        }}
    })
    pcall(function()
        game:HttpPost(CFG_WH_URL, payload, false, "application/json")
    end)
end

-- ════════════════════════════════════════════════════
-- STORE FRUIT
-- ════════════════════════════════════════════════════
local function StoreFruitFromBackpack()
    local bp   = LocalPlayer:WaitForChild("Backpack")
    local char = LocalPlayer.Character
    for _, entry in ipairs(FruitStoreList) do
        local name = entry[1]
        local key  = entry[2]
        local obj  = bp:FindFirstChild(name) or (char and char:FindFirstChild(name))
        if obj and not StoredThisSession[name] then
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", key, obj)
            end)
            StoredThisSession[name] = true
            task.wait(0.3)
            task.spawn(SendWebhook, name, FruitRarity[name] or "Common")
        end
    end
end

local function IsFruitStored(fruitName)
    if StoredThisSession[fruitName] then return true end
    local ok, stored = pcall(function()
        return ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits", false)
    end)
    if ok and stored then
        for _, f in pairs(stored) do
            if f.Name == fruitName then return true end
        end
    end
    return false
end

-- ════════════════════════════════════════════════════
-- AUTO RANDOM FRUIT - Mua random fruit qua Cousin
-- Chạy liên tục + check lại mỗi CFG_RANDOM_INTERVAL giây
-- ════════════════════════════════════════════════════

-- Đếm thời gian cho label hiển thị
local RandomFruitTimer    = 0
local RandomFruitLastBuy  = 0  -- tick() lần mua gần nhất
local RandomFruitRunning  = false

local function BuyRandomFruit()
    if not CFG_AUTO_RANDOM then return end
    pcall(function()
        ReplicatedStorage.Remotes.CommF_:InvokeServer("Cousin", "Buy")
    end)
    RandomFruitLastBuy = tick()
end

-- Loop mua random: mua liên tục mỗi 0.15s (spam nhẹ, không lag)
-- Sau mỗi CFG_RANDOM_INTERVAL giây thì store lại toàn bộ rồi mua tiếp
task.spawn(function()
    if not CFG_AUTO_RANDOM then return end
    RandomFruitRunning = true
    local cycleStart   = tick()

    while true do
        -- Mua random fruit liên tục trong interval
        while tick() - cycleStart < CFG_RANDOM_INTERVAL do
            pcall(BuyRandomFruit)
            task.wait(3600)  -- spam mua nhẹ
        end

        -- Hết 1 chu kỳ → store toàn bộ fruit nhận được
        if CFG_AUTO_STORE then
            pcall(StoreFruitFromBackpack)
            task.wait(0.5)
        end

        -- Reset chu kỳ
        cycleStart = tick()
        task.wait(0.1)
    end
end)

-- ════════════════════════════════════════════════════
-- HOURLY STORE TIMER - Mỗi 1h check và store
-- (chạy độc lập với loop trên để đảm bảo không bỏ sót)
-- ════════════════════════════════════════════════════
task.spawn(function()
    while true do
        task.wait(CFG_RANDOM_INTERVAL)  -- đợi đúng interval
        if CFG_AUTO_STORE then
            pcall(StoreFruitFromBackpack)
        end
    end
end)

-- ════════════════════════════════════════════════════
-- FIND FRUITS
-- ════════════════════════════════════════════════════
local function FindFruitsInServer()
    local fruits = {}
    local seen   = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if not seen[obj] and obj:IsA("Tool")
        and string.find(obj.Name, "Fruit")
        and obj:FindFirstChild("Handle") then
            seen[obj] = true
            table.insert(fruits, obj)
        end
    end
    return fruits
end

local function GetFruitDist(fruit)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return 999999 end
    if not fruit:FindFirstChild("Handle") then return 999999 end
    return (fruit.Handle.Position - char.HumanoidRootPart.Position).Magnitude
end

-- ════════════════════════════════════════════════════
-- NOCLIP
-- ════════════════════════════════════════════════════
RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    for _, p in pairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end)

-- ════════════════════════════════════════════════════
-- ANTI AFK
-- ════════════════════════════════════════════════════
LocalPlayer.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    task.wait(0.5)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)

-- ════════════════════════════════════════════════════
-- FLY THẲNG - BodyPosition + BodyGyro
-- Lực vô hạn, không bao giờ bị gravity kéo lên xuống
-- ════════════════════════════════════════════════════
local function FlyTo(targetPos)
    local char = LocalPlayer.Character
    if not char then return end
    local hrp      = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not hrp then return end

    -- Tắt humanoid để không interrupt
    if humanoid then
        humanoid.PlatformStand = true
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.Physics) end)
    end

    -- BodyPosition: giữ đúng vị trí, MaxForce vô hạn → không bị gravity
    local bp = Instance.new("BodyPosition")
    bp.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bp.D        = 500
    bp.P        = 10000
    bp.Position = hrp.Position
    bp.Parent   = hrp

    -- BodyGyro: giữ thẳng hướng
    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bg.D         = 100
    bg.P         = 10000
    bg.CFrame    = CFrame.new(hrp.Position)
    bg.Parent    = hrp

    local startPos = hrp.Position
    local dist     = (targetPos - startPos).Magnitude
    local duration = math.max(0.05, dist / 350)
    local elapsed  = 0

    -- Lerp BodyPosition mỗi Heartbeat → bay đường thẳng tuyệt đối
    local conn
    conn = RunService.Heartbeat:Connect(function(dt)
        elapsed = elapsed + dt
        local alpha = math.min(elapsed / duration, 1)
        local lerpPos = startPos:Lerp(targetPos, alpha)
        bp.Position = lerpPos
        bg.CFrame   = CFrame.new(lerpPos)
    end)

    -- Chờ đủ thời gian
    task.wait(duration)
    conn:Disconnect()

    -- Snap và dọn dẹp
    bp:Destroy()
    bg:Destroy()
    hrp.CFrame = CFrame.new(targetPos)

    if humanoid then
        humanoid.PlatformStand = false
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

-- ════════════════════════════════════════════════════
-- SERVER HOP - Quét tất cả server, ưu tiên server đông
-- ════════════════════════════════════════════════════
local VisitedServers = { [JobId] = true }

-- Forward declare (gán sau khi tạo GUI)
local HopStatusLabel
local FruitInfoLabel
local FruitListLabel

local function GetAllServers()
    local list     = {}
    local cursor   = ""
    local attempts = 0

    repeat
        attempts = attempts + 1
        local url = "https://games.roblox.com/v1/games/" .. PlaceId
            .. "/servers/Public?sortOrder=Desc&limit=100"
            .. (cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or "")

        local ok, req = pcall(function() return game:HttpGet(url) end)
        if not ok or not req then break end

        local ok2, data = pcall(function() return HttpService:JSONDecode(req) end)
        if not ok2 or not data or not data.data then break end

        for _, s in pairs(data.data) do
            if s.id and s.playing and s.maxPlayers
            and s.playing < s.maxPlayers
            and not VisitedServers[s.id] then
                table.insert(list, s)
            end
        end

        cursor = data.nextPageCursor or ""
        if cursor ~= "" then task.wait(0.15) end

    until cursor == "" or attempts >= 5

    return list
end

local function HopToServer()
    pcall(function()
        if HopStatusLabel then HopStatusLabel.Text = "🌐 Đang quét tất cả server..." end

        local servers = GetAllServers()

        if #servers == 0 then
            VisitedServers = { [JobId] = true }
            task.wait(1)
            servers = GetAllServers()
        end

        if #servers == 0 then
            if HopStatusLabel then HopStatusLabel.Text = "⚠️ Không tìm server → Rejoin..." end
            task.wait(2)
            pcall(function() TeleportService:Teleport(PlaceId, LocalPlayer) end)
            return
        end

        -- Ưu tiên server đông (nhiều fruit hơn), random trong top 40%
        table.sort(servers, function(a,b) return (a.playing or 0) > (b.playing or 0) end)
        local topN   = math.max(1, math.floor(#servers * 0.4))
        local picked = servers[math.random(1, topN)]
        VisitedServers[picked.id] = true

        -- Đếm ngược theo Delay hop
        for i = CFG_DELAY_HOP, 1, -1 do
            if HopStatusLabel then
                HopStatusLabel.Text = string.format(
                    "⏳ Hop sau %ds • %d players • %d svr",
                    i, picked.playing or 0, #servers
                )
            end
            task.wait(1)
        end

        local ok = pcall(function()
            TeleportService:TeleportToPlaceInstance(PlaceId, picked.id, LocalPlayer)
        end)
        if not ok then
            if HopStatusLabel then HopStatusLabel.Text = "⚠️ Hop lỗi → Rejoin..." end
            task.wait(1)
            pcall(function() TeleportService:Teleport(PlaceId, LocalPlayer) end)
        end
    end)
end

-- ════════════════════════════════════════════════════
-- GUI
-- ════════════════════════════════════════════════════
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "SwitchHubFindFruit"
ScreenGui.ResetOnSpawn   = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent         = LocalPlayer.PlayerGui

local BgImage = Instance.new("ImageLabel")
BgImage.Size             = UDim2.new(1,0,1,0)
BgImage.BackgroundColor3 = Color3.fromRGB(0,0,0)
BgImage.BorderSizePixel  = 0
BgImage.Image            = "rbxassetid://16060333448"
BgImage.ScaleType        = Enum.ScaleType.Crop
BgImage.ImageTransparency= 0.55
BgImage.ZIndex           = 1
BgImage.Parent           = ScreenGui

local BgOverlay = Instance.new("Frame")
BgOverlay.Size              = UDim2.new(1,0,1,0)
BgOverlay.BackgroundColor3  = Color3.fromRGB(0,0,0)
BgOverlay.BackgroundTransparency = 0.35
BgOverlay.BorderSizePixel   = 0
BgOverlay.ZIndex            = 2
BgOverlay.Parent            = ScreenGui

local MainFrame = Instance.new("Frame")
MainFrame.Name               = "MainFrame"
MainFrame.Size               = UDim2.new(0,430,0,285)
MainFrame.Position           = UDim2.new(0.5,-215,0.5,-142)
MainFrame.BackgroundTransparency = 1
MainFrame.BorderSizePixel    = 0
MainFrame.ZIndex             = 5
MainFrame.Parent             = ScreenGui

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size              = UDim2.new(1,-50,0,70)
TitleLabel.Position          = UDim2.new(0,0,0,5)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text              = "Switch Hub ( Find Fruit )"
TitleLabel.TextColor3        = Color3.fromRGB(100,200,255)
TitleLabel.TextSize          = 34
TitleLabel.Font              = Enum.Font.GothamBold
TitleLabel.TextXAlignment    = Enum.TextXAlignment.Center
TitleLabel.ZIndex            = 6
TitleLabel.Parent            = MainFrame

local TitleShadow = Instance.new("TextLabel")
TitleShadow.Size             = TitleLabel.Size
TitleShadow.Position         = UDim2.new(0,3,0,8)
TitleShadow.BackgroundTransparency = 1
TitleShadow.Text             = TitleLabel.Text
TitleShadow.TextColor3       = Color3.fromRGB(20,60,140)
TitleShadow.TextSize         = 34
TitleShadow.Font             = Enum.Font.GothamBold
TitleShadow.TextXAlignment   = Enum.TextXAlignment.Center
TitleShadow.ZIndex           = 5
TitleShadow.Parent           = MainFrame

local Divider = Instance.new("Frame")
Divider.Size             = UDim2.new(0.7,0,0,1)
Divider.Position         = UDim2.new(0.15,0,0,78)
Divider.BackgroundColor3 = Color3.fromRGB(80,180,255)
Divider.BackgroundTransparency = 0.4
Divider.BorderSizePixel  = 0
Divider.ZIndex           = 6
Divider.Parent           = MainFrame

FruitInfoLabel = Instance.new("TextLabel")
FruitInfoLabel.Size              = UDim2.new(1,-20,0,26)
FruitInfoLabel.Position          = UDim2.new(0,10,0,84)
FruitInfoLabel.BackgroundTransparency = 1
FruitInfoLabel.Text              = "🔍 Đang khởi động..."
FruitInfoLabel.TextColor3        = Color3.fromRGB(255,255,255)
FruitInfoLabel.TextSize          = 14
FruitInfoLabel.Font              = Enum.Font.Gotham
FruitInfoLabel.TextXAlignment    = Enum.TextXAlignment.Center
FruitInfoLabel.ZIndex            = 6
FruitInfoLabel.Parent            = MainFrame

FruitListLabel = Instance.new("TextLabel")
FruitListLabel.Size              = UDim2.new(1,-20,0,115)
FruitListLabel.Position          = UDim2.new(0,10,0,112)
FruitListLabel.BackgroundTransparency = 1
FruitListLabel.Text              = ""
FruitListLabel.TextColor3        = Color3.fromRGB(220,220,220)
FruitListLabel.TextSize          = 13
FruitListLabel.Font              = Enum.Font.Gotham
FruitListLabel.TextXAlignment    = Enum.TextXAlignment.Center
FruitListLabel.TextYAlignment    = Enum.TextYAlignment.Top
FruitListLabel.TextWrapped       = true
FruitListLabel.ZIndex            = 6
FruitListLabel.Parent            = MainFrame

HopStatusLabel = Instance.new("TextLabel")
HopStatusLabel.Size              = UDim2.new(1,-20,0,22)
HopStatusLabel.Position          = UDim2.new(0,10,0,228)
HopStatusLabel.BackgroundTransparency = 1
HopStatusLabel.Text              = "🌐 Server: Đang tìm trái..."
HopStatusLabel.TextColor3        = Color3.fromRGB(100,255,150)
HopStatusLabel.TextSize          = 13
HopStatusLabel.Font              = Enum.Font.Gotham
HopStatusLabel.TextXAlignment    = Enum.TextXAlignment.Center
HopStatusLabel.ZIndex            = 6
HopStatusLabel.Parent            = MainFrame

-- Random Fruit status + timer
local RandomStatusLabel = Instance.new("TextLabel")
RandomStatusLabel.Name              = "RandomStatus"
RandomStatusLabel.Size              = UDim2.new(1,-20,0,20)
RandomStatusLabel.Position          = UDim2.new(0,10,0,252)
RandomStatusLabel.BackgroundTransparency = 1
RandomStatusLabel.Text              = CFG_AUTO_RANDOM
    and string.format("🎲 Auto Random Fruit • Check sau: %dm", math.floor(CFG_RANDOM_INTERVAL/60))
    or  "🎲 Auto Random Fruit: TẮT"
RandomStatusLabel.TextColor3        = CFG_AUTO_RANDOM
    and Color3.fromRGB(255,220,80) or Color3.fromRGB(160,160,160)
RandomStatusLabel.TextSize          = 12
RandomStatusLabel.Font              = Enum.Font.Gotham
RandomStatusLabel.TextXAlignment    = Enum.TextXAlignment.Center
RandomStatusLabel.ZIndex            = 6
RandomStatusLabel.Parent            = MainFrame

-- Resize MainFrame để chứa thêm label
MainFrame.Size = UDim2.new(0,430,0,310)

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size             = UDim2.new(0,30,0,30)
MinimizeBtn.Position         = UDim2.new(1,-36,0,8)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(40,140,255)
MinimizeBtn.BorderSizePixel  = 0
MinimizeBtn.Text             = "—"
MinimizeBtn.TextColor3       = Color3.fromRGB(255,255,255)
MinimizeBtn.TextSize         = 14
MinimizeBtn.Font             = Enum.Font.GothamBold
MinimizeBtn.ZIndex           = 7
MinimizeBtn.Parent           = MainFrame
Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(0,6)

local MiniBar = Instance.new("Frame")
MiniBar.Size             = UDim2.new(0,250,0,36)
MiniBar.Position         = UDim2.new(0.5,-125,0,6)
MiniBar.BackgroundColor3 = Color3.fromRGB(8,10,20)
MiniBar.BackgroundTransparency = 0.1
MiniBar.BorderSizePixel  = 0
MiniBar.Visible          = false
MiniBar.ZIndex           = 10
MiniBar.Parent           = ScreenGui
Instance.new("UICorner", MiniBar).CornerRadius = UDim.new(0,10)
local miniStroke = Instance.new("UIStroke", MiniBar)
miniStroke.Color = Color3.fromRGB(60,160,255)
miniStroke.Thickness = 1.5

local MiniLabel = Instance.new("TextLabel")
MiniLabel.Size              = UDim2.new(1,-42,1,0)
MiniLabel.Position          = UDim2.new(0,8,0,0)
MiniLabel.BackgroundTransparency = 1
MiniLabel.Text              = "🍎 Switch Hub • Đang chạy..."
MiniLabel.TextColor3        = Color3.fromRGB(100,190,255)
MiniLabel.TextSize          = 11
MiniLabel.Font              = Enum.Font.GothamBold
MiniLabel.TextXAlignment    = Enum.TextXAlignment.Left
MiniLabel.ZIndex            = 11
MiniLabel.Parent            = MiniBar

local ExpandBtn = Instance.new("TextButton")
ExpandBtn.Size              = UDim2.new(0,30,0,26)
ExpandBtn.Position          = UDim2.new(1,-34,0.5,-13)
ExpandBtn.BackgroundColor3  = Color3.fromRGB(40,140,255)
ExpandBtn.BorderSizePixel   = 0
ExpandBtn.Text              = "⬆"
ExpandBtn.TextColor3        = Color3.fromRGB(255,255,255)
ExpandBtn.TextSize          = 12
ExpandBtn.Font              = Enum.Font.GothamBold
ExpandBtn.ZIndex            = 12
ExpandBtn.Parent            = MiniBar
Instance.new("UICorner", ExpandBtn).CornerRadius = UDim.new(0,6)

-- ════════════════════════════════════════════════════
-- MINIMIZE / EXPAND
-- ════════════════════════════════════════════════════
local isMinimized = false
MinimizeBtn.MouseButton1Click:Connect(function()
    isMinimized       = true
    MainFrame.Visible = false
    MiniBar.Visible   = true
end)
ExpandBtn.MouseButton1Click:Connect(function()
    isMinimized       = false
    MiniBar.Visible   = false
    MainFrame.Visible = true
end)

-- ════════════════════════════════════════════════════
-- DRAG
-- ════════════════════════════════════════════════════
do
    local dragging       = false
    local dragMouseStart = Vector2.new()
    local dragFrameStart = Vector2.new()

    local function startDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging       = true
            dragMouseStart = Vector2.new(input.Position.X, input.Position.Y)
            local p        = MainFrame.Position
            dragFrameStart = Vector2.new(p.X.Offset, p.Y.Offset)
        end
    end

    TitleLabel.InputBegan:Connect(startDrag)
    TitleShadow.InputBegan:Connect(startDrag)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    RunService.Heartbeat:Connect(function()
        if not dragging then return end
        local m = UserInputService:GetMouseLocation()
        MainFrame.Position = UDim2.new(
            0, dragFrameStart.X + (m.X - dragMouseStart.X),
            0, dragFrameStart.Y + (m.Y - dragMouseStart.Y)
        )
    end)
end

-- ════════════════════════════════════════════════════
-- DISPLAY
-- ════════════════════════════════════════════════════
local RIcon = {Common="⚪",Uncommon="🟢",Rare="🔵",Legendary="🟠",Mythical="🔴"}

local function UpdateDisplay()
    local fruits = FindFruitsInServer()
    if #fruits == 0 then
        FruitListLabel.Text = "❌ Không có trái trong server"
        FruitInfoLabel.Text = "🔍 Đang tìm..."
        if isMinimized then MiniLabel.Text = "🍎 Switch Hub • Không có trái" end
        return fruits
    end
    local lines = {}
    for i, f in ipairs(fruits) do
        if i > 6 then break end
        local r = FruitRarity[f.Name] or "Common"
        table.insert(lines, string.format(
            "%s %s • %s • 📍%d",
            RIcon[r] or "⚪", f.Name, r, math.floor(GetFruitDist(f))
        ))
    end
    FruitListLabel.Text = table.concat(lines, "\n")
    FruitInfoLabel.Text = string.format("🍎 %d trái trong server", #fruits)
    if isMinimized then
        MiniLabel.Text = string.format("🍎 Switch Hub • %d trái", #fruits)
    end
    return fruits
end

-- ════════════════════════════════════════════════════
-- MAIN LOOP
-- ════════════════════════════════════════════════════
local function MainLoop()
    while true do
        pcall(function()
            local fruits = UpdateDisplay()

            if #fruits == 0 then
                HopStatusLabel.Text = "🌐 Không có trái → Đổi server..."
                FruitInfoLabel.Text = "⚡ Đang quét server..."
                task.wait(0.5)
                HopToServer()
                return
            end

            local target = nil
            for _, f in ipairs(fruits) do
                if not StoredThisSession[f.Name] then
                    if IsFruitStored(f.Name) then
                        StoredThisSession[f.Name] = true
                    else
                        target = f
                        break
                    end
                end
            end

            if not target then
                HopStatusLabel.Text = "✅ Đã lưu tất cả → Đổi server..."
                task.wait(0.5)
                HopToServer()
                return
            end

            if target:FindFirstChild("Handle") then
                FruitInfoLabel.Text = "✈️ Bay đến: " .. target.Name
                HopStatusLabel.Text = "🟡 Đang nhặt..."
                FlyTo(target.Handle.Position)

                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart")
                and target.Parent and target:FindFirstChild("Handle") then
                    char.HumanoidRootPart.CFrame = target.Handle.CFrame
                end
                task.wait(0.3)
            end

            FruitInfoLabel.Text = "💾 Đang lưu trữ..."
            StoreFruitFromBackpack()
            task.wait(0.3)

            UpdateDisplay()
            HopStatusLabel.Text = "✅ Đã lưu! Tiếp tục..."
            task.wait(0.5)
        end)
        task.wait(0.05)
    end
end

task.spawn(function()
    while task.wait(0.4) do pcall(StoreFruitFromBackpack) end
end)

task.spawn(function()
    while task.wait(2) do pcall(UpdateDisplay) end
end)

-- Cập nhật timer countdown Random Fruit mỗi giây
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            if not CFG_AUTO_RANDOM then return end
            local elapsed  = tick() - RandomFruitLastBuy
            local remain   = math.max(0, CFG_RANDOM_INTERVAL - elapsed)
            local mins     = math.floor(remain / 60)
            local secs     = math.floor(remain % 60)
            RandomStatusLabel.Text = string.format(
                "🎲 Auto Random • Store sau: %02d:%02d",
                mins, secs
            )
        end)
    end
end)

-- ════════════════════════════════════════════════════
-- KHỞI ĐỘNG
-- ════════════════════════════════════════════════════
FruitInfoLabel.Text = "✅ Đang chạy tự động..."
HopStatusLabel.Text = "🌐 Đang tìm trái..."
RandomFruitLastBuy  = tick()   -- bắt đầu đếm ngay

task.spawn(MainLoop)

print(string.format([[
╔══════════════════════════════════════════════════════╗
║   Switch Hub ( Find Fruit ) - Loaded & Running!      ║
║   Team        : %s                                   
║   Auto Random : %s (check mỗi %ds)                  
║   Auto Store  : %s                                   
║   Webhook     : %s                                   
╚══════════════════════════════════════════════════════╝
]],
    CFG_TEAM,
    CFG_AUTO_RANDOM and "BẬT" or "TẮT", CFG_RANDOM_INTERVAL,
    CFG_AUTO_STORE  and "BẬT" or "TẮT",
    (CFG_WH_ON and CFG_WH_URL ~= "") and "BẬT" or "TẮT"
))
