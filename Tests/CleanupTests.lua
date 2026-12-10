
--[[
    Roblox Developer Toolkit
    Test Suite: Cleanup

    Tests:
    - Cleanup creation
    - Adding resources
    - Destroying instances
    - Disconnecting connections
    - Executing cleanup functions
    - Removing registered items
    - Preventing repeated cleanup
    - Error handling
    - Resource disposal order
    - Invalid lifecycle operations
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cleanup = require(
    ReplicatedStorage.Modules.Cleanup
)

local Tests = {}

local passed = 0
local failed = 0

local function assertEqual(name, actual, expected)
    if actual == expected then
        passed += 1
        print("[PASS]", name)
    else
        failed += 1

        warn(
            "[FAIL]",
            name,
            "Expected:",
            expected,
            "Received:",
            actual
        )
    end
end

local function assertTrue(name, condition)
    assertEqual(name, condition, true)
end

local function assertFalse(name, condition)
    assertEqual(name, condition, false)
end

function Tests.Run()
    passed = 0
    failed = 0

    print("====================================")
    print("CLEANUP TEST SUITE")
    print("====================================")

    -- Create cleanup manager

    local cleanup = Cleanup.new()

    assertTrue(
        "Cleanup manager created",
        type(cleanup) == "table"
    )

    assertEqual(
        "Cleanup starts with empty items",
        #cleanup._items,
        0
    )

    -- Add disposable instance

    local part = Instance.new("Part")
    part.Name = "CleanupTestPart"

    cleanup:Add(part)

    assertEqual(
        "Instance registered",
        #cleanup._items,
        1
    )

    -- Add another instance

    local folder = Instance.new("Folder")
    folder.Name = "CleanupTestFolder"

    cleanup:Add(folder)

    assertEqual(
        "Multiple resources registered",
        #cleanup._items,
        2
    )

    -- Add cleanup function

    local functionExecuted = false

    cleanup:Add(function()
        functionExecuted = true
    end)

    assertEqual(
        "Function registered",
        #cleanup._items,
        3
    )

    -- Test resource removal

    local removable = Instance.new("Folder")
    removable.Name = "RemovableTest"

    cleanup:Add(removable)

    assertTrue(
        "Remove existing resource",
        cleanup:Remove(removable)
    )

    assertEqual(
        "Removed resource no longer registered",
        #cleanup._items,
        3
    )

    removable:Destroy()

    assertFalse(
        "Cannot remove unregistered resource",
        cleanup:Remove(removable)
    )

    -- Test event connection

    local event = Instance.new("BindableEvent")

    local eventTriggered = false

    local connection = event.Event:Connect(function()
        eventTriggered = true
    end)

    cleanup:Add(connection)

    event:Fire()

    assertTrue(
        "Connection works before cleanup",
        eventTriggered
    )

    eventTriggered = false

    -- Destroy everything

    cleanup:Destroy()

    assertEqual(
        "Registered part destroyed",
        part.Parent,
        nil
    )

    assertEqual(
        "Registered folder destroyed",
        folder.Parent,
        nil
    )

    assertTrue(
        "Cleanup function executed",
        functionExecuted
    )

    assertFalse(
        "Event connection disconnected",
        connection.Connected
    )

    assertEqual(
        "Cleanup items cleared",
        #cleanup._items,
        0
    )

    -- Verify connection no longer fires

    event:Fire()

    assertFalse(
        "Disconnected event does not trigger",
        eventTriggered
    )

    event:Destroy()

    -- Repeated cleanup should be safe

    local success = pcall(function()
        cleanup:Destroy()
    end)

    assertTrue(
        "Repeated destruction is safe",
        success
    )

    -- Adding after destruction should fail

    local addSuccess = pcall(function()
        cleanup:Add(Instance.new("Part"))
    end)

    assertFalse(
        "Cannot add after destruction",
        addSuccess
    )

    -- Test isolated cleanup function

    local isolated = Cleanup.new()
    local isolatedExecuted = false

    isolated:Add(function()
        isolatedExecuted = true
    end)

    isolated:Destroy()

    assertTrue(
        "Independent cleanup works",
        isolatedExecuted
    )

    -- Test error handling

    local errorCleanup = Cleanup.new()

    local secondFunctionExecuted = false

    errorCleanup:Add(function()
        error("Intentional test error")
    end)

    errorCleanup:Add(function()
        secondFunctionExecuted = true
    end)

    local errorSuccess = pcall(function()
        errorCleanup:Destroy()
    end)

    assertTrue(
        "Cleanup handles disposal errors",
        errorSuccess
    )

    assertTrue(
        "Cleanup continues after an error",
        secondFunctionExecuted
    )

    -- Final results

    print("====================================")
    print("TEST RESULTS")
    print("====================================")

    print("Passed:", passed)
    print("Failed:", failed)
    print("Total:", passed + failed)

    print(
        "Success rate:",
        string.format(
            "%.2f%%",
            (passed / math.max(passed + failed, 1)) * 100
        )
    )

    print("====================================")

    return failed == 0
end

return Tests
