
--[[
    Roblox Developer Toolkit
    Automated Test Runner

    Runs all available toolkit test suites.

    Place this Script in ServerScriptService.
    Keep the Tests folder inside ReplicatedStorage.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TestsFolder = ReplicatedStorage:WaitForChild("Tests")

local TestSuites = {
    "NumberFormatterTests",
    "TableUtilsTests",
    "CleanupTests"
}

local totalPassed = 0
local totalFailed = 0
local completedSuites = 0

print("")
print("============================================")
print(" ROBLOX DEVELOPER TOOLKIT TEST RUNNER")
print("============================================")

for _, suiteName in ipairs(TestSuites) do
    print("")
    print("Running:", suiteName)

    local suite = TestsFolder:FindFirstChild(suiteName)

    if not suite then
        warn("Missing test suite:", suiteName)
        totalFailed += 1
        continue
    end

    local success, result = pcall(function()
        local testModule = require(suite)

        assert(
            type(testModule.Run) == "function",
            "Test suite must expose a Run function"
        )

        return testModule.Run()
    end)

    if success then
        completedSuites += 1

        if result then
            print("[SUCCESS]", suiteName)
        else
            warn("[FAILED]", suiteName)
        end
    else
        warn("[ERROR]", suiteName, result)
        totalFailed += 1
    end
end

print("")
print("============================================")
print(" FINAL TEST REPORT")
print("============================================")

print("Completed suites:", completedSuites)
print("Total suites:", #TestSuites)
print("Runner errors:", totalFailed)

print("============================================")
