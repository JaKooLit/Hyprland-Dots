-- /* ---- 💫 https://github.com/JaKooLit 💫 ---- */
-- Monitor configuration
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

local installSettings = require("configs.InstallSettings")

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

if installSettings.virtual_machine then
    hl.monitor({
        output = "Virtual-1",
        mode = "1920x1080@60",
        position = "auto",
        scale = 1,
    })
end

hl.monitor({
    output = "desc:InfoVision Optoelectronics (Kunshan) Co.Ltd China 0x057D",
    mode = "1920x1080@60.01",
    position = "0x0",
    scale = 1,
})

hl.monitor({
    output = "desc:Dell Inc. DELL S2721DS FHMKQ43",
    mode = "1920x1080@60",
    position = "-1920x0",
    scale = 1,
})

hl.monitor({
    output = "desc:Dell Inc. DELL S2721DS 8BMKQ43",
    mode = "2560x1440@60",
    position = "-4480x0",
    scale = 1,
})
