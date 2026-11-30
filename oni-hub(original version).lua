local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local slientaim = false
local RunService = game:GetService("RunService")
local espline = false
local espbox = false
local LineType = "Below" 

local ESPThickness = 1.5
local ESPBoxes = {}
local LineThickness = 1.5
local RainbowSpeed = 0.5
local ESPLines = {}


local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Oni Hub",
   Icon = 0, -- Icon in Topbar. Can use Lucide Icons (string) or Roblox Image (number). 0 to use no icon (default).
   LoadingTitle = "tiktok: @bokhangtrn29",
   LoadingSubtitle = "by KhangMods",
   ShowText = "OniHub", -- for mobile users to unhide Rayfield, change if you'd like
   Theme = "Default", -- Check https://docs.sirius.menu/rayfield/configuration/themes

   ToggleUIKeybind = "K", -- The keybind to toggle the UI visibility (string like "K" or Enum.KeyCode)

   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false, -- Prevents Rayfield from emitting warnings when the script has a version mismatch with the interface.

   -- ScriptID = "sid_xxxxxxxxxxxx", -- Your Script ID from developer.sirius.menu — enables analytics, managed keys, and script hosting

   ConfigurationSaving = {
      Enabled = true,
      FolderName = nil, -- Create a custom folder for your hub/game
      FileName = "Big Hub"
   },

   Discord = {
      Enabled = false, -- Prompt the user to join your Discord server if their executor supports it
      Invite = "noinvitelink", -- The Discord invite code, do not include Discord.gg/. E.g. Discord.gg/ABCD would be ABCD
      RememberJoins = true -- Set this to false to make them join the Discord every time they load it up
   },

   KeySystem = false, -- Set this to true to use our key system
   KeySettings = {
      Title = "Untitled",
      Subtitle = "Key System",
      Note = "No method of obtaining the key is provided", -- Use this to tell the user how to get a key
      FileName = "Key", -- It is recommended to use something unique, as other scripts using Rayfield may overwrite your key file
      SaveKey = true, -- The user's key will be saved, but if you change the key, they will be unable to use your script
      GrabKeyFromSite = false, -- If this is true, set Key below to the RAW site you would like Rayfield to get the key from
      Key = {"Hello"} -- List of keys that the system will accept, can be RAW file links (pastebin, github, etc.) or simple strings ("hello", "key22")
   }
})

local Tab1 = Window:CreateTab("Main", 4483362458) -- Title, Image

local Tab2 = Window:CreateTab("Esp", 4483362458) -- Title, Image

local function getValidEnemies()
    local enemies = {}
        local charactersFolder = workspace:FindFirstChild("PlayersCharacters")
    if not charactersFolder then return enemies end
    for _, model in ipairs(charactersFolder:GetChildren()) do
        if model:IsA("Model") and model ~= LocalPlayer.Character then
            local humanoid = model:FindFirstChild("Humanoid")
            local head = model:FindFirstChild("Head")
            if humanoid and humanoid.Health > 0 and head and head:IsA("BasePart") then
                if not model:FindFirstChild("ForceField") then
                    table.insert(enemies, {model = model, head = head})
                end
            end
        end
    end
    return enemies
end
local function getClosestEnemyToCrosshair()
    local enemies = getValidEnemies()
    if #enemies == 0 then return nil end
    local viewportSize = Camera.ViewportSize
    local center = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
    local bestEnemy = nil
    local bestDistance = math.huge
    for _, enemy in ipairs(enemies) do
        local headPos = enemy.head.Position
        local screenPos, onScreen = Camera:WorldToViewportPoint(headPos)
        if onScreen then
            local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
            if distance < bestDistance then
                bestDistance = distance
                bestEnemy = enemy
            end
        end
    end
    if not bestEnemy then
        local cameraPos = Camera.CFrame.Position
        local minDist = math.huge
        for _, enemy in ipairs(enemies) do
            local dist = (enemy.head.Position - cameraPos).Magnitude
            if dist < minDist then
                minDist = dist
                bestEnemy = enemy
            end
        end
    end
    return bestEnemy
end

local CameraController = require(game:GetService("ReplicatedStorage").Utils.CameraController)
local originalGetAimRay = CameraController.GetAimRay
CameraController.GetAimRay = function(self, ...)

 if slientaim == true then
     local origin, _ = originalGetAimRay(self, ...)
    local targetEnemy = getClosestEnemyToCrosshair()
    if targetEnemy then
        local headPos = targetEnemy.head.Position
        local direction = (headPos - origin).Unit
        return origin, direction
        
    end
   end
    return originalGetAimRay(self, ...)
end

--ESP BOX--
local function GetEnemyCharacters()
    local list = {}
    local customFolder = workspace:FindFirstChild("PlayersCharacters")
    
    if customFolder then
        for _, model in ipairs(customFolder:GetChildren()) do
            if model:IsA("Model") and model ~= LocalPlayer.Character then
                table.insert(list, model)
            end
        end
    else
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                table.insert(list, player.Character)
            end
        end
    end
    return list
end

-- Hàm tạo khung vẽ 2D mới
local function CreateESPBox()
    local box = Drawing.new("Square")
    box.Visible = false
    box.Thickness = ESPThickness
    box.Transparency = 1
    box.Filled = false
    return box
end

-- Vòng lặp cập nhật khung theo từng khung hình (FPS)
RunService.RenderStepped:Connect(function()
    if espbox == true then
         local validEnemies = {}
         local rainbowColor = Color3.fromHSV((tick() * 0.5) % 1, 1, 1)
        for _, model in ipairs(GetEnemyCharacters()) do
            local humanoid = model:FindFirstChild("Humanoid")
            local rootPart = model:FindFirstChild("HumanoidRootPart")
            local head = model:FindFirstChild("Head")

            if humanoid and humanoid.Health > 0 and rootPart and head then
                validEnemies[model] = true

                if not ESPBoxes[model] then
                    ESPBoxes[model] = CreateESPBox()
                end

                local box = ESPBoxes[model]
                local rootPos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)

                if onScreen then
                    local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                    local legPos = Camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))

                    local height = math.abs(headPos.Y - legPos.Y)
                    local width = height / 1.8

                    box.Size = Vector2.new(width, height)
                    box.Position = Vector2.new(rootPos.X - width / 2, headPos.Y)
                    box.Color = rainbowColor
                    box.Visible = true
                else
                    box.Visible = false
                end
            end
        end

        -- Xóa khung của kẻ địch đã chết hoặc thoát trận
        for model, box in pairs(ESPBoxes) do
            if not validEnemies[model] then
                box:Remove()
                ESPBoxes[model] = nil
            end
        end
    end
end)

--ESP LINE--
local function GetEnemyCharacters()
    local list = {}
    local customFolder = workspace:FindFirstChild("PlayersCharacters")
    
    if customFolder then
        for _, model in ipairs(customFolder:GetChildren()) do
            if model:IsA("Model") and model ~= LocalPlayer.Character then
                table.insert(list, model)
            end
        end
    else
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                table.insert(list, player.Character)
            end
        end
    end
    return list
end

local function CreateESPLine()
    local line = Drawing.new("Line")
    line.Visible = false
    line.Thickness = LineThickness
    line.Transparency = 1
    return line
end

RunService.RenderStepped:Connect(function()
    if espline == true then
        local validEnemies = {}
        local viewportSize = Camera.ViewportSize
        local lineOrigin = Vector2.new(viewportSize.X / 2, viewportSize.Y) -- Mặc định Ở dưới

        if LineType == "top" then
            lineOrigin = Vector2.new(viewportSize.X / 2, 0) -- Mép trên cùng màn hình
        elseif LineType == "Center" then
            lineOrigin = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2) -- Chính giữa tâm ngắm
        end
 -- Xuất phát từ đáy màn hình
        local rainbowColor = Color3.fromHSV((tick() * RainbowSpeed) % 1, 1, 1)

        for _, model in ipairs(GetEnemyCharacters()) do
            local humanoid = model:FindFirstChild("Humanoid")
            local rootPart = model:FindFirstChild("HumanoidRootPart")

            if humanoid and humanoid.Health > 0 and rootPart then
                validEnemies[model] = true

                if not ESPLines[model] then
                    ESPLines[model] = CreateESPLine()
                end

                local line = ESPLines[model]
                local rootPos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)

                if onScreen then
                    local legPos = Camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))
                    line.From = lineOrigin
                    line.To = Vector2.new(rootPos.X, legPos.Y)
                    line.Color = rainbowColor
                    line.Visible = true
                else
                    line.Visible = false
                end
            end
        end

        for model, line in pairs(ESPLines) do
            if not validEnemies[model] then
                line:Remove()
                ESPLines[model] = nil
            end
        end
    end
end)

local Toggle = Tab1:CreateToggle({
   Name = "Slient aim",
   CurrentValue = false,
   Flag = "Toggle1", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(Value)

   slientaim = Value
   -- The function that takes place when the toggle is pressed
   -- The variable (Value) is a boolean on whether the toggle is true or false
   end,
})

local Toggle = Tab2:CreateToggle({
   Name = "Esp Box",
   CurrentValue = false,
   Flag = "Toggle1", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(Value)
    espbox = Value

    if espbox == false then
           for model, box in pairs(ESPBoxes) do
               if box then
                   box:Remove() 
               end
           end
           ESPBoxes = {} 
       end
   end,
})

local Toggle = Tab2:CreateToggle({
   Name = "Esp Line",
   CurrentValue = false,
   Flag = "Toggle1", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(Value)
    espline = Value

    if espline == false then
           for model, line in pairs(ESPLines) do
               if line then
                   line:Remove() -- Xóa khung vuông khỏi màn hình
               end
           end
           ESPLines = {} -- Làm sạch danh sách lưu trữ
       end
   end,

 
})

  Tab2:CreateDropdown({
   Name = "Type line",
   Options = {"Below", "Center", "Top"},
   CurrentOption = {"Ở dưới"},
   MultipleOptions = false,
   Flag = "LineTypeFlag",
   Callback = function(Options)
       LineType = Options[1] -- Lấy tên lựa chọn người dùng vừa bấm
       
        if espline == true then
           LineType = Options[1]
       else
           Rayfield:Notify({
               Title = "Notification",
               Content = Please enable ESP first!",
               Duration = 3
           })
       end
   end,
})
