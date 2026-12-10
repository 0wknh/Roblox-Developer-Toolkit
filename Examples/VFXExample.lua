
--[[
    Roblox Developer Toolkit
    Example: Advanced VFX System

    Demonstrates:
    - VFXHelper integration
    - AttachmentUtils integration
    - Character attachment
    - ParticleEmitter management
    - Beam and Trail support
    - Aura configuration
    - Effect toggling
    - Cleanup management
    - Character respawning

    Requirements:
    - VFXHelper in ReplicatedStorage.VFX
    - AttachmentUtils in ReplicatedStorage.VFX
    - An aura model named ExampleVFX in ReplicatedStorage

    The ExampleVFX model should contain:
    - ParticleEmitters
    - Attachments
    - Optional Beams and Trails
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local VFXHelper = require(
    ReplicatedStorage.VFX.VFXHelper
)

local AttachmentUtils = require(
    ReplicatedStorage.VFX.AttachmentUtils
)

local Cleanup = require(
    ReplicatedStorage.Modules.Cleanup
)

local player = Players.LocalPlayer

-- Configuration

local CONFIG = {
    AuraName = "ExampleVFX",

    Enabled = true,

    ParticleMultiplier = 1,

    FollowCharacter = true,

    CleanupOnRespawn = true,

    Debug = true
}

-- Runtime variables

local currentAura = nil
local currentCleanup = nil
local characterConnection = nil

-- Debugging helper

local function debugLog(...)
    if CONFIG.Debug then
        print("[VFX System]", ...)
    end
end

-- Validate the aura asset

local function getAuraTemplate()
    local template = ReplicatedStorage:FindFirstChild(
        CONFIG.AuraName
    )

    if not template then
        warn(
            "[VFX System] Missing aura:",
            CONFIG.AuraName
        )

        return nil
    end

    if not template:IsA("Model")
        and not template:IsA("Folder")
        and not template:IsA("BasePart") then

        warn("[VFX System] Invalid aura asset type")

        return nil
    end

    return template
end

-- Locate character attachment point

local function getCharacterRoot(character)
    return character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("Torso")
end

-- Count effect components

local function getEffectStatistics(object)
    local statistics = {
        Emitters = 0,
        Beams = 0,
        Trails = 0,
        Attachments = 0
    }

    for _, descendant in ipairs(object:GetDescendants()) do
        if descendant:IsA("ParticleEmitter") then
            statistics.Emitters += 1

        elseif descendant:IsA("Beam") then
            statistics.Beams += 1

        elseif descendant:IsA("Trail") then
            statistics.Trails += 1

        elseif descendant:IsA("Attachment") then
            statistics.Attachments += 1
        end
    end

    return statistics
end

-- Apply particle configuration

local function configureParticles(object)
    local emitters = VFXHelper.GetEmitters(object)

    for _, emitter in ipairs(emitters) do
        local originalRate = emitter.Rate

        emitter.Rate = originalRate
            * CONFIG.ParticleMultiplier
    end

    debugLog("Configured", #emitters, "particle emitters")
end

-- Attach aura to character

local function attachAura(character)
    local root = getCharacterRoot(character)

    if not root then
        warn("[VFX System] Character root not found")
        return nil
    end

    local template = getAuraTemplate()

    if not template then
        return nil
    end

    local aura = template:Clone()

    aura.Name = player.Name .. "_ActiveAura"

    aura.Parent = character

    -- Position model or individual parts

    if aura:IsA("Model") then
        aura:PivotTo(root.CFrame)

        local weld = Instance.new("WeldConstraint")
        weld.Name = "AuraWeld"

        local primaryPart = aura.PrimaryPart

        if primaryPart then
            primaryPart.Anchored = false
            weld.Part0 = root
            weld.Part1 = primaryPart
            weld.Parent = primaryPart
        else
            warn(
                "[VFX System] Aura model needs a PrimaryPart"
            )
        end

    elseif aura:IsA("BasePart") then
        aura.Anchored = false
        aura.CFrame = root.CFrame

        local weld = Instance.new("WeldConstraint")
        weld.Part0 = root
        weld.Part1 = aura
        weld.Parent = aura
    end

    return aura
end

-- Enable all effects

local function enableAura(aura)
    if not aura then
        return
    end

    VFXHelper.SetEnabled(aura, true)

    debugLog("Aura enabled")
end

-- Disable all effects

local function disableAura(aura)
    if not aura then
        return
    end

    VFXHelper.SetEnabled(aura, false)

    debugLog("Aura disabled")
end

-- Trigger particle bursts

local function burstAura(aura, amount)
    if not aura then
        return
    end

    VFXHelper.Emit(aura, amount or 10)

    debugLog("Particle burst triggered")
end

-- Display effect statistics

local function printStatistics(aura)
    local stats = getEffectStatistics(aura)

    print("========== VFX STATISTICS ==========")

    for name, amount in pairs(stats) do
        print(name .. ":", amount)
    end

    print("====================================")
end

-- Remove existing aura

local function removeAura()
    if currentCleanup then
        currentCleanup:Destroy()
        currentCleanup = nil
    end

    if currentAura then
        currentAura:Destroy()
        currentAura = nil
    end

    debugLog("Aura removed")
end

-- Load aura

local function loadAura(character)
    removeAura()

    currentCleanup = Cleanup.new()

    currentAura = attachAura(character)

    if not currentAura then
        return
    end

    configureParticles(currentAura)

    if CONFIG.Enabled then
        enableAura(currentAura)
    else
        disableAura(currentAura)
    end

    printStatistics(currentAura)

    debugLog("Aura successfully loaded")
end

-- Public-style controls

local function toggleAura()
    CONFIG.Enabled = not CONFIG.Enabled

    if currentAura then
        if CONFIG.Enabled then
            enableAura(currentAura)
        else
            disableAura(currentAura)
        end
    end

    return CONFIG.Enabled
end

local function playBurst()
    burstAura(currentAura, 25)
end

local function changeParticleMultiplier(multiplier)
    assert(
        type(multiplier) == "number" and multiplier >= 0,
        "Multiplier must be a non-negative number"
    )

    CONFIG.ParticleMultiplier = multiplier

    if currentAura then
        configureParticles(currentAura)
    end
end

-- Character handling

local function onCharacterAdded(character)
    debugLog("Character spawned")

    if CONFIG.CleanupOnRespawn then
        removeAura()
    end

    loadAura(character)
end

local function onCharacterRemoving()
    debugLog("Character removing")

    removeAura()
end

-- Initialize

local function initialize()
    debugLog("Initializing VFX system")

    if player.Character then
        onCharacterAdded(player.Character)
    end

    characterConnection = player.CharacterAdded:Connect(
        onCharacterAdded
    )

    player.CharacterRemoving:Connect(
        onCharacterRemoving
    )

    debugLog("VFX system initialized")
end

-- Example usage

initialize()

-- Example: Trigger a particle burst after loading

task.delay(2, function()
    if currentAura then
        playBurst()
    end
end)

-- Example: Print current status

task.delay(3, function()
    print("Aura enabled:", CONFIG.Enabled)

    print(
        "Particle multiplier:",
        CONFIG.ParticleMultiplier
    )
end)

print("Advanced VFX Example Loaded!")
