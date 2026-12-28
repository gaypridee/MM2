-- Stream proof switch (kept non-functional for config compatibility), FPS cap, anti-lag and capped speed.
V.Misc = (function()
    local M = {}
    local Lighting = V.Services.Lighting
    local Players = V.Services.Players

    M.StreamStatus = "Stream proof: off"
    M.FpsStatus = "FPS cap: off"
    M.AntiLagStatus = "Anti-lag: off"
    M.SpeedStatus = "Speed: off"
    M.StreamActive = false
    M.OriginalFpsCap = nil
    M.LightSaved = nil
    M.SpeedActive = false
    M.OriginalSpeed = nil

    local function resolve(name)
        local global = (type(getgenv) == "function" and getgenv()) or {}
        local ok, value = pcall(function()
            return global[name]
        end)
        if ok and value ~= nil then
            return value
        end
        local ok2, value2 = pcall(function()
            return getfenv()[name]
        end)
        if ok2 and value2 ~= nil then
            return value2
        end
        return nil
    end

    -- Stream proof is intentionally non-functional in this build: the switch is kept only so
    -- old configs still load, and no executor API is touched.
    function M.ApplyStreamProof(enabled)
        M.StreamActive = false
        M.StreamFn = nil
        M.StreamStatus = "Stream proof: disabled in this build"
        return false, M.StreamStatus
    end

    local function getFpsCapFn()
        local fn = resolve("getfpscap") or resolve("get_fps_cap")
        return type(fn) == "function" and fn or nil
    end

    local function setFpsCapFn()
        local fn = resolve("setfpscap") or resolve("set_fps_cap")
        return type(fn) == "function" and fn or nil
    end

    function M.ApplyFpsCap()
        local setFn = setFpsCapFn()
        if not V.Config.Misc.FpsCapEnabled then
            local restore = M.OriginalFpsCap or 60
            if setFn then
                pcall(setFn, restore)
            end
            M.FpsStatus = "FPS cap: off"
            return true
        end
        if not setFn then
            M.FpsStatus = "Unavailable - executor has no setfpscap"
            return false
        end
        local cap = math.clamp(math.floor(tonumber(V.Config.Misc.FpsCap) or 240), 30, 360)
        V.Config.Misc.FpsCap = cap
        local ok, err = pcall(setFn, cap)
        if ok then
            M.FpsStatus = ("FPS cap: %d"):format(cap)
            return true
        end
        M.FpsStatus = "FPS cap failed: " .. tostring(err):sub(1, 40)
        return false
    end

    function M.ApplyAntiLag()
        if V.Config.Misc.AntiLag then
            if not M.LightSaved then
                local saved = {
                    EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
                    EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
                    GlobalShadows = Lighting.GlobalShadows,
                    Effects = {},
                }
                for _, child in ipairs(Lighting:GetChildren()) do
                    if child:IsA("PostEffect") then
                        saved.Effects[child] = child.Enabled
                    end
                end
                M.LightSaved = saved
            end
            pcall(function()
                Lighting.EnvironmentDiffuseScale = 0
                Lighting.EnvironmentSpecularScale = 0
                Lighting.GlobalShadows = false
                for _, child in ipairs(Lighting:GetChildren()) do
                    if child:IsA("PostEffect") then
                        child.Enabled = false
                    end
                end
            end)
            M.AntiLagStatus = "Anti-lag: lighting effects suppressed"
        else
            if M.LightSaved then
                local saved = M.LightSaved
                pcall(function()
                    Lighting.EnvironmentDiffuseScale = saved.EnvironmentDiffuseScale
                    Lighting.EnvironmentSpecularScale = saved.EnvironmentSpecularScale
                    Lighting.GlobalShadows = saved.GlobalShadows
                    for child, wasEnabled in pairs(saved.Effects) do
                        if child and child.Parent then
                            child.Enabled = wasEnabled
                        end
                    end
                end)
                M.LightSaved = nil
            end
            M.AntiLagStatus = "Anti-lag: off"
        end
        return true
    end

    local function currentHumanoid()
        local char = V.LocalPlayer.Character
        return char and char:FindFirstChildOfClass("Humanoid") or nil
    end

    function M.SetSpeedEnabled(enabled)
        local target = math.clamp(tonumber(V.Config.Innocent.Speed) or 18, 16, 22)
        if enabled then
            if not M.SpeedActive then
                M.SpeedActive = true
                local humanoid = currentHumanoid()
                M.OriginalSpeed = humanoid and humanoid.WalkSpeed or 16
                if M.OriginalSpeed > 22 then
                    M.OriginalSpeed = 16
                end
            end
            local humanoid = currentHumanoid()
            if humanoid then
                humanoid.WalkSpeed = target
            end
            M.SpeedStatus = ("Speed: %d walk speed"):format(target)
        else
            local humanoid = currentHumanoid()
            if M.SpeedActive and humanoid then
                humanoid.WalkSpeed = M.OriginalSpeed or 16
            end
            M.SpeedActive = false
            M.SpeedStatus = "Speed: off"
        end
    end

    function M.ApplyAll()
        V.Config.Misc.StreamProof = false
        M.ApplyStreamProof(false)
        M.ApplyFpsCap()
        M.ApplyAntiLag()
        M.SetSpeedEnabled(V.Config.Innocent.SpeedEnabled == true)
    end

    function M.Init()
        local getFn = getFpsCapFn()
        if getFn then
            local ok, cap = pcall(getFn)
            if ok and type(cap) == "number" then
                M.OriginalFpsCap = cap
            end
        end
        M.ApplyAll()
        local lastAnti = os.clock()
        task.spawn(function()
            while V.Alive do
                if V.Config.Innocent.SpeedEnabled then
                    local humanoid = currentHumanoid()
                    if humanoid then
                        local target = math.clamp(tonumber(V.Config.Innocent.Speed) or 18, 16, 22)
                        if math.abs(humanoid.WalkSpeed - target) > 0.01 then
                            humanoid.WalkSpeed = target
                        end
                        M.SpeedStatus = ("Speed: %d walk speed"):format(target)
                    end
                elseif M.SpeedActive then
                    M.SetSpeedEnabled(false)
                end
                if V.Config.Misc.AntiLag and os.clock() - lastAnti > 2 then
                    lastAnti = os.clock()
                    M.ApplyAntiLag()
                end
                task.wait(0.25)
            end
        end)
    end

    function M.Cleanup()
        pcall(M.ApplyStreamProof, false)
        pcall(function()
            local setFn = setFpsCapFn()
            if setFn then
                setFn(M.OriginalFpsCap or 60)
            end
        end)
        pcall(function()
            if M.SpeedActive then
                local humanoid = currentHumanoid()
                if humanoid then
                    humanoid.WalkSpeed = M.OriginalSpeed or 16
                end
            end
            M.SpeedActive = false
        end)
        pcall(function()
            if M.LightSaved then
                local saved = M.LightSaved
                Lighting.EnvironmentDiffuseScale = saved.EnvironmentDiffuseScale
                Lighting.EnvironmentSpecularScale = saved.EnvironmentSpecularScale
                Lighting.GlobalShadows = saved.GlobalShadows
                for child, wasEnabled in pairs(saved.Effects) do
                    if child and child.Parent then
                        child.Enabled = wasEnabled
                    end
                end
                M.LightSaved = nil
            end
        end)
    end

    return M
end)()
