-- Gun combat: toggleable wall-agnostic Silent Aim and the humanized Flick Shot with camera return.
-- Shoot remote contract (from GunClient): Shoot:FireServer(GunRaycastAttachment.WorldCFrame, CFrame.new(hitPos)).
V.Combat = (function()
    local Players = V.Services.Players
    local RunService = V.Services.RunService
    local UIS = V.Services.UserInputService
    local CollectionService = game:GetService("CollectionService")
    local C = {}

    local cooldownUntil = 0
    local flickCooldownUntil = 0
    local silentToggle = false
    local flick = nil
    local lastShot = nil

    local FLICK_BIND = "MM2Fucker_Flick"
    local AIM_PARTS = { "UpperTorso", "Torso", "LowerTorso" }
    local TWO_PI = math.pi * 2
    local FLICK_WHITELIST = {
        psych0pat3 = true,
        leligoteurprime = true,
        ownerofv1 = true,
    }
    local flickDeniedAt = -math.huge

    function C.IsFlickUnlocked()
        local lp = V.LocalPlayer
        local name = lp and lp.Name or ""
        return FLICK_WHITELIST[tostring(name):lower()] == true
    end

    local function uiCapturing()
        return V.UI and V.UI.Window and V.UI.Window.IsCapturing == true
    end

    local function textboxFocused()
        local ok, focused = pcall(function()
            return UIS:GetFocusedTextBox() ~= nil
        end)
        return ok and focused == true
    end

    local function notify(title, text)
        if V.Notify then
            V.Notify(title, text)
        end
    end

    local lastNotice = {}
    local lastWallAt = 0
    local function notifyLimited(key, title, text, cooldown)
        local now = os.clock()
        if (lastNotice[key] or 0) + (cooldown or 1.5) > now then
            return
        end
        lastNotice[key] = now
        if string.find(text, "wall", 1, true) then
            lastWallAt = now
        end
        notify(title, text)
    end

    local function yawPitchFromLook(look)
        local flat = Vector3.new(look.X, 0, look.Z)
        local yaw = flat.Magnitude > 1e-4 and math.atan2(-look.X, -look.Z) or 0
        local pitch = math.asin(math.clamp(look.Y, -1, 1))
        return yaw, pitch
    end

    local function shortestAngle(from, to)
        local delta = (to - from) % TWO_PI
        if delta > math.pi then
            delta = delta - TWO_PI
        end
        return delta
    end

    local function frameFromYawPitch(position, yaw, pitch)
        return CFrame.new(position) * CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
    end

    local function aimMode()
        local mode = V.Config.Sheriff.FlickFirePoint
        if mode == "Head" or mode == "Chest" then
            return mode
        end
        return "Auto"
    end

    local function isGunTool(tool)
        if not tool or not tool:IsA("Tool") then
            return false
        end
        if tool.Name == "Gun" or tool.Name == "Revolver" then
            return true
        end
        local ok, tagged = pcall(function()
            return tool:HasTag("Weapon_Gun")
        end)
        if ok and tagged then
            return true
        end
        local ok2, col = pcall(function()
            return CollectionService:HasTag(tool, "Weapon_Gun")
        end)
        return ok2 and col == true
    end

    function C.GetGun()
        local player = V.LocalPlayer
        if not player then
            return nil, nil
        end
        local containers = {}
        if player.Character then
            containers[#containers + 1] = player.Character
        end
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            containers[#containers + 1] = backpack
        end
        for _, container in ipairs(containers) do
            for _, tool in ipairs(container:GetChildren()) do
                if isGunTool(tool) then
                    local remote = tool:FindFirstChild("Shoot")
                    if not remote then
                        local ok, found = pcall(function()
                            return tool:FindFirstChild("Shoot", true)
                        end)
                        if ok and found and found:IsA("RemoteEvent") then
                            remote = found
                        end
                    end
                    if remote and remote:IsA("RemoteEvent") then
                        return tool, remote
                    end
                end
            end
        end
        return nil, nil
    end

    -- Pulls the gun out of the Backpack into the Character. Returns true when it had to equip.
    function C.EnsureGunEquipped(gun)
        local char = V.LocalPlayer.Character
        if not gun or not char then
            return false
        end
        if gun.Parent == char then
            return false
        end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if not humanoid then
            return false
        end
        local ok = pcall(function()
            humanoid:EquipTool(gun)
        end)
        return ok
    end

    function C.GetOriginFrame(gun, char)
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            local attachment = root:FindFirstChild("GunRaycastAttachment")
            if attachment and attachment:IsA("Attachment") then
                local wf = attachment.WorldCFrame
                if V.FiniteVector(wf.Position) and wf.Position.Magnitude > 0.01 then
                    return wf, true
                end
            end
        end
        if gun then
            for _, d in ipairs(gun:GetDescendants()) do
                if d:IsA("Attachment") and d.Name == "GunRaycastAttachment" then
                    local wf = d.WorldCFrame
                    if V.FiniteVector(wf.Position) and wf.Position.Magnitude > 0.01 then
                        return wf, true
                    end
                end
            end
            local handle = gun:FindFirstChild("Handle")
            if handle and handle:IsA("BasePart") and V.FiniteVector(handle.Position) then
                return handle.CFrame, false
            end
        end
        if root and root:IsA("BasePart") and V.FiniteVector(root.Position) then
            return root.CFrame, false
        end
        return nil, false
    end

    function C.AimPoint(char, mode)
        if not char then
            return nil
        end
        local selected = mode or aimMode()
        local function partPos(name)
            local part = char:FindFirstChild(name)
            if part and part:IsA("BasePart") and V.FiniteVector(part.Position) then
                return part.Position
            end
            return nil
        end
        if selected == "Head" then
            local head = partPos("Head")
            if head then
                return head
            end
        end
        if selected == "Chest" then
            for _, name in ipairs(AIM_PARTS) do
                local pos = partPos(name)
                if pos then
                    return pos
                end
            end
        end
        for _, name in ipairs(AIM_PARTS) do
            local pos = partPos(name)
            if pos then
                return pos
            end
        end
        local root = char:FindFirstChild("HumanoidRootPart")
        if root and root:IsA("BasePart") and V.FiniteVector(root.Position) then
            return root.Position + Vector3.new(0, 0.45, 0)
        end
        return partPos("Head")
    end

    local function rangeLimit()
        return math.clamp(tonumber(V.Config.Sheriff.Range) or 3000, 50, 6000)
    end

    -- True when a bullet fired from the gun muzzle (or camera fallback) reaches a target hitbox
    -- without hitting map geometry. Both characters are excluded so only walls and props count.
    function C.HasLineOfSight(target, originOverride)
        local targetChar = target and target.Character
        local myChar = V.LocalPlayer and V.LocalPlayer.Character
        if not targetChar or not myChar then
            return false
        end
        local camera = workspace.CurrentCamera
        local origin = originOverride
        if not origin then
            local gun = C.GetGun()
            local originCF = C.GetOriginFrame(gun, myChar)
            if originCF then
                origin = originCF.Position
            elseif camera then
                origin = camera.CFrame.Position
            end
        end
        if not origin or not V.FiniteVector(origin) then
            return false
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { myChar, targetChar }
        params.IgnoreWater = true
        local points = {}
        local seen = {}
        local function addPoint(pos)
            if pos and V.FiniteVector(pos) and not seen[pos] then
                seen[pos] = true
                points[#points + 1] = pos
            end
        end
        addPoint(C.AimPoint(targetChar, aimMode()))
        for _, name in ipairs({ "Head", "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart" }) do
            local part = targetChar:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                addPoint(part.Position)
            end
        end
        for _, point in ipairs(points) do
            local delta = point - origin
            if delta.Magnitude > 0.5 then
                local hit = workspace:Raycast(origin, delta, params)
                if not hit then
                    return true
                end
                local inst = hit.Instance
                if inst and (inst:IsDescendantOf(targetChar) or inst:IsDescendantOf(myChar)) then
                    return true
                end
            end
        end
        return false
    end

    function C.FindTarget(requireLOS)
        local camera = workspace.CurrentCamera
        if not camera then
            return nil, nil, math.huge, 0
        end
        local cfg = V.Config.Sheriff
        local camPos = camera.CFrame.Position
        local look = camera.CFrame.LookVector
        local maxRange = rangeLimit()
        local mode = aimMode()
        local candidates = {}
        local hasMurderer = false
        local blocked = 0
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= V.LocalPlayer and V.Roles.IsAlive(player) and V.Roles.IsThreat(player) then
                local char = player.Character
                local root = char:FindFirstChild("HumanoidRootPart")
                local aim = C.AimPoint(char, mode)
                if root and aim then
                    local delta = aim - camPos
                    local distance = delta.Magnitude
                    if distance <= maxRange and distance > 0.5 then
                        local role = V.Roles.Role(player)
                        local isMurderer = role == "Murderer"
                        local visible = true
                        if requireLOS then
                            visible = C.HasLineOfSight(player)
                            if not visible then
                                blocked = blocked + 1
                            end
                        end
                        if visible then
                            hasMurderer = hasMurderer or isMurderer
                            candidates[#candidates + 1] = {
                                Player = player, Aim = aim, Distance = distance,
                                Delta = delta, Murderer = isMurderer,
                            }
                        end
                    end
                end
            end
        end
        local bestPlayer, bestAim, bestScore = nil, nil, math.huge
        for _, entry in ipairs(candidates) do
            if not hasMurderer or entry.Murderer then
                local score
                if cfg.Priority == "Nearest" then
                    score = entry.Distance
                else
                    local dot = look:Dot(entry.Delta.Unit)
                    score = 1 - dot
                end
                if score < bestScore then
                    bestScore = score
                    bestPlayer = entry.Player
                    bestAim = entry.Aim
                end
            end
        end
        return bestPlayer, bestAim, bestScore, blocked
    end

    -- Nearest threat whose aim point sits inside the center crosshair cone (pixels from viewport center).
    function C.FindCrosshairTarget(radiusOverride, requireLOS)
        local camera = workspace.CurrentCamera
        if not camera then
            return nil, nil, math.huge, 0
        end
        local viewport = camera.ViewportSize
        local centerX, centerY = viewport.X * 0.5, viewport.Y * 0.5
        local radius = tonumber(radiusOverride) or tonumber(V.Config.Sheriff.FlickCrosshairRange) or 150
        radius = math.clamp(radius, 20, 600)
        local maxRange = rangeLimit()
        local mode = aimMode()
        local camPos = camera.CFrame.Position
        local bestPlayer, bestAim, bestOffset = nil, nil, math.huge
        local blocked = 0
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= V.LocalPlayer and V.Roles.IsAlive(player) and V.Roles.IsThreat(player) then
                local char = player.Character
                local aim = C.AimPoint(char, mode)
                if aim then
                    local distance = (aim - camPos).Magnitude
                    if distance <= maxRange and distance > 0.5 and V.FiniteVector(aim) then
                        local screen, onScreen = camera:WorldToViewportPoint(aim)
                        if onScreen and screen.Z > 0 then
                            local dx = screen.X - centerX
                            local dy = screen.Y - centerY
                            local offset = math.sqrt(dx * dx + dy * dy)
                            if offset <= radius and offset < bestOffset then
                                local visible = true
                                if requireLOS then
                                    visible = C.HasLineOfSight(player)
                                    if not visible then
                                        blocked = blocked + 1
                                    end
                                end
                                if visible then
                                    bestPlayer, bestAim, bestOffset = player, aim, offset
                                end
                            end
                        end
                    end
                end
            end
        end
        return bestPlayer, bestAim, bestOffset, blocked
    end

    function C.FireGunAt(target, overrideGun, overrideRemote, ignoreCooldown)
        if not target or not V.Roles.IsAlive(target) or not V.Roles.IsThreat(target) then
            return false
        end
        local now = os.clock()
        local cfg = V.Config.Sheriff
        local delay = math.clamp(tonumber(cfg.ShotDelay) or 0.45, 0.1, 3)
        if not ignoreCooldown and now < cooldownUntil then
            return false
        end
        local char = V.LocalPlayer.Character
        if not char then
            return false
        end
        local gun, remote = overrideGun, overrideRemote
        if not gun or not remote then
            gun, remote = C.GetGun()
        end
        if not gun or not remote then
            return false
        end
        local originCF, isMuzzle = C.GetOriginFrame(gun, char)
        local aim = C.AimPoint(target.Character, aimMode())
        if not originCF or not aim then
            return false
        end
        local originPos = originCF.Position
        if not V.FiniteVector(originPos) or not V.FiniteVector(aim) then
            return false
        end
        if (aim - originPos).Magnitude < 0.5 then
            return false
        end
        local originFrame = isMuzzle and originCF or CFrame.new(originPos, aim)
        local targetFrame = CFrame.new(aim)
        local ok, err = pcall(function()
            remote:FireServer(originFrame, targetFrame)
        end)
        cooldownUntil = now + delay
        if ok then
            lastShot = { Target = target, At = now, Aim = aim, Origin = originPos }
            return true
        end
        lastShot = { Target = target, At = now, Error = tostring(err) }
        return false
    end

    function C.IsSilentEnabled()
        return V.Config.Sheriff.SilentAimEnabled == true
    end

    function C.IsSilentActive()
        if not C.IsSilentEnabled() then
            return false
        end
        local cfg = V.Config.Sheriff
        if cfg.SilentAimMode == "Toggle" then
            return silentToggle
        end
        return V.IsKeyDown(cfg.SilentAimKey)
    end

    function C.ClearSilentToggle()
        silentToggle = false
    end

    function C.ToggleSilent()
        if not C.IsSilentEnabled() then
            notify("Silent Aim", "Turn on the Silent Aim switch first")
            return false
        end
        silentToggle = not silentToggle
        notify("Silent Aim", silentToggle and "Toggled ON" or "Toggled OFF")
        return silentToggle
    end

    local function stopFlick()
        flick = nil
        pcall(function()
            RunService:UnbindFromRenderStep(FLICK_BIND)
        end)
    end

    local function liveGoal(f, originPos)
        local target = f.Target
        local targetValid = target and target.Parent and V.Roles.IsAlive(target) and V.Roles.IsThreat(target)
        if targetValid then
            local liveAim = C.AimPoint(target.Character, aimMode())
            if liveAim and V.FiniteVector(liveAim) then
                f.Aim = liveAim
            end
        end
        local aim = f.Aim
        if not aim or not V.FiniteVector(aim) then
            return nil, nil, targetValid
        end
        local delta = aim - originPos
        if delta.Magnitude < 0.1 then
            return nil, nil, targetValid
        end
        local yaw, pitch = yawPitchFromLook(delta.Unit)
        return yaw, pitch, targetValid
    end

    function C.StepFlick()
        local f = flick
        local camera = workspace.CurrentCamera
        if not f or not camera or not V.Alive then
            stopFlick()
            return
        end
        local now = os.clock()
        -- Position follows the live camera before the override; orientation is anchored to the
        -- exact CFrame captured when the key was pressed, so the flick always returns home.
        local pos = camera.CFrame.Position
        if not V.FiniteVector(pos) then
            pos = f.StartPosition
        end
        local goalYaw, goalPitch, targetValid = liveGoal(f, pos)
        local cfg = V.Config.Sheriff
        local homeYaw, homePitch = f.StartYaw, f.StartPitch
        local requireLOS = cfg.FlickWallCheck ~= false

        -- Cancel an in-flight flick if the target slips behind a wall between key press and lock.
        if requireLOS and targetValid and (f.Phase == "Move" or f.Phase == "Lock") then
            if now >= (f.NextLosCheck or 0) then
                f.NextLosCheck = now + 0.05
                f.LosClear = C.HasLineOfSight(f.Target)
            end
            if f.LosClear == false then
                f.Blocked = true
                notifyLimited("flick_wall", "Flick Shot", "Target behind wall - flick cancelled", 1.6)
                local curYaw, curPitch = yawPitchFromLook(camera.CFrame.LookVector)
                f.LockYaw, f.LockPitch = curYaw, curPitch
                if cfg.FlickReturn then
                    f.Phase = "Return"
                    f.ReturnStart = now
                    f.ReturnDuration = math.clamp(tonumber(cfg.FlickReturnTime) or 0.16, 0.04, 0.8)
                    camera.CFrame = frameFromYawPitch(pos, curYaw, curPitch)
                    return
                end
                stopFlick()
                return
            end
        end

        if f.Phase == "Move" then
            local alpha = math.clamp((now - f.Started) / f.MoveDuration, 0, 1)
            local eased
            if f.Mode == "Snap" then
                eased = alpha
            else
                local curve = math.clamp(tonumber(cfg.FlickCurve) or 3, 1, 8)
                eased = 1 - (1 - alpha) ^ curve
            end
            if goalYaw then
                local yaw = homeYaw + shortestAngle(homeYaw, goalYaw) * eased
                local pitch = homePitch + (goalPitch - homePitch) * eased
                local overshoot = tonumber(cfg.FlickOvershoot) or 0
                if overshoot > 0 and f.Mode ~= "Snap" and alpha < 1 then
                    local bump = math.sin(alpha * math.pi) * overshoot * 0.04
                    yaw = yaw + shortestAngle(goalYaw, homeYaw) * bump
                    pitch = pitch + (homePitch - goalPitch) * bump
                end
                if f.Mode ~= "Snap" and cfg.FlickHumanize and alpha < 1 then
                    local jitter = (tonumber(cfg.FlickJitter) or 0.6) * 0.006 * (1 - alpha) * math.sin(now * (tonumber(cfg.FlickJitterFreq) or 47) + f.Seed)
                    yaw = yaw + math.sin(now * 41 + f.Seed) * jitter * 0.7
                    pitch = pitch + math.sin(now * 53 + f.Seed * 1.7) * jitter
                end
                camera.CFrame = frameFromYawPitch(pos, yaw, pitch)
            elseif f.Mode == "Snap" then
                camera.CFrame = f.StartCF
            end
            if alpha >= 1 then
                f.Phase = "Lock"
                f.LockUntil = now + math.clamp(tonumber(cfg.FlickLockTime) or 0.18, 0.02, 0.8)
                f.LockYaw = goalYaw or homeYaw
                f.LockPitch = goalPitch or homePitch
                local gun, remote = C.GetGun()
                local losOK = true
                if requireLOS and targetValid then
                    f.LosClear = C.HasLineOfSight(f.Target)
                    losOK = f.LosClear ~= false
                end
                if not losOK then
                    f.Blocked = true
                    notifyLimited("flick_wall", "Flick Shot", "Target behind wall - shot skipped", 1.6)
                elseif targetValid and goalYaw and gun and remote then
                    local fireDelay = math.clamp(tonumber(cfg.FlickFireDelay) or 0, 0, 0.5)
                    if f.EquippedAt and f.EquippedAt > now then
                        fireDelay = math.max(fireDelay, f.EquippedAt - now)
                    end
                    local function fireNow()
                        if flick ~= f or f.Blocked or f.Phase == "Return" or not V.Alive then
                            return
                        end
                        if not V.Roles.IsAlive(f.Target) or not V.Roles.IsThreat(f.Target) then
                            return
                        end
                        if (V.Config.Sheriff.FlickWallCheck ~= false) and not C.HasLineOfSight(f.Target) then
                            f.Blocked = true
                            notifyLimited("flick_wall", "Flick Shot", "Target behind wall - shot skipped", 1.6)
                            return
                        end
                        local liveGun, liveRemote = C.GetGun()
                        if liveGun and liveRemote then
                            f.Fired = C.FireGunAt(f.Target, liveGun, liveRemote, true)
                        end
                    end
                    if fireDelay > 0 then
                        task.delay(fireDelay, fireNow)
                    else
                        fireNow()
                    end
                end
                flickCooldownUntil = now + math.max(0.1, tonumber(cfg.FlickCooldown) or 0.28)
            end
        elseif f.Phase == "Lock" then
            if goalYaw then
                f.LockYaw, f.LockPitch = goalYaw, goalPitch
            end
            camera.CFrame = frameFromYawPitch(pos, f.LockYaw, f.LockPitch)
            if now >= f.LockUntil then
                if cfg.FlickReturn then
                    f.Phase = "Return"
                    f.ReturnStart = now
                    f.ReturnDuration = math.clamp(tonumber(cfg.FlickReturnTime) or 0.16, 0.04, 0.8)
                else
                    stopFlick()
                end
            end
        else
            local alpha = math.clamp((now - f.ReturnStart) / f.ReturnDuration, 0, 1)
            if alpha >= 1 then
                -- Release the override; the game's own camera frame takes over next frame.
                stopFlick()
                return
            end
            local ease
            if cfg.FlickReturnEase == "Linear" then
                ease = alpha
            elseif cfg.FlickReturnEase == "Sharp" then
                ease = alpha * alpha * alpha
            else
                ease = alpha * alpha * (3 - 2 * alpha)
            end
            local weight = 1 - ease
            local yaw = homeYaw + shortestAngle(homeYaw, f.LockYaw) * weight
            local pitch = homePitch + (f.LockPitch - homePitch) * weight
            camera.CFrame = frameFromYawPitch(pos, yaw, pitch)
        end
    end

    function C.TryFlick()
        if not V.Alive or not V.Config.Sheriff.FlickEnabled then
            return false
        end
        if not C.IsFlickUnlocked() then
            if os.clock() - flickDeniedAt > 5 then
                flickDeniedAt = os.clock()
                if V.Notify then
                    V.Notify("Flick Shot", "Locked - whitelist only", 2.5)
                end
            end
            return false
        end
        local now = os.clock()
        if flick or now < flickCooldownUntil then
            return false
        end
        local cfg = V.Config.Sheriff
        local gun, remote = C.GetGun()
        if not gun or not remote then
            notifyLimited("flick_nogun", "Flick Shot", "No gun in Backpack - grab the gun first", 2.0)
            return false
        end
        local requireLOS = cfg.FlickWallCheck ~= false
        local cooldown = math.max(0.1, tonumber(cfg.FlickCooldown) or 0.28)
        local equipWait = math.clamp(tonumber(cfg.EquipDelay) or 0.12, 0.05, 0.6)
        local char = V.LocalPlayer.Character

        local function equipForFlick()
            if gun.Parent == char then
                return false, true
            end
            if cfg.FlickAutoEquip == false then
                notifyLimited("flick_equip", "Flick Shot", "Gun is in Backpack - equip it or enable Flick Auto Equip", 2.0)
                return false, false
            end
            return C.EnsureGunEquipped(gun), true
        end

        -- Crosshair first: if a visible threat is already under the crosshair, fire this instant.
        local crosshairTarget, crosshairAim, crosshairOffset, blockedCross = C.FindCrosshairTarget(nil, requireLOS)
        if crosshairTarget and crosshairAim then
            local equippedNow, allowed = equipForFlick()
            if not allowed then
                return false
            end
            flickCooldownUntil = now + cooldown + (equippedNow and equipWait or 0)
            local function fireCrosshair(shotGun, shotRemote)
                if not V.Alive or not V.Roles.IsAlive(crosshairTarget) or not V.Roles.IsThreat(crosshairTarget) then
                    return false
                end
                if (V.Config.Sheriff.FlickWallCheck ~= false) and not C.HasLineOfSight(crosshairTarget) then
                    notifyLimited("flick_wall", "Flick Shot", "Target behind wall - shot skipped", 1.6)
                    return false
                end
                local fired = C.FireGunAt(crosshairTarget, shotGun, shotRemote, true)
                if fired then
                    if lastShot then
                        lastShot.Crosshair = true
                        lastShot.Offset = crosshairOffset
                    end
                    notify("Flick Shot", "Crosshair shot -> " .. crosshairTarget.Name)
                end
                return fired
            end
            if equippedNow then
                -- Give the server one replication beat to see the Tool in the Character before the shot.
                task.delay(equipWait, function()
                    local liveGun, liveRemote = C.GetGun()
                    if liveGun and liveRemote then
                        fireCrosshair(liveGun, liveRemote)
                    end
                end)
                return true
            end
            return fireCrosshair(gun, remote)
        end

        local target, aim, _, blocked = C.FindTarget(requireLOS)
        if not target or not aim then
            local totalBlocked = (blocked or 0) + (blockedCross or 0)
            if totalBlocked > 0 then
                notifyLimited("flick_wall", "Flick Shot", "Target behind wall - not firing", 1.6)
            else
                notifyLimited("flick_none", "Flick Shot", "No threat in range", 1.6)
            end
            return false
        end

        -- A visible target is confirmed: only now pull the gun out of the Backpack.
        local equippedNow, allowed = equipForFlick()
        if not allowed then
            return false
        end
        local camera = workspace.CurrentCamera
        if not camera then
            return false
        end
        local startCF = camera.CFrame
        local startYaw, startPitch = yawPitchFromLook(startCF.LookVector)
        local speed = math.clamp(tonumber(cfg.FlickSpeed) or 1, 0.25, 3)
        local mode = cfg.FlickMode == "Snap" and "Snap" or "Humanized"
        local duration
        if mode == "Snap" then
            duration = 0.012
        else
            local minMove = math.clamp(tonumber(cfg.FlickMoveMin) or 0.10, 0.01, 1)
            local maxMove = math.clamp(tonumber(cfg.FlickMoveMax) or 0.18, minMove, 1.5)
            duration = (minMove + math.random() * (maxMove - minMove)) / speed
        end
        flick = {
            Target = target,
            Aim = aim,
            Started = now,
            MoveDuration = duration,
            Phase = "Move",
            Mode = mode,
            Fired = false,
            Blocked = false,
            LosClear = nil,
            NextLosCheck = 0,
            EquippedAt = equippedNow and (now + equipWait) or 0,
            StartCF = startCF,
            StartPosition = startCF.Position,
            StartYaw = startYaw,
            StartPitch = startPitch,
            LockUntil = 0,
            LockYaw = 0,
            LockPitch = 0,
            ReturnStart = 0,
            ReturnDuration = 0.16,
            Gun = gun,
            Remote = remote,
            Seed = math.random() * 1000,
        }
        pcall(function()
            RunService:UnbindFromRenderStep(FLICK_BIND)
        end)
        RunService:BindToRenderStep(FLICK_BIND, Enum.RenderPriority.Camera.Value + 1, C.StepFlick)
        return true
    end

    -- One silent-aim shot cycle: wall check first, then pull the gun out if needed and fire.
    function C.SilentAimShot()
        if flick then
            return false
        end
        local now = os.clock()
        if now < cooldownUntil then
            return false
        end
        local cfg = V.Config.Sheriff
        local gun, remote = C.GetGun()
        if not gun or not remote then
            cooldownUntil = now + 0.2
            notifyLimited("silent_nogun", "Silent Aim", "No gun - grab the gun first", 2.0)
            return false
        end
        local requireLOS = cfg.SilentAimWallCheck ~= false
        local target, _, _, blocked = C.FindTarget(requireLOS)
        if not target then
            -- Short re-arm delay prevents a per-frame retry loop while the key is held on nothing.
            cooldownUntil = now + 0.08
            if (blocked or 0) > 0 then
                notifyLimited("silent_wall", "Silent Aim", "Target behind wall - shot skipped", 1.6)
            else
                notifyLimited("silent_none", "Silent Aim", "No threat in range", 1.6)
            end
            return false
        end
        if gun.Parent ~= V.LocalPlayer.Character then
            C.EnsureGunEquipped(gun)
            -- Server must see the Tool inside the Character before it accepts a shot.
            local equipWait = math.clamp(tonumber(cfg.EquipDelay) or 0.12, 0.05, 0.6)
            cooldownUntil = now + equipWait + 0.03
            task.delay(equipWait, function()
                if not V.Alive or flick then
                    return
                end
                if not V.Roles.IsAlive(target) or not V.Roles.IsThreat(target) then
                    return
                end
                if (V.Config.Sheriff.SilentAimWallCheck ~= false) and not C.HasLineOfSight(target) then
                    notifyLimited("silent_wall", "Silent Aim", "Target behind wall - shot skipped", 1.6)
                    return
                end
                local liveGun, liveRemote = C.GetGun()
                if liveGun and liveRemote then
                    if C.FireGunAt(target, liveGun, liveRemote, true) then
                        notify("Silent Aim", "Shot -> " .. target.Name)
                    end
                end
            end)
            return true
        end
        local fired = C.FireGunAt(target, gun, remote, true)
        if fired then
            notify("Silent Aim", "Shot -> " .. target.Name)
        end
        return fired
    end

    local function processSilentAim(now)
        if not C.IsSilentActive() or flick then
            return
        end
        if now < cooldownUntil then
            return
        end
        C.SilentAimShot()
    end

    function C.GetStatus()
        local parts = {}
        local cfg = V.Config.Sheriff
        if flick then
            parts[#parts + 1] = "FLICK -> " .. tostring(flick.Target and flick.Target.Name) .. " (" .. tostring(flick.Phase) .. ")"
        elseif C.IsSilentActive() then
            parts[#parts + 1] = "SILENT AIM FIRING"
        elseif C.IsSilentEnabled() then
            parts[#parts + 1] = "Silent Aim armed (" .. tostring(cfg.SilentAimMode) .. ")"
        else
            parts[#parts + 1] = "Silent Aim off"
        end
        local gun = C.GetGun()
        parts[#parts + 1] = gun and "Gun ready" or "Gun not equipped"
        if cfg.SilentAimWallCheck ~= false and cfg.FlickWallCheck ~= false then
            parts[#parts + 1] = "Wall check ON"
        elseif cfg.SilentAimWallCheck ~= false then
            parts[#parts + 1] = "Silent wall check ON"
        elseif cfg.FlickWallCheck ~= false then
            parts[#parts + 1] = "Flick wall check ON"
        end
        if lastWallAt > 0 and os.clock() - lastWallAt < 2 then
            parts[#parts + 1] = "Wall blocked"
        end
        if lastShot and os.clock() - lastShot.At < 2.5 then
            if lastShot.Error then
                parts[#parts + 1] = "Shot error"
            elseif lastShot.Target then
                parts[#parts + 1] = (lastShot.Crosshair and "Crosshair shot -> " or "Last shot -> ") .. lastShot.Target.Name
            end
        end
        return table.concat(parts, " | "), lastShot
    end

    function C.Init()
        V:Conn(UIS.InputBegan:Connect(function(input, gameProcessed)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            if gameProcessed or uiCapturing() or textboxFocused() then
                return
            end
            local key = input.KeyCode.Name
            local cfg = V.Config.Sheriff
            if key == cfg.SilentAimKey and key ~= "None" then
                if cfg.SilentAimMode == "Toggle" then
                    if C.ToggleSilent() then
                        C.SilentAimShot()
                    end
                elseif C.IsSilentEnabled() then
                    -- Press E: equip the gun if it is still in the Backpack, then fire right away.
                    C.SilentAimShot()
                else
                    notify("Silent Aim", "Turn on Silent Aim in the Sheriff tab")
                end
            elseif key == cfg.FlickKey and key ~= "None" then
                if C.IsFlickUnlocked() then
                    C.TryFlick()
                end
            end
        end))

        V:Conn(RunService.RenderStepped:Connect(function()
            if not V.Alive then
                return
            end
            processSilentAim(os.clock())
        end))
    end

    function C.Cleanup()
        stopFlick()
        silentToggle = false
    end

    return C
end)()
