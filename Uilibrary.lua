--[[
    Mobile UI Library v1.0
    Compatível com: Delta, Vega X e outros executores Android
    Totalmente client-side e otimizado para mobile
]]

local MobileUI = {}
MobileUI.__index = MobileUI

-- Sistema de proteção contra execução dupla
if _G.MobileUILoaded then
    return _G.MobileUILoaded
end

-- Configurações padrão
local Themes = {
    Default = {
        Background = Color3.fromRGB(25, 25, 25),
        Surface = Color3.fromRGB(35, 35, 35),
        Primary = Color3.fromRGB(0, 120, 255),
        Text = Color3.fromRGB(255, 255, 255),
        TextSecondary = Color3.fromRGB(200, 200, 200),
        Border = Color3.fromRGB(45, 45, 45),
        Shadow = Color3.fromRGB(0, 0, 0)
    },
    Dark = {
        Background = Color3.fromRGB(10, 10, 10),
        Surface = Color3.fromRGB(20, 20, 20),
        Primary = Color3.fromRGB(100, 100, 255),
        Text = Color3.fromRGB(240, 240, 240),
        TextSecondary = Color3.fromRGB(180, 180, 180),
        Border = Color3.fromRGB(30, 30, 30),
        Shadow = Color3.fromRGB(0, 0, 0)
    },
    Green = {
        Background = Color3.fromRGB(20, 25, 20),
        Surface = Color3.fromRGB(30, 35, 30),
        Primary = Color3.fromRGB(0, 200, 100),
        Text = Color3.fromRGB(240, 255, 240),
        TextSecondary = Color3.fromRGB(180, 200, 180),
        Border = Color3.fromRGB(40, 50, 40),
        Shadow = Color3.fromRGB(0, 0, 0)
    },
    Blue = {
        Background = Color3.fromRGB(20, 25, 35),
        Surface = Color3.fromRGB(30, 35, 45),
        Primary = Color3.fromRGB(50, 150, 255),
        Text = Color3.fromRGB(240, 240, 255),
        TextSecondary = Color3.fromRGB(180, 190, 210),
        Border = Color3.fromRGB(40, 45, 60),
        Shadow = Color3.fromRGB(0, 0, 0)
    },
    Transparent = {
        Background = Color3.fromRGB(15, 15, 15),
        Surface = Color3.fromRGB(25, 25, 25),
        Primary = Color3.fromRGB(0, 200, 255),
        Text = Color3.fromRGB(255, 255, 255),
        TextSecondary = Color3.fromRGB(200, 200, 200),
        Border = Color3.fromRGB(40, 40, 40),
        Shadow = Color3.fromRGB(0, 0, 0)
    }
}

-- Utilitários
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Criação do ScreenGui principal
local function createMainGui()
    local gui = Instance.new("ScreenGui")
    gui.Name = "MobileUILibrary"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999
    
    -- Tenta parentear no CoreGui primeiro (mais estável)
    local success, result = pcall(function()
        gui.Parent = game:GetService("CoreGui")
    end)
    
    if not success then
        -- Fallback para PlayerGui
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    
    return gui
end

-- Função para criar elementos arredondados
local function createRoundedFrame(parent, size, position, color, transparency)
    local frame = Instance.new("Frame")
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = color
    frame.BackgroundTransparency = transparency or 0
    frame.BorderSizePixel = 0
    frame.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame
    
    return frame
end

-- Função para criar texto
local function createText(parent, text, size, position, color, font, textSize)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.Font = font or Enum.Font.Gotham
    label.TextSize = textSize or 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    
    return label
end

-- Sistema de personalização
function MobileUI:SetTheme(themeName)
    if Themes[themeName] then
        self.CurrentTheme = Themes[themeName]
        self:ApplyTheme()
    end
end

function MobileUI:UpdateColor(element, colorType, color)
    if self.CurrentTheme[colorType] then
        self.CurrentTheme[colorType] = color
        self:ApplyTheme()
    end
end

function MobileUI:ApplyTheme()
    if not self.Gui then return end
    
    -- Aplica cores a todos os elementos
    for _, window in pairs(self.Windows or {}) do
        window:ApplyTheme(self.CurrentTheme)
    end
    
    -- Atualiza botão flutuante
    if self.FloatingButton then
        self.FloatingButton.BackgroundColor3 = self.CurrentTheme.Primary
    end
end

-- Sistema de salvar configurações
function MobileUI:SaveConfig(configName)
    local config = {
        Theme = self.CurrentTheme,
        Windows = {}
    }
    
    for name, window in pairs(self.Windows) do
        config.Windows[name] = window:GetState()
    end
    
    local success, result = pcall(function()
        writefile(configName .. ".json", game:GetService("HttpService"):JSONEncode(config))
    end)
    
    return success
end

function MobileUI:LoadConfig(configName)
    local success, data = pcall(function()
        local content = readfile(configName .. ".json")
        return game:GetService("HttpService"):JSONDecode(content)
    end)
    
    if success then
        self:SetTheme(data.Theme)
        for name, state in pairs(data.Windows) do
            if self.Windows[name] then
                self.Windows[name]:SetState(state)
            end
        end
    end
end

-- Botão flutuante
function MobileUI:CreateFloatingButton()
    local button = createRoundedFrame(self.Gui, UDim2.new(0, 50, 0, 50), UDim2.new(0.5, -25, 0.5, -25), self.CurrentTheme.Primary, 0)
    button.Name = "FloatingButton"
    
    -- Ícone
    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(1, 0, 1, 0)
    icon.BackgroundTransparency = 1
    icon.Text = "☰"
    icon.TextColor3 = self.CurrentTheme.Text
    icon.TextSize = 24
    icon.Font = Enum.Font.GothamBold
    icon.Parent = button
    
    -- Sombra
    local shadow = Instance.new("ImageLabel")
    shadow.Size = UDim2.new(1, 10, 1, 10)
    shadow.Position = UDim2.new(0, -5, 0, -5)
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://1316045217"
    shadow.ImageColor3 = self.CurrentTheme.Shadow
    shadow.ImageTransparency = 0.7
    shadow.ZIndex = button.ZIndex - 1
    shadow.Parent = button
    
    -- Arrastar
    local dragging = false
    local dragInput, dragStart, startPos
    
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = button.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    button.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch and dragging then
            local delta = input.Position - dragStart
            button.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    -- Abrir/fechar menu
    button.MouseButton1Click:Connect(function()
        self.MenuVisible = not self.MenuVisible
        
        local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        
        if self.MenuVisible then
            for _, window in pairs(self.Windows) do
                window.Frame.Visible = true
                local tween = TweenService:Create(window.Frame, tweenInfo, {Position = UDim2.new(0.5, -300, 0.5, -200)})
                tween:Play()
            end
        else
            for _, window in pairs(self.Windows) do
                local tween = TweenService:Create(window.Frame, tweenInfo, {Position = UDim2.new(0.5, -300, 0.5, -400)})
                tween:Play()
                tween.Completed:Connect(function()
                    window.Frame.Visible = false
                end)
            end
        end
    end)
    
    self.FloatingButton = button
    return button
end

-- Sistema de Janelas
function MobileUI:CreateWindow(name, title)
    local window = {}
    window.Name = name
    window.Title = title or name
    window.Elements = {}
    window.Tabs = {}
    window.CurrentTab = nil
    
    -- Frame principal
    local frame = createRoundedFrame(self.Gui, UDim2.new(0, 600, 0, 400), UDim2.new(0.5, -300, 0.5, -200), self.CurrentTheme.Surface, 0)
    frame.Visible = false
    frame.Name = "Window_" .. name
    
    -- Barra de título
    local titleBar = createRoundedFrame(frame, UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 0, 0), self.CurrentTheme.Background, 0)
    titleBar.Name = "TitleBar"
    
    -- Título
    local titleLabel = createText(titleBar, title, UDim2.new(0.5, -20, 1, 0), UDim2.new(0, 10, 0, 0), self.CurrentTheme.Text, Enum.Font.GothamBold, 16)
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Botões de controle
    local minimizeBtn = createRoundedFrame(titleBar, UDim2.new(0, 30, 0, 30), UDim2.new(1, -70, 0, 5), self.CurrentTheme.Primary, 0)
    local minimizeText = createText(minimizeBtn, "−", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), self.CurrentTheme.Text, Enum.Font.GothamBold, 16)
    minimizeText.TextXAlignment = Enum.TextXAlignment.Center
    
    local closeBtn = createRoundedFrame(titleBar, UDim2.new(0, 30, 0, 30), UDim2.new(1, -35, 0, 5), Color3.fromRGB(200, 50, 50), 0)
    local closeText = createText(closeBtn, "×", UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), self.CurrentTheme.Text, Enum.Font.GothamBold, 20)
    closeText.TextXAlignment = Enum.TextXAlignment.Center
    
    -- Container de abas
    local tabContainer = createRoundedFrame(frame, UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 0, 40), self.CurrentTheme.Background, 0)
    tabContainer.Name = "TabContainer"
    
    -- Container de elementos
    local elementContainer = Instance.new("ScrollingFrame")
    elementContainer.Size = UDim2.new(1, 0, 1, -80)
    elementContainer.Position = UDim2.new(0, 0, 0, 80)
    elementContainer.BackgroundTransparency = 1
    elementContainer.BorderSizePixel = 0
    elementContainer.ScrollBarThickness = 4
    elementContainer.ScrollBarImageColor3 = self.CurrentTheme.Primary
    elementContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    elementContainer.Parent = frame
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = elementContainer
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        elementContainer.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 16)
    end)
    
    -- Arrastar janela
    local dragging = false
    local dragInput, dragStart, startPos
    
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    titleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    -- Minimizar/Restaurar
    local minimized = false
    minimizeBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        
        if minimized then
            local tween = TweenService:Create(frame, tweenInfo, {Size = UDim2.new(0, 600, 0, 40)})
            tween:Play()
            elementContainer.Visible = false
            tabContainer.Visible = false
        else
            elementContainer.Visible = true
            tabContainer.Visible = true
            local tween = TweenService:Create(frame, tweenInfo, {Size = UDim2.new(0, 600, 0, 400)})
            tween:Play()
        end
    end)
    
    -- Fechar
    closeBtn.MouseButton1Click:Connect(function()
        local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        local tween = TweenService:Create(frame, tweenInfo, {Position = UDim2.new(0.5, -300, 0.5, -400)})
        tween:Play()
        tween.Completed:Connect(function()
            frame.Visible = false
            self.MenuVisible = false
        end)
    end)
    
    -- Métodos da janela
    function window:CreateTab(name)
        local tab = {}
        tab.Name = name
        tab.Elements = {}
        
        -- Botão da aba
        local tabBtn = createRoundedFrame(tabContainer, UDim2.new(0, 100, 0, 30), UDim2.new(0, (#self.Tabs * 105) + 5, 0, 5), self.CurrentTheme.Surface, 0)
        local tabText = createText(tabBtn, name, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0), self.CurrentTheme.Text, Enum.Font.Gotham, 14)
        tabText.TextXAlignment = Enum.TextXAlignment.Center
        
        tabBtn.MouseButton1Click:Connect(function()
            if self.CurrentTab then
                self.CurrentTab.Button.BackgroundColor3 = self.CurrentTheme.Surface
            end
            
            tabBtn.BackgroundColor3 = self.CurrentTheme.Primary
            self.CurrentTab = tab
            
            -- Limpar elementos atuais
            for _, element in pairs(self.Elements) do
                element.Visible = false
            end
            
            -- Mostrar elementos da aba
            for _, element in pairs(tab.Elements) do
                element.Visible = true
            end
        end)
        
        tab.Button = tabBtn
        tab.Text = tabText
        
        function tab:CreateSection(name)
            local section = {}
            section.Name = name
            section.Elements = {}
            
            local sectionFrame = createRoundedFrame(elementContainer, UDim2.new(0, 580, 0, 0), UDim2.new(0, 10, 0, 0), self.CurrentTheme.Background, 0)
            sectionFrame.BackgroundTransparency = 1
            sectionFrame.Visible = false
            
            local sectionTitle = createText(sectionFrame, name, UDim2.new(1, -20, 0, 20), UDim2.new(0, 10, 0, 5), self.CurrentTheme.Text, Enum.Font.GothamBold, 14)
            
            local sectionContent = Instance.new("Frame")
            sectionContent.Size = UDim2.new(1, -20, 0, 0)
            sectionContent.Position = UDim2.new(0, 10, 0, 25)
            sectionContent.BackgroundTransparency = 1
            sectionContent.Parent = sectionFrame
            
            local contentLayout = Instance.new("UIListLayout")
            contentLayout.Padding = UDim.new(0, 4)
            contentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
            contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
            contentLayout.Parent = sectionContent
            
            contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                sectionFrame.Size = UDim2.new(0, 580, 0, contentLayout.AbsoluteContentSize.Y + 30)
            end)
            
            table.insert(tab.Elements, sectionFrame)
            table.insert(self.Elements, sectionFrame)
            
            -- Métodos da seção
            function section:CreateButton(text, callback)
                local btnFrame = createRoundedFrame(sectionContent, UDim2.new(0, 560, 0, 35), UDim2.new(0, 0, 0, 0), self.CurrentTheme.Surface, 0)
                btnFrame.BackgroundColor3 = self.CurrentTheme.Surface
                
                local btnText = createText(btnFrame, text, UDim2.new(1, -10, 1, 0), UDim2.new(0, 10, 0, 0), self.CurrentTheme.Text, Enum.Font.Gotham, 14)
                
                btnFrame.MouseButton1Click:Connect(function()
                    if callback then
                        callback()
                    end
                    
                    -- Efeito de clique
                    btnFrame.BackgroundColor3 = self.CurrentTheme.Primary
                    wait(0.1)
                    btnFrame.BackgroundColor3 = self.CurrentTheme.Surface
                end)
                
                return btnFrame
            end
            
            function section:CreateToggle(text, default, callback)
                local toggleFrame = createRoundedFrame(sectionContent, UDim2.new(0, 560, 0, 35), UDim2.new(0, 0, 0, 0), self.CurrentTheme.Surface, 0)
                
                local toggleText = createText(toggleFrame, text, UDim2.new(0, 500, 1, 0), UDim2.new(0, 10, 0, 0), self.CurrentTheme.Text, Enum.Font.Gotham, 14)
                
                local toggleBtn = createRoundedFrame(toggleFrame, UDim2.new(0, 40, 0, 20), UDim2.new(1, -50, 0, 7.5), self.CurrentTheme.Background, 0)
                local toggleIndicator = createRoundedFrame(toggleBtn, UDim2.new(0, 16, 0, 16), UDim2.new(0, 2, 0, 2), self.CurrentTheme.Text, 0)
                
                local state = default or false
                
                local function updateToggle()
                    if state then
                        toggleIndicator:TweenPosition(UDim2.new(0, 22, 0, 2), "Out", "Quart", 0.2, true)
                        toggleBtn.BackgroundColor3 = self.CurrentTheme.Primary
                    else
                        toggleIndicator:TweenPosition(UDim2.new(0, 2, 0, 2), "Out", "Quart", 0.2, true)
                        toggleBtn.BackgroundColor3 = self.CurrentTheme.Background
                    end
                end
                
                updateToggle()
                
                toggleFrame.MouseButton1Click:Connect(function()
                    state = not state
                    updateToggle()
                    if callback then
                        callback(state)
                    end
                end)
                
                return toggleFrame, function() return state end
            end
            
            function section:CreateSlider(text, min, max, default, callback)
                local sliderFrame = createRoundedFrame(sectionContent, UDim2.new(0, 560, 0, 50), UDim2.new(0, 0, 0, 0), self.CurrentTheme.Surface, 0)
                
                local sliderText = createText(sliderFrame, text, UDim2.new(0, 400, 0, 20), UDim2.new(0, 10, 0, 5), self.CurrentTheme.Text, Enum.Font.Gotham, 14)
                
                local valueText = createText(sliderFrame, tostring(default or min), UDim2.new(0, 150, 0, 20), UDim2.new(1, -160, 0, 5), self.CurrentTheme.TextSecondary, Enum.Font.Gotham, 14)
                valueText.TextXAlignment = Enum.TextXAlignment.Right
                
                local sliderBar = createRoundedFrame(sliderFrame, UDim2.new(0, 540, 0, 4), UDim2.new(0, 10, 0, 30), self.CurrentTheme.Background, 0)
                
                local sliderFill = createRoundedFrame(sliderBar, UDim2.new(0, 0, 1, 0), UDim2.new(0, 0, 0, 0), self.CurrentTheme.Primary, 0)
                sliderFill.Corner.CornerRadius = UDim.new(0, 0)
                
                local sliderKnob = createRoundedFrame(sliderFrame, UDim2.new(0, 20, 0, 20), UDim2.new(0, 10, 0, 22), self.CurrentTheme.Text, 0)
                sliderKnob.Corner.CornerRadius = UDim.new(0, 10)
                
                local value = default or min
                
                local function updateSlider(inputPos)
                    local barPos = sliderBar.AbsolutePosition.
