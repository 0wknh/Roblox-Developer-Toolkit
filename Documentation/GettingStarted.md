# Getting Started

Welcome to Roblox Developer Toolkit!

This repository provides reusable Luau modules and utilities designed to simplify Roblox development.

## Installation

1. Open Roblox Studio.
2. Locate ReplicatedStorage.
3. Create folders named Modules and VFX.
4. Copy the relevant Lua modules from this repository.
5. Place each module in its corresponding folder.

## Using Modules

Modules can be loaded using require():

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NumberFormatter = require(
    ReplicatedStorage.Modules.NumberFormatter
)

print(NumberFormatter.Format(1500000))
```

## Available Modules

### Modules
- NumberFormatter
- TableUtils
- InstanceUtils
- Cleanup

### VFX
- VFXHelper
- AttachmentUtils

## Examples

Check the Examples folder for practical implementations and usage instructions.

## Contributing

Developers are welcome to suggest improvements, report bugs and contribute additional utilities.

Please ensure contributions are documented and tested before submitting a pull request.
