-- Boot sequence and ordered teardown.
local function boot()
    local deadline = os.clock() + 10
    while not V.LocalPlayer and os.clock() < deadline do
        task.wait(0.1)
        V.LocalPlayer = V.Services.Players.LocalPlayer
    end
    if not V.LocalPlayer then
        error("LocalPlayer unavailable")
    end
    V.LoadConfig()
    V.RefreshProfileList()
    V.Roles.Init()
    V.Pickup.Init()
    V.ESP.Init()
    V.Combat.Init()
    V.Fling.Init()
    V.Teleport.Init()
    V.AntiFling.Init()
    V.AutoFarm.Init()
    V.Murder.Init()
    V.Trade.Init()
    V.Misc.Init()
    V.UI.Build()
end

function V.Unload()
    if V._Unloaded then
        return
    end
    V._Unloaded = true
    V.Alive = false
    pcall(function()
        if V.Combat then
            V.Combat.Cleanup()
        end
    end)
    pcall(function()
        if V.Pickup then
            V.Pickup.Cleanup()
        end
    end)
    pcall(function()
        if V.ESP then
            V.ESP.Cleanup()
        end
    end)
    pcall(function()
        if V.Teleport then
            V.Teleport.Cleanup()
        end
    end)
    pcall(function()
        if V.Fling then
            V.Fling.Cleanup()
        end
    end)
    pcall(function()
        if V.AntiFling then
            V.AntiFling.Cleanup()
        end
    end)
    pcall(function()
        if V.AutoFarm then
            V.AutoFarm.Cleanup()
        end
    end)
    pcall(function()
        if V.Murder then
            V.Murder.Cleanup()
        end
    end)
    pcall(function()
        if V.Trade then
            V.Trade.Cleanup()
        end
    end)
    pcall(function()
        if V.Misc then
            V.Misc.Cleanup()
        end
    end)
    pcall(function()
        V:DisconnectAll()
    end)
    pcall(function()
        if V.UI then
            V.UI.Cleanup()
        end
    end)
    pcall(function()
        V.WriteConfigNow()
    end)
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if env then
        if env.__MM2Fucker == V then
            env.__MM2Fucker = nil
        end
    end
end

local ok, err = xpcall(boot, debug.traceback)
if not ok then
    warn("[MM2Fucker] init error: " .. tostring(err))
    pcall(V.Unload)
end
