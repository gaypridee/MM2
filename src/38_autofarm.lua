-- Auto Farm: glides the character to every uncollected Coin_Server at up to 22 studs/s,
-- registers the touch, then rests on the ground before the next coin so the server accepts
-- the movement. Counts only real CoinCollected events. Never teleports faster than 22.
V.AutoFarm = (function()
    local Players = V.Services.Players
    local RunService = V.Services.RunService
    local RS = V.Services.ReplicatedStorage
    local Workspace = V.Services.Workspace
    local F = {}

    local COIN_NAME = "Coin_Server"
    local ARRIVE_RANGE = 2.0
    local MAX_SPEED = 22
    local MIN_SPEED = 16
    local SKIP_SECONDS = 20
    local HOLD_AT_COIN = 0.9

    local container = nil
    local coins = {}
    local skipping = {}
    local target = nil
    local arrivedAt = nil
    local targetSince = 0
    local state = "idle"
    local restUntil = 0
    local nextScanAt = 0
    local nextTouchAt = 0
    local nextGunTry = 0
    local platformHum = nil
    local lastError = nil
    local statusText = "Auto farm: off"

    F.Collected = 0
    F.Bag = nil
    F.Active = false

    local function cfg()
        return V.Config.AutoFarm
    end

    local function clampSpeed(value)
        return math.clamp(tonumber(value) or MAX_SPEED, MIN_SPEED, MAX_SPEED)
    end

    local function resolveTouch()
        local genv = type(getgenv) == "function" and getgenv() or nil
        if genv and type(genv.firetouchinterest) == "function" then
            return genv.firetouchinterest
        end
        local ok, fn = pcall(function()
            return firetouchinterest
        end)
        if ok and type(fn) == "function" then
            return fn
        end
        return nil
    end

    local function rig()
        local char = V.LocalPlayer and V.LocalPlayer.Character
        if not char then
            return nil, nil, nil
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 or not root.Parent then
            return nil, nil, nil
        end
        return char, hum, root
    end

    local function releasePlatform()
        local hum = platformHum
        platformHum = nil
        if hum and hum.Parent and hum.Health > 0 then
            pcall(function()
                hum.PlatformStand = false
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
    end

    local function holdPlatform(hum)
        if not hum or not hum.Parent then
            return
        end
        platformHum = hum
        if not hum.PlatformStand then
            pcall(function()
                hum.PlatformStand = true
            end)
        end
    end

    local function partPosition(object)
        if not object or not object.Parent then
            return nil
        end
        if object:IsA("BasePart") then
            return object.Position
        end
        if object:IsA("Model") then
            local ok, pivot = pcall(function()
                return object:GetPivot().Position
            end)
            return ok and pivot or nil
        end
        return nil
    end

    local function findContainer()
        if container and container.Parent then
            return container
        end
        container = nil
        for _, child in ipairs(Workspace:GetChildren()) do
            if child.Name ~= "Lobby" and (child:IsA("Model") or child:IsA("Folder")) then
                local found = child:FindFirstChild("CoinContainer", true)
                if found then
                    container = found
                    return container
                end
            end
        end
        -- Bounded fallback: a container sitting directly in Workspace.
        local direct = Workspace:FindFirstChild("CoinContainer")
        if direct then
            container = direct
        end
        return container
    end

    local function coinSource(object)
        if not object then
            return nil
        end
        if object.Name == COIN_NAME and (object:IsA("BasePart") or object:IsA("Model")) then
            return object
        end
        return nil
    end

    local function isCollected(object)
        if not object or not object.Parent then
            return true
        end
        local ok, value = pcall(function()
            return object:GetAttribute("Collected")
        end)
        return ok and value == true
    end

    local function scanCoins(now)
        local found = {}
        local box = container
        if box then
            for _, child in ipairs(box:GetChildren()) do
                local src = coinSource(child)
                if src and not isCollected(src) and (skipping[src] or 0) <= now then
                    local pos = partPosition(src)
                    if pos then
                        found[#found + 1] = { Part = src, Position = pos }
                    end
                end
            end
        end
        coins = found
    end

    local function touchCoin(root, coin, now)
        local fn = resolveTouch()
        if not fn or not coin or not coin.Parent then
            return
        end
        if now < nextTouchAt then
            return
        end
        nextTouchAt = now + 0.08
        pcall(fn, root, coin, 0)
        pcall(fn, root, coin, 1)
    end

    local function finishTarget(now, hum)
        target = nil
        arrivedAt = nil
        coins = {}
        nextScanAt = 0
        state = "resting"
        local rest = math.clamp(tonumber(cfg().RestTime) or 1.5, 0.3, 8)
        restUntil = now + rest
        releasePlatform()
    end

    local function stopInternal()
        target = nil
        arrivedAt = nil
        state = "idle"
        restUntil = 0
        releasePlatform()
        F.Active = false
    end

    local function selectTarget(root, now)
        local range = tonumber(cfg().MaxDistance) or 2000
        local best, bestDist = nil, math.huge
        for _, entry in ipairs(coins) do
            local src = entry.Part
            if src.Parent and not isCollected(src) then
                local pos = partPosition(src) or entry.Position
                local d = (pos - root.Position).Magnitude
                if d <= range and d < bestDist then
                    best, bestDist = src, d
                end
            end
        end
        return best
    end

    local function step(dt)
        local now = os.clock()
        local config = cfg()
        if not config.Enabled then
            if F.Active or target or platformHum then
                stopInternal()
            end
            statusText = "Auto farm: off"
            return
        end
        if not V.Alive then
            return
        end
        if not F.Active then
            F.Active = true
        end
        local char, hum, root = rig()
        if not (char and hum and root) then
            target = nil
            arrivedAt = nil
            state = "idle"
            releasePlatform()
            statusText = "Auto farm: waiting for a round"
            return
        end
        if V.Fling and V.Fling.IsActive() then
            target = nil
            arrivedAt = nil
            state = "idle"
            releasePlatform()
            statusText = "Auto farm: paused while you fling"
            return
        end
        if V.Teleport and ((V.Teleport.IsBusy and V.Teleport.IsBusy()) or (V.Teleport.IsLooping and V.Teleport.IsLooping())) then
            releasePlatform()
            statusText = "Auto farm: paused while teleporting"
            return
        end
        if hum.SeatPart then
            releasePlatform()
            statusText = "Auto farm: paused while seated"
            return
        end

        -- Optional gun pickup: reuse the existing grabber silently while farming.
        if config.GrabGun and now >= nextGunTry then
            nextGunTry = now + 0.4
            if V.Pickup and not V.Pickup.HasGun() then
                local drops = V.Pickup.GetDrops()
                if drops and next(drops) ~= nil then
                    V.Pickup.TriggerManual(true)
                end
            end
        end

        if now >= nextScanAt then
            nextScanAt = now + 0.8
            scanCoins(now)
        end

        if state == "resting" then
            if now < restUntil then
                statusText = "Auto farm: resting before next coin"
            else
                state = "idle"
            end
            local bag = F.Bag and (" | bag " .. tostring(F.Bag)) or ""
            statusText = ("Auto farm: on | %d coins collected%s"):format(F.Collected, bag)
            return
        end

        if target then
            local gone = (not target.Parent) or isCollected(target)
            if gone then
                finishTarget(now, hum)
                statusText = ("Auto farm: coin collected | %d total"):format(F.Collected)
                return
            end
        end

        if not target then
            if #coins == 0 then
                releasePlatform()
                statusText = container and "Auto farm: on - waiting for coins" or "Auto farm: on - waiting for map coins"
                return
            end
            target = selectTarget(root, now)
            if not target then
                releasePlatform()
                statusText = "Auto farm: on - no coin in range"
                return
            end
            arrivedAt = nil
            targetSince = now
            state = "moving"
        end

        local goal = partPosition(target)
        if not goal then
            finishTarget(now, hum)
            return
        end

        holdPlatform(hum)
        local current = root.Position
        local delta = goal - current
        local distance = delta.Magnitude
        local speed = clampSpeed(config.Speed)
        if distance <= ARRIVE_RANGE then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = CFrame.new(goal) * root.CFrame.Rotation
            if not arrivedAt then
                arrivedAt = now
            end
            touchCoin(root, target, now)
            statusText = "Auto farm: collecting coin"
            if now - arrivedAt >= HOLD_AT_COIN then
                local collected = (not target.Parent) or isCollected(target)
                if not collected then
                    skipping[target] = now + SKIP_SECONDS
                end
                finishTarget(now, hum)
            elseif now - arrivedAt > 3 then
                -- Hard safety: never get stuck on one coin.
                skipping[target] = now + SKIP_SECONDS
                finishTarget(now, hum)
            end
            return
        end

        local travel = math.min(distance, speed * math.max(dt, 0))
        if travel <= 0 then
            travel = math.min(distance, speed / 60)
        end
        local nextPos = current + delta / distance * travel
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.new(nextPos) * root.CFrame.Rotation
        arrivedAt = nil
        statusText = ("Auto farm: gliding to coin (%d studs) | %d collected"):format(math.floor(distance + 0.5), F.Collected)

        -- If a coin never gets reached (blocked by an odd map), skip it after a generous window.
        if now - targetSince > 25 then
            skipping[target] = now + SKIP_SECONDS
            target = nil
            releasePlatform()
        end
    end

    function F.GetStatus()
        return statusText, F.Collected, F.Bag
    end

    function F.GetStats()
        return { Collected = F.Collected, Active = F.Active, Bag = F.Bag, Targets = #coins }
    end

    function F.ResetCount()
        F.Collected = 0
        F.Bag = nil
    end

    function F.Init()
        -- Never auto-start a saved farm on load; the user turns it on explicitly.
        V.Config.AutoFarm.Enabled = false
        V.Config.AutoFarm.Speed = clampSpeed(V.Config.AutoFarm.Speed)
        local remotes = RS:FindFirstChild("Remotes")
        local gameplay = remotes and remotes:FindFirstChild("Gameplay")
        local coinEvent = gameplay and gameplay:FindFirstChild("CoinCollected")
        if coinEvent and coinEvent:IsA("RemoteEvent") then
            V:Conn(coinEvent.OnClientEvent:Connect(function(a1, a2, a3)
                F.Collected = F.Collected + 1
                if type(a2) == "number" and type(a3) == "number" then
                    F.Bag = tostring(math.floor(a2 + 0.5)) .. " of " .. tostring(math.floor(a3 + 0.5))
                elseif type(a1) == "string" or type(a1) == "number" then
                    F.Bag = tostring(a1)
                end
            end))
        end
        V:Conn(RunService.Heartbeat:Connect(function(dt)
            if not V.Alive then
                return
            end
            local ok, err = pcall(step, math.clamp(tonumber(dt) or 0.016, 0, 0.1))
            if not ok then
                lastError = tostring(err)
                target = nil
                arrivedAt = nil
                state = "idle"
                releasePlatform()
                statusText = "Auto farm error: " .. lastError:sub(1, 50)
            end
        end))
    end

    function F.Cleanup()
        V.Config.AutoFarm.Enabled = false
        stopInternal()
        coins = {}
        skipping = {}
        container = nil
        statusText = "Auto farm: off"
    end

    F._clampSpeed = clampSpeed

    return F
end)()
