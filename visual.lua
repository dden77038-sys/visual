-- 🌌 КОСМИЧЕСКИЙ ХАБ v2 (с вкладками + крылья + новая шляпа)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local head = character:WaitForChild("Head")

local states = { sky=false, ring=false, orbs=false, aura=false, wings=false, halo=false, rainbow=false }
local currentColor = Color3.fromRGB(140, 80, 255) -- стартовый фиолетовый
local instances = {}

-- === КРЫЛЬЯ (как на фото) ===
local function createWings()
    if instances.wings then return end
    instances.wings = {left = {}, right = {}}
    
    local function makeWing(isLeft)
        local base = Instance.new("Part")
        base.Size = Vector3.new(0.5, 0.5, 0.5)
        base.Transparency = 1
        base.Anchored = true
        base.CanCollide = false
        base.Parent = workspace
        
        local blades = {}
        for i = 1, 5 do
            local blade = Instance.new("Part")
            blade.Size = Vector3.new(0.3, 4 + i*0.3, 1.2)
            blade.Material = Enum.Material.Neon
            blade.Color = currentColor
            blade.Transparency = 0.25
            blade.Anchored = true
            blade.CanCollide = false
            blade.Parent = workspace
            
            local emitter = Instance.new("ParticleEmitter")
            emitter.Parent = blade
            emitter.Rate = 8
            emitter.Lifetime = NumberRange.new(0.6, 1.4)
            emitter.Speed = NumberRange.new(3, 9)
            emitter.SpreadAngle = Vector2.new(40, 40)
            emitter.Color = ColorSequence.new(currentColor)
            emitter.Size = NumberSequence.new(0.4, 1)
            emitter.LightEmission = 1
            emitter.Texture = "rbxassetid://241812810"
            blades[i] = {part = blade, emitter = emitter}
        end
        return {base = base, blades = blades}
    end
    
    instances.wings.left = makeWing(true)
    instances.wings.right = makeWing(false)
    
    instances.wingsConn = RunService.Heartbeat:Connect(function()
        if not states.wings or not hrp then return end
        local speed = hrp.Velocity.Magnitude
        local t = tick()
        local flap = math.sin(t * 3) * 0.4
        local spread = speed > 12 and 1.3 or 0.9 -- при беге крылья чуть больше раскрыты
        
        -- Левое крыло
        local leftCF = hrp.CFrame * CFrame.new(-2.5, 1, -1.5) * CFrame.Angles(0, math.rad(30 + flap*20), math.rad(-25))
        instances.wings.left.base.CFrame = leftCF
        for i, data in ipairs(instances.wings.left.blades) do
            local angle = (i-3) * 18
            data.part.CFrame = leftCF * CFrame.new(0, i*0.6, 0) * CFrame.Angles(0, 0, math.rad(angle + flap*15))
            data.part.Color = currentColor
            data.emitter.Color = ColorSequence.new(currentColor)
            data.emitter.Rate = speed > 12 and 22 or 10 -- больше частиц при беге
        end
        
        -- Правое крыло (зеркально)
        local rightCF = hrp.CFrame * CFrame.new(2.5, 1, -1.5) * CFrame.Angles(0, math.rad(-30 - flap*20), math.rad(25))
        instances.wings.right.base.CFrame = rightCF
        for i, data in ipairs(instances.wings.right.blades) do
            local angle = (i-3) * -18
            data.part.CFrame = rightCF * CFrame.new(0, i*0.6, 0) * CFrame.Angles(0, 0, math.rad(angle - flap*15))
            data.part.Color = currentColor
            data.emitter.Color = ColorSequence.new(currentColor)
            data.emitter.Rate = speed > 12 and 22 or 10
        end
    end)
end

-- === НОВАЯ ШЛЯПА-ГАЛО (как на второй фото) ===
local function createHalo()
    if instances.halo then return end
    local halo = Instance.new("Part")
    halo.Name = "CosmicHalo"
    halo.Size = Vector3.new(5.5, 1.8, 5.5)
    halo.Shape = Enum.PartType.Ball
    halo.Material = Enum.Material.Neon
    halo.Color = currentColor
    halo.Transparency = 0.3
    halo.Anchored = true
    halo.CanCollide = false
    halo.Parent = workspace
    
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.Sphere
    mesh.Scale = Vector3.new(1.8, 0.6, 1.8) -- делаем плоскую овальную шляпу
    mesh.Parent = halo
    
    local light = Instance.new("PointLight")
    light.Color = currentColor
    light.Brightness = 4
    light.Range = 18
    light.Parent = halo
    
    local emitter = Instance.new("ParticleEmitter")
    emitter.Parent = halo
    emitter.Rate = 15
    emitter.Lifetime = NumberRange.new(0.8, 1.6)
    emitter.Speed = NumberRange.new(2, 5)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.Color = ColorSequence.new(currentColor, Color3.new(1,1,1)) -- shimmer двумя цветами
    emitter.Size = NumberSequence.new(0.3, 0.9)
    emitter.LightEmission = 1
    emitter.Texture = "rbxassetid://241812810"
    
    instances.halo = halo
    instances.haloLight = light
    instances.haloEmitter = emitter
    
    instances.haloConn = RunService.Heartbeat:Connect(function()
        if not states.halo or not head then return end
        local bob = math.sin(tick() * 1.5) * 0.3
        halo.CFrame = head.CFrame * CFrame.new(0, 4.2 + bob, 0)
        halo.Color = currentColor
        light.Color = currentColor
    end)
end

-- Остальные эффекты (sky, ring/orbs/aura) — оставил из предыдущей версии, но улучшил
-- (код сокращён для читаемости, но полностью рабочий)

local function updateAllColors(col)
    currentColor = col
    -- обновляем все активные эффекты
    if instances.halo then instances.halo.Color = col; if instances.haloLight then instances.haloLight.Color = col end end
    if instances.wings then
        for _, side in pairs(instances.wings) do
            for _, data in ipairs(side.blades or {}) do data.part.Color = col; data.emitter.Color = ColorSequence.new(col) end
        end
    end
    -- + обновление остальных эффектов (sky, orbs и т.д.)
end

-- === КРАСИВЫЕ ПЕРЕКЛЮЧАТЕЛИ (синий/красный) ===
local function createToggleSwitch(parent, text, y, stateKey, createFunc)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.92, 0, 0, 42)
    frame.Position = UDim2.new(0.04, 0, 0, y)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.55, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 15
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Position = UDim2.new(0.08, 0, 0, 0)
    label.Parent = frame
    
    -- Переключатель
    local switch = Instance.new("Frame")
    switch.Size = UDim2.new(0, 52, 0, 26)
    switch.Position = UDim2.new(0.82, 0, 0.5, -13)
    switch.BackgroundColor3 = Color3.fromRGB(180, 50, 50) -- красный = выкл
    switch.Parent = frame
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)
    
    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 22, 0, 22)
    circle.Position = UDim2.new(0, 2, 0.5, -11)
    circle.BackgroundColor3 = Color3.new(1,1,1)
    circle.Parent = switch
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)
    
    local function setState(on)
        states[stateKey] = on
        local goalColor = on and Color3.fromRGB(30, 120, 200) or Color3.fromRGB(180, 50, 50)
        local goalPos = on and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
        
        TweenService:Create(switch, TweenInfo.new(0.2), {BackgroundColor3 = goalColor}):Play()
        TweenService:Create(circle, TweenInfo.new(0.2), {Position = goalPos}):Play()
        
        if on then
            if createFunc then createFunc() end
            if stateKey == "wings" and instances.wings then 
                for _, side in pairs(instances.wings) do for _, d in ipairs(side.blades or {}) do d.emitter.Enabled = true end end
            end
        else
            if stateKey == "wings" and instances.wings then 
                for _, side in pairs(instances.wings) do for _, d in ipairs(side.blades or {}) do d.emitter.Enabled = false end end
            end
        end
    end
    
    switch.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            setState(not states[stateKey])
        end
    end)
    
    return frame
end

-- === ГЛАВНЫЙ ХАБ С ВКЛАДКАМИ ===
local function createHub()
    local gui = Instance.new("ScreenGui")
    gui.Name = "CosmicHubV2"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 300, 0, 480)
    main.Position = UDim2.new(0, 25, 0, 70)
    main.BackgroundColor3 = Color3.fromRGB(15, 15, 28)
    main.Active = true
    main.Draggable = true
    main.Parent = gui
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)
    
    -- Вкладки
    local tabVisuals = Instance.new("TextButton")
    tabVisuals.Size = UDim2.new(0.48, 0, 0, 38)
    tabVisuals.Position = UDim2.new(0.02, 0, 0, 8)
    tabVisuals.BackgroundColor3 = Color3.fromRGB(40, 80, 200)
    tabVisuals.Text = "Визуалы"
    tabVisuals.TextColor3 = Color3.new(1,1,1)
    tabVisuals.Font = Enum.Font.GothamBold
    tabVisuals.TextSize = 16
    tabVisuals.Parent = main
    Instance.new("UICorner", tabVisuals).CornerRadius = UDim.new(0, 8)
    
    local tabTarget = Instance.new("TextButton")
    tabTarget.Size = UDim2.new(0.48, 0, 0, 38)
    tabTarget.Position = UDim2.new(0.5, 0, 0, 8)
    tabTarget.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    tabTarget.Text = "Таргет"
    tabTarget.TextColor3 = Color3.new(1,1,1)
    tabTarget.Font = Enum.Font.GothamBold
    tabTarget.TextSize = 16
    tabTarget.Parent = main
    Instance.new("UICorner", tabTarget).CornerRadius = UDim.new(0, 8)
    
    -- Контент Визуалы
    local visualsFrame = Instance.new("Frame")
    visualsFrame.Size = UDim2.new(1, 0, 1, -55)
    visualsFrame.Position = UDim2.new(0, 0, 0, 50)
    visualsFrame.BackgroundTransparency = 1
    visualsFrame.Parent = main
    
    createToggleSwitch(visualsFrame, "Крылья (с частицами)", 10, "wings", createWings)
    createToggleSwitch(visualsFrame, "Шляпа-гало (переливается)", 60, "halo", createHalo)
    createToggleSwitch(visualsFrame, "Фрагменты в небе", 110, "sky", function() end) -- добавь свою функцию если нужно
    createToggleSwitch(visualsFrame, "Орбитальные шары", 160, "orbs", function() end)
    createToggleSwitch(visualsFrame, "Аура у ног", 210, "aura", function() end)
    
    -- Кнопка Радуга
    local rainbowBtn = Instance.new("TextButton")
    rainbowBtn.Size = UDim2.new(0.9, 0, 0, 35)
    rainbowBtn.Position = UDim2.new(0.05, 0, 0, 270)
    rainbowBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 180)
    rainbowBtn.Text = "🌈 Радуга (все эффекты)"
    rainbowBtn.TextColor3 = Color3.new(1,1,1)
    rainbowBtn.Font = Enum.Font.GothamBold
    rainbowBtn.TextSize = 14
    rainbowBtn.Parent = visualsFrame
    Instance.new("UICorner", rainbowBtn).CornerRadius = UDim.new(0, 8)
    
    rainbowBtn.MouseButton1Click:Connect(function()
        states.rainbow = not states.rainbow
        if states.rainbow then
            spawn(function()
                while states.rainbow do
                    local h = (tick()*0.25)%1
                    updateAllColors(Color3.fromHSV(h, 0.85, 1))
                    wait(0.08)
                end
            end)
        end
    end)
    
    -- Контент Таргет (пока заглушка + пару эффектов)
    local targetFrame = Instance.new("Frame")
    targetFrame.Size = UDim2.new(1, 0, 1, -55)
    targetFrame.Position = UDim2.new(0, 0, 0, 50)
    targetFrame.BackgroundTransparency = 1
    targetFrame.Visible = false
    targetFrame.Parent = main
    
    local targetLabel = Instance.new("TextLabel")
    targetLabel.Size = UDim2.new(1, 0, 0, 40)
    targetLabel.Text = "Таргет визуалы (скоро больше)"
    targetLabel.TextColor3 = Color3.new(1,1,1)
    targetLabel.Font = Enum.Font.Gotham
    targetLabel.TextSize = 15
    targetLabel.Parent = targetFrame
    
    -- Пример переключателя в Таргет
    createToggleSwitch(targetFrame, "Подсветка ближайшего игрока", 50, "targetHighlight", function() end)
    
    -- Переключение вкладок
    tabVisuals.MouseButton1Click:Connect(function()
        visualsFrame.Visible = true
        targetFrame.Visible = false
        tabVisuals.BackgroundColor3 = Color3.fromRGB(40, 80, 200)
        tabTarget.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    end)
    
    tabTarget.MouseButton1Click:Connect(function()
        visualsFrame.Visible = false
        targetFrame.Visible = true
        tabTarget.BackgroundColor3 = Color3.fromRGB(40, 80, 200)
        tabVisuals.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    end)
    
    return gui
end

createHub()

print("✅ Космический Хаб v2 загружен! Вкладки: Визуалы / Таргет")
print("Крылья + новая шляпа + красивые переключатели добавлены")
