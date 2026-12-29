-- Gun drop tracking and fastest pickup: discovered pickup remotes, prompt/click, touch fallback.
-- Never moves, teleports or pivots the character; every call is client-side remote / touch only.
V.Pickup = (function()
    local Workspace = V.Services.Workspace
    local UIS = V.Services.UserInputService
    local RS = V.Services.ReplicatedStorage
    local Players = V.Services.Players
    local CollectionService = game:GetService("CollectionService")
    local P = {}
    local dropList = {}
    local lastDropScan = 0

    local function hasTag(inst, tag)
        if not inst then
            return false
        end
        local ok, result = pcall(function()
            return inst:HasTag(tag)
        end)
        if ok then
            return result == true
        end
        local ok2, result2 = pcall(function()
            return CollectionService:HasTag(inst, tag)
        end)
        return ok2 and result2 == true
    end

    local function inPlayerContainer(object)
        local node = object
        while node and node ~= Workspace do
            if Players:GetPlayerFromCharacter(node) then
                return true
            end
            local parent = node.Parent
            if parent and parent.Name == "Backpack" and Players:GetPlayerFromCharacter(parent.Parent) then
                return true
            end
            node = parent
        end
        return false
    end

    local function isDropObject(object)
        if not object or object == Workspace or not object:IsDescendantOf(Workspace) then
            return false
        end
        if inPlayerContainer(object) then
            return false
        end
        local name = tostring(object.Name)
        if name == "GunDrop" or name == "DroppedGun" then
            return true
        end
        if hasTag(object, "Weapon_Gun") then
            return true
        end
        local parent = object.Parent
        local depth = 0
        while parent and parent ~= Workspace and depth < 3 do
            if hasTag(parent, "Weapon_Gun") then
                return true
            end
            parent = parent.Parent
            depth = depth + 1
        end
        if object:IsA("Tool") and (name == "Gun" or name == "Revolver") then
            return object:FindFirstChild("Shoot") ~= nil or hasTag(object, "Weapon") or name == "Revolver"
        end
        return false
    end
    local drops = {}
    local touches = {}
    local activeDrop = nil
    local nextAttempt = 0
    local nextDropCleanup = 0
    local nextRemoteScan = 0
    local manualUntil = 0
    local status = "Auto grab: off"
    local lastMethod = nil
    local remoteFiredAt = -math.huge
    local remoteList = {}
    local remoteInfo = "Pickup remote: scanning"
    local remoteFired = {}
    local remoteNext = {}
    local remoteBusy = {}
    local function resolve(name)
        local ok, value = pcall(function()
            return rawget(getfenv(), name)
        end)
        if ok and type(value) == "function" then
            return value
        end
        local genv = type(getgenv) == "function" and getgenv() or nil
        if genv and type(genv[name]) == "function" then
            return genv[name]
        end
        local fallback = { firetouchinterest = firetouchinterest, fireproximityprompt = fireproximityprompt, fireclickdetector = fireclickdetector }
        return type(fallback[name]) == "function" and fallback[name] or nil
    end
    local function touchFn()
        return resolve("firetouchinterest")
    end
    local function promptFn()
        return resolve("fireproximityprompt")
    end
    local function clickFn()
        return resolve("fireclickdetector")
    end

    local REMOTE_PATTERNS = {
        "guntake", "takegun", "gunpickup", "pickupgun", "grabgun", "gungrab",
        "gundrop", "droppedgun", "pickuptool", "toolpickup", "grabtool", "takeitem",
        "pickupitem", "itempickup", "guncollect", "collectgun", "takegundrop", "gunpick",
        "grabtool", "takegundrop", "pickupdrop", "dropgun",
    }
    local EXACT_REMOTES = {
        pickup = true, pick = true, grab = true, collect = true, take = true, touch = true,
    }
    local SKIP_CONTAINERS = {
        LocalScript = true, Script = true, ModuleScript = true, Tool = true,
    }
    local REMOTE_RETRY = 0.45
    local MAX_TOUCH_PARTS = 4
    local MAX_TRACKED_TOUCHES = 16

    local function dropPart(object)
        if not object or not object.Parent then
            return nil
        end
        if object:IsA("BasePart") then
            return object
        end
        local handle = object:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart") then
            return handle
        end
        for _, d in ipairs(object:GetDescendants()) do
            if d:IsA("BasePart") then
                return d
            end
        end
        return nil
    end

    local function dropParts(object)
        local parts = {}
        if not object then
            return parts
        end
        if object:IsA("BasePart") then
            parts[1] = object
            return parts
        end
        local handle = object:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart") then
            parts[#parts + 1] = handle
        end
        for _, d in ipairs(object:GetDescendants()) do
            if #parts >= MAX_TOUCH_PARTS then
                break
            end
            if d:IsA("BasePart") and d ~= handle then
                parts[#parts + 1] = d
            end
        end
        return parts
    end

    local function firstPrompt(object)
        if not object then
            return nil
        end
        if object:IsA("ProximityPrompt") then
            return object
        end
        for _, d in ipairs(object:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                return d
            end
        end
        return nil
    end

    local function firstClickDetector(object)
        if not object then
            return nil
        end
        if object:IsA("ClickDetector") then
            return object
        end
        for _, d in ipairs(object:GetDescendants()) do
            if d:IsA("ClickDetector") then
                return d
            end
        end
        return nil
    end

    local function isPickupRemoteName(name)
        local lower = string.lower(tostring(name or ""))
        if EXACT_REMOTES[lower] then
            return true
        end
        if lower == "shoot" then
            return false
        end
        for _, pattern in ipairs(REMOTE_PATTERNS) do
            if string.find(lower, pattern, 1, true) then
                return true
            end
        end
        return false
    end

    -- Scans ReplicatedStorage and PlayerGui (bounded) for a dedicated pickup/gun-take remote.
    -- Uses every match, never the gun's own Shoot remote.
    local function scanRemotes(now)
        if now < nextRemoteScan then
            return
        end
        nextRemoteScan = now + 4
        local found = {}
        local scanned = 0
        local queue = { RS }
        local playerGui = V.LocalPlayer and V.LocalPlayer:FindFirstChild("PlayerGui")
        if playerGui then
            queue[#queue + 1] = playerGui
        end
        while #queue > 0 and scanned < 6000 do
            local node = table.remove(queue, 1)
            scanned = scanned + 1
            local children = node:GetChildren()
            for _, child in ipairs(children) do
                local ok, class = pcall(function()
                    return child.ClassName
                end)
                if ok then
                    if class == "RemoteEvent" or class == "RemoteFunction" then
                        if isPickupRemoteName(child.Name) and child.Name ~= "Shoot" then
                            found[#found + 1] = child
                        end
                    elseif not SKIP_CONTAINERS[class] then
                        local okSize, count = pcall(function()
                            return #child:GetChildren()
                        end)
                        if okSize and count > 0 then
                            queue[#queue + 1] = child
                        end
                    end
                end
            end
            if scanned % 250 == 0 then
                task.wait()
            end
        end
        remoteList = found
        if #remoteList > 0 then
            local names = {}
            for i = 1, math.min(#remoteList, 3) do
                names[i] = remoteList[i].Name
            end
            remoteInfo = "Pickup remote: " .. table.concat(names, ", ")
                .. (#remoteList > 3 and (" +" .. tostring(#remoteList - 3)) or "")
        else
            remoteInfo = "Pickup remote: none found (prompt/touch fallback)"
        end
    end

    local function registerDrop(object)
        if not object or drops[object] then
            return
        end
        local target = nil
        if isDropObject(object) then
            target = object
        elseif object.Parent and isDropObject(object.Parent) then
            target = object.Parent
        end
        if not target then
            return
        end
        drops[target] = true
        dropList[#dropList + 1] = target
        remoteFired[target] = nil
        remoteNext[target] = nil
        remoteBusy[target] = nil
        -- New drop: allow the worker to fire on the very next tick instead of waiting out the interval.
        if V.Config.Innocent.GrabOnSpawn then
            nextAttempt = 0
        end
    end

    local function unregisterDrop(object)
        if drops[object] then
            drops[object] = nil
        end
        remoteFired[object] = nil
        remoteNext[object] = nil
        remoteBusy[object] = nil
        if activeDrop == object then
            activeDrop = nil
        end
    end

    local function collectExistingDrops()
        local stack = { Workspace }
        local scanned = 0
        while #stack > 0 and scanned < 12000 do
            local node = table.remove(stack)
            scanned = scanned + 1
            for _, child in ipairs(node:GetChildren()) do
                if isDropObject(child) then
                    registerDrop(child)
                end
                if not child:IsA("Player") and not child:IsA("Camera") then
                    stack[#stack + 1] = child
                end
            end
            if scanned % 300 == 0 then
                task.wait()
            end
        end
    end

    local function refreshKnownDrops()
        -- Tag changes are not always paired with DescendantAdded; cheap pass over the tracked list.
        for object in pairs(drops) do
            if not object.Parent then
                drops[object] = nil
                remoteFired[object] = nil
                remoteNext[object] = nil
                remoteBusy[object] = nil
                if activeDrop == object then
                    activeDrop = nil
                end
            end
        end
        for _, inst in ipairs(CollectionService:GetTagged("Weapon_Gun")) do
            registerDrop(inst)
        end
    end

    local function pruneDrops()
        for object in pairs(drops) do
            if not object.Parent then
                drops[object] = nil
                remoteFired[object] = nil
                remoteNext[object] = nil
                remoteBusy[object] = nil
            end
        end
    end

    local function hasTool(names, tag)
        local player = V.LocalPlayer
        local containers = {}
        if player.Character then
            containers[#containers + 1] = player.Character
        end
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            containers[#containers + 1] = backpack
        end
        for _, container in ipairs(containers) do
            for _, d in ipairs(container:GetChildren()) do
                if d:IsA("Tool") and (names[d.Name] or (tag and hasTag(d, tag))) then
                    return true
                end
            end
        end
        return false
    end

    local GUN_NAMES = { Gun = true, Revolver = true }
    local KNIFE_NAMES = { Knife = true }

    local function hasGun()
        return hasTool(GUN_NAMES, "Weapon_Gun")
    end

    local function hasKnife()
        return hasTool(KNIFE_NAMES, "Weapon_Knife")
    end

    local function releaseTouch(entry)
        local fn = touchFn()
        if fn and entry.root and entry.root.Parent and entry.part and entry.part.Parent then
            pcall(fn, entry.root, entry.part, 1)
        end
    end

    local function releaseAllTouches()
        for i = #touches, 1, -1 do
            releaseTouch(touches[i])
            touches[i] = nil
        end
    end

    local function processTouches(now)
        for i = #touches, 1, -1 do
            local entry = touches[i]
            local valid = entry.root and entry.root.Parent and entry.part and entry.part.Parent
            if not valid or now >= entry.releaseAt then
                if valid then
                    releaseTouch(entry)
                end
                table.remove(touches, i)
            end
        end
    end

    local function findNearestDrop(root)
        local bestObject, bestPart, bestDistance = nil, nil, math.huge
        pruneDrops()
        for object in pairs(drops) do
            if object:IsDescendantOf(Workspace) then
                local part = dropPart(object)
                if part then
                    local distance = (part.Position - root.Position).Magnitude
                    if distance < bestDistance then
                        bestObject, bestPart, bestDistance = object, part, distance
                    end
                end
            end
        end
        return bestObject, bestPart, bestDistance
    end

    local function shouldRun(now)
        return V.Config.Innocent.AutoGrab or now < manualUntil
    end

    local function remoteVariants(drop, part, root)
        return {
            { part },
            { drop },
            { drop, part },
            { part, drop },
            { root, part },
            { drop, part, root },
            { root, drop, part },
            { part.Position },
            { drop.Name },
            { part.Name },
        }
    end

    -- Fires every discovered pickup remote with the common argument shapes, retrying while the drop lives.
    local function fireRemotes(drop, part, root, now)
        if not V.Config.Innocent.PickupRemote or #remoteList == 0 then
            return false
        end
        if now < (remoteNext[drop] or 0) then
            return remoteFired[drop] == true
        end
        remoteNext[drop] = now + REMOTE_RETRY
        remoteFired[drop] = true
        local variants = remoteVariants(drop, part, root)
        local functionsToCall = nil
        for _, remote in ipairs(remoteList) do
            if remote and remote.Parent then
                local okClass, class = pcall(function()
                    return remote.ClassName
                end)
                if okClass and class == "RemoteEvent" then
                    for _, args in ipairs(variants) do
                        pcall(function()
                            remote:FireServer(unpack(args))
                        end)
                    end
                elseif okClass and class == "RemoteFunction" then
                    functionsToCall = functionsToCall or {}
                    functionsToCall[#functionsToCall + 1] = remote
                end
            end
        end
        -- One in-flight invoke batch per drop so a yielding RemoteFunction never piles up threads.
        if functionsToCall and not remoteBusy[drop] then
            remoteBusy[drop] = true
            task.spawn(function()
                for _, remote in ipairs(functionsToCall) do
                    if remote.Parent then
                        for _, args in ipairs(variants) do
                            if not remote.Parent then
                                break
                            end
                            pcall(function()
                                remote:InvokeServer(unpack(args))
                            end)
                        end
                    end
                end
                remoteBusy[drop] = nil
            end)
        end
        remoteFiredAt = now
        return true
    end

    local function touchDrop(root, drop, part, now)
        local fn = touchFn()
        if not fn or not V.Config.Innocent.PickupTouch then
            return false
        end
        local parts = dropParts(drop)
        if #parts == 0 and part then
            parts[1] = part
        end
        local hold = math.clamp(tonumber(V.Config.Innocent.GrabHold) or 0.05, 0.02, 0.2)
        local sent = false
        for i = 1, #parts do
            if #touches >= MAX_TRACKED_TOUCHES then
                local oldest = table.remove(touches, 1)
                releaseTouch(oldest)
            end
            local targetPart = parts[i]
            local ok = pcall(fn, root, targetPart, 0)
            if ok then
                touches[#touches + 1] = { root = root, part = targetPart, releaseAt = now + hold }
                sent = true
            end
        end
        return sent
    end

    function P.TriggerManual(silent)
        manualUntil = os.clock() + 2.5
        nextAttempt = 0
        if hasGun() then
            status = "You already have the gun"
        elseif hasKnife() then
            status = "You are holding a knife"
        else
            status = "Grab gun requested"
        end
        if not silent and V.Notify then
            V.Notify("Gun pickup", status)
        end
    end

    function P.GetStatus()
        return status
    end

    function P.GetRemoteInfo()
        return remoteInfo
    end

    function P.GetMethod()
        return lastMethod
    end

    function P.GetDrops()
        pruneDrops()
        return drops
    end

    function P.HasGun()
        return hasGun()
    end

    function P.SetAuto(enabled)
        V.Config.Innocent.AutoGrab = enabled == true
        if enabled then
            nextAttempt = 0
        end
        V.SaveConfig()
    end

    function P.Init()
        V:Conn(Workspace.DescendantAdded:Connect(registerDrop))
        V:Conn(Workspace.DescendantRemoving:Connect(unregisterDrop))
        V:Conn(CollectionService:GetInstanceAddedSignal("Weapon_Gun"):Connect(function(inst)
            task.defer(function()
                registerDrop(inst)
            end)
        end))
        task.spawn(collectExistingDrops)
        task.spawn(function()
            scanRemotes(os.clock())
        end)
        V:Conn(UIS.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            if V.UI and V.UI.Window and V.UI.Window.IsCapturing then
                return
            end
            local okFocus, focused = pcall(function()
                return UIS:GetFocusedTextBox() ~= nil
            end)
            if okFocus and focused then
                return
            end
            local key = input.KeyCode.Name
            if key == V.Config.Innocent.GrabKey and key ~= "None" then
                P.TriggerManual()
            end
        end))

        task.spawn(function()
            while V.Alive do
                local now = os.clock()
                if now >= nextDropCleanup then
                    nextDropCleanup = now + 2
                    pruneDrops()
                    refreshKnownDrops()
                end
                if now >= nextRemoteScan then
                    scanRemotes(now)
                end
                processTouches(now)

                local enabled = shouldRun(now)
                local gun = hasGun()
                if gun then
                    releaseAllTouches()
                    if activeDrop then
                        if remoteFired[activeDrop] and now - remoteFiredAt < 0.75 then
                            lastMethod = "remote"
                        else
                            lastMethod = "touch"
                        end
                        activeDrop = nil
                    end
                    status = lastMethod == "remote" and "Gun acquired via remote" or "You already have the gun"
                elseif not enabled then
                    releaseAllTouches()
                    status = "Auto grab: off"
                elseif hasKnife() then
                    releaseAllTouches()
                    status = "You are holding a knife - cannot pick up gun"
                else
                    local char = V.LocalPlayer.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
                    if not root or not humanoid or humanoid.Health <= 0 then
                        status = "Waiting for your character"
                    else
                        local object, part, distance = findNearestDrop(root)
                        if not object or not part then
                            activeDrop = nil
                            status = "Auto grab: armed - waiting for gun drop"
                        else
                            activeDrop = object
                            if now >= nextAttempt then
                                local interval = math.clamp(tonumber(V.Config.Innocent.GrabInterval) or 0.12, 0.03, 1)
                                nextAttempt = now + interval
                                local usedRemote = fireRemotes(object, part, root, now)
                                local prompt = firstPrompt(object)
                                local promptCall = promptFn()
                                if prompt and promptCall and V.Config.Innocent.PickupPrompt then
                                    pcall(promptCall, prompt)
                                end
                                local detector = firstClickDetector(object)
                                local clickCall = clickFn()
                                if detector and clickCall and V.Config.Innocent.PickupPrompt then
                                    pcall(clickCall, detector)
                                end
                                local touchedOk = touchDrop(root, object, part, now)
                                local how = usedRemote and "remote + touch" or (touchedOk and "touch" or "no method")
                                if usedRemote then
                                    how = "remote + touch"
                                elseif not touchedOk and remoteInfo:find("none", 1, true) then
                                    how = "unavailable: no pickup remote and no firetouchinterest"
                                end
                                status = ("Grab (%d studs): %s"):format(math.floor(distance + 0.5), how)
                            end
                        end
                    end
                end

                task.wait(#touches > 0 and 0.02 or 0.05)
            end
        end)
    end

    function P.Cleanup()
        releaseAllTouches()
        table.clear(drops)
        table.clear(remoteFired)
        table.clear(remoteNext)
        table.clear(remoteBusy)
        remoteList = {}
    end

    return P
end)()
