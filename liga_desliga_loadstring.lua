--[[
    Painel Liga/Desliga para Roblox AutoJoiner - Versão LoadString
    Use este script com: loadstring(game:HttpGet("SEU_LINK_AQUI"))()
    Funciona em conjunto com o painel Python
]]

-- Serviços
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Configurações
local WEBSOCKET_URL = "ws://127.0.0.1:51948"
local SCRIPT_NAME = "AutoJoiner Control Panel"
local VERSION = "1.0"

-- Variáveis de controle
local isConnected = false
local isEnabled = true
local websocket = nil
local mainGui = nil
local statusLabel = nil
local toggleButton = nil
local logFrame = nil
local logs = {}

-- Funções de utilidade
local function log(message, color)
    color = color or Color3.fromRGB(255, 255, 255)
    local timestamp = os.date("%H:%M:%S")
    local logText = string.format("[%s] %s", timestamp, message)
    
    table.insert(logs, {text = logText, color = color})
    if #logs > 50 then
        table.remove(logs, 1)
    end
    
    if logFrame then
        updateLogDisplay()
    end
    
    print(string.format("[%s] %s", SCRIPT_NAME, message))
end

local function updateLogDisplay()
    if not logFrame then return end
    
    for i, child in pairs(logFrame:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    
    for i, logEntry in pairs(logs) do
        if i > #logs - 20 then -- Mostra apenas os últimos 20 logs
            local logLabel = Instance.new("TextLabel")
            logLabel.Text = logEntry.text
            logLabel.TextColor3 = logEntry.color
            logLabel.TextSize = 12
            logLabel.Font = Enum.Font.SourceSans
            logLabel.BackgroundTransparency = 1
            logLabel.Position = UDim2.new(0, 5, 0, (i - 1) * 15)
            logLabel.Size = UDim2.new(1, -10, 0, 15)
            logLabel.TextXAlignment = Enum.TextXAlignment.Left
            logLabel.Parent = logFrame
        end
    end
end

-- Função para conectar ao WebSocket
local function connectWebSocket()
    if websocket then
        websocket:Close()
        websocket = nil
    end
    
    log("Tentando conectar ao painel...", Color3.fromRGB(255, 255, 0))
    
    local success, ws = pcall(function()
        return WebSocket.connect(WEBSOCKET_URL)
    end)
    
    if success and ws then
        websocket = ws
        isConnected = true
        
        websocket.OnMessage:Connect(function(message)
            if isEnabled then
                log("Recebido: " .. message, Color3.fromRGB(0, 255, 0))
                
                -- Executa o script recebido
                local func, err = loadstring(message)
                if func then
                    local ok, result = pcall(func)
                    if ok then
                        log("Script executado com sucesso!", Color3.fromRGB(0, 255, 0))
                    else
                        log("Erro ao executar script: " .. tostring(result), Color3.fromRGB(255, 0, 0))
                    end
                else
                    log("Erro ao carregar script: " .. tostring(err), Color3.fromRGB(255, 0, 0))
                end
            else
                log("Script ignorado (sistema desabilitado)", Color3.fromRGB(128, 128, 128))
            end
        end)
        
        websocket.OnClose:Connect(function()
            log("Conexão perdida com o painel", Color3.fromRGB(255, 0, 0))
            isConnected = false
            websocket = nil
            
            -- Tenta reconectar após 3 segundos
            wait(3)
            if isEnabled then
                connectWebSocket()
            end
        end)
        
        log("Conectado ao painel com sucesso!", Color3.fromRGB(0, 255, 0))
        updateStatus()
    else
        log("Falha ao conectar ao painel", Color3.fromRGB(255, 0, 0))
        isConnected = false
        updateStatus()
    end
end

-- Função para desconectar
local function disconnectWebSocket()
    if websocket then
        websocket:Close()
        websocket = nil
    end
    isConnected = false
    updateStatus()
    log("Desconectado do painel", Color3.fromRGB(255, 128, 0))
end

-- Função para alternar liga/desliga
local function toggleSystem()
    isEnabled = not isEnabled
    
    if isEnabled then
        log("Sistema ATIVADO", Color3.fromRGB(0, 255, 0))
        if not isConnected then
            connectWebSocket()
        end
    else
        log("Sistema DESATIVADO", Color3.fromRGB(255, 0, 0))
        disconnectWebSocket()
    end
    
    updateStatus()
end

-- Função para atualizar o status visual
local function updateStatus()
    if not mainGui then return end
    
    if isEnabled then
        if isConnected then
            statusLabel.Text = "Status: ATIVO - Conectado"
            statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
            toggleButton.Text = "DESATIVAR"
            toggleButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        else
            statusLabel.Text = "Status: ATIVO - Desconectado"
            statusLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
            toggleButton.Text = "DESATIVAR"
            toggleButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        end
    else
        statusLabel.Text = "Status: DESATIVADO"
        statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
        toggleButton.Text = "ATIVAR"
        toggleButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    end
end

-- Função para criar a interface gráfica
local function createGui()
    if mainGui then
        mainGui:Destroy()
    end
    
    mainGui = Instance.new("ScreenGui")
    mainGui.Name = "AutoJoinerControlPanel"
    mainGui.Parent = playerGui
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 350, 0, 400)
    mainFrame.Position = UDim2.new(0.5, -175, 0.5, -200)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = mainGui
    
    -- Título
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(1, 0, 0, 40)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    titleLabel.BorderSizePixel = 0
    titleLabel.Text = SCRIPT_NAME .. " v" .. VERSION
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 18
    titleLabel.Font = Enum.Font.SourceSansBold
    titleLabel.Parent = mainFrame
    
    -- Status
    statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "StatusLabel"
    statusLabel.Size = UDim2.new(1, -20, 0, 25)
    statusLabel.Position = UDim2.new(0, 10, 0, 50)
    statusLabel.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    statusLabel.BorderSizePixel = 0
    statusLabel.Text = "Status: Iniciando..."
    statusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    statusLabel.TextSize = 14
    statusLabel.Font = Enum.Font.SourceSans
    statusLabel.Parent = mainFrame
    
    -- Botão liga/desliga
    toggleButton = Instance.new("TextButton")
    toggleButton.Name = "ToggleButton"
    toggleButton.Size = UDim2.new(0.8, 0, 0, 40)
    toggleButton.Position = UDim2.new(0.1, 0, 0, 85)
    toggleButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    toggleButton.BorderSizePixel = 0
    toggleButton.Text = "ATIVAR"
    toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleButton.TextSize = 16
    toggleButton.Font = Enum.Font.SourceSansBold
    toggleButton.Parent = mainFrame
    
    -- Botão conectar/desconectar
    local connectButton = Instance.new("TextButton")
    connectButton.Name = "ConnectButton"
    connectButton.Size = UDim2.new(0.8, 0, 0, 30)
    connectButton.Position = UDim2.new(0.1, 0, 0, 135)
    connectButton.BackgroundColor3 = Color3.fromRGB(0, 100, 255)
    connectButton.BorderSizePixel = 0
    connectButton.Text = "Conectar Manualmente"
    connectButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    connectButton.TextSize = 14
    connectButton.Font = Enum.Font.SourceSans
    connectButton.Parent = mainFrame
    
    -- Frame de logs
    local logTitle = Instance.new("TextLabel")
    logTitle.Name = "LogTitle"
    logTitle.Size = UDim2.new(1, -20, 0, 25)
    logTitle.Position = UDim2.new(0, 10, 0, 175)
    logTitle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    logTitle.BorderSizePixel = 0
    logTitle.Text = "Logs:"
    logTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    logTitle.TextSize = 14
    logTitle.Font = Enum.Font.SourceSansBold
    logTitle.Parent = mainFrame
    
    logFrame = Instance.new("Frame")
    logFrame.Name = "LogFrame"
    logFrame.Size = UDim2.new(1, -20, 0, 180)
    logFrame.Position = UDim2.new(0, 10, 0, 200)
    logFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    logFrame.BorderSizePixel = 0
    logFrame.Parent = mainFrame
    
    -- Scroll para logs
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "ScrollFrame"
    scrollFrame.Size = UDim2.new(1, 0, 1, 0)
    scrollFrame.Position = UDim2.new(0, 0, 0, 0)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.ScrollBarThickness = 6
    scrollFrame.Parent = logFrame
    
    -- Eventos dos botões
    toggleButton.MouseButton1Click:Connect(toggleSystem)
    connectButton.MouseButton1Click:Connect(function()
        if isEnabled then
            connectWebSocket()
        else
            log("Ative o sistema primeiro!", Color3.fromRGB(255, 255, 0))
        end
    end)
    
    -- Tornar a janela arrastável
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    titleLabel.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    log("Interface criada com sucesso!", Color3.fromRGB(0, 255, 255))
    updateStatus()
end

-- Função principal
local function main()
    log("Iniciando " .. SCRIPT_NAME .. "...", Color3.fromRGB(0, 255, 255))
    
    -- Aguarda o jogo carregar
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end
    
    -- Cria a interface
    createGui()
    
    -- Conecta automaticamente se estiver ativo
    if isEnabled then
        wait(1)
        connectWebSocket()
    end
    
    log("Sistema iniciado! Use a interface para controlar.", Color3.fromRGB(0, 255, 0))
end

-- Inicia o sistema
main()

-- Comandos no chat (opcional)
local function onChatted(message)
    message = message:lower()
    
    if message == "/liga" or message == "/ativar" then
        if not isEnabled then
            toggleSystem()
        else
            log("Sistema já está ativo!", Color3.fromRGB(255, 255, 0))
        end
    elseif message == "/desliga" or message == "/desativar" then
        if isEnabled then
            toggleSystem()
        else
            log("Sistema já está desativado!", Color3.fromRGB(255, 255, 0))
        end
    elseif message == "/status" then
        local status = isEnabled and "ATIVO" or "DESATIVADO"
        local connection = isConnected and "Conectado" or "Desconectado"
        log("Status: " .. status .. " - " .. connection, Color3.fromRGB(0, 255, 255))
    elseif message == "/conectar" then
        if isEnabled then
            connectWebSocket()
        else
            log("Ative o sistema primeiro!", Color3.fromRGB(255, 255, 0))
        end
    end
end

player.Chatted:Connect(onChatted)

log("Comandos disponíveis: /liga, /desliga, /status, /conectar", Color3.fromRGB(255, 255, 0))
