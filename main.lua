local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local wasCarrying = false

-- 1. Check if player is carrying an item
local function isCarrying()
    local char = LocalPlayer.Character
    if not char then return false end
    
    for _, child in pairs(char:GetChildren()) do
        local name = child.Name:lower()
        if name:find("brainrot") or name:find("brain") or name:find("animal") or 
           name:find("carry") or name:find("stolen") or name:find("held") or name:find("steal") then
            return true
        end
    end
    
    for attrName, attrValue in pairs(char:GetAttributes()) do
        local name = attrName:lower()
        if (name:find("carrying") or name:find("carry") or name:find("stealing") or 
            name:find("isstealing") or name:find("hasbrainrot")) and attrValue == true then
            return true
        end
    end
    
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.WalkSpeed > 0 and humanoid.WalkSpeed <= 25 and humanoid.WalkSpeed ~= 16 then
        return true
    end
    
    return false
end

-- 2. Clean Text-Only Above Head Notification
local function startE01HeadCountdown()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("Head") then return end
    
    local head = char.Head
    
    -- Delete old UI
    if head:FindFirstChild("HeadStealUI") then
        head.HeadStealUI:Destroy()
    end
    
    -- BillboardGui directly attached to Head
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "HeadStealUI"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 600, 0, 80)
    billboard.StudsOffset = Vector3.new(0, 7, 0) -- Ù…Ø±ØªÙØ¹ Ø¬Ø¯Ø§Ù‹ ÙŠØªØ¹Ø¯Ù‰ Ø§Ù„Ø­ÙŠÙˆØ§Ù†Ø§Øª Ø§Ù„Ø¶Ø®Ù…Ø©
    billboard.AlwaysOnTop = true -- ÙŠØ¸Ù‡Ø± ÙÙˆÙ‚ Ù…Ø¬Ø³Ù… Ø§Ù„Ø­ÙŠÙˆØ§Ù† Ø¯Ø§Ø¦Ù…Ø§Ù‹
    billboard.Parent = head
    
    -- Text Label Only (No Background Box)
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1 -- Ø´ÙØ§Ù Ø¨Ø¯ÙˆÙ† Ù…Ø±Ø¨Ø¹
    textLabel.TextColor3 = Color3.fromRGB(255, 60, 60) -- Ø£Ø­Ù…Ø± ÙŠÙ†Ø¨Ù‡ Ø¨Ø§Ù„Ø®Ø·Ø±
    textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0) -- ØªØ­Ø¯ÙŠØ¯ Ø£Ø³ÙˆØ¯ Ø³Ù…ÙŠÙƒ Ù„Ø¨Ø±ÙˆØ² Ø§Ù„Ù†Øµ
    textLabel.TextStrokeTransparency = 0
    textLabel.Font = Enum.Font.FredokaOne
    textLabel.TextSize = 28 -- Ø®Ø· Ø¨Ø§Ø±Ø² ÙˆØ¶Ø®Ù… Ø¬Ø¯Ø§Ù‹
    textLabel.Text = ""
    textLabel.Parent = billboard

    -- Countdown Logic
    local duration = 3.0
    local startTime = tick()
    local finished = false
    local connection
    
    connection = RunService.RenderStepped:Connect(function()
        if finished then return end
        
        local elapsed = tick() - startTime
        local remaining = math.max(0, duration - elapsed)
        
        if textLabel and textLabel.Parent then
            if remaining > 0 then
                -- Danger State
                textLabel.Text = string.format("âš ï¸ DONT STEAL OR E01 DISCONNECT (%.1fs)", remaining)
            else
                -- Safe State
                finished = true
                connection:Disconnect()
                
                textLabel.Text = "âš¡ STEAL NOW!"
                textLabel.TextColor3 = Color3.fromRGB(50, 255, 130) -- Ø£Ø®Ø¶Ø± Ù„Ù„Ø¨Ø¯Ø¡
                
                -- Fade and destroy
                task.spawn(function()
                    task.wait(2)
                    if billboard and billboard.Parent then
                        local fadeOut = TweenService:Create(textLabel, TweenInfo.new(0.5), {
                            TextTransparency = 1,
                            TextStrokeTransparency = 1
                        })
                        fadeOut:Play()
                        fadeOut.Completed:Connect(function()
                            billboard:Destroy()
                        end)
                    end
                end)
            end
        end
    end)
end

-- 3. Automatic Detection
task.spawn(function()
    while task.wait(0.1) do
        local currentlyCarrying = isCarrying()
        
        if not wasCarrying and currentlyCarrying then
            startE01HeadCountdown()
        end
        
        wasCarrying = currentlyCarrying
    end
end)
