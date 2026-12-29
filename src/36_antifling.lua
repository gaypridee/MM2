-- Anti-fling guard (v3): guaranteed zero collision + launch guard.
-- 1. Zero-collision shield: every other player's BaseParts are kept CanCollide=false for the
--    whole time the guard is active. Enforced before every physics step, on DescendantAdded and
--    on the CanCollide property itself, so a re-enabled part is flipped back the same instant.
--    Your own floor and world collision stay untouched. Restored when disabled, paused for your
--    own fling, or when the script unloads.
-- 2. Launch guard: runs after physics. Impossible velocity, spin, or a sudden launch jump is
--    rewound to the last clean frame, velocities zeroed and the root briefly anchored so no
--    impulse can stick.
-- 3. Loose parts moving at fling speed near you are stripped for the threat window.
-- 4. Upright lock disables Ragdoll/FallingDown and clears an injected PlatformStand.
V.AntiFling = (function()
    local Players = V.Services.Players
    local RunService = V.Services.RunService
    local Workspace = V.Services.Workspace
    local A = {}

    local FLING_SPIN = 40
    local FLING_SPEED = 150
    local ANCHOR_HOLD = 0.14
    local LOOSE_INTERVAL = 0.2
    local MAX_PARTS_PER_CHAR = 200
    local TUMBLE = { Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll }

    local entries = {}        -- [char] = { Char, Stripped = { [part] = true }, Conns = {}, PropConns = {}, Count = n }
    local playerConns = {}    -- [player] = { CharAdded, CharRemoving, Ancestry }
    local loose = {}          -- [part] = restore deadline (only parts we stripped)
    local guardedPlayers = 0
    local strippedParts = 0
    local guardActive = false
    local stoppedCount = 0
    local lastError = nil
    local statusText = "Anti-fling: on"
    local nextStatusAt = 0

    local lastRoot, lastFrame, lastVelY = nil, nil, 0
    local lastPos, lastPosAt, lastPosRoot = nil, nil, nil
    local safeRoot, safeFrame = nil, nil
    local stableRoot, stableSince = nil, nil
    local resumeAt, lastToast = -math.huge, -math.huge
    local anchor = { Root = nil, Until = 0, Frame = nil }
    local steady = nil
    local myChar, myHum, myRoot = nil, nil, nil
    local nextLoose = 0

    local query = OverlapParams.new()
    query.FilterType = Enum.RaycastFilterType.Exclude
    query.RespectCanCollide = true
    local filterBuffer = {}

    local function cfg()
        return V.Config.AntiFling
    end

    local function flinging()
        return V.Fling ~= nil and V.Fling.IsActive()
    end

    local function teleportBusy()
        return V.Teleport ~= nil and V.Teleport.IsBusy ~= nil and V.Teleport.IsBusy()
    end

    local function releaseAnchor()
        local root = anchor.Root
        anchor.Root, anchor.Until, anchor.Frame = nil, 0, nil
        if root and root.Parent then
            pcall(function()
                root.Anchored = false
            end)
        end
    end

    local function engageAnchor(root, frame, now)
        if anchor.Root and anchor.Root ~= root then
            releaseAnchor()
        end
        anchor.Root, anchor.Frame, anchor.Until = root, frame, now + ANCHOR_HOLD
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = frame
            root.Anchored = true
        end)
    end

    local function applyAnchor(now)
        local root = anchor.Root
        if not root then
            return false
        end
        if teleportBusy() then
            releaseAnchor()
            return false
        end
        if now < anchor.Until and root.Parent and anchor.Frame then
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                root.CFrame = anchor.Frame
                root.Anchored = true
            end)
            return true
        end
        releaseAnchor()
        return false
    end

    ------------------------------------------------------------------ collision shield
    local function countGuarded()
        local n = 0
        for _ in pairs(entries) do
            n = n + 1
        end
        guardedPlayers = n
    end

    local function dropPartRecord(entry, part)
        entry.Stripped[part] = nil
        entry.SolidRestore[part] = nil
        local conn = entry.PropConns[part]
        if conn then
            entry.PropConns[part] = nil
            pcall(function()
                conn:Disconnect()
            end)
        end
    end

    local function releaseChar(char)
        local entry = entries[char]
        if not entry then
            return
        end
        entries[char] = nil
        for _, conn in ipairs(entry.Conns) do
            pcall(function()
                conn:Disconnect()
            end)
        end
        for part, conn in pairs(entry.PropConns) do
            pcall(function()
                conn:Disconnect()
            end)
            entry.PropConns[part] = nil
        end
        for part in pairs(entry.Stripped) do
            -- Only parts that were solid before the shield get their collision back.
            if part.Parent and entry.SolidRestore[part] then
                pcall(function()
                    part.CanCollide = true
                end)
            end
            entry.Stripped[part] = nil
            entry.SolidRestore[part] = nil
        end
        strippedParts = math.max(0, strippedParts - (entry.Count or 0))
        countGuarded()
    end

    local function stripPart(entry, part)
        if entry.Stripped[part] then
            if part.CanCollide then
                entry.SolidRestore[part] = true
                part.CanCollide = false
            end
            return
        end
        if entry.Count >= MAX_PARTS_PER_CHAR then
            return
        end
        entry.Stripped[part] = true
        if part.CanCollide then
            entry.SolidRestore[part] = true
            part.CanCollide = false
        end
        entry.Count = entry.Count + 1
        strippedParts = strippedParts + 1
        -- The game or a flinger script may turn collision back on at any time; flip it back
        -- synchronously so there is no frame where another player's part is solid.
        local ok, conn = pcall(function()
            return part:GetPropertyChangedSignal("CanCollide"):Connect(function()
                if guardActive and entries[entry.Char] == entry and entry.Stripped[part] then
                    if part.Parent and part.CanCollide then
                        entry.SolidRestore[part] = true
                        part.CanCollide = false
                    end
                end
            end)
        end)
        if ok and conn then
            entry.PropConns[part] = conn
        end
    end

    local function attachChar(char)
        local existing = entries[char]
        if existing then
            return existing
        end
        local entry = { Char = char, Stripped = {}, SolidRestore = {}, Conns = {}, PropConns = {}, Count = 0 }
        entries[char] = entry
        countGuarded()
        for _, item in ipairs(char:GetDescendants()) do
            if entry.Count >= MAX_PARTS_PER_CHAR then
                break
            end
            if item:IsA("BasePart") then
                stripPart(entry, item)
            end
        end
        entry.Conns[#entry.Conns + 1] = char.DescendantAdded:Connect(function(item)
            if entries[char] == entry and item:IsA("BasePart") then
                stripPart(entry, item)
            end
        end)
        entry.Conns[#entry.Conns + 1] = char.DescendantRemoving:Connect(function(item)
            if entry.Stripped[item] then
                local wasSolid = entry.SolidRestore[item] == true
                dropPartRecord(entry, item)
                entry.Count = math.max(0, entry.Count - 1)
                strippedParts = math.max(0, strippedParts - 1)
                if wasSolid and item.Parent then
                    pcall(function()
                        item.CanCollide = true
                    end)
                end
            end
        end)
        entry.Conns[#entry.Conns + 1] = char.AncestryChanged:Connect(function(_, parent)
            if not parent or not char:IsDescendantOf(Workspace) then
                releaseChar(char)
            end
        end)
        return entry
    end

    local function reassertCollisions()
        local playersCount = 0
        local partsCount = 0
        for _, entry in pairs(entries) do
            playersCount = playersCount + 1
            for part in pairs(entry.Stripped) do
                if part.Parent then
                    if part.CanCollide then
                        part.CanCollide = false
                    end
                    partsCount = partsCount + 1
                else
                    dropPartRecord(entry, part)
                end
            end
        end
        guardedPlayers = playersCount
        strippedParts = partsCount
    end

    local unwatchPlayer

    local function watchPlayer(player)
        if player == V.LocalPlayer or playerConns[player] then
            return
        end
        local rec = {}
        rec.CharAdded = player.CharacterAdded:Connect(function(char)
            if guardActive and player ~= V.LocalPlayer then
                attachChar(char)
            end
        end)
        rec.CharRemoving = player.CharacterRemoving:Connect(function(char)
            releaseChar(char)
        end)
        rec.Ancestry = player.AncestryChanged:Connect(function(_, parent)
            if not parent then
                unwatchPlayer(player)
            end
        end)
        playerConns[player] = rec
    end

    unwatchPlayer = function(player)
        local rec = playerConns[player]
        if not rec then
            return
        end
        playerConns[player] = nil
        releaseChar(player.Character)
        for _, conn in pairs(rec) do
            pcall(function()
                conn:Disconnect()
            end)
        end
    end

    local function syncPlayers()
        local present = {}
        local list = Players:GetPlayers()
        for _, player in ipairs(list) do
            present[player] = true
            if player ~= V.LocalPlayer then
                watchPlayer(player)
                if guardActive then
                    local char = player.Character
                    if char and not entries[char] then
                        attachChar(char)
                    end
                end
            end
        end
        local stale = nil
        for player in pairs(playerConns) do
            if not present[player] then
                stale = stale or {}
                stale[#stale + 1] = player
            end
        end
        if stale then
            for _, player in ipairs(stale) do
                unwatchPlayer(player)
            end
        end
    end

    local function releaseAll()
        local chars = {}
        for char in pairs(entries) do
            chars[#chars + 1] = char
        end
        for _, char in ipairs(chars) do
            releaseChar(char)
        end
        guardedPlayers, strippedParts = 0, 0
    end

    ------------------------------------------------------------------------ loose parts
    local function restoreLoose(now, force)
        for part, untilAt in pairs(loose) do
            if force or now >= untilAt or not part.Parent then
                loose[part] = nil
                if part.Parent then
                    pcall(function()
                        part.CanCollide = true
                    end)
                end
            end
        end
    end

    local function disarmLoose(position, now)
        table.clear(filterBuffer)
        for _, player in ipairs(Players:GetPlayers()) do
            local char = player.Character
            if char then
                filterBuffer[#filterBuffer + 1] = char
            end
        end
        query.FilterDescendantsInstances = filterBuffer
        local radius = math.clamp(tonumber(cfg().LooseRadius) or 7, 2, 20)
        local duration = math.clamp(tonumber(cfg().ThreatDuration) or 3, 0.5, 10)
        local ok, parts = pcall(function()
            return Workspace:GetPartBoundsInRadius(position, radius, query)
        end)
        if not ok or type(parts) ~= "table" then
            return
        end
        for _, part in ipairs(parts) do
            if part.Parent and not part.Anchored and not loose[part] then
                local fast = false
                pcall(function()
                    fast = part.AssemblyAngularVelocity.Magnitude > FLING_SPIN
                        or part.AssemblyLinearVelocity.Magnitude > FLING_SPEED
                end)
                if fast and part.CanCollide then
                    part.CanCollide = false
                    loose[part] = now + duration
                end
            end
        end
    end

    ----------------------------------------------------------------------- upright lock
    local function keepUpright(hum)
        if steady and steady.Humanoid == hum then
            return
        end
        if steady then
            local old = steady
            steady = nil
            if old.Humanoid and old.Humanoid.Parent then
                for state, was in pairs(old.Was) do
                    pcall(function()
                        old.Humanoid:SetStateEnabled(state, was)
                    end)
                end
            end
        end
        if not hum then
            return
        end
        steady = { Humanoid = hum, Was = {} }
        for _, state in ipairs(TUMBLE) do
            local ok, was = pcall(function()
                return hum:GetStateEnabled(state)
            end)
            if ok then
                steady.Was[state] = was
                pcall(function()
                    hum:SetStateEnabled(state, false)
                end)
            end
        end
    end

    -------------------------------------------------------------------------- self guard
    local function clearSelf()
        releaseAnchor()
        keepUpright(nil)
        safeRoot, safeFrame = nil, nil
        lastRoot, lastFrame, lastVelY = nil, nil, 0
        lastPos, lastPosAt, lastPosRoot = nil, nil, nil
        stableRoot, stableSince = nil, nil
    end

    local function launchedNow(root, hum, velocity, spin, mult, now)
        local gravity = Workspace.Gravity or 196.2
        local jump = hum.UseJumpPower and hum.JumpPower or math.sqrt(2 * gravity * (hum.JumpHeight or 7.2))
        local side = math.max(150, hum.WalkSpeed * 2.5) * mult
        local up = math.max(200, jump * 1.4) * mult
        local limitSpin = math.clamp(tonumber(cfg().SpinLimit) or 60, 10, 300)
        if spin.Magnitude > limitSpin then
            return true
        end
        if Vector3.new(velocity.X, 0, velocity.Z).Magnitude > side then
            return true
        end
        if velocity.Y > up then
            return true
        end
        if lastRoot == root and velocity.Y < -400 * mult
            and velocity.Y - (lastVelY or 0) < -150 * mult then
            return true
        end
        -- A forced CFrame jump: impossible displacement in one physics frame with launch signs.
        if lastPosRoot == root and lastPos and lastPosAt then
            local delta = root.Position - lastPos
            local moved = delta.Magnitude
            local dt = math.max(now - lastPosAt, 1 / 240)
            if moved > math.max(60, 600 * dt) and (delta.Y < -30 or spin.Magnitude > 25 or velocity.Magnitude > 120) then
                return true
            end
        end
        return false
    end

    local function cleanFrame(root)
        if safeRoot == root and safeFrame then
            return safeFrame
        end
        if lastRoot == root and lastFrame then
            return lastFrame
        end
        return root.CFrame
    end

    local function snapBack(root, now, toast)
        local frame = cleanFrame(root)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = frame
        engageAnchor(root, frame, now)
        safeRoot, safeFrame = nil, nil
        stableRoot, stableSince = nil, nil
        lastPos, lastPosAt, lastPosRoot = nil, nil, nil
        stoppedCount = stoppedCount + 1
        if toast and now - lastToast >= 3 and V.Notify then
            lastToast = now
            V.Notify("Anti-fling", "Fling blocked", 2)
        end
    end

    local function setStatus(now, prefix)
        if now < nextStatusAt then
            return
        end
        nextStatusAt = now + 0.2
        local parts = { prefix or "Anti-fling: on" }
        if prefix == nil then
            if guardedPlayers > 0 then
                parts[#parts + 1] = "collision off for " .. guardedPlayers .. (guardedPlayers == 1 and " player" or " players")
            end
            if stoppedCount > 0 then
                parts[#parts + 1] = stoppedCount .. (stoppedCount == 1 and " fling stopped" or " flings stopped")
            end
        end
        statusText = table.concat(parts, " | ")
    end

    -- Runs before every physics step: enforce zero collision and strip fast loose parts.
    local function shieldStep(now)
        local config = cfg()
        if not config.Enabled then
            if guardActive then
                guardActive = false
                releaseAll()
                restoreLoose(now, true)
            end
            nextLoose = 0
            setStatus(now, "Anti-fling: off")
            return
        end
        if flinging() then
            if guardActive then
                guardActive = false
                releaseAll()
                restoreLoose(now, true)
                resumeAt = now + math.clamp(tonumber(config.GracePeriod) or 0.5, 0.1, 3)
            end
            setStatus(now, "Anti-fling: paused while you fling")
            return
        end
        if not guardActive then
            guardActive = true
            syncPlayers()
            nextLoose = now
        end
        -- Re-discover players each physics step: a joining player must never be solid for a frame.
        syncPlayers()
        reassertCollisions()
        if now >= nextLoose then
            nextLoose = now + LOOSE_INTERVAL
            local char = V.LocalPlayer.Character
            local rootNow = char and char:FindFirstChild("HumanoidRootPart")
            if rootNow then
                disarmLoose(rootNow.Position, now)
            end
        end
        restoreLoose(now, false)
    end

    -- Runs after physics: detect a launch and rewind it in the same frame.
    local function selfStep(now)
        local config = cfg()
        if not config.Enabled or flinging() then
            clearSelf()
            return
        end
        if applyAnchor(now) then
            setStatus(now, "Anti-fling: stabilizing")
            return
        end
        local char = V.LocalPlayer.Character
        if char ~= myChar then
            myChar = char
            myHum = char and char:FindFirstChildOfClass("Humanoid") or nil
            myRoot = char and char:FindFirstChild("HumanoidRootPart") or nil
            safeRoot, safeFrame = nil, nil
            lastRoot, lastFrame, lastVelY = nil, nil, 0
            lastPos, lastPosAt, lastPosRoot = nil, nil, nil
            stableRoot, stableSince = nil, nil
            keepUpright(nil)
        elseif char then
            if not myHum or myHum.Parent ~= char then
                myHum = char:FindFirstChildOfClass("Humanoid")
            end
            if not myRoot or myRoot.Parent ~= char then
                myRoot = char:FindFirstChild("HumanoidRootPart")
            end
        end
        if not (myHum and myRoot and myRoot.Parent and myHum.Health > 0) then
            releaseAnchor()
            keepUpright(nil)
            safeRoot, safeFrame = nil, nil
            lastRoot, lastFrame, lastVelY = nil, nil, 0
            lastPos, lastPosAt, lastPosRoot = nil, nil, nil
            stableRoot, stableSince = nil, nil
            setStatus(now, nil)
            return
        end
        keepUpright(myHum)
        if myHum.PlatformStand then
            pcall(function()
                myHum.PlatformStand = false
            end)
        end
        local hstate = myHum:GetState()
        if hstate == Enum.HumanoidStateType.PlatformStanding
            or hstate == Enum.HumanoidStateType.Ragdoll
            or hstate == Enum.HumanoidStateType.FallingDown then
            pcall(function()
                myHum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
        if teleportBusy() or myHum.SeatPart or now < resumeAt then
            lastRoot, lastFrame = myRoot, myRoot.CFrame
            lastVelY = myRoot.AssemblyLinearVelocity.Y
            lastPos, lastPosAt, lastPosRoot = myRoot.Position, now, myRoot
            if teleportBusy() then
                setStatus(now, "Anti-fling: teleporting")
            elseif myHum.SeatPart then
                setStatus(now, "Anti-fling: seated")
            else
                setStatus(now, "Anti-fling: stabilizing")
            end
            return
        end
        local velocity, spin = myRoot.AssemblyLinearVelocity, myRoot.AssemblyAngularVelocity
        local mult = math.clamp(tonumber(config.SpeedMultiplier) or 1, 0.4, 3)
        if launchedNow(myRoot, myHum, velocity, spin, mult, now) then
            snapBack(myRoot, now, true)
            setStatus(now, "Anti-fling: stabilizing")
            return
        end
        lastRoot, lastFrame, lastVelY = myRoot, myRoot.CFrame, velocity.Y
        lastPos, lastPosAt, lastPosRoot = myRoot.Position, now, myRoot
        if stableRoot ~= myRoot then
            stableRoot, stableSince = myRoot, now
        end
        local grace = math.clamp(tonumber(config.GracePeriod) or 0.5, 0.1, 3)
        if now - stableSince >= grace then
            safeRoot, safeFrame = myRoot, myRoot.CFrame
        end
        setStatus(now, nil)
    end

    local function safeCall(fn, now)
        if not V.Alive then
            return
        end
        local ok, err = pcall(fn, now)
        if not ok then
            lastError = tostring(err)
            guardActive = false
            releaseAll()
            clearSelf()
            statusText = "Anti-fling error: " .. lastError:sub(1, 60)
        end
    end

    function A.Init()
        V:Conn(Players.PlayerAdded:Connect(function(player)
            if guardActive and player ~= V.LocalPlayer then
                watchPlayer(player)
                if player.Character then
                    attachChar(player.Character)
                end
            end
        end))
        V:Conn(Players.PlayerRemoving:Connect(function(player)
            unwatchPlayer(player)
        end))
        local shieldSignal = RunService.PreSimulation or RunService.Stepped or RunService.Heartbeat
        V:Conn(shieldSignal:Connect(function()
            safeCall(shieldStep, os.clock())
        end))
        V:Conn(RunService.Heartbeat:Connect(function()
            safeCall(selfStep, os.clock())
        end))
    end

    -- Called by the fling engine before it starts: collisions must be back on so the
    -- fling physics can transfer the impulse into the target.
    function A.BeforeFling()
        if guardActive then
            guardActive = false
            releaseAll()
            restoreLoose(os.clock(), true)
            clearSelf()
            resumeAt = os.clock() + math.clamp(tonumber(cfg().GracePeriod) or 0.5, 0.1, 3)
        end
    end

    function A.GetStatus()
        return statusText
    end

    function A.Stats()
        return { Stopped = stoppedCount, Shielded = guardedPlayers, Parts = strippedParts }
    end

    function A.ResetStats()
        stoppedCount = 0
    end

    function A.Cleanup()
        guardActive = false
        releaseAll()
        restoreLoose(math.huge, true)
        clearSelf()
        local players = {}
        for player in pairs(playerConns) do
            players[#players + 1] = player
        end
        for _, player in ipairs(players) do
            unwatchPlayer(player)
        end
        myChar, myHum, myRoot = nil, nil, nil
        statusText = "Anti-fling: off"
    end

    return A
end)()
