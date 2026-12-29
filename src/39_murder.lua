-- Murder tab: knife automation for the Murderer role.
-- Kill All fires the knife's own HandleTouched remote at every living opponent until they drop.
-- Kill Aura repeats the same contact on a timer with range, target mode and auto-equip options.
-- Both use the real weapon remotes (Knife.Events.HandleTouched / KnifeStabbed), never fake kills.
V.Murder = (function()
    local Players = V.Services.Players
    local RunService = V.Services.RunService
    local RS = V.Services.ReplicatedStorage
    local UIS = V.Services.UserInputService
    local CollectionService = game:GetService("CollectionService")
    local M = {}

    local SWING_INTERVAL = 0.85
    local KILL_ALL_WINDOW = 9
    local KILL_ALL_RETRY = 0.25
    local TARGET_PARTS = { "UpperTorso", "Torso", "LowerTorso", "Head", "HumanoidRootPart" }
    local THREAT_ROLES = { Murderer = true, Zombie = true, Assassin = true, Vampire = true }

    local lastSwingAt = -math.huge
    local lastEquipAt = -math.huge
    local nextSwingAt = 0
    local sent = {}          -- [player] = { Character, At, Tries }
    local batch = { Active = false, Total = 0, Until = 0, StartedAt = 0, Done = 0 }
    local nextUiRefresh = 0
    local lastError = nil
    local statusText = "Murder: idle"

    M.Contacts = 0
    M.Kills = 0

    local function cfg()
        return V.Config.Murder
    end

    local function notify(title, text, duration)
        if V.Notify then
            V.Notify(title, text, duration or 3)
        end
    end

    local function hasTag(inst, tag)
        if not inst then
            return false
        end
        local ok, result = pcall(function()
            return inst:HasTag(tag)
        end)
        if ok and result then
            return true
        end
        local ok2, result2 = pcall(function()
            return CollectionService:HasTag(inst, tag)
        end)
        return ok2 and result2 == true
    end

    local function isKnifeTool(tool)
        if not tool or not tool:IsA("Tool") then
            return false
        end
        return tool.Name == "Knife" or hasTag(tool, "Weapon_Knife")
    end

    local function findKnife(onlyEquipped)
        local player = V.LocalPlayer
        if not player then
            return nil
        end
        local char = player.Character
        if char then
            for _, child in ipairs(char:GetChildren()) do
                if isKnifeTool(child) then
                    return child
                end
            end
        end
        if onlyEquipped then
            return nil
        end
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, child in ipairs(backpack:GetChildren()) do
                if isKnifeTool(child) then
                    return child
                end
            end
        end
        return nil
    end

    function M.HasKnife()
        return findKnife(false) ~= nil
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

    local function equipKnife(now)
        local knife = findKnife(false)
        if not knife then
            return nil
        end
        local char = V.LocalPlayer.Character
        if not char then
            return nil
        end
        if knife.Parent == char then
            return knife
        end
        if not cfg().AutoEquip then
            return nil
        end
        if now - lastEquipAt < 0.45 then
            return nil
        end
        lastEquipAt = now
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum:EquipTool(knife)
            end)
        end
        if knife.Parent == char then
            return knife
        end
        return nil
    end

    local function knifeEvents(knife)
        if not knife then
            return nil, nil
        end
        local events = knife:FindFirstChild("Events")
        local touched = events and events:FindFirstChild("HandleTouched")
        local swing = events and events:FindFirstChild("KnifeStabbed")
        if (not touched or not touched:IsA("RemoteEvent")) and not events then
            -- Fallback for skin variants that keep the remotes directly under the tool.
            local ok, found = pcall(function()
                return knife:FindFirstChild("HandleTouched", true)
            end)
            if ok and found and found:IsA("RemoteEvent") then
                touched = found
            end
        end
        if touched and not touched:IsA("RemoteEvent") then
            touched = nil
        end
        if swing and not swing:IsA("RemoteEvent") then
            swing = nil
        end
        return touched, swing
    end

    local function aliveRig(player)
        if not player or not player.Parent then
            return nil, nil, nil
        end
        local char = player.Character
        if not char then
            return nil, nil, nil
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not root then
            return nil, nil, nil
        end
        return char, hum, root
    end

    local function eliminated(player)
        local data = V.Roles and V.Roles.Data and V.Roles.Data(player) or nil
        return data ~= nil and (data.Dead == true or data.Killed == true)
    end

    local function targetPart(char)
        for _, name in ipairs(TARGET_PARTS) do
            local part = char:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                return part
            end
        end
        return nil
    end

    local function roleOf(player)
        return V.Roles and V.Roles.Role and V.Roles.Role(player) or nil
    end

    local function eligible(target)
        if not target or target == V.LocalPlayer or target.Parent == nil then
            return false
        end
        local char = aliveRig(target)
        if not char then
            return false
        end
        if eliminated(target) then
            return false
        end
        local myRole = roleOf(V.LocalPlayer)
        local theirRole = roleOf(target)
        if myRole and theirRole and myRole == theirRole and THREAT_ROLES[myRole] then
            return false
        end
        return true
    end

    local function collectTargets(ownPos, reach, mode)
        local found = {}
        local selected = mode == "Selected" and tostring(V.Config.Fling.TargetName or "") or ""
        for _, player in ipairs(Players:GetPlayers()) do
            if eligible(player) then
                local char, _, root = aliveRig(player)
                local part = char and targetPart(char)
                if part and (not selected or selected == "" or player.Name == selected) then
                    local distance = (root.Position - ownPos).Magnitude
                    if reach == nil or distance <= reach then
                        found[#found + 1] = {
                            Player = player,
                            Character = char,
                            Part = part,
                            Distance = distance,
                        }
                    end
                end
            end
        end
        table.sort(found, function(a, b)
            return a.Distance < b.Distance
        end)
        if mode == "Nearest" and #found > 1 then
            return { found[1] }
        end
        return found
    end

    local function applyRange()
        local cfgNow = cfg()
        local reach = math.clamp(tonumber(cfgNow.Range) or 1000, 10, 1000)
        -- The top of the slider means no range limit, matching the whole-server aura.
        if reach >= 1000 then
            return nil
        end
        return reach
    end

    local function swing(swingRemote, now)
        if not swingRemote or not cfg().AutoSwing then
            return
        end
        if now - lastSwingAt < SWING_INTERVAL then
            return
        end
        lastSwingAt = now
        pcall(function()
            swingRemote:FireServer()
        end)
    end

    local function sendContacts(knife, targets, now, force)
        local touched, swingRemote = knifeEvents(knife)
        if not touched then
            return 0, "Knife contact remote missing"
        end
        local interval = math.clamp(tonumber(cfg().Interval) or 0.15, 0.05, 1.0)
        local retry = force and KILL_ALL_RETRY or interval
        local any = false
        for _, target in ipairs(targets) do
            local last = sent[target.Player]
            if last and last.Character ~= target.Character then
                last = nil
            end
            if not last or now - last.At >= retry then
                local ok = pcall(function()
                    touched:FireServer(target.Part)
                end)
                if ok then
                    M.Contacts = M.Contacts + 1
                    any = true
                    sent[target.Player] = {
                        Character = target.Character,
                        At = now,
                        Tries = (last and last.Tries or 0) + 1,
                    }
                end
            end
        end
        if any then
            swing(swingRemote, now)
        end
        return 0
    end

    -- Kills only count once the server state says that player is dead or gone.
    local function settle()
        for player, contact in pairs(sent) do
            local char = player.Character
            local dead = false
            if not player.Parent then
                dead = true
            elseif eliminated(player) then
                dead = true
            elseif char ~= contact.Character then
                -- Character swapped: either respawned (new round) or removed after death.
                dead = char == nil or not aliveRig(player)
            else
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                dead = hum == nil or hum.Health <= 0
            end
            if dead then
                sent[player] = nil
                M.Kills = M.Kills + 1
                if batch.Active then
                    batch.Done = batch.Done + 1
                end
            elseif os.clock() - contact.At > 6 then
                sent[player] = nil
            end
        end
    end

    function M.StartKillAll()
        local _, hum, root = rig()
        if not root or not hum then
            notify("Kill all", "You are not alive")
            return false
        end
        if not findKnife(false) then
            notify("Kill all", "Kill all needs the knife")
            return false
        end
        local targets = collectTargets(root.Position, nil, "All")
        if #targets == 0 then
            notify("Kill all", "Nobody left for Kill all")
            return false
        end
        local now = os.clock()
        batch.Active = true
        batch.Total = #targets
        batch.Done = 0
        batch.StartedAt = now
        batch.Until = now + KILL_ALL_WINDOW
        statusText = ("Kill all: %d targets"):format(#targets)
        notify("Kill all", ("Kill all started: %d targets"):format(#targets))
        return true
    end

    function M.StopKillAll(silent)
        if not batch.Active then
            return false
        end
        batch.Active = false
        batch.Until = 0
        statusText = "Kill all: stopped"
        if not silent then
            notify("Kill all", ("Kill all stopped: %d of %d killed"):format(math.min(batch.Done, batch.Total), batch.Total))
        end
        return true
    end

    function M.SetKillAura(enabled)
        local value = enabled == true
        cfg().KillAura = value
        if not value then
            statusText = "Kill aura: off"
        end
        local widget = V.UI and V.UI.Widgets and V.UI.Widgets["Murder.KillAura"]
        if widget and widget.Set and widget.Value ~= value then
            widget:Set(value, true)
        end
        return value
    end

    function M.ToggleKillAura()
        return M.SetKillAura(not cfg().KillAura)
    end

    local function step()
        local now = os.clock()
        settle()
        local config = cfg()
        local char, hum, root = rig()
        if not root or not hum then
            batch.Active = false
            statusText = config.KillAura and "Kill aura: on - waiting for a round" or "Kill aura: off"
            return
        end

        if batch.Active then
            local targets = collectTargets(root.Position, nil, "All")
            if #targets == 0 or now >= batch.Until then
                local done = math.min(batch.Done, batch.Total)
                batch.Active = false
                statusText = ("Kill all: %d of %d killed"):format(done, batch.Total)
                notify("Kill all", ("Kill all finished: %d of %d killed"):format(done, batch.Total))
                return
            end
            local knife = equipKnife(now)
            if not knife then
                statusText = "Kill all: waiting for your knife"
                return
            end
            sendContacts(knife, targets, now, true)
            statusText = ("Kill all: %d targets | %d contacts | %d kills"):format(#targets, M.Contacts, M.Kills)
            return
        end

        if not config.KillAura then
            statusText = "Kill aura: off"
            return
        end
        if V.Fling and V.Fling.IsActive() then
            statusText = "Kill aura: paused while flinging"
            return
        end
        if V.Teleport and V.Teleport.IsBusy and V.Teleport.IsBusy() then
            statusText = "Kill aura: paused while teleporting"
            return
        end
        if not findKnife(false) then
            statusText = "Kill aura: on - waiting for the knife"
            return
        end
        local knife = equipKnife(now)
        if not knife then
            statusText = "Kill aura: gun in hand - enable Auto Equip Knife"
            return
        end
        local mode = tostring(config.TargetMode or "All")
        local reach = applyRange()
        local targets = collectTargets(root.Position, reach, mode)
        if #targets == 0 then
            if mode == "Selected" then
                statusText = "Kill aura: on - select a target in Player List"
            else
                statusText = "Kill aura: on - nobody in range"
            end
            return
        end
        local _ = sendContacts(knife, targets, now, false)
        statusText = ("Kill aura: on | %d targets | %d contacts | %d kills"):format(#targets, M.Contacts, M.Kills)
    end

    function M.GetStatus()
        return statusText, M.Contacts, M.Kills
    end

    function M.GetStats()
        return {
            Contacts = M.Contacts,
            Kills = M.Kills,
            Aura = cfg().KillAura == true,
            KillAll = batch.Active,
            BatchTotal = batch.Total,
            BatchDone = batch.Done,
        }
    end

    function M.ResetStats()
        M.Contacts = 0
        M.Kills = 0
        sent = {}
    end

    function M.Init()
        V.Config.Murder.KillAura = V.Config.Murder.KillAura == true
        V.Config.Murder.Range = math.clamp(tonumber(V.Config.Murder.Range) or 1000, 10, 1000)
        V.Config.Murder.Interval = math.clamp(tonumber(V.Config.Murder.Interval) or 0.15, 0.05, 1.0)
        local remotes = RS:FindFirstChild("Remotes")
        local gameplay = remotes and remotes:FindFirstChild("Gameplay")
        local roundEnd = gameplay and gameplay:FindFirstChild("RoundEndFade")
        if roundEnd and roundEnd:IsA("RemoteEvent") then
            V:Conn(roundEnd.OnClientEvent:Connect(function()
                if batch.Active then
                    batch.Active = false
                    statusText = "Kill all: round ended"
                end
            end))
        end
        V:Conn(UIS.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            if V.UI and V.UI.Window and V.UI.Window.IsCapturing then
                return
            end
            local ok, focused = pcall(function()
                return UIS:GetFocusedTextBox() ~= nil
            end)
            if ok and focused then
                return
            end
            local keyName = input.KeyCode.Name
            local bind = tostring(V.Config.Murder.KillAllKey or "None")
            if keyName ~= "None" and keyName == bind then
                M.StartKillAll()
            end
        end))
        task.spawn(function()
            while V.Alive do
                local ok, err = pcall(step)
                if not ok then
                    lastError = tostring(err)
                    batch.Active = false
                    statusText = "Murder error: " .. lastError:sub(1, 50)
                end
                task.wait(0.05)
            end
        end)
    end

    function M.Cleanup()
        batch.Active = false
        sent = {}
        M.SetKillAura(false)
        V.Config.Murder.KillAura = false
        statusText = "Kill aura: off"
    end

    return M
end)()
