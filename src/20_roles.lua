-- Role and game-mode data straight from Murder Mystery 2's round module.
V.Roles = (function()
    local Players = V.Services.Players
    local RS = V.Services.ReplicatedStorage
    local CollectionService = game:GetService("CollectionService")
    local R = {}
    local roundModule = nil
    local lastAttempt = -math.huge
    local mode = "Unknown"
    local GUN_NAMES = { Gun = true, Revolver = true }

    local ROLE_COLORS = {
        Murderer = Color3.fromRGB(255, 72, 72),
        Sheriff = Color3.fromRGB(80, 160, 255),
        Hero = Color3.fromRGB(255, 214, 70),
        Innocent = Color3.fromRGB(70, 255, 120),
        Zombie = Color3.fromRGB(255, 100, 70),
        Survivor = Color3.fromRGB(90, 235, 140),
        Freezer = Color3.fromRGB(120, 200, 255),
        Runner = Color3.fromRGB(255, 180, 90),
        Spectator = Color3.fromRGB(160, 165, 180),
        Dead = Color3.fromRGB(150, 150, 160),
    }
    local THREATS = {
        Murderer = true,
        Zombie = true,
        Freezer = true,
        Assassin = true,
        Vampire = true,
    }
    local ROLE_LABELS = {
        Murderer = "Murderer",
        Sheriff = "Sheriff",
        Hero = "Hero",
        Innocent = "Innocent",
        Zombie = "Zombie",
        Survivor = "Survivor",
        Freezer = "Freezer",
        Runner = "Runner",
    }

    local function refreshModule()
        if roundModule and roundModule.PlayerData ~= nil then
            return
        end
        local now = os.clock()
        if now - lastAttempt < 1 then
            return
        end
        lastAttempt = now
        pcall(function()
            local modules = RS:FindFirstChild("Modules")
            local candidate = modules and modules:FindFirstChild("CurrentRoundClient")
            if candidate then
                local ok, result = pcall(require, candidate)
                if ok and type(result) == "table" then
                    roundModule = result
                end
            end
        end)
    end

    function R.Init()
        refreshModule()
        local tick = 0
        task.spawn(function()
            while V.Alive do
                tick = tick + 1
                if tick % 8 == 1 then
                    refreshModule()
                    local worldMode = workspace:GetAttribute("GameMode")
                    mode = type(worldMode) == "string" and worldMode or "Unknown"
                end
                task.wait(0.15)
            end
        end)
    end

    function R.RawData()
        if roundModule and type(roundModule.PlayerData) == "table" then
            return roundModule.PlayerData
        end
        return {}
    end

    function R.Data(player)
        if not player then
            return nil
        end
        local all = R.RawData()
        local row = all[player.Name] or all[tostring(player.UserId)] or all[player.UserId]
        if type(row) == "table" then
            return row
        end
        return nil
    end

    local function isGunTool(inst)
        if not inst or not inst:IsA("Tool") then
            return false
        end
        if GUN_NAMES[inst.Name] then
            return true
        end
        local ok, tagged = pcall(function()
            return inst:HasTag("Weapon_Gun")
        end)
        if ok and tagged then
            return true
        end
        local ok2, col = pcall(function()
            return CollectionService:HasTag(inst, "Weapon_Gun")
        end)
        return ok2 and col == true
    end

    -- True the instant a player carries the gun, equipped in Character or still in Backpack.
    function R.HoldsGun(player)
        if not player then
            return false
        end
        local char = player.Character
        if char then
            for _, child in ipairs(char:GetChildren()) do
                if isGunTool(child) then
                    return true
                end
            end
        end
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, child in ipairs(backpack:GetChildren()) do
                if isGunTool(child) then
                    return true
                end
            end
        end
        return false
    end

    function R.Role(player)
        local row = R.Data(player)
        local role = row and row.Role
        if type(role) ~= "string" or #role == 0 then
            role = nil
        end
        -- Gun possession is the live Hero signal: the moment an innocent picks the gun up
        -- (equipped or in Backpack) the round role becomes Hero, before the role table updates.
        -- Sheriff, Murderer, dead and spectator roles keep their own color.
        local keepRole = role == "Sheriff" or role == "Hero" or role == "Murderer"
            or role == "Dead" or role == "Spectator"
        if not keepRole and R.IsAlive(player) and R.HoldsGun(player) then
            return "Hero"
        end
        return role
    end

    function R.Perk(player)
        local row = R.Data(player)
        local perk = row and row.Perk
        return type(perk) == "string" and perk or nil
    end

    function R.Mode()
        return mode
    end

    function R.HasRoleData()
        return next(R.RawData()) ~= nil
    end

    function R.HasThreatRole()
        for _, player in ipairs(Players:GetPlayers()) do
            local role = R.Role(player)
            if role and THREATS[role] then
                return true
            end
        end
        return false
    end

    function R.IsThreat(player)
        if not player or player == V.LocalPlayer then
            return false
        end
        local role = R.Role(player)
        if role then
            return THREATS[role] == true
        end
        -- Round roles are authoritative. Only when the mode exposes no role table at all
        -- (some event rounds), fall back to knife possession as a threat signal.
        if R.HasThreatRole() then
            return false
        end
        local char = player.Character
        local backpack = player:FindFirstChild("Backpack")
        if char and char:FindFirstChild("Knife") then
            return true
        end
        if backpack and backpack:FindFirstChild("Knife") then
            return true
        end
        return false
    end

    function R.Color(role)
        return ROLE_COLORS[role] or Color3.fromRGB(210, 215, 225)
    end

    function R.Label(role)
        return ROLE_LABELS[role] or role or "?"
    end

    function R.IsAlive(player)
        local char = player and player.Character
        if not char then
            return false
        end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        return humanoid ~= nil and humanoid.Health > 0
    end

    return R
end)()
