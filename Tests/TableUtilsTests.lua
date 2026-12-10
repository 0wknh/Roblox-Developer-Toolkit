
--[[
    Roblox Developer Toolkit
    Test Suite: TableUtils

    Tests:
    - DeepCopy
    - Nested table copying
    - Original table preservation
    - Merge
    - Nested merging
    - Contains
    - Count
    - Empty tables
    - Different value types
    - Source table isolation
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TableUtils = require(
    ReplicatedStorage.Modules.TableUtils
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
    print("TABLE UTILS TEST SUITE")
    print("====================================")

    -- Deep copy

    local original = {
        Name = "Example",
        Level = 50,

        Stats = {
            Strength = 100,
            Speed = 75
        }
    }

    local copy = TableUtils.DeepCopy(original)

    assertEqual(
        "Copied string",
        copy.Name,
        "Example"
    )

    assertEqual(
        "Copied number",
        copy.Level,
        50
    )

    assertEqual(
        "Copied nested value",
        copy.Stats.Strength,
        100
    )

    assertFalse(
        "Copy is a different table",
        copy == original
    )

    assertFalse(
        "Nested table is independently copied",
        copy.Stats == original.Stats
    )

    -- Ensure original remains unchanged

    copy.Stats.Strength = 500

    assertEqual(
        "Original table remains unchanged",
        original.Stats.Strength,
        100
    )

    -- Empty table copying

    local empty = TableUtils.DeepCopy({})

    assertTrue(
        "Empty table copied successfully",
        type(empty) == "table"
            and next(empty) == nil
    )

    -- Merge

    local first = {
        Name = "Player",
        Level = 10,

        Settings = {
            Music = true,
            Effects = true
        }
    }

    local second = {
        Level = 20,

        Settings = {
            Music = false,
            Shadows = true
        }
    }

    local merged = TableUtils.Merge(first, second)

    assertEqual(
        "Merge overrides existing values",
        merged.Level,
        20
    )

    assertEqual(
        "Merge preserves original keys",
        merged.Name,
        "Player"
    )

    assertEqual(
        "Merge updates nested values",
        merged.Settings.Music,
        false
    )

    assertEqual(
        "Merge preserves untouched nested values",
        merged.Settings.Effects,
        true
    )

    assertEqual(
        "Merge adds new nested values",
        merged.Settings.Shadows,
        true
    )

    -- Merge isolation

    merged.Settings.Music = true

    assertEqual(
        "Merge does not mutate original first table",
        first.Settings.Music,
        true
    )

    assertEqual(
        "Merge does not mutate second table",
        second.Settings.Music,
        false
    )

    -- Contains

    local inventory = {
        "Sword",
        "Shield",
        "Potion",
        "RareItem"
    }

    assertTrue(
        "Find existing item",
        TableUtils.Contains(inventory, "Sword")
    )

    assertTrue(
        "Find final item",
        TableUtils.Contains(inventory, "RareItem")
    )

    assertFalse(
        "Missing item returns false",
        TableUtils.Contains(inventory, "Dragon")
    )

    -- Count

    assertEqual(
        "Count inventory items",
        TableUtils.Count(inventory),
        4
    )

    assertEqual(
        "Count empty table",
        TableUtils.Count({}),
        0
    )

    -- Mixed key types

    local mixed = {
        [1] = "First",
        [2] = "Second",
        ["Name"] = "Example",
        ["Enabled"] = true
    }

    assertEqual(
        "Count mixed keys",
        TableUtils.Count(mixed),
        4
    )

    assertTrue(
        "Find mixed value",
        TableUtils.Contains(mixed, true)
    )

    -- Nested table preservation

    local nested = {
        A = {
            B = {
                C = {
                    Value = 123
                }
            }
        }
    }

    local nestedCopy = TableUtils.DeepCopy(nested)

    assertEqual(
        "Deep nested value",
        nestedCopy.A.B.C.Value,
        123
    )

    nestedCopy.A.B.C.Value = 999

    assertEqual(
        "Deep nested isolation",
        nested.A.B.C.Value,
        123
    )

    -- Results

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
