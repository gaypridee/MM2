--[[
    MM2 Fucker By psych0pat3 - standalone cheat suite for Murder Mystery 2
    Built for Real executor. All state lives on the V table; no globals except __MM2Fucker.
]]

local V: any = {}

V.Brand = "MM2 Fucker By psych0pat3"
V.ShortName = "MM2 Fucker"
V.Author = "psych0pat3"
V.Version = "3.7.0"
V.Alive = true
V.Connections = {}

function V:Conn(conn)
    if conn then
        self.Connections[#self.Connections + 1] = conn
    end
    return conn
end

function V:DisconnectAll()
    for _, conn in ipairs(self.Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(self.Connections)
end

V.Services = {
    Players = game:GetService("Players"),
    RunService = game:GetService("RunService"),
    UserInputService = game:GetService("UserInputService"),
    TweenService = game:GetService("TweenService"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    HttpService = game:GetService("HttpService"),
    Lighting = game:GetService("Lighting"),
    Workspace = workspace,
}
V.LocalPlayer = V.Services.Players.LocalPlayer

function V.DeepCopy(source)
    if type(source) ~= "table" then
        return source
    end
    local out = {}
    for k, v in pairs(source) do
        out[k] = V.DeepCopy(v)
    end
    return out
end

function V.MergeDefaults(target, defaults)
    if type(target) ~= "table" then
        target = {}
    end
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            target[k] = V.MergeDefaults(type(target[k]) == "table" and target[k] or {}, v)
        elseif target[k] == nil then
            target[k] = v
        end
    end
    return target
end

function V.FormatNumber(value)
    if type(value) ~= "number" or value ~= value then
        return "?"
    end
    local rounded = math.floor(value + 0.5)
    local text = tostring(rounded)
    local sign = ""
    if text:sub(1, 1) == "-" then
        sign = "-"
        text = text:sub(2)
    end
    text = text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return sign .. text
end

function V.FiniteVector(v)
    return typeof(v) == "Vector3"
        and v.X == v.X and v.Y == v.Y and v.Z == v.Z
        and math.abs(v.X) < 1e6 and math.abs(v.Y) < 1e6 and math.abs(v.Z) < 1e6
end

V.Defaults = {
    General = {
        GuiKey = "LeftControl",
        Theme = "Emerald",
        Animations = true,
    },
    ESP = {
        Enabled = true,
        Boxes = true,
        Outline = true,
        Skeleton = true,
        Names = true,
        Distance = true,
        RoleText = true,
        GunESP = true,
    },
    Innocent = {
        GrabKey = "G",
        AutoGrab = true,
        SpeedEnabled = false,
        Speed = 18,
        GrabOnSpawn = true,
        PickupRemote = true,
        PickupTouch = true,
        PickupPrompt = true,
        GrabInterval = 0.12,
        GrabHold = 0.05,
    },
    Sheriff = {
        SilentAimEnabled = true,
        SilentAimKey = "E",
        SilentAimMode = "Hold",
        SilentAimWallCheck = true,
        FlickWallCheck = true,
        EquipDelay = 0.12,
        FlickKey = "F",
        FlickEnabled = true,
        FlickMode = "Humanized",
        FlickAutoEquip = true,
        FlickSpeed = 1,
        FlickMoveMin = 0.10,
        FlickMoveMax = 0.18,
        FlickCurve = 3,
        FlickOvershoot = 0.0,
        FlickLockTime = 0.18,
        FlickReturn = true,
        FlickReturnTime = 0.16,
        FlickHumanize = true,
        FlickJitter = 0.6,
        FlickJitterFreq = 47,
        FlickFirePoint = "Auto",
        FlickCrosshairRange = 150,
        FlickFireDelay = 0.0,
        FlickCooldown = 0.28,
        FlickReturnEase = "Smooth",
        ShotDelay = 0.45,
        Range = 3000,
        Priority = "Crosshair",
    },
    Fling = {
        Mode = "Void",
        TargetMode = "Selected",
        TargetName = "",
        FlingKey = "X",
        AutoFling = false,
        AutoRange = 400,
        ReturnToStart = true,
        PushSpeed = 30000,
        HoldOffset = 1.0,
        BurstDuration = 0.55,
        SpinRate = 240,
        MaxBursts = 0,
        CancelOnMove = true,
        RecoveryDuration = 0.18,
        TeleportKey = "T",
        LoopTeleportKey = "H",
        TeleportLoop = false,
        TeleportDelay = 0.06,
    },
    AntiFling = {
        Enabled = true,
        SpeedMultiplier = 1.0,
        SpinLimit = 60,
        ThreatDuration = 3,
        TouchRadius = 15,
        LooseRadius = 7,
        GracePeriod = 0.5,
    },
    Trade = {
        Enabled = true,
        Badges = true,
        Panel = true,
        AutoFetch = true,
    },
    Misc = {
        FpsCapEnabled = false,
        FpsCap = 240,
        AntiLag = false,
        StreamProof = false,
    },
    AutoFarm = {
        Speed = 22,
        GrabGun = true,
        RestTime = 1.5,
        MaxDistance = 2000,
        Enabled = false,
    },
    Murder = {
        KillAura = false,
        AutoEquip = true,
        AutoSwing = true,
        Range = 1000,
        Interval = 0.15,
        TargetMode = "All",
        KillAllKey = "K",
    },
}

V.Config = V.DeepCopy(V.Defaults)
V.ConfigVersion = 7

V.ConfigFolder = "mm2_fucker"
V.ConfigPath = V.ConfigFolder .. "/config.json"
V.ProfilesFolder = V.ConfigFolder .. "/profiles"
V.ActiveProfile = "Default"
V.ProfileList = {}
V.ValuesCachePath = V.ConfigFolder .. "/values_cache.json"

local function sanitizeProfile(name)
    local clean = tostring(name or ""):gsub("[^%w_%- ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if clean == "" then
        clean = "Default"
    end
    return clean:sub(1, 32)
end

local function profilePath(name)
    return V.ProfilesFolder .. "/" .. sanitizeProfile(name):lower():gsub("%s+", "_") .. ".json"
end

local function ensureFolder(path)
    if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(path) then
        pcall(makefolder, path)
    end
end

local function readJson(path)
    local out = nil
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(path) then
            local text = readfile(path)
            if type(text) == "string" and #text > 0 and #text < 300000 then
                local decoded = V.Services.HttpService:JSONDecode(text)
                if type(decoded) == "table" then
                    out = decoded
                end
            end
        end
    end)
    return out
end

local function writeJson(path, data)
    local ok = pcall(function()
        if type(writefile) ~= "function" then
            error("writefile unavailable")
        end
        ensureFolder(V.ConfigFolder)
        ensureFolder(V.ProfilesFolder)
        local encoded = V.Services.HttpService:JSONEncode(data)
        writefile(path, encoded)
    end)
    return ok
end

local function normalize(data, legacy)
    local sourceVersion = type(data) == "table" and tonumber(data.ConfigVersion) or nil
    local cfg = V.MergeDefaults(data, V.Defaults)
    if legacy then
        cfg.Sheriff.SilentAimEnabled = true
    end
    -- v6: contact-slam fling needs a real spike speed. Older configs stored 300..6000;
    -- lift those into the working range once so the saved setup flings like the default.
    if not sourceVersion or sourceVersion < 6 then
        local speed = tonumber(cfg.Fling.PushSpeed) or 0
        if speed < 10000 then
            cfg.Fling.PushSpeed = 30000
        end
        local hold = tonumber(cfg.Fling.HoldOffset) or 1.0
        if hold > 3 then
            cfg.Fling.HoldOffset = 1.0
        end
    end
    -- v7: the zero-collision anti-fling guard is always armed on upgrade.
    if not sourceVersion or sourceVersion < 7 then
        cfg.AntiFling.Enabled = true
    end
    cfg.AutoFarm.Speed = math.clamp(tonumber(cfg.AutoFarm.Speed) or 22, 16, 22)
    cfg.AutoFarm.RestTime = math.clamp(tonumber(cfg.AutoFarm.RestTime) or 1.5, 0.3, 8)
    cfg.AutoFarm.MaxDistance = math.clamp(tonumber(cfg.AutoFarm.MaxDistance) or 2000, 100, 4000)
    cfg.AutoFarm.Enabled = false
    cfg.Murder.Range = math.clamp(tonumber(cfg.Murder.Range) or 1000, 10, 1000)
    cfg.Murder.Interval = math.clamp(tonumber(cfg.Murder.Interval) or 0.15, 0.05, 1.0)
    cfg.ConfigVersion = V.ConfigVersion
    return cfg
end

function V.LoadConfig()
    local loaded = readJson(V.ConfigPath) or readJson(profilePath(V.ActiveProfile))
    if loaded then
        V.Config = normalize(loaded, loaded.ConfigVersion == nil)
        if type(loaded.ActiveProfile) == "string" and loaded.ActiveProfile ~= "" then
            V.ActiveProfile = sanitizeProfile(loaded.ActiveProfile)
        end
        V.ConfigLoadedFromFile = true
    else
        V.Config = normalize({}, false)
        V.ConfigLoadedFromFile = false
    end
end

function V.WriteConfigNow()
    local payload = V.DeepCopy(V.Config)
    payload.ActiveProfile = V.ActiveProfile
    local ok = writeJson(V.ConfigPath, payload)
    if ok then
        writeJson(profilePath(V.ActiveProfile), V.Config)
    end
    V.ConfigWritable = ok
    return ok
end

V.SaveToken = 0
function V.SaveConfig()
    if not V.Alive then
        return
    end
    V.SaveToken = V.SaveToken + 1
    local token = V.SaveToken
    task.delay(0.3, function()
        if not V.Alive or token ~= V.SaveToken then
            return
        end
        V.WriteConfigNow()
    end)
end

function V.ResetConfig()
    local keepTheme = V.Config and V.Config.General and V.Config.General.Theme or V.Defaults.General.Theme
    local keepKey = V.Config and V.Config.General and V.Config.General.GuiKey or V.Defaults.General.GuiKey
    V.Config = V.DeepCopy(V.Defaults)
    V.Config.General.Theme = keepTheme
    V.Config.General.GuiKey = keepKey
    V.SaveToken = V.SaveToken + 1
    V.WriteConfigNow()
end

function V.RefreshProfileList()
    local names, seen = {}, {}
    local function add(name)
        local clean = sanitizeProfile(name)
        local key = clean:lower()
        if not seen[key] then
            seen[key] = true
            names[#names + 1] = clean
        end
    end
    add("Default")
    add(V.ActiveProfile)
    if type(listfiles) == "function" and type(isfolder) == "function" then
        pcall(function()
            ensureFolder(V.ConfigFolder)
            ensureFolder(V.ProfilesFolder)
            if isfolder(V.ProfilesFolder) then
                for _, file in ipairs(listfiles(V.ProfilesFolder)) do
                    local base = tostring(file):match("([^/\\]+)%.json$")
                    if base then
                        add(base:gsub("_", " "))
                    end
                end
            end
        end)
    end
    table.sort(names, function(a, b)
        if a == "Default" then return b ~= "Default" end
        if b == "Default" then return false end
        return a:lower() < b:lower()
    end)
    V.ProfileList = names
    return names
end

function V.SaveProfile(name)
    local clean = sanitizeProfile(name)
    local data = V.DeepCopy(V.Config)
    data.ConfigVersion = V.ConfigVersion
    local ok = writeJson(profilePath(clean), data)
    if ok then
        V.ActiveProfile = clean
        V.SaveToken = V.SaveToken + 1
        V.WriteConfigNow()
    end
    V.RefreshProfileList()
    return ok, clean
end

function V.LoadProfile(name)
    local clean = sanitizeProfile(name)
    local data = readJson(profilePath(clean))
    if not data and clean == "Default" then
        data = readJson(V.ConfigPath)
    end
    if not data and clean == "Default" then
        data = {}
    end
    if not data then
        return false, clean
    end
    V.Config = normalize(data, data.ConfigVersion == nil)
    V.ActiveProfile = clean
    V.SaveToken = V.SaveToken + 1
    V.WriteConfigNow()
    return true, clean
end

function V.DeleteProfile(name)
    local clean = sanitizeProfile(name)
    if clean == "Default" then
        return false
    end
    local path = profilePath(clean)
    local ok = pcall(function()
        if type(isfile) == "function" and type(delfile) == "function" and isfile(path) then
            delfile(path)
        end
    end)
    if clean == V.ActiveProfile then
        V.ActiveProfile = "Default"
        V.SaveToken = V.SaveToken + 1
        V.WriteConfigNow()
    end
    V.RefreshProfileList()
    return ok
end

-- Held-key tracking shared by hold keybinds and hotkey listeners.
V.HeldKeys = {}
function V.IsKeyDown(name)
    if type(name) ~= "string" or name == "" or name == "None" then
        return false
    end
    if V.HeldKeys[name] then
        return true
    end
    local ok, down = pcall(function()
        local keyEnum = Enum.KeyCode[name]
        return keyEnum ~= nil and V.Services.UserInputService:IsKeyDown(keyEnum)
    end)
    return ok and down == true
end

local genv = (type(getgenv) == "function" and getgenv()) or _G
if genv then
    for _, key in ipairs({ "__MM2Fucker", "__VertexMM2" }) do
        local previous = genv[key]
        if type(previous) == "table" and type(previous.Unload) == "function" and previous ~= V then
            pcall(previous.Unload, previous)
        end
    end
    genv.__MM2Fucker = V
end
