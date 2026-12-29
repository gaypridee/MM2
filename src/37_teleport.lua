-- Teleport helper: instant teleport to the selected target and a throttled loop follow.
-- Every move validates both characters first; an unavailable target pauses the loop instead
-- of erroring, and each tick is a single CFrame write so there is no frame spike.
V.Teleport = (function()
    local Players = V.Services.Players
    local UIS = V.Services.UserInputService
    local Workspace = V.Services.Workspace
    local T = {}

    local followPlayer = nil
    local followName = nil
    local nextFindAt = 0
    local graceUntil = 0
    local teleportCount = 0
    local statusText = "Teleport: idle"
    local lastError = nil

    local function cfg()
        return V.Config.Fling
    end

    local function finite(vec)
        return typeof(vec) == "Vector3"
            and vec.X == vec.X and vec.Y == vec.Y and vec.Z == vec.Z
            and math.abs(vec.X) < 1e6 and math.abs(vec.Y) < 1e6 and math.abs(vec.Z) < 1e6
    end

    local function rigOf(player)
        if not player or player.Parent == nil then
            return nil, nil, nil
        end
        local char = player.Character
        if not char then
            return nil, nil, nil
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 or not root.Parent or not finite(root.Position) then
            return nil, nil, nil
        end
        return char, hum, root
    end

    local function resolveTarget()
        local config = cfg()
        if config.TargetMode == "Selected" then
            local wanted = tostring(config.TargetName or "")
            if wanted == "" then
                return nil, "Select a player in the Player List"
            end
            local picked = Players:FindFirstChild(wanted)
            if not picked then
                return nil, "Selected player is not in the server"
            end
            if picked == V.LocalPlayer then
                return nil, "Select another player"
            end
            local _, _, root = rigOf(picked)
            if not root then
                return nil, wanted .. " is not alive"
            end
            return picked, nil, root
        end
        local picked = V.Fling and V.Fling.FindTarget and V.Fling.FindTarget() or nil
        if not picked then
            return nil, "No eligible player nearby"
        end
        local _, _, root = rigOf(picked)
        if not root then
            return nil, tostring(picked.Name) .. " is not alive"
        end
        return picked, nil, root
    end

    local function moveTo(target, now)
        local _, hum, myRoot = rigOf(V.LocalPlayer)
        if not myRoot then
            return false, "You are not alive"
        end
        if not target or target == V.LocalPlayer then
            return false, "Select another player"
        end
        if V.Fling and V.Fling.IsActive and V.Fling.IsActive() then
            return false, "Paused while you fling"
        end
        local _, _, targetRoot = rigOf(target)
        if not targetRoot then
            return false, tostring(target.Name) .. " is not alive"
        end
        if not finite(targetRoot.Position) then
            return false, "Target position unavailable"
        end
        if hum.SeatPart then
            pcall(function()
                hum.Sit = false
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
        local ok, err = pcall(function()
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
            myRoot.CFrame = CFrame.new(targetRoot.Position) * myRoot.CFrame.Rotation
        end)
        if not ok then
            lastError = tostring(err)
            return false, "Teleport failed"
        end
        graceUntil = now + 0.3
        teleportCount = teleportCount + 1
        return true, nil
    end

    local function spawnPositionFrom(container)
        if not container then
            return nil
        end
        local ok, descendant = pcall(function()
            return container:FindFirstChild("Spawns", true)
        end)
        if ok and descendant then
            for _, child in ipairs(descendant:GetChildren()) do
                if child:IsA("BasePart") and finite(child.Position) then
                    return child.Position
                end
            end
        end
        for _, name in ipairs({ "SpawnLocation", "Spawn", "RandomSpawn" }) do
            local found = container:FindFirstChild(name, true)
            if found and found:IsA("BasePart") and finite(found.Position) then
                return found.Position
            end
        end
        for _, child in ipairs(container:GetDescendants()) do
            if child:IsA("SpawnLocation") and finite(child.Position) then
                return child.Position
            end
        end
        return nil
    end

    local function findLobby()
        local direct = Workspace:FindFirstChild("Lobby") or Workspace:FindFirstChild("RegularLobby")
        if direct then
            return direct
        end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA("Model") and child.Name:lower():find("lobby", 1, true) then
                return child
            end
        end
        return nil
    end

    local function findMap()
        local best = nil
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA("Model") and child.Name ~= "Lobby" and not child.Name:lower():find("lobby", 1, true) then
                local hasSpawns = child:FindFirstChild("Spawns", true) ~= nil
                local hasBase = child:FindFirstChild("Base", true) ~= nil
                if hasSpawns and (hasBase or child.Name ~= "Camera") then
                    if not best or (hasBase and not best.hasBase) then
                        best = { Model = child, hasBase = hasBase }
                    end
                end
            end
        end
        return best and best.Model or nil
    end

    local function teleportToPosition(position, label)
        local now = os.clock()
        local char, hum, myRoot = rigOf(V.LocalPlayer)
        if not myRoot then
            statusText = "Teleport: you are not alive"
            return false, "You are not alive"
        end
        if not finite(position) then
            statusText = "Teleport: " .. label .. " spawn not found"
            return false, "Spawn not found"
        end
        if hum and hum.SeatPart then
            pcall(function()
                hum.Sit = false
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
        local ok, err = pcall(function()
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
            myRoot.CFrame = CFrame.new(position + Vector3.new(0, 3, 0)) * myRoot.CFrame.Rotation
        end)
        if not ok then
            lastError = tostring(err)
            statusText = "Teleport: " .. label .. " failed"
            return false, "Teleport failed"
        end
        graceUntil = now + 0.3
        teleportCount = teleportCount + 1
        statusText = "Teleport: moved to " .. label
        if V.Notify then
            V.Notify("Teleport", "Moved to " .. label, 2)
        end
        return true, label
    end

    function T.TeleportToLobby()
        local lobby = findLobby()
        local pos = spawnPositionFrom(lobby)
        if not pos and lobby then
            local ok, pivot = pcall(function()
                return lobby:GetPivot().Position
            end)
            if ok and finite(pivot) then
                pos = pivot + Vector3.new(0, 6, 0)
            end
        end
        return teleportToPosition(pos, "Lobby")
    end

    function T.TeleportToMap()
        local map = findMap()
        local pos = spawnPositionFrom(map)
        if not pos then
            -- Fallback: use the game's current respawn location while a round is live.
            for _, child in ipairs(Workspace:GetChildren()) do
                if child:IsA("SpawnLocation") and finite(child.Position) then
                    pos = child.Position
                    break
                end
            end
        end
        return teleportToPosition(pos, "Map")
    end

    function T.TeleportToTarget()
        local now = os.clock()
        local target, err = resolveTarget()
        if not target then
            statusText = "Teleport: " .. tostring(err)
            return false, err
        end
        local ok, why = moveTo(target, now)
        if ok then
            statusText = "Teleport: teleported to " .. target.Name
            return true, target.Name
        end
        statusText = "Teleport: " .. tostring(why)
        return false, why
    end

    function T.SyncLoop()
        if cfg().TeleportLoop then
            nextFindAt = 0
        else
            followPlayer, followName = nil, nil
            statusText = "Teleport: idle"
        end
    end

    function T.ToggleLoop()
        local value = not cfg().TeleportLoop
        cfg().TeleportLoop = value
        V.SaveConfig()
        local widget = V.UI and V.UI.Widgets and V.UI.Widgets["Fling.TeleportLoop"]
        if widget and widget.Set then
            widget:Set(value, true)
        end
        T.SyncLoop()
        if value then
            statusText = "Teleport: loop on"
        end
        if V.Notify then
            V.Notify("Loop Teleport", value and "Following the selected target" or "Stopped", 2)
        end
        return value
    end

    local function step(now)
        local config = cfg()
        if not config.TeleportLoop then
            followPlayer, followName = nil, nil
            if statusText ~= "Teleport: idle" then
                statusText = "Teleport: idle"
            end
            return 0.15
        end
        local delay = math.clamp(tonumber(config.TeleportDelay) or 0.06, 0.03, 0.5)
        if V.Fling and V.Fling.IsActive and V.Fling.IsActive() then
            statusText = "Teleport: paused while you fling"
            return 0.15
        end
        local _, _, myRoot = rigOf(V.LocalPlayer)
        if not myRoot then
            statusText = "Teleport: waiting for you to respawn"
            return 0.15
        end
        local target = nil
        if config.TargetMode == "Selected" then
            local wanted = tostring(config.TargetName or "")
            if wanted == "" then
                followPlayer, followName = nil, nil
                statusText = "Teleport: select a player in the Player List"
                return 0.2
            end
            if followName ~= wanted or not followPlayer or followPlayer.Parent == nil then
                followName = wanted
                followPlayer = Players:FindFirstChild(wanted)
                if followPlayer == V.LocalPlayer then
                    followPlayer = nil
                end
            end
            target = followPlayer
        else
            if now >= nextFindAt or not followPlayer or followPlayer.Parent == nil then
                nextFindAt = now + 0.35
                followPlayer = V.Fling and V.Fling.FindTarget and V.Fling.FindTarget() or nil
            end
            target = followPlayer
        end
        if not target then
            statusText = "Teleport: waiting for target"
            return 0.15
        end
        local ok, why = moveTo(target, now)
        if ok then
            statusText = ("Teleport: loop on | following %s | %d tps"):format(target.Name, teleportCount)
            return delay
        end
        statusText = "Teleport: " .. tostring(why)
        return 0.15
    end

    function T.Init()
        -- Never auto-start a saved loop on load; the user turns it on explicitly.
        V.Config.Fling.TeleportLoop = false
        V:Conn(UIS.InputBegan:Connect(function(input, gameProcessed)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            if gameProcessed or (V.UI and V.UI.Window and V.UI.Window.IsCapturing) then
                return
            end
            local ok, focused = pcall(function()
                return UIS:GetFocusedTextBox() ~= nil
            end)
            if ok and focused then
                return
            end
            local key = input.KeyCode.Name
            if key == "None" then
                return
            end
            local config = cfg()
            if key == tostring(config.TeleportKey or "None") then
                local success, result = T.TeleportToTarget()
                if V.Notify then
                    if success then
                        V.Notify("Teleport", "Teleported to " .. tostring(result), 2)
                    else
                        V.Notify("Teleport", tostring(result), 3)
                    end
                end
            elseif key == tostring(config.LoopTeleportKey or "None") then
                T.ToggleLoop()
            end
        end))
        task.spawn(function()
            while V.Alive do
                local waitTime = 0.15
                local ok, result = pcall(step, os.clock())
                if ok then
                    waitTime = tonumber(result) or 0.1
                else
                    lastError = tostring(result)
                    statusText = "Teleport error: " .. lastError:sub(1, 50)
                    waitTime = 0.25
                end
                task.wait(waitTime)
            end
            followPlayer, followName = nil, nil
        end)
    end

    function T.IsBusy()
        return os.clock() < graceUntil
    end

    function T.IsLooping()
        return cfg().TeleportLoop == true
    end

    function T.GetStatus()
        return statusText
    end

    function T.GetReport()
        return {
            Loop = cfg().TeleportLoop == true,
            Count = teleportCount,
            Target = followPlayer and followPlayer.Name or nil,
            LastError = lastError,
        }
    end

    function T.Cleanup()
        followPlayer, followName = nil, nil
        statusText = "Teleport: idle"
    end

    return T
end)()
