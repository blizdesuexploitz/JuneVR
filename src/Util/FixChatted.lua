--[[
    Chatted Fix (Updated for TextChatService)
    Original by Stefanuk12

    Information:
    Fixes old .Chatted scripts by firing Player.Chatted and Players.PlayerChatted
    when TextChatService.MessageReceived (or legacy OnMessageDoneFiltering) fires.
    Simply put in autoexec or load before SauceVR.
]]

-- // Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

-- // Vars
local LocalPlayer = Players.LocalPlayer

-- // Helper to fire legacy signals safely
local function FireChattedSignals(Player, Message, Channel)
    if not Player or Player == LocalPlayer then
        return
    end

    if firesignal then
        pcall(firesignal, Player.Chatted, Message, Channel)
        pcall(firesignal, Players.PlayerChatted, nil, Player, Message, nil)
    end
end

-- // Connect to TextChatService (Modern Chat)
if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
    TextChatService.MessageReceived:Connect(function(TextChatMessage)
        local TextSource = TextChatMessage.TextSource
        if not TextSource then
            return
        end

        local Player = Players:GetPlayerByUserId(TextSource.UserId)
        local Message = TextChatMessage.Text
        local Channel = TextChatMessage.TextChannel and TextChatMessage.TextChannel.Name or "RBXGeneral"

        FireChattedSignals(Player, Message, Channel)
    end)
else
    -- // Fallback for Legacy Chat (if ever present)
    local ChatEvents = ReplicatedStorage:WaitForChild("DefaultChatSystemChatEvents", 5)
    local OnMessageDoneFiltering = ChatEvents and ChatEvents:WaitForChild("OnMessageDoneFiltering", 5)

    if OnMessageDoneFiltering then
        OnMessageDoneFiltering.OnClientEvent:Connect(function(Data)
            if type(Data) ~= "table" then
                return
            end

            local Player = Data.FromSpeaker and Players:FindFirstChild(Data.FromSpeaker)
            local Message = Data.Message
            local Channel = Data.OriginalChannel

            FireChattedSignals(Player, Message, Channel)
        end)
    end
end

return true
