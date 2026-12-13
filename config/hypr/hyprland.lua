-- LUA FORK OF 💫 https://github.com/JaKooLit 💫
-- Always refer to Hyprland wiki
-- https://wiki.hyprland.org/

-- ENV Variables (Default + User Overridden)
require("configs.ENVariables")
require("UserConfigs.ENVariables")

-- SYSTEM SETTINGS
require("configs.SystemSettings")

-- LAPTOPS
require("configs.Laptops")
require("UserConfigs.Laptops")
require("UserConfigs.LaptopDisplay")

-- DISPLAYS
require("configs.Monitors")
require("workspaces")

-- PLUGINS
require("UserConfigs.Plugins")

-- KEYBINDS
require("configs.Keybinds")

-- WINDOW RULES
require("configs.WindowRules")
require("UserConfigs.WindowRules")

-- USER DEFINED CONFIGURATION
require("UserConfigs.UserDecorations")
require("UserConfigs.UserAnimations")
require("UserConfigs.UserKeybinds")
require("UserConfigs.UserSettings")
require("UserConfigs.01-UserDefaults")

-- STARTUP APPS (Default + User Overridden)
require("configs.Startup_Apps")
require("UserConfigs.Startup_Apps")
