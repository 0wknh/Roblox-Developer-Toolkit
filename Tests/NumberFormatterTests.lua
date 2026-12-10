
--[[
    Roblox Developer Toolkit
    Test Suite: NumberFormatter

    Tests:
    - Standard number formatting
    - Thousands and millions
    - Billions and trillions
    - Decimal precision
    - Negative numbers
    - Zero handling
    - Infinity handling
    - NaN handling
    - Large number boundaries
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NumberFormatter = require(
    ReplicatedStorage.Modules.NumberFormatter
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

local function assertContains(name, actual, expected)
    if string.find(actual, expected, 1, true) then
        passed += 1
        print("[PASS]", name)
    else
        failed += 1
        warn("[FAIL]", name, actual)
    end
end

local function assertType(name, actual, expected)
    assertEqual(name, typeof(actual), expected)
end

function Tests.Run()
    passed = 0
    failed = 0

    print("====================================")
    print("NUMBER FORMATTER TEST SUITE")
    print("====================================")

    -- Basic numbers

    assertEqual(
        "Zero formatting",
        NumberFormatter.Format(0),
        "0"
    )

    assertEqual(
        "Basic integer",
        NumberFormatter.Format(100),
        "100"
    )

    assertEqual(
        "Small integer",
        NumberFormatter.Format(999),
        "999"
    )

    -- Thousands

    assertEqual(
        "One thousand",
        NumberFormatter.Format(1000),
        "1.0K"
    )

    assertEqual(
        "Ten thousand",
        NumberFormatter.Format(10000),
        "10.0K"
    )

    assertEqual(
        "One hundred thousand",
        NumberFormatter.Format(100000),
        "100.0K"
    )

    -- Millions

    assertEqual(
        "One million",
        NumberFormatter.Format(1000000),
        "1.0M"
    )

    assertEqual(
        "Five million",
        NumberFormatter.Format(5000000),
        "5.0M"
    )

    assertEqual(
        "One hundred million",
        NumberFormatter.Format(100000000),
        "100.0M"
    )

    -- Billions and trillions

    assertEqual(
        "One billion",
        NumberFormatter.Format(1000000000),
        "1.0B"
    )

    assertEqual(
        "One trillion",
        NumberFormatter.Format(1000000000000),
        "1.0T"
    )

    -- Decimal precision

    assertEqual(
        "One decimal place",
        NumberFormatter.Format(1500000, 1),
        "1.5M"
    )

    assertEqual(
        "Two decimal places",
        NumberFormatter.Format(1500000, 2),
        "1.50M"
    )

    assertEqual(
        "Three decimal places",
        NumberFormatter.Format(1250000, 3),
        "1.250M"
    )

    -- Negative values

    assertEqual(
        "Negative thousand",
        NumberFormatter.Format(-1000),
        "-1.0K"
    )

    assertEqual(
        "Negative million",
        NumberFormatter.Format(-1000000),
        "-1.0M"
    )

    -- Special numeric values

    assertEqual(
        "Positive infinity",
        NumberFormatter.Format(math.huge),
        "Infinity"
    )

    assertEqual(
        "Negative infinity",
        NumberFormatter.Format(-math.huge),
        "-Infinity"
    )

    assertEqual(
        "NaN",
        NumberFormatter.Format(0 / 0),
        "NaN"
    )

    -- Return type

    assertType(
        "Formatted result is a string",
        NumberFormatter.Format(1000000),
        "string"
    )

    -- Invalid input

    local success = pcall(function()
        NumberFormatter.Format("hello")
    end)

    assertEqual(
        "Rejects string input",
        success,
        false
    )

    -- Output consistency

    local formatted = NumberFormatter.Format(2500000)

    assertContains(
        "Contains expected suffix",
        formatted,
        "M"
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
