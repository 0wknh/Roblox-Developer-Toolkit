
--[[
    Roblox Developer Toolkit
    Example: Advanced Number Formatting

    Demonstrates:
    - Large number formatting
    - Custom decimal precision
    - Currency formatting
    - Negative number support
    - Compact number display
    - Leaderboard integration
    - Live UI updates

    Requirements:
    - NumberFormatter ModuleScript in ReplicatedStorage.Modules
    - A ScreenGui with a TextLabel named CurrencyLabel
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NumberFormatter = require(
    ReplicatedStorage.Modules.NumberFormatter
)

local player = Players.LocalPlayer

-- Configuration

local CONFIG = {
    CurrencySymbol = "$",
    DecimalPlaces = 2,
    UpdateInterval = 0.25,

    TestValues = {
        100,
        1000,
        15000,
        1500000,
        2500000000,
        1000000000000,
        1000000000000000,
        -5000000
    }
}

-- Custom formatting helpers

local function formatCurrency(amount)
    return CONFIG.CurrencySymbol
        .. NumberFormatter.Format(
            amount,
            CONFIG.DecimalPlaces
        )
end

local function formatPercentage(value)
    return string.format("%.2f%%", value * 100)
end

local function formatWithSign(value)
    if value > 0 then
        return "+" .. NumberFormatter.Format(value)
    elseif value < 0 then
        return NumberFormatter.Format(value)
    end

    return "0"
end

-- Print formatting examples

local function runFormattingTests()
    print("================================")
    print("NUMBER FORMATTER TESTS")
    print("================================")

    for _, value in ipairs(CONFIG.TestValues) do
        print(
            "Original:",
            value,
            "| Formatted:",
            NumberFormatter.Format(value)
        )
    end

    print("================================")
end

-- Demonstrate currency formatting

local function runCurrencyTests()
    print("CURRENCY FORMATTING")

    local balances = {
        250,
        1500,
        250000,
        1000000,
        750000000
    }

    for _, balance in ipairs(balances) do
        print(formatCurrency(balance))
    end
end

-- Demonstrate percentage formatting

local function runPercentageTests()
    print("PERCENTAGE FORMATTING")

    local chances = {
        0.01,
        0.05,
        0.25,
        0.5,
        1
    }

    for _, chance in ipairs(chances) do
        print(formatPercentage(chance))
    end
end

-- UI integration

local function setupCurrencyDisplay()
    local playerGui = player:WaitForChild("PlayerGui")

    local screenGui = playerGui:FindFirstChild("CurrencyGui")

    if not screenGui then
        screenGui = Instance.new("ScreenGui")
        screenGui.Name = "CurrencyGui"
        screenGui.ResetOnSpawn = false
        screenGui.Parent = playerGui
    end

    local label = screenGui:FindFirstChild("CurrencyLabel")

    if not label then
        label = Instance.new("TextLabel")
        label.Name = "CurrencyLabel"
        label.Size = UDim2.fromOffset(300, 60)
        label.Position = UDim2.fromOffset(20, 20)
        label.BackgroundTransparency = 0.2
        label.TextScaled = true
        label.Font = Enum.Font.GothamBold
        label.Parent = screenGui
    end

    return label
end

-- Leaderstats integration

local function setupLeaderboardDisplay()
    local label = setupCurrencyDisplay()

    local leaderstats = player:WaitForChild("leaderstats")
    local coins = leaderstats:WaitForChild("Coins")

    local function updateDisplay()
        label.Text = formatCurrency(coins.Value)
    end

    updateDisplay()

    local connection = coins:GetPropertyChangedSignal("Value"):Connect(
        updateDisplay
    )

    return connection
end

-- Demonstration of number progression

local function simulateProgression()
    local currentValue = 100

    print("SIMULATING INCREMENTAL PROGRESSION")

    for index = 1, 10 do
        currentValue *= 10

        print(
            "Stage:",
            index,
            "| Balance:",
            NumberFormatter.Format(currentValue)
        )

        task.wait(0.1)
    end
end

-- Run demonstrations

runFormattingTests()
runCurrencyTests()
runPercentageTests()
simulateProgression()

-- Connect to the player's leaderboard if available

task.spawn(function()
    local success, result = pcall(setupLeaderboardDisplay)

    if success then
        print("Currency display connected successfully")
    else
        warn("Could not connect currency display:", result)
    end
end)

print("Number Formatting Example Loaded!")
