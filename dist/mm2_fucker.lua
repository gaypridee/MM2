--[[ MM2 Fucker By psych0pat3 - standalone MM2 cheat suite - loadstring ready ]]
-- ==== 00_core.lua ====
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
-- ==== 05_assets.lua ====
-- Generated by tools/embed_assets.js. Do not edit by hand.
-- Fallback copies of assets/ so icons and the MM2 logo render in any executor workspace.
V.AssetData = {
    ["icons/autofarm.png"] = { Bytes = 3130, B64 = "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" },
    ["icons/esp.png"] = { Bytes = 1375, B64 = "iVBORw0KGgoAAAANSUhEUgAAAGQAAABkCAYAAABw4pVUAAAACXBIWXMAAAsTAAALEwEAmpwYAAAFEUlEQVR4nO3cW4xeUxTA8UNrqoJGtUoi2jSheKCI6xtGXYpep4NImgnpwxC3mlAtwUPbUfHEi4QHkcYlIVSaaRt9Ih6IukSMdjptQoVKBWNo0f5lZVZjMr7L2fvsfS7zrV8yyeSbmW+tvc/59t5nXyZJjDHGGGOMMcYYY4wxxhhjjDHGGGOMMcYYkx/gGGBGDnFmSKzYcSoJmAjMA14AXgSm5RBzmsZ6HrgOmJC0OuAcYB2wjxHr87xrgWOBXo0tOawFzk5asEmaD2wHjvCf1QXmtGZUHpLT+8BN47pJA44DuoCv+L+1JchvXY28vgSWS5OajLNPRAewk9o2l6H9ZqT5erdOjnuAFWXIMxOgHfiM+r4FTk5KApgCfNcg3x3ANUnVAGcCr9DcgqRkgJtT5L0JmJVUZPi6CvgjTaGSkgLeS5H/MNBT2v4FmAt8SnqXZYjVBnQCG4F+4Hf96tfXlsnvZHj/yx3K8TFwQVIW2hk+AvzlUIhtGeItAXaniDEALM4QR4blaR0CHi58mAycBvTh7naPWBOAZz1ibZCbxiPenR6xZMQ4PSkCcPWoJ2wXB31GVvhdjKN6PeKdBPzpEetH4PokL3qnPg0c9qyczZ7NVFYLPeL6fPrFP8BT0Z9bgBMbPDyl9aRHBz5AdoOuHb3eeFnIBZ3iXNEpk5ulUwlZ3eoYt5NwOhxjLwwQ8wtgpnOFN0nsSm0bQzjXMfZGwnnVMfb5geL+AFzhXPF1klrm2bnVc7pj/G8Cxu53jH1GwNhSh0ucL0CNod/fhDXJMYehgLGHHGMfT1jS2d/lfCE0me4MI6lG2gq8IL86xp5EeLLe8qDrxZD5qFhOrVCTNZ14Hk2bxP3ENacFO/V67muWQNeYZdUYbvEYVISytIBhbyNS1131gi/STie2VQU9GO6SZWTH2KuJT+p8Ua3ge8lHn0ulCJm1DRDXeTFMZqXJx2CRF0TWLSZ7VM6GnCcXT0i50BbtgiyONMytpdNz3eUZj1i9ntPvd5CPw3XXbYB7y9psjelopT9oZleWNXtgaw71IJ16d7NEVuaUyIUZ93h1yDAW+FofHof0e3ltqWsHPub9L85htCkeSJuQLEfG9lZSUmRfYkjjIdekenK4S+YlJcPIFtKYpE5X+ibXFWFycbSBEm6UG4xYXtkIsjxrkrJV/7eISb6elARhp2lqDffnh0r0UmB/xGTXBEk0A1lajli+A8BVoROeE2gKo57uoAm7le2eiOXaGe3MCTAV2BIx+fVREm9cJtnkF4tscjgldgGObliLNQJ7LY+OXjvwNyOV4YjOEOR3fEGfmH+OVKCBmJvNgBsjjqYOuO6sCVmwmcBHxPO2bOIOmO9FwDsR8/0QOCtUvlmmMZ5w3Gzt+vHvA27znCWerBOFWyI2s4f0nOLEsh1H+Jy4hrViZc1/AXCeDjTa9GuqviY/e0wnCOVvYtqRZV4uKq2Ux3NcRyjSsK4oek9ilvFIW1VtqsSRtjoTdSH2A5eF7NO9IakyXelrdCy6CvaMi2PRNUZjKwJvfItNzizeXYl+IuMnpl3b4TxW5Xx8oJ/q8fOJSENOrwLPAd9TvH2aS3lO1BZF58fagZeBn3K8CBLrJeBan50pLQOYrf3NG8AvgReJtukM7yV2Efz7nNn6Ly969I6WM+Sf6Hn1/Xqy96B+v1t/tl1/t0f/HZS8h10AY4wxxhhjjDHGGGOMMcYYY4wxxhhjjElay799MusZwhUDmAAAAABJRU5ErkJggg==" },
    ["icons/fling.png"] = { Bytes = 2831, B64 = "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" },
    ["icons/innocent.png"] = { Bytes = 1275, B64 = "iVBORw0KGgoAAAANSUhEUgAAAGQAAABkCAYAAABw4pVUAAAACXBIWXMAAAsTAAALEwEAmpwYAAAErUlEQVR4nO2dW6hWRRSAp4ukZpYaeaFetAwxMPKhhxIkIkUwK3zRwgolMIygBCt8iEqPYEEWWWIJagbmo/pkFwiMBKEwLxjmg7e0kydv1cnL+WI48/Ajnd/zz579r5k184Fw4KCutT/23rPnspYxCQLcBywFvgZOAN3uj/35K/e7idJxqgYYCiwGfqH/HARetX9XOn41AGOAd4Gz+HMGWAmMls4nWYARwArgb8JhH2trgFHS+SUDMAx4BzhPfZwD3rb/l3S+0QIMAZYAXTWK+D8x9i68TTr/aABuBl4GTiLHaeDNrF/+wO1ueHqKeDjlYhphcgEYC6wCLhAv3cAGYILRCjDZJXmZdLgCbAUeNRqwL0vgRWA36bMbWJjcAAC4EZgGfB74GyIWbE4bgcdsriZGgOuBh927QXK0JDE6s4/hmcCAGL6k57o7obPtlyI+Ot2dM6ctozRgMPCIG69/n9jLud3Ya7PTXSt7zQaHugNmAB3uH7/Y9rT08K+7hh3umrZ+B0lnoJ0iRIGQS9JBK+aijxCN3xCxcMFHSJUVukJzunyElG+L+jjpI8Tu4CjUwxEfIYdqCqYAB3yEaJihjZWdPkJ2SEetmK0+QjZLR62Y9T5CPpGOWjHv+whZLh21Ypb6CFkkHbVi5vkImSUdtWKm+gh5QDpqxYzzEXKHdNRK6QFu8hFyHfCPdPQKOd6yjAYpP0tHr5AdVYRskY5eIR9UEfKWdPQKWVhFiN1jVJAe8jYImRQ4mNzpAYZXETKgrK0H5aC3jAYpP4SNKWs2hhDyoXQWingphJB50lko4sEQQu6VzkIJ54KdJwGOSWejgG1BZDghm6SzUcArIYUskM5GAfeHPspc8Oe4nT0PJsRJOVAhoNz5OKgMJ8TWBCn4Mb0OIQ95BpM7571WCPsh5IbI6pKkwhfBZTRIKZvnWmdGnUKmeASUM7/XWlDAbXw4LJ1lFsu1LUhZJp1lQkxuh5B73MpXoTm7apfRIMUWKy4059l2Cpl9jWBypytIfZMW19rLodC+WdY2GQ1S3mgSUM50ixRqBm51JbwLdU8ktiDlvauCyZ1LwN2SQu50t2ihl3ViMhqklG1CvdgCb2NjEDIa+MsFlTMfmVhwvTly3+IzykTWYiLn6kGvm9jI+Bj1YWCgibSi9V7y4wkTK/YwSmYzwZtN7ACryYM/gJEmkY45v6KfuSYVXHltzY+u7SY1gE/RyVngLpNoMxeNxxieManiHl2auiisManjehNq4CdgkEkdt5cr9RIdf0YxkxsK4BZgP2nSAzxltOF6oMfcu7AvlhutAE8m9pLfFPzkU2wAL5AG39ZyriNGXLOsmNmbXANJxWdNjtjNGyY33Ims2IbDx4DxJleclPXEwW+qu0O3KOUzYRlHRTe4RdpLd7XgO6PI6GOKpaPNMvZk+QJvBeB516q0br7JbmhbsUhBZ40ytkS5dSdm6C2cti+wiCu2d4f66ZC6AAYBawMuvc6SzkkFwPyK5Wrt4lIZSYUEGAd857GWsSqbSUKhj8jX+tlGw06DTJOOOae7ZXsTGV9WKuld8AN4/KqR2I+2QI50XFlD72PsaeA5+7N0PFX5Dy2Qukw2axrTAAAAAElFTkSuQmCC" },
    ["icons/misc.png"] = { Bytes = 514, B64 = "iVBORw0KGgoAAAANSUhEUgAAAGQAAABkCAYAAABw4pVUAAAACXBIWXMAAAsTAAALEwEAmpwYAAABtElEQVR4nO3cTU7CUBRA4U50wi4YCgsR9oYRjKsRVyFuAF0BOsQc80JHTYxQ0r7b1/MlJMZgc9Mby08OVJUkSZIkSZIkSdkAc+AR2AHf9W1X/26ee77RAG6BZ+CHvx2Bp3Tf3POOYRmvnG/rUjrE6T/jUpvcc5f8mHFssZD0N7Pc8xcHWNPeQzVUwBL4IL9pY673K4711jjWlPzSOV6cs5AIy0gmjbkOtHdoHGtCDHsXUg1vIYt0x9yTUv4lK53j+2qoOL0Cb2uVe/7icN3T3rvc8xeJ09shl1rnnrv0t062FyzjBbjJPfcYlrL55/J1rF9Iuoy+ALP0Cjw9gwK+6lv6eeVjhiRJkiRJkqQwbImDsCUOxJY4GFviQGyJgyFKSxyo7S09zBtc2zuGdHVQbW/fwi4kSttb+iVr2G1v32yJg8GWOB5b4mBsiQOyJQ7KlliSJEmSJEnqmU1sEDaxgdjEBmMTG4hNbDBhmthS1G3v5wUnsfQvq+xKKkSXXaSkY/g616500va6kPY6aXu9ZLWzP+vjCNeyiQ3GJjYgm9hgbGIDsokNyiZWkiRJkiRJklSNzi8GJiA/o3I5rgAAAABJRU5ErkJggg==" },
    ["icons/murder.png"] = { Bytes = 1596, B64 = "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" },
    ["icons/settings.png"] = { Bytes = 1617, B64 = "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" },
    ["icons/sheriff.png"] = { Bytes = 2540, B64 = "iVBORw0KGgoAAAANSUhEUgAAAGQAAABkCAYAAABw4pVUAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAmBSURBVHhe7Z1rjF1VGYYLVZGLCIaLAVEMKAIBCjVc6h8xRKEk5SKNNgoKxB8QJNEQDJeUADEaL8FEaKEKba2plZBClIi3SIzpH1EhEBMEQS4VEEuprdO5nHMGnu/sd5ppOzPrW/ucffba0/Ukb/b0nO9b+13f6pyz99pr75nTRMbHx+9BbwT0BHqPUjJVQZE/hNpvOSDuMqVlqoIiX6B6ByF2udIyVUGdv1yUOwwDslppmaqgzjEDslJpmaqgznlAUoI65wFJCeqcByQlqHMekJSgznlAUoI65wFJCeqcByQlqHMekJSgyJep3kGIvU9pmaqgyJeq3kHyb0gFUNeD0Ccp7s3oQfR8t9oOiLVp+N+iH6BLeOmDajYTA4U7mAIuQes7nc5r3er2AdobQhvQdehY7S4zHdRsHoVahv5dlLA62Mcwehgt0u4zE1CU09Fa5Lrw1G/Y7wY2i2Vnz4VCHI7uRuNFaeoFG39EC2Rvz4KOX4leUS2SAU/GXfz4Xlmd3VhH6fBPu71PGDz+HZ0h27MTOvhx66j6nDx4HUFXyf7sgo4tRNvU10aB72+pG7MDOnQpquUIql/g/8ds9lKXmosNRtGl5kNffqJuNRM6YB9THfWnJ2jnWbSMH1cVr4Qh3g5jb0N/1ks9Q1t3qHvNAuOnof+rH6Ug3z7m7md7PtpH7Z5fvBuG2GVdMzA6OnoaL32b114t3i0PbVyvZpvBpk2bDsT0M/JfFvtNmKcmd0C7pxZvhyH2G0rbAa8dim5EbyisFOR/Sk2mD2Z/Jt/RkPsYOltN7QYhczudzmNF9PTQxtjw8PAxStuN7du32xrh1QqPhtyN6DA1ly6YvFyeoyH3h6j70TQTxJzFoLSUNiXE3KDwGSHOjgD/p7QoyFuvZtIEj4dg8vXCrh9yjCvVjAviz2NQXlATO+B1m2K/SWEuiD8J/VNNREHeBWomPSiQHatHQYfsbLhUp0i36yZXIJugvA9djz6it6Mg7wPoicKVH3KeR/urmXTAlPvLdgIGkLR0rkfgxWafn5Y9N+RE/UYOBHzdX9jzQ0euUHoy4OlY9B9ZdEH86+hANVE/mDkRRZ0AEn+n0pMDb+fKphtyrlN6/WBmhXy5IP5xNu9SepLg8TuFWx/Ev8jm3UqvD0zY9Y1NXVdOiE/+qhwe90VRR17EL1R6fbTb7S/IjwtMN+Y2M/q2WLZd0Le1Sq0PTDwsP0GIbaHjlZo8WN4Lv/bx6mULOkTpg4edH4ThzV0rDohdp9TGgOcvyr6LVqtV32E8Zs+WDy/nKLUx0Mf9OV9yL9Yj/ntKHTzs/Fb5CELsc2zeqdRGgfflRS/CEGvXXuq5ssjOf1HYCEPsd5XWV0ZGRj5G23YhbBG7mY/21lt9g7Y/0e2EA2JtorK3Q3oasano89CXkM3W2j0YQRFrx94uiL0XLUInabc9QTtnod+gnWZ9+feTqC8zALRjdTkXfR3NOLs8GWJtYbjdNjFl3SaLOKv3hWyLuvCDPcilpyt7sbC/R1HpNU/k2pR5aPr9HoVHQ7rNWttk5aDr8oh1rq71tMMckUx7IWo6yDsDuaZpiNvtimEI0mwwnixaGCzst2Ud7OlSZi+w75dQ1COUiH9U6UGItWsjRyjVBfGlryL2CvveXOuAGOzf/QglYo9DsZOYVys9CLH2nTGm1IHDvpMYkLtVjyDEXqQ0N+S4v0sIv7DIqodUBsR9HyCxn1OaG3LcN34S+3ml1QL7T2JA3F+8xJ6pNDfkLFV6EGKjr3r2E/Zf74Cw7xmX6uwK8fsgO+N3MzY2Nl/pQQh3LTGqiokBGdK/Bw77di3VmUy73f6K0oNQ3OhlOngKLjGqCva91QwM/H4N+0+ASi8MIHelmpoW6xcqtZCNvCmXGFUN+33Ndv4+ZEtplqPVaKVH5NtST5v/d0GOnZ2vQKWX6kyGNm5BW9X8TvD6A+hwhZaCZiaWGNldwetifmuI/yWyM/0pazdZhK9ia9NKvdeFBv5QWAjDR03fFyjT7NF4uAbZ9I8VYCnfGX2/DY12j0fe2YERNgcrdbCwc7s9wAWxG5TWOPB+o7oRhNhn2bxDqYOFnbvPC4ht1OXbyeDbvaKR2Ppu6mHnRyH7FXVB7O1KbQz2ESj7Lujj5UqtBwz8VV6C8MX4CvGNeh47nn8u+0HoW2dkZOQ4pdYDJtyfrwbx6azwC4BduxrpPrpi8Or/nsTwMcg9Q0rsf1H6N7oAPt1LnAzi3TPLlYIR9+GvQXzyT3prtVoXy64L+mQzHu9Xer1g5rOFLT+Wo/TkGBoaOgJ/UTeH8nGVzn8y/OxNB2JW+NmAvIk+qiaSAl+/l00XxNsh/QlKTwMMLZE/N+Q8jXqa4ug3+PmR7Lkhp/41vbuCr7noL12HEdAZu+v2UDUTDbl22bW7Lgv1tMSI/O/Llhty7Ja8eg91pwNjC+QzCvJsLdWH1YwL0qZcqsO/o5cYkWaLqqPucZmAvLRPdjF4r7xGQd7LHNl8Ws3MCOEzLtXhPfcSI2JttuERpUZBnj0hdT81lSYYtGnrqKt6E5A3ztHK7Wz2VXNTwvvBpTrEBJcYEbaYmI1FRjzkNuNpDhg9E5W+6kbuU+giNbcTvO5eqkPclEuMeP0UtF5hpSDffa0+CTB8rbyXhjbsGbu2EuQANWsnbAuLd8Pw23aX0rrQ1gK0BvV0iZb8X6vJZoHxO9SHnqCdFyjunfx4Dj9/rXg1DLH2zJX5bG9AfVm8QDuPb9mypZ4LUP2AQq5RX/oCBYmZNxvVj32B9uypDUeqa82EfthZ/LqiS82FPjyHkpxZKAWdsWfhNhK8/w0dpa7MHujUUvWxMeD5V2ya+50Rgg7a4/pKH/sPEnzeItuzGzpqZ8cPqd/Jgbd/oM/I7p4DnV7CUVips/oqwI/9CYtvoj3377BTB3v4gD3KtW9/uCUW9t1Ga0dHR0+Wrcy2bdsOa7fbN1GYf6lOlcO+tiKbMT5VNjK7Qp0OoEB2PdseiOZeO+yFtu0xdn9CX+Wf+W9SxUDRjkSXIHtaqZ0LTLm4eibIse+FZ9Aau5WB7YlqPtMrFNOeieg+lyHWlvEcjRr5SI9GQJHd9wESu0JpmaqgzvZIChcMSP7DklVDnfOApAR1zgOSEtQ5D0hKUOc8IClBnfOApAR1zgOSEtQ5D0hKUOc8IClBkWP+gs8qpWWqggGJmTpJ/k6txkOd5xXlDsOARD9zMRMJdZ5LoX+HNs+kTqezMebRT2kwZ87bl6GLpcfIcI0AAAAASUVORK5CYII=" },
    ["icons/trade.png"] = { Bytes = 1586, B64 = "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" },
    ["images/mm2_logo.png"] = { Bytes = 32503, B64 = "iVBORw0KGgoAAAANSUhEUgAAAQAAAAEACAYAAABccqhmAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAH6MSURBVHhe7V0FdB3X2ZQek2QG2ZIsMzMzsyyLLGPM7DA52DSctGFwoEGHOQ400LRN27RNm6ZN05TpL6SQtmkTs+Nk/pl73z4/yWtHtmVbsPecObtveffdme/7LmZ4qV6kGJFL9CJGErOJZcTpxKXEjcRdxEPEE8QzxHPE80lo/VniKeJR4n5iE/El4nxiPTGfmEwMJDoTzQgf4SUveekYpCjRkRhDLCEuITYT3yR+RrxP7CBwlLGX+JD4HfEWsYW4hTiVKCL6ES0JL3nJS4eZsom+xFzickIke5f4D+FGytqE3cQfiTcIeR0nExOIdoSXvOQll9SWmEScS8g9/yWxi3AjWF3FP4jvEwotFhO9iQjhJS81uNSEGEsovn6Z+CvhRpr6jJ3ETwl5CScQXQkveaneJsXvsnwPEL8h3EjRkPER8R3iYmI0kSC85KU6nWTVTiS+SvybcMv4Htzxc+JmYhrRiPCSl+pEKiDWEi8RsmpumdvDoeFXxA3EOCJMeMlLtSplEcWE6tn/SbhlYg81gx8TKjvpTnjJS8c1dSO+SPyCcMusHo4ePiaeJsoJr7zAS8csBYjpxCNEHXPxM6sJt3NrNVReoCpUhV9e8tJRSY2JlcT3CLdMWAcgcvuqgTopAoLCL7VKHEB4yUs1ktSs9UxCjXPcMp2H2gc1iZaHprYWXvLSYaXWhAqb1KzVLZN5qP1QvwU1o1YnJi95qVqpOaF48k+EW6byUPfwGSEhUDWil7zkmuKEGu2ol5tbJqp3yMw8vFjfOe9wzz+O+IR4mPDKCLxUKanXneqX3TJNrYeI6PP5DLTu4EDHOfu0XvWYAyH9uulwO7YOYBtxE+H1UGzgaSihwTDcMkmdQToh0wnutt/BwfY5SL9Gurik/04/pg7i78TZhBpyeakBpVbEtcR2wi1j1Ck4xEwnqBtqkrA1ea1aAHl/GszESw0gaTSd3xNuGaHOoSrptR4KhRAIBPaD3+9H06ZN0K5dPvLycg3y8/NS6/t+5yE3N5fQOo/Nz+f2dmjfvj0SiSzex96vnomAcB/RgfBSPUxqtvsk4fbH12k4RBTx27Ztg8GDB2HggP4Y0L8/+vfvh379+hr06d0LAwf2x7ChgzFs2BCzHJ5cDh06CEOHDDLbhw4dgiGDB2PIIG4bzP3DhmL48GEYMWI4+vbtiw4UgnA4VB8FQNDAJRoD0U94qR4k/ZEnEf8i3P7weoFwOIyePXtg5IhhGDVyOJdDzXLE8KEGIroIPogC0L9fH4MB/ftaJH872wZqW1+u9+ltkdrf25w/ZPBANG3S2PU56hE0WGpPwkt1OKk/fp0v5KsOEomEsfaDBg0wRB86ZIAh6mD+FmkHDuhnyN2vb2+Dvn16uUL7+pP0/ektCH1790SfPj3Nvt69ephrdurYAX4fQw+X56hn0BiMqhrmq3qprqUVxAeE2x9b7xCJRI0HMDhFelryAdbCy3o7pO9DQovIDnr17F4Z3NaHS6F3cltPonu3LslzuiM7W+UAGfBluj9LPYSGS29PeKkOJLXku4dw+yPrHZw4PCsrC71lsUl0a+mt1XYILyKLxEKP7l3Rs0e3FAzJk+va10PHde2Cbl07V4K8gRYtmpv7+f2qBnR/pnqKPxNzCC/V4qQx8zVGvtsfWK8RiUTQVSTta934Pr2T1jtJahG4S+eO6Nqlk1l3hEBwhME5RujcqQM6tG+Hjh0KzLr2tcvPQzAQSBKfwlM/CwEPBjUpvobQRCxeqmXpFEItvNz+uAYBWefetNKy/D17iNyW1CK9Q+rOHdszhm9v1rtwe6V9hAjfnsQX+dsX5KOgXZ45XsdFwiFzH3kd9bQGoLr4BuGNYlxLkgaMbDAu/8HQqlVLIwCy/D26y22vTPAOSXIbgnO9o8SA20VwrTvkb5efWwnaLnFxCv1Efp+vQQuAoJmYNAycl45j6kG8Sbj9QQ0GjjVu3rwZeiRd/u7dKpNfJHfIny4CDpxt7Wjx80n6vNw2yM9ra7wALdMJ7/P5ec86PXBITWEPoZ6jXjoOaSYhFXb7Yxok1NpP5O1pBECxvHXrjYVPI7lQQGKnr4v4KfKT8CK9IA+gTU7rSi5/ZqafS6H6nYnqOdSC0OtPcAzTBkIzy7j9GQ0ODjnVQaegfb6N+zvbWF/EFxTTi+gO2UX0dIj0Qi4tf9u2OchNQh5ALBpN3cfeSz0PJQAN3gNIx+uENybhUU5qkHEl4fYHNFg4AqC2/rLocvs7dWxXqVDvQMRPJ78g8rdp0xo5Oa2S660QDAb3u6cHV/yaGEx46SgkVb1o3nq3D9+gke6eN2mcnSR+PrEvrv88AXCW8gBEfkHrTZo0qnQvD58LNT6bQXipBlMz4kXC7YM3eKQLQDQSNu5+h/Z5hI3zRXw38jvbqgqALH/r1i2NJ9CyZXPjWaTfz8PnQoOSLiK8VAMpj/gu4fahPRD7YvMMxGNRE7eL/I777yYA+u3mFUgARHxBQiBEKCpV7+nhc6EBSU8mvHQEqRPxE8LtA3sgHPKnC4BtwZcUgCTJq0Lklzg45QOOGDgegBWA1sYrUCvDqvf1UG141YSHmdR/35tyqxpIF4BYUgBsCGDJ7Vh8h/jp5E9HAaFj9wlAjhEETwCOGJo+zkuHkER+zQjr9jE9VIEVAFsnH4tGkh5AUgBIeuPei/xJARDZnQZApoowCW1Xvb+svhMG5OZ6IUAN4RLCS9VIamPtkf8Q4Fh/oUmjrMoeQFIAjPUn7L52po2AA4mAAx1jBEBeQLImwBOAGoMnAp+TFPN7bv8hwhEAv89nGu9YMqsg0IYAjuufTn5VFVaFtpumvxQMpywgl2IQj8f3u6eHw8aFhJdckkr73yHcPpqHgyAzgyEAl+kC0Kkj0UEegCMAtmtvR27v3FGEVx+BjuhKdCH5hc6d2huBkACoL4AEQCFByxYtKnkZHo4YmmvSS2lJ9fx1eNbd4wcRP0By+ikCVgDamh5+suhdOtDFz6PbTxFo374AXTpSBDrRE+gswndBt45d0aNjZ/Tq2Ak9eGwXCkBniQRJ3yGvDQratOL5bZHXqiV8VQTAio4nCkeAVYSXmKLES4TbR/LweSAxMzU6D9f9XM+jAHTu2pnoRGuej460/J2IDu0UFrRD984d0c1Y/07o2rUrunbhbwpC104FFAQKR4cOpjAwLzeH12qN9u0YDrRutU8AkqMAeQJwxFBPwjKiQSe17fea9x4JREi11PPZWYHkuqsbcOfuFIAuBWjfIR9d6QX0bZuP3vQEBuYXYGi7DujNeL8L93fsTnHoQXQroAh0YNjQCbkUitbtc9E6vw1aUQhyGAro2qn7cSnBESo9i4dDxUfEaKLBJq9jTw1AVYCmKpAikJebi55du6Brj86M97me2wqjWrfGjMYtUJrdCLMaZWMqY/qxOTkYTHe/ZzeSvgetfneGC13pAXTsiPyCAuS0y0Nruv9t8/OQ06aNvb7LvT0cMTTWYHeiwSV16XX7IB4OASJlkK64j8tGoTg6t+2A7t16oFe3Tuib3wrTWzbBknAU5wXDeCSehU3RCNYF/aigGExrk4fh7TtiQOcu6MlQoEu3juikbsTt26O9ZgTKaYN8Ckpe21xEgiFzDyF1/4Y1KOjRhAq/WxINJk0jFAO5fQwPhwg/IWI2a9QM3Tp0J6G7Y2y79pjWvDHJ78cNPj/eJvk/SMTxt3gcXw9Fcbk/yH1xFDZrhbF57TCIlr8nQ4DuHYkCikBuHvLpJeS2aUtB6IBmjZsYsdG9PE/gqEATkQSIep/Uys8byaem4EuC602aNkEPWu+x+e1Q2LQpTgqFcF8giF/G4tjB9d202HvpLWwLxvCLWBM8zOXptOwljeMY16YFRpH4A9p3Rtf8fHRi/N82tzVyuMzv2B6NeW3dwxEbTwSOCjTicL1OGsDzLcLt5T0cDuSGB1QOkIG8RgmMYcxf1CwLJ9HyP8eQ4MNIY+yltd/pz8BuCoVEgK4Xt4XxYTiBb8WiuDrkw4poAMUk+bg2uejP2L9LXkvk5bVAy/yWaNM5H9nN7FRgIr/jBXgicFSwkqi36V7C7aU9HC5I6CCJ3ZyWfQzJvCA7hI2hDHwzFMF/w42wxxfC3sxM7An4SH4/dvKcXf5M7ObSIBDA+9EYnqGHcGbQh8WxCGY0a4qhOS3RrVVT5OU0pQeQh8bNrAeQmaEqR1vtuN+zeKgJbCWGEvUuadx+txf2cJhQPXyAaJ3hxwjG80tJ4lsDfrwTjmJbOELy+7CD5N/lD+CTzCA+zQzR+tMb0HaKxie8Bi/EfZn4bzSKH8XjuIdCsYHnzmrUFGOaNkOvFs3QLb8tmiVHBhL5zWCg6nwk7yP5LB5qFL8kWhH1Jo0gNEqK28s2OFSynlVJpN+pbZmp+F7nBAgft2k9SGQR7WnVx5H4axjr38N4/vfxLHwSCGMPr7GL5+6ktd9Fwiv2/zSDQkDs4vouXyY+SYrAXh67hyKwIxDC+/QAXiUuo2ewOBLG1MaNMaJVDvKyGtkaAD2PA55X+V34vIKeW3DeRUg/zkN18ChRL1ILwuvgk4QIkyLNgchhtotAPtMCz4m7A7S8/syAEYEm/N3d78PMYBAbuXwyFMb7iWzsohDIogs7SPydvIbW9/J4xf57eO7BoGM/oqD8Ih7Dw1ye4QtgTqIRhvParbgvzGv4SH6fP/kezjsQaodgPAPjJfC50/bt944eqoNTiTqfNGa628t5SCOGyFSpii1JnBDXZfntsX6SKoBsWv1eoQBKokF8kZb6e5Fs/CvSmIQP0Mpbi67Cvt08/hNC1t8KgDvpq2Knz0+E8d9gAm+EY7g26MfykB+TwyF0CwZMeYO8D/NchvS2cNB6KHrOfb/1TtYjsNs9HBI01V2dHmV4GeH2Yg0XIrID/hbhRRZZdZ8pXLOwHoCsKo9LWtswj2nBeH5gNIaKWBhfJjHfDWdjO4m6h6Ig4sut35nEbuPyWwH4hPvcyH4gfGqux1CBYcVfIjFsIfk3hn0o5n2HhyNoR0sf53HySkR0h+yOV+AImU+iZTwC+9vDIUND4mUTdS51Jv5JuL1Uw4WI74C/93WqcVxni1RJO8mveDvO9Q509ScwLl9JMm4ORvCHUBZ2+aOM6W28r4K9bcT2oNZV0h8g+eUFcP1QBIDHGg+C15LnsMPvx78YEvwkFsVd9ABWRIIYF4+iWyBkCiD1bMbSO+9lYN9J7+E378RtHg4X1xN1KtGoZXyVcHuZhg2HIFwXwVPkN6Xqgn7LG8g0TXxVv9+Iy64k4XS6/GfR6r9AAfhPOEFrH2aMTyvNYyQAuygWO5Lru3mtPSTnHl57N88/FAEQ8ffoGsRWnw8f+xUWqNAwiH+G43gxGsf50TDKYhEM57Iz9ykkMO9Fkcqg9+B3LH/Sk9nvO3g4FDCyM61n60w6kXB7EQ8iAyHyy/VPCYCIQ6I5petyqSPc15xxfV9a+4pQGJcw7n8l6sO2cABUBkP2bQGfsfCfErakX/AZ7KEIiLgSCFl1N7K7gsfqWvIgPmbIsd0nIdF1M/AZib0rFMc79Ahui4VwMgWglF7BQD5TMz5/gPdUOUWI54Z4jgTMeDFa6v09HC40TJ7Gzaj1qQvxb8LtJTyICIQVACfe30d+P/eppD1GtKIoDKa1X0C3/xaKwLu0vP+NkowklFxzEVuuvuL8Twm5+4LI/wkh8ptQgMfpeAnFfmR3wV6S17QXoCWXB6FraalqRAmMyhN2UXj+HY7gu9FGuIbPuDzixxQu5alk8RiNTaCBSkwYI1HT0sOR4kai1qcthNvDexBInv0EgIQRSVRtFuF2yjw6c30srf2SiA/3M9b+YyTB2N62598esOR36u9FTpF1O8mnqj+ReLc8BIUEhCW1hGJ/srsjQOsvAbBehO6hMGIv77PXeBX23p9yfUcwhj/z2baEIjgn5Ed5JICRoSDa8Zwo3yPA42xNgIcagEKBcUStTQsJtwf34ICEMOC6CsdSAsBtqvIT+bvR2k8JR3EmXestXP5DrfpocfeSeCLdrswQttHN3ikS8ng15tlOS781YEkvC61tEgsVDKrln9x5CYU74StD50osdonsEgCumxDDXEviIy9A3ga9At5jD4Xn3/EsvJmVhZsDfmwI+jGd3kA3ClZjnqfaCzOmoMBrezgivE1oFK1al1oSfyDcHrrBwBbsOb/TM7wlQCaJm0kymjH8uN2BWvY1I5n6BAKYGUvgPBL/29EE4/2Esbqq3lNsLnd8b0aYxA7R4ss9t+69U/WnAkBtM8LA4yUCEoBdSQGQZyACC1WJL2i/qU7UNY0A0OvgebYmgQJDIdL15CVYj8Dedxuf5eNgGH+ON8JL9Agu4ntUhGMYxucv8IUZFqi6cN/3sPMYaM5BQevJ78Tr2YJDHWthy0mS+z0IG4lal1RV4fawDQPKuFxaQsuyJzO2ydDap0zN7Zlhuv4hHqNScmv1VY3Wmhl+cCSERdEwrgqF8VYsy9TBV99trw7kPdhyAZHWKRgUsVVrYMRBAsLtn/CY7RKOzKDxHnbxeXdSvLbxuG0SAO6XyAi6hi1spGfg82NbMIr36BHcHY3iJIYvJaE4BnBbDr0GvW+mX0KomoKgEUMjAjzXNCoyZSH6bpb4+pa2GtETgTR8SKiavdakgcQuwu1hGxiUUZVhbaaVNyBRcBrKyPKbjG668Kr6LBMdfQGMi0SwPBLEfdEY/hBphN3+iLHsNSkAIr5Iaq8r70DbVbhnWwxqXfdzvAd7rPZTIHiuU5WovgUqF9BxTmGkxMSIAZcqo9gZDOJfkWy8Ti/m8pAfS0MBTA4H6A1kIk4hifB+KujUd0m3+unfq1LjIsEcl1z38AhRKxL/H6/O32ZSkT9J8GRm1fZK0DZaWT+RoBXs6o9iOi3kaYEgtkSi+DsJIyvKC9Ws9Se5VD4gEouonyWvL8uvWF+QAKiwUAV/IrlE4jOub6V7/68Ql4T6CphuxFw6z7edVlu/HeFQ+wEThvDcjyNh/CoRxtMk/3kBP0qjEfQPR9CG75jgMQp9TFUhv5m8AdsiMllFqu1mXxr0m8dYaL3Bgn9hxhTiuCcNbez2gA0KtkQ/6cqSaDajJpdOJuZS1XxxQoV9/ejyzyYuIfm/HYrhv5EY9gYD1tIKSYLVGJLXFTkt+eUV+OjqW2HQdvUSlIsvAfiM2z4mWb/GUOQOHvsan/VDEtqWLfBcElzlAWonoLEGHG/BhBCqfdB1dS+/H/8Nx/B2LIFNfL9V4SDGxsNoH/ahEY+RCOxrCp0kN69hvpm+pZD8fgY8zhMAg+8T/HzHL9GL82bzEWxpPpHMqLL2il3VFt4pD9AxMWbcHJJnaDSIhZEArg368G4ixng/Qstv++nvkAvNpSuJjwDG9eeziey2HMB6BRotyBEHrasL8bZQEH+ORfCMP4jT6M7Pi8dwaiiEJ0hgbd9Ba65ryDtQ2YC6Ge/N0HgDIV7X7lMtha6pPgVqQKRRiP4ajeM5hjsXhP2YEw9iYCyINryGWhKqfGBf+YkVAXkBKY+AMN+b16v6/Rsw1N/muKV1hNtDNUBIALgkcZVplZkjJEWQhMjMCJqMbdrzZ9L6haNYSgG4g27xH6Jh7CaZDAGZ6eWKO+SsSuAjhbHMXDoFgabQjs+khkU71X+AS+Pi00L/LBbGtYEIljKOn57IxnAKwsRoDCdEEriRocqvacF3MiRQ9eNOEljtBFSWsIvvutUfwnZTe6D2BNzGa0p8jAjw/XeokDAUwb2hKE6kqMygCPSmELbkcXEeEyQChLwC1RyoSbRTHmC+Md+j8rdv0PgNoaH2jnlqSjT4aj8HyqzGQjFzWgFQxrVVfrJYat3XkVavMBbFWXT5n4tl0RrGSAaSx1h7xeBBEkXWVIS1glCTkNtuS/t1LxvDm4I83l9hwFY+19ZQFr5HK31ZwIcFFKrJTVvRVY+ZeD2Hxw/lthMYFlxHT+Dn9Ao+oXiZvggSF4HH7GI4IK/AEQD1VzDhgDwNXuczbt/jj+I/vO73eK1reK1F4RDG0zNoz/UsHm+aEfNYeQLynJxCQXkCbt+/geMM4pgn1UW6PUyDhCyVyZwkgWAtlqr9GPMz4/eMZqI46sPFJNZ3ognG+42MNTRut7HGIv7RFQAb+9vCPomB7is3Xffb6Y/QtW+KLeEEzqKrXhyPY2zzpujbohXiIU0PTkHjOa14jaH0BhZEYribVvzf9Ab28tlNewBCRDeFgTxe7QecMMN2UOI2Ex7Y+/PjmKrO34bjeJL3PZPewPRYAP0ifrTltdQq0nxfCpZEwHaQ8kTABZpcRO1wjlnSzf5CuD1Mg0SqAIsZV5ZLIYCawjajezwwGsCSUAY2cf0dWv2ttHSfkDRqs79XBWhJQjgdeUzTW8KNxEcCY+25FDFNKz+SU0IjEv4h3hj30uVfRQs8vXETDG7WHF1aNUWH3DaI8pkV4mh6MJGyJd9xGD2B9RSG50naj0IUMwrXrkAGtjGUkKjpXXRPuf+qQlT5hv1t7+uUO3zGbXsZLvw7mo1vxbNwXSSMdfSUZoUC6Ob3I5v305gDToMhfeNUWYCHdJxPHLN0LuH2EPUSynBOQdR++5mJ7THJkmn+lpViUIZ2zPTj6PKvDfrxSCCEPzOe3sXlHr8lhmnhR6iQTDGyA1XDOW56dVAdsZBFNlV8hDmeUHPerbTiP4qEcA09k0XREKY2a4ZBrXPQvlUrtGnT3Mw1GKGVzyDBbeMdK2xt+Hxjed4ZIT++xbBBg5KI2B9RBJxxBPZB76l2BgJ/8xuZMg/C9lGQ6NEzkBAlsvFKJIFr/QEsDYcxhCFCjj+EGO9vPSr3AkBPFDL+ShyTgUSbE3I53B6i/oGZVMS3MX2S5PydcvdpyVLiwN8KBUT+royNJ9Pyn8oY/zlayn/R7d/OGNsMxsljqpLTIUT69upAZN6edLEdkotQsrTp7f+d7aqWM/ehN/IfuvEvxaM4m89YlohjYsvWGNg2Fx3btkFO29Zo3bYl2ubmIEwiOu/tvHuI1y+g91JMb+bySAB/isdIbHozvIfKApz30fM5zZCdZ676/vu22RoITWLyu2AUmwNhrA8HMTUaQZ9gGK14fZWl2CbF8ghU7cpn4rvvazCkffqfkoWyDQvnEEc9nU643bz+IZm5rAjYwihn0A5lOFMqrWO4T+uK+5tyvX8wgpmxEC6gG/ttus//CzFO9tnedXL3q2b+I4E8BVPgxqUI51hdG+vbIcGMSFB4RH55HRKiP8RieJLu9kY+T3kiC6NyctA/vx26E3mOALRphdyUAJBgadZXrriEbhjJuppewMv0BrYyLJC1VzWj0xjIFgJKANyfvxKMWKhswo9t/GZ/izXC17i8IhTEYnono6JhFAQCvK+tWlVzaoUkhvj6HwhbYKjmw3xWbdP/p/0NA/9HqHD+qKUs4teE283rH5wMlMxctgkvwaUIrwE75JZKAGSZ2nD7kGT//euCQfwkRqtPF5snm5hY7r7pXsv1moOa8YaNtXea5FoR0D614dd2kcrW/W+jOP0ylo1bGeuvpHUtbdQYk1vnol9BOxR0KED7ggK6/W3RhgKQk7O/AKSLgEKdfL5PEUOcK+hF/IpityfZBkDPoWrBfeMKpD/zgaBvE+L5YWzjOdtJ9o9579/G4niC4nIWn7eQItCX37cFnyPKc1TWompDW9tiLb9TY5D637TecKBJd49aWkq43bTeIlXopIxEV1tt+CUAcoNVPy1Lo2UeM+s4WsE1EY3PH8AfZQ0Zx6rgzXGFPyVMvTuPrynI0mugDl1fpe2mxJ33sy61vAOFA7L8mfhHPILvkaTXk6Tz6FZPYKw/OK8AfXML0L2gA9p2IigCefm5jP/pAbRmCNA2BxESzu3byBNSecAAit0ivvtzPE4TkuwwNRoKO4Jcqj3A/s/tDh8+4/F6HzMgKUXLtIpkuPK/aBZ+EMnGDcEQVkaDGB8LohOFR15ImOdl8F42LLAegSCRNqFZw8LPCDXQq/FEUc14k3C7ab2EMlGImUskryQCJJUylpr1RplJO5MAU2NRnEoLJRL8l1ZLDWpMqzueu5NCsJW/jVusDF0p0x8ZJCim2o3XVSGcuuVuYxyteFrbjTvuD+I/FKRnKU5nUcAqKASj6fL3LOiILpoMlMvO7Wj927VDGwpATn5btE0JQOuUB7AfeD9161Uvv0nxKL4c9uP/olE+i6oz9Wxy/W3Bn9uzu0Hn2XMdT8Z2Nd7GEGqPP45/hLPxNAVgY8SHuRE/RjDMyuFz+CXK/MbG8ieRCtMaHiqIGk/qeKAOCG43rJcQ6VXwJy9AhHdEQOuKPZuQTD3DPsynW30+M+LXIjFawLgdJIOwre00ik+EmdiPrTxeVs0t4x8+0gUgQKKo8Q238bfIs4fx/l8YSz9IkVofDmB6swSGtG2JniR7x/Yd0b4jUZCHzrT6XfPykFuQj9YUgDaM/yUAWh5YAAgKQIJEH8A4fUPIh2/SRdc9TVmAT+UBVgjdn70KeJzxkLg0fRN0Lrerz8F2U8ColoQMC3iv9+jB3BGSx+XHzEgAnRmaNeY5+l+M1ee6xMlUzTrP23DwGsHsWrPpccLtZvUatuDPegCOACjet/331c3Vj7v8EfyIGfJ/tLKmlRv376DVsiPx2DhYMboKt0QI18x/BNA1d3K5U/ciUdTTTx15dvLZ3iIhv0yirKAwTW7SDAPb5KAbya5Y38T7HfOQV9AGHfNy0JHEz8tT/J9j4v9WRgDkAYRcv40gkoV4306832ze73aS8z900/eoYFIFntxuhKjKMx8QfBe9jy23sHCaLeu76loSvB0Muf4Sj1NwYrgpEEZ5NIQOFFg1t7akJ/hsbs/cAMDPlDGMqLHUldCspW43q79g5jUdT2TpjLWzIqBmsb0Z5y+ny38fM/vvY1kkG4nP/XL51aJvJ91gU+rP8208rO616ixT3QKxaoL30IxAOxhmyFKqsFFdeD+MhfGNeBDn0SoXZScwunkO+ubkoXvbfHTKzUO7drnIL8hFbnuSngKQ164N8om83NbG/c9pbT0AlQEcTAA0jqHKQNRCcEQshLMYZvxE5QAkpbHg/G6HInqm+pKQEOh7ymMyVZxcd4REoqDGRZr8dFcgij9Em+FShiBDoj5k63+SaPM7p5pnN0zcQdRYuphwu0mDgGP5JQKKKRszxh4Xi+DGaIJWqDHJz/hUGZ2QJXaa9O7gcWrxJoslYtp6+RoWALnavKbtRKRJQYL4aziGZyJRnBgJY0bjbAxr0RJdSeQO+fnoQDe/fV4bFOTnoC3J347b2uUVoE1+O+TmURAoALmM+9vktEbrVi2MCOwnAPoWadA3UYl8F3oaC+kJPRmL4eOovCFL3m2qBRCp93v2KiDpjWjynfS9DOF5/X2wAmELNnk8r63Cwq3BLNybiGE6Ba8lPQN1vtLcBAoFTDjQMPEBkUMccaLBM2OSu92kXkPEV6GSXH5ZOg3koaqvprSqUxJhPBbNxifBuI2/SXTbhdcZVMNmfqfgT7GtcWVludIzfQ1A91PcvzUawHt8rk1BP9ZG4piR1QqDm+eha2u697mtaPXp7hP5JH9+O4KhQH5ue7Rr2wn5bTuibW4+2uRSGIwAtKIXYAUgOytR+dvwfdKh76RQKYchznQKz5coBH+n+HCj8Uq2+RUCfb4AmFAm+b3URFiek8Y9lEcgD8q8J48xIQK/4w7G/fIG1P7gHoZjFfRAOvtC/I+Sw4zxWuYZ05+9YWE9ccSpiHC7eIOALIjpgKKMRJJLEJqEA5hEoj1C9/NTfxififjcb2JUZk4VwJnqq+TSVs3ZjOuW8Q8MhQ02nNCYfKaEnNeQZRThdydL+3WfD5j5v5UdwVWMwxeThJOym6Nf87bo0JoWvk0eOrfhMjeXMX4+8trK0tP115Lb89oUcL0dXf9ckr8N43/VALRCy5bNud4CzZs3hl/tH3gvzQCsPgGmXMSA34XQUu32h9Dyn0lC/oZeyKciM3FI75081lZjOrH/vt8pyBPQd+fzbAsE8WI8glX0xHowFLItBfmMngC8QTALH1nS2GNuF28YYAaSCCiDm6G8uJ4d8GMMCXd7JIF/R7KNlRfpBc3TZ7q/MoMaS2XW01A1Ix8EyvSyfiYm1m+e7xBqt1rXcamms+/HEniRrve5JGlpNIgxjRqjd7PWyGudi1Z57ZBDsrfLocWnAOQSbduqlJ9Eb5ODNiS8fov4Whdat2mLFq1yDFq2ao1WPDeRlc1voQ5BfgRIMs3+o9Z46h8gd1uCIE+pG+P/1eE4vkVx3Bq05SJOR6CahBpV6VtLEHcGQvhmNI4Teb9efo0loP9unzi5/q8NA3Q8M4YQh53yiP8QbhdvGEjLQBICCYBKmvuFAjglHMTX4gkzcaZjieWyajJN2zJPA2RY11UxrdxWx6J9HmzBIclurJxIb2FIT0gAdtH7+D/e/8FwAht47akMTfomIujcpAnyGPc3p/VulNsUWS3jaN4sjBbNImjRNIzmTUJo3jRo0UTLkN1HNOf+Fo0jaEZvokXjGJpnR9G8URzNGmchyHfTd5DLrwI2W9hWuQFOLrfPI/kfDUXwAUmpmF3fwe0djwQSAAmhQisJwOvxOE6iAPShOMtj8wQghS8Rh51WE24XbThIZiJlbpFfIqC65gKSYUrUj/PCfnw7loWP6PZuVTzK7SK9LfBTnbwIIFfexqvVFQBjOYlUCEERsKKgfWoZF8FPGeff7gtjBV3f8fEQumeH0SknG51I+o55TdC+fTbadUhg0dwROGfDdJy9egIuPHkKrthYiKvPL8KV5xbi8o0zcfHpU7BxzRicunwEzlgxBhtXjMNZS8ZgTelALJjWCyXje2DG6B4YN7QrBvftiCYUhShj7ngkiARj/UZ8liaxCJomouhClNElv5Xf46/8Lur2rCpB13c8UiQFYHcgjG8n4jiF36FfQHMS6r9LCoBZb9BQ+Z3K8Q45Mc9nvEy4XbQBIRnvcl3k1zZlMDVB7USLOzMexKW+EL7LDP8vuuIq8HIas5jqKpJVJf+2TYBLJj4A7Kg6jP15vlr26XzjSZBM20JZ+DrJdQHvsTorjDW922LNhJ5YXTYcaxeMwSkLRuO8ZeNwzVkzcddlpXjpzqX4xlcW47V7FuG7j6/Euy+fjF9941T88uun4L1XT8Tbz6/Ba/cvwDO3FOO5TRV46a7F2HLnCbjvqhJ86cyJFISRWF8xCKvKBmFZ6RCUTumFWRO6YNbELiif0h2rZvfHqQuH49y143D1uqk4vXsbnM93/2UwCPjULLjmQwBBcxcYAfCH8EYsjtMoAP3pASgU8QSgEg5r9GBN8vkx4XbBBgOnIVBqGzOVxECZTCLQOejH7EgMX6DV+zZd8Y8JWW4VgMl91wg4agikQjxr1d0z8/5QGGE70kgETIjB0OKfkQSe9MdxOvcvaRXB+tF5OG12P5w8bxhOWjwSpy0dhfOWjMDVa8fgzvOm4pnrSvHyLSV45aZZeHnTLHzjrjL84NGFeGfLEmIxfvL0Irz5yDy8fFsRnrh6EjEVT984HU/dWoj7r5yML582DGcv6YMN5T2xsqgnls7shaWz+uKEGX0wb3o3LC7sjFMqeuL8FYNwxRmjcMtZFIwR7XBiJAM/jgTwmfF6bOji/p6HD5WHGLGl6H6XIYAEYBCh/gkSgPT/sYFjE3HIyZvi2yCd/FxnhtZSBU0KBdQoqH0ohMJoAhcF6QlQDHZG7dDZ1hPwYYfITEsoAXDLyG4w7r5IQ8uveQJ2MGP/lpn8bmb2dSE/zujTDl8s7Y2Llg/AF2ihz10+HBtXDsdF60bhqvWjcfMpY3H/BVPw/PUleP2u+fju5oX41n0VeOOBeXj7qaV478WV+PlXV+Jnzy/Dj548Aa/fW44Xbi7EczcWGqF49fZZeO6Gmbj7grG4ct0AXLi0H85aQEs/tz9OnNMfq4t7Y3lRb6whTivtgfMW98WVpwzGjaeOwFljCrAqKxNvRUJWABjCHA0BMIKqb8xv8oNEAmfzGw2l16Eymsr/YYPHb4ls4pDSS4TbxRocZPGNEJDMdtoqGw4oFFC5QJiZuyPDgKnRKM4nOd9kXLyd63L5zRh4fp8pHDSWMD0DHwTphX//ZXz9A4YXV/P+K7L8uHRiNzx4ThHu+UIx7v7iHGy6oAzXn12I6+jy33xOIW47l67/BYW49wuFePDSQjx85Sw88qVCPHqNMBNPXD8LT91YRGg5C0/eUITHr5vFfUV47JpiPHNtKZ79cgmeYgjw0MUzcNf5k3H7uRNx68YJuOmscbjx7LG49fwJuO2Cabj7Ql770hkUi1J87Stz8Ppt83D5rF5YGfXjRwxV4GNIdAjvXX0kawGI3bzHW1lZOC8cxAiKgIYYd/sfGzDUh2cyUe1UQGj+MbeLNSyQhLYAUB2CRP59AmAGneBS++Pc3pHWZ3osZDLi98Kayz8b/6Pb/jEtoGm6yvOqGwJoAI+PKCb/iYfxVVrSsxkKLGmWhVOH5+KSim64cFFvbFw4DEun9kHZhB4ondgD5RN7oYK/K6b2wrxpxNSeqJjcDXMmd8acKV0wf2oPzJ/cAwum9MBCrguLpvU0vxfx+MUz+2Jp4QC6+QOwZGY/LJneC+vLB+GitRNx8bqxuHzDSHzp5OEUgTG466LJeODyyfQYJuGN+6fh3efm4c/fWIa/v7oedy4dglVhH37oSwCmZ+BREAB+b9PNmdeWd/XDeAznhQIpAbCi7SEN1xHVTicQbhdpWGAGcxqTqL27Bp6wdd7JAkEuVdCkcEDz4Mdp5TvQHZ0ZieMLqppiOPBhhJ4ASa+MWn0iqElvAL+nVXskGMGp3LY6twXOJMnPndMLZ8zthXWze2PJ1P6Y0L8z+vfsiv69e2JA7x7o36cH+vXpjj69u3HZw2zrJ/TtyX3JY1LobtCrW2f07NoRvbt35HpH9CS6dW6HTgWtMWxQdyyeNxPLFxZixcLpWHPCdKxfMgsblhThnFXj8DRDhrefXYRffGMV/v32qfjvd8/ETYuHYEnQh+8GY9irKlF+m5oOAUzjIl43FQLE4jgn6MdwwnYISv6HHhxoAh9GrdVLDxBuF2l4YCbTUoS3dd/W6juQACgMMMcRmvmnEy3SjEgE5zFjvk43WAWDpgaA+1WdJ+ulobo+zQhRFFQ2YAvKTLkBLf8OehLv0e2/zp+JDdEAziUJLyodi/MWjsPGJeNxysLxWFM+FsuLx2LiiL4YMmgwhg0bhSFDh2Ho0OFcClofkcRI/iaGcbuQPMYeOwz9+g9AX6L/wIHJ9f7o3bcP+vTtjdnFhVi7bpXBunWrsW7tKmxYvw7r163HFzcux7P3nojXnjwDb776RfzwlUtw9vKJGNs6G/ODmRSACD7ltziU0Ke60FgDti2ARiIO4M0EBYCiO4zfXIWAEgBPBCqBdsVM4vu5qRHxe8LtIh4OBGZEQYOEaNbbDgE/RSCK840nkIVtahRD8mvobI2fr7n09mTa4cHVpNf0G+D2D6NR/IDu7GXctqp1Y5w4uAvWTxuOcX06oUV2HK0bZyOnURZaZSfM7xZNszFwYH8KwDAMHy5SD7HrhJbpGDp06H4YMmQI+vXrh/4kfQr9KAC9e2HMmFFYvWo5Tjl5A04+aR1O3LAGJ3F5xpmnoKy8GDmtmyM/pwna0zvpkN8K7XJbGW+oI9/lhIQf3w+GTDWgabjkQuIjgaYhkwjou30U9uNNfg8JwGBfKNkOwBHstP/Ig8bz/Nw0lmhQA3/UBJTZVCbgNBaSCHQiiQujQVzIWP6NcAwfMTRweg1uI7bSPdYknCL+LrrMf9ewWuEITmccu6BVc6wdSXK2bpFs2XZgFLQvwMiRIy3xKQKCs54uAG6QCFQiP9G3b18u+6GiohynnnISyb9+nwCcuBYnnbwOBR3yzb31rumWNs5v0CsUwpIYrTLf+zM/BU+1ANxek9BwY3vpRSkE2KZwIxbD6RSAfoFgSgDknXleQCW8QHxuuoBwO9nDQaBJQG3TWDsKjSyhXFGJwOxIAOczNn09nI2PQnFTfy3Lpe67ZmYefwDv01u4P6SBOsMYTaHoFImhZTRirmMatAR47UAAGbSoGZlBZNLSZfrUDDcDiUSCXsBAjBgxwkDE1vJQBUCegMjfp08fjB07BqtWrTDk37B+jXH9161dSUHYgKKiQvj8GqPfh0BmiAjT8wnAx2eL0zL3Z9izKhLEj4JhEwKYGYOqEPjIYdtGmGHP+F1ej8XNRCU9GT6petb8L3w+rz1AJfyN+Ny5A7zWf4cFS36nqlAioIzYmCRvH8jEDMbyG2mhvhHOwsfqQETCqK5/RziE90j+TXSXl4ZiGBRNoBXJLfFwChozKCIZjHMzKBSmnzvPTR+iXPfv1KkTRo0alfIAHDFwfovszno6JADpxO/du7dZnzFjBtasWcUQYAVWrlhKLMGK5Yuxds1y3meEuad6BhroOfiOmXzvbArhcAqAZhJ+N5zAZ75YcqQiNxIfPjR8uDwnjTmwm9/1BQrAYt6zM70q4wHwuex/4glAFRy0VWBrQirhdqKHg8AJAQwxlflIBnVLdRoMtacFVzuBjf4gXos0xl9jzfF+IhuvxiP4Al3YcopA30AcjRnXOvMMmjEIJAAiOWG64nK7qXXQfsK5f1ZWliG5QgHBEYB0EXCDBMAS35K/V6+e/N0bhYUzsPiEhVi4YB4WzJ+TwpzyEmRnZ5l7ZtK1T3W55bqetSm3TwxFcAm9nt/Sg1E1YHXGAjhkqFyB91bNyrZAGPfScyqhmObzu5tC2ZQACPYbeTDQ4D4HTJMIt5M8fA5ESFkeLc029Z+nmywLpAxpRICZcxLj+w3BCG5gOHA9rf2qWBDj4iF0YuyaRUtp+7LzfJGfSwciu64j6B5OWYNzf1nfgoIC4wVUFYCqcMivdYmGiC8R6NWrF3r06EEPoA9mzpyO8rISlBQXEYUonj0TpSVFKOT2RCJu72nureclJE585hxuK6I3c1M0iL/Gg8ZCm6o6kbYmwXs5NSr/DcZxDck/JRZGa+6zoinw+wvmOT0k8QpxwHQe4XaSh2pAAiCiGwskKG73adIKnyGrCgbbMGP2pMUfygyrCTb70Hppnj31LXAIrmMtue2EFzrfXiNtlNtUJtdxFjk5ORg9enRKBNJRVQQEbZcAiPhCz5490b17d4YEfTF5ykSGAdMwfdoUTJs6CVP1e/pUTBg/FrGYJguVAMgjSQ7BxWfVM7fjM1ZQ4O6k9f8gK2IEwPRgrGFIVBQCaMj131MALoyEMDIaNh7Ivu9iBdj5Ph4MNKlvS8I1PUO4neTh88AMJ8sj6ywRMAQ2FkgNh6xbKoupasIQEaMLm819cRJHwuHs1/nCvv72lvwmtEhh3z6tO7P1hBgDDx48GGPGjNlPAAQ3EXAEQOSX9e/WrRs9gN4YO3Y0JkwYh4kTx2MilyK+MH7cGLRo0dzcT+Pw25mRVDZh37Ez3+kEfwSbGdJonAS1d7CDoboT+XAhATA1AKEwvkchPSUcMGM0qG+GIwD2u3kCUAWq4RtD7Jca1rRfNQ6V0JMMSREQTOGYKbDTPHbMiMqYOoa/RVzNYWeFQttthjXbJBqKYbWd+3WMdbcrwwkNNESXRKB58+aG6I4AyBNIx4GEQDUAIr8VgO5cduP2YaYdwDgKwVgux4zm9UaOwPixY41Y2Oey4Y0RIj6v3rl7IIDlDAGeoEX+IB6mlVYbgKMwIAjvJe/io3AEW+htrAj60S3ZFdiQPikAXlsAV5xM7Jf6EDsJtxM8fC5k6UVc+9sSWxnRZkKTEQ2hZZVkMW2saoitc1SIZo5Lkl8FbEkB0DEOnPtZ8lsCOh5A586dabEnGrI7oYCbAKRDx8lrSPcAunbtgoEDBxgRGDliOEYMH4phQwZj+NChGDViJLp06WLup5DEzN2v5w9Yz6YvvZCTSP7Xo0GS02cK6pwhzaqDqmMnqqbEHRngjfGfaBbuz0pgHoWngEJoxdJ+a/uN9n0zDyncR+yX5hJuB3uoRbADcVIojNWXh2HJL0gAxo8fb0jthqqCIGj7oEGD0jwACUBXqFBQrQSHDh5imhoPGjAQgwcOwkAudR/zDCSgGYFXYkUBaMRnGhWO4dxQEL8Lh/AphWwvt5nxC0nK6sAZNUkkt0OpOSMCq/l0+joFIDOIP4Ua4/JIGNOCAVMAaL6FvolEKSmgHvbDWwQdtsrpcsLtYA+1CI67nw5t18Cecv2rkv7zoHMkACr8kwBoKQuvdYUGA/sPwMB+AzCgX3/079vPLFVIqPvJwtpektbS5lCQpkdiuJLx+N9Iys/4bBoQ9FAEwHShJhwBELRu9vF6qeNI7j0UgHdD2TgpHMRQeh1NzPPwO4n4SfKne00eUtCcAflEpfQs4Xawh1qCqsR3yB8MBk1h3rhx41JW3VlWJbsbqgqA4wX05O8BffunyN+vT1/069vHFBL27t0T0WjU3D9EQqoTVA9/BAtCUTyYHTNjFipG14Ame3zVFwCH+NbNt9tEfOMZpEEdpz5muLElGMaCaAgd6QGolkXlEI4AKBTwCgEPiEoFgVHiXcLtQA+1CCK94wVoKfKrJZ9cf5F57NixZlmV/AcSAB2vMgAnBDAi0INeQNcuxhPo1bMn+qqBEJe9enJ/9y4UiC7oTrTvmG/KK1QT0CwjhBGhGE4jEd9IxLAt5EyNbsczrG5nIGcCkH3kt9V9DlT/r+269p/iYVxHyz+NotOU22z8b70Ra/lV4MoQxax7qAIN+JtKHQhvAJA6gHTrL4j8U6dOTZHZQdXfzraq0HbF+k5bAKFHr57olgwFrAhofIGetP69MXBAPwwdMtgUEI4dNwLtCvLMc+T7YygMR3GT3H9a/11+S2Azfj/X0933g8ERAK2bGoQk6Z3xFBx85vPjzWgY68N+DAtEEE+2RRDx5QXY2gnVtgj7f0cPlQcIGU24HeShFkKEc5ay7FOmTNmP7J+HdAFQq0CnQ1B/9Qsg+jDOV82ABEDNgk8/7WScfdYZ+MKF5+OKyy/FVVddgeuvuwpnnLYBMcb7PQJhrOTy5UQUuwN2ZGRbWEcyJ612deCcY8nPbUnyy+IrpLCFgpnYQW/j2XAEFZEAuvvUA7CyABgPQLUyngAcCJV6Bi4h3A7yUIshAVBVngRA8X86qhLebZuzXW0BBgwYYGBEgMt+/SkCffsad3/J4kW4+647cc/dd+Lee4SvmPVHHroPV116IVrHYphIl/+SgA+/ovuvkn9rxW3136GMCSgB0NKZREXnivxWBOT6+7HbH8Dv4o1xbSCAafQ4WtHLyMwMkfRBkl9xP78Pz0s1xEp+Lw+V8FMiTJh0CeF2kIdajIMJQHWhsgMJgLoTCxKBfgP6oy8FQKMCSQDmzZ2Dm268HjfecB1uuP7LBtdf/yVsuvVGXHL2WRgQi2JVIBNbQn78NxwypJX1thOiWPJWJfqB4MwhUFkANB+C9Qw0TPpHkSheiGWZ7r+D/D5T+Kdu0mqWrKHbnBoApzCw6nfzYPB3QjN/mbSZcDvIQy2GBEDkVRmAG7EdVN2XjgMJQL+BA4wAdO/eFaWlxbj6qsuJy3DlFZek8OUvXYWLTz4VRfQAriZhf0P3/xO/Wv1l4GN6AzuMJ3BonYGcECAlADzXWn9NBhrEx8EQ3o9GcaM/hOnRCHL9tgWiaVjFY2x/ieQ38sh/MPDTZgwgTPom4XaQh1oMRwCmTZtWifBucMie/vtAAtCf5JcIqBxAzYJnFc7ApZdcRHwBl1x8ocHFX7RlAZesW4+V8ShepuXfGgkbompK8P8F7WxIitsPTQBEepE/ObOS+W2vsZMu/79p/d8Ih3FyIIg+4SCyeJz6V1hrb0VAtRIpEfBwMBQSpgrwveQGD3UMKsCTAEyYMME0A3ag3w5EcmdZFdquMEJtAQRHBLRUgx95ADNnTCPhRfoLcdEXzuPyAnzxovNx+eUX4+rVK/AlWv4/R4IgA7GLcfjHvihFwA54Ygld/abAivcFlf7voADspJikqgHpVfwxkoXrg2FMo/VvS29DHa/2xfwqHE3zAsw2+508uGINkZFLvJ/c4KGOQQIwffr0SuSvinQxqArtV6MhtQWQAIj8DvomBWDa1Mm48ILzTA3AhRdsxIUXnosLzt+I8y8+D7cvX4ofxZvSOvuTU3VpvP4QyasJUTKwzSBZou9C+KoQ0TXvv60FkNtPAeFvicLHjPlfjsSxNhTCAHocjbnNGf/P9sHwBOAQcSmR0YvYkdzgoY4hXQAmTZpUifjVhaoS1RYg3QMQHA9g8qQJOPecs0n6c3DeuWcZnLPxDJx14dm4c+kivB9vQledpJUAECKwmRac5JUIbCeqIwA6ZluAx/M8zY1oPAcSWAWByPTTy2iEK2n5Z0RDyOexGjYt1fKP50gARH7bBiC53ROAg+EuImNU2gYPdQxVBcBBVZIfCJMnTzbtASQA8gKcsgAbAvRD9x7dzDgAagMgATj3HEv+s886DWecdxZuWzwff0nESFhLfllwEV6FeZ+RkCZ253Y3wleFBGCrhk2n92CH/fYZ8usa24NxfC3UCMsoAH0ZbmhiVhHd9PZLEV2tEm2hYOXtHg6ALUTG7LQNHuoYJAAawDOd/IKIXXWbG5xGRBobsKoAaGjwHj26m0FAzjj9NFr+jdh49umW/KefjFMpBHcsmo/3NRkqn8W46ySchj7fk6EyADsrkGJ5N8LvBwqAhvlS68FPMzTst7wIiorfh18ksnFpKIqpRGte01h+IUlyFYiK9BIFwQsBqoXvEhnL0jZ4qGNwBECEdyBiV1cAdJw8gKoCoBBAAtCrVw8zIMgZp59KATjbkF84nQJw+sazcPuCBfhTVhw7SOCdKvgj4YRtvjBd+YAhf/UFgJ4DYQsCnerADPyLAvNAJIx54TD6+EP75v4TuZPQ73QBMN/H2e/89lAV6v9jZgtx2+mhDsBNAKpCVl5wflcVgHQPQOUAzrJ//wFGAEaNHI5TTj6R1v9MnHWmFYAzzjgZZ5x1Nm5evRpv9WiHf/sdt9268jszI1zaac+qPSowyaowwrYd0HUoIMEovhWJ4sxQACPDQTPmnxn1xyF3kuASAEcEjDh4qA40A5gpCXTb6aEO4GAC4BC/Kpz9VQXAKQewhYH7BGD4sCE4ccM6Ev90nHnGKQann3YSTj39DFy9fh1eHtkb75OgoMuv5r8i/G6KgWbuUSu+Q6kGVGGiPIgdXH5Md/9X0Ua4JhDEbJK/Hber1F8FfSnyVxEAj/yHBLUGzLgxbYOHOgY3AXAjvaAWg4LW049VgyCNJ5DuBQgKA3r36YWhQwZh3drVRgBEfEP+UzZgwymn4uI1a/Dc8AH4S8QZAtyPXZlhQmUATjPg6guAOZakVp3/3xNZuC8Uxgl0/zXjTzavZWN/Dalm2/jvR3wXUXC+lYf98D/CVAW47fRQB5BeCJhOfjUOEhzSp8M5xoGbAGipsoA+FIDBgwdizeqVdP+tAKgA8LRTT8R6rl+8YS22DB2Mv4TUEMiW9u/UACB0/Z1mwNWpAnTgzPf3UVizKIVwWsiPIRSARiS1rL/mScykuNixFa3Lb0r8HaQEQPsF23PSgys0BmjGQ2kbPNQxiLgzZ85Mkd8heTr507dXhdOMWEKSLgJWCAaaSUIGDuhv5gncuPFMuv+qAbAhwMlnnITL16/GS0OH4K8BhQCq/9dMPTaGd3rx2fb9tpZA7fst0ZO1BcQurZttBM//KBLCG1kJnBcKYXI0hjY+HwI8TsS2hE/2+EvCs/KHDf5FGRmPp23wUMfgJgCO9U9HVeI70D55D+oP4AhAelmA2gJo+vEVK5YmCwHlBZxsBOAkegFXMTT42tBhFICgIbyp9vOT7Jm2Dl/uvGbvsZ17rAjIO1DZgEivGgJV80kkFP/vCPrw86w4rjdTfUXQORgyvf1Me3+9M4XAI3yNwpsMpC5DpC0sLNzP+lcXakSkpVoD6lpVRUDjAwygB7BkyQk405D/FOP+qwzgpJM34LK1a/D08BH4v1DEWntj4dX8V70BHdLbJr1qIKRtnxgBUBlBkEIR5DG2B6GaE/8+EcfdDCeW8bj+/kxT5ae4X66/qd7juaafP8XD7Xt4OGRkPFdlg4c6BBF21qxZ+xH7YBDpHaj8QEvVBFT1ArR02gMsWDCXxD/ZVAeedOI6Yq2pGdi4ZhVumzQev05kmxDADARC0m9PCoA8All6lQP8N5SJrdyuWoG9FIDdxB6KgCYO2RkM4G/xMDbT7V9DIRgWzES2rD3PUxyvFn62fj85yIcRgf2/h4dDRsbzVTZ4qENwEwDHqqf/rgoRPx0qCFSnoPSyACsAahLcBxUV5Tg5Sf4TN4j8a7BhHbF+NS45oQQ/b9UqKQC20E99AUR826jHthBUp6BtftUSqM2AFQcT91MEPowl8EI4YDr6jI5E0FIxv4GPIqChvmzcb6sAVQPgeQA1BE8A6jJE1qKiIleSu8EhvMoN0iEBULdgxwuQByCoJkACoEFBJACy+iK/cNL6tVh10hqcuXYB3sltkxIA0/iHAiByi/yqHlThnq3iC2EXLb5+C58R28NRfDsSx9mhAMZEo2hNkUh18jFIK/Tjb68MoEbhhQB1GW4CkG7ZD4SDCYC8ACcEUEGgagJKSmbj5JM24ESSfsN6a/lPXLcaq0+kAKxcjLdzc1MCoBoANQNWQaDEwGkP4MT9n8gDoHX/lGTeSdK/GYvifIYAE00ffw3rZd9tv1Z9EgOep1CgUtWfhyOBNyFIXUa6ALgRPR1VSZ8OJwRwBMCGAcNSAlA0uxAnUQA2GAFYhXVrV2H92pVYRxG4YPEyCkCeIbkjANtI5K2M5XeYsQD2eQC7M4MUBRX8+Wj5w/hhPIoLQj5MjgWRz3OcmZXNvImEPIFU236FBNym354XUGPIeKrKBg91CLLSEoCqZHfzBtyI7yBdANJFQDUBEoDCWTNx4onrjQewfp0EgORfswxruLxg0XK81TbPWHpZdQnADnoAxgvwZabq++UN7KQgbKcH8FE4C99l3H8ePYCp8RDa0wOIUyD2lfYTxtpncpsa9HgFf0cJGY9W2eChDkECMHv27P2Ink7+qmR3gxoDVfUABIUCRgAKZ1gB2LAuKQCrsHbNEqxYsxxnLVmOH1IAjPUncW3LP1vCb/sBqIEQyR/gkqTeGYrih+GYcfsnxSLoEAiiMckd4jESAJ/I7yeMxVfpf4DQuP8Bu01Ivr+HI0bG/VU2eKhDOJAHkE5utRNwkL49fb+bAOjaEgCNDDRt2hScRAFQCCDrv3bNCqwh+ZetW4EzFy/C263aGQHYGSTJSV71CfiMMPX7JKw8AC0/DiXwdigLl9MLmBYJoSAYpOW3xBexHfffkt++o6y/mTadYmK2Jbd7OGLw78nIuC1tg4c6hs8TgHTyp+PzBCBdBNQQaMqUSdhgrP8aIwBrVi/H6lWrsHzNSpyxdB6+3rUX/k0yb0+S/VMzqg/jf66L+Jol+MNIDN+JZOEifxBTw0GS30/y2zb+ps0+wwWP3McU24iML6Vt8FDHIJIqBEgndDqxqwtHAFQT4AiAIwIDBw7ApEkTsHbtapJ/Ncm/guRfhlUrl2E5cdLyhdg8biR+0ShhCwJJYoUBWiok2EnC/4PEfzEYwZlhP8Zl+dEqkoEg9yneD9GyayhvbxqvY45/Exnnp23wUMdwIAFwI/nB4CYAurYjABMmjMPq1Suxfu2apPVfhpUrl2DJysVYv2QB7pk4AT9v1MyOA0iLv5sW3zTyIfn/Es3G/aEI1gUzMSrmQ6twJiJ+O3afCvlMAZ/iewP39/RwVPBnImN92gYPdQw1KQDqD5DeFkDXVgigzkBjx44m4ZebEEACsGrlUqxaQQFYsQgrls3Hpgnj8bPGzUxNgDoDqcnv7kAUvw8ncJvfj8XhEIZFgmjFfSFafll9W7pPy0+xUOu+1HDeHo4VfkVkzE/b4KGOIV0A3IhdHagpsaoBHQFwPABBbQHkAYwZMwrLli3B2jWrDPlXLF+MNUtPwMqlC7F86VzcPHE0ftq0senRt53W/T+RKN5kzH9dIID5jPUHBUn+ZCm/ncJLc/nZJr5OBx9183V7Rw9HDW8TGZPTNnioY6iuABxov8gvaIhwDQ7qXhU4iOIwEicsWkDyL8fyZSdg2dJFWHnCAqxcOBdrF5Rj05iReK9xY+zxBfBBLIavh8M4L+jD7EgIfekBNOez2ll8RHK5+rY9f6pVH70Cr3rvmOM1ImMgsTe5wUMdgwhaUlJSicxCVaJ/ngCo05AjAFXLASQAI0cOx7x5FST+Yiwm8U9YNA+LSf7FCyuwsqIEN48cgbdbtMUfw1l4NODH+qgPUyMBdKFlzybUn1/uvRUAFfhZa59q7qt6/yAhIdBvD8cCjxAZnYkPkxs81DGIpKWlpZXIL7iR3Q2OMKjqUAIg8jsC4HgAGhJs2LAhKC8vxWJ6AQsXzMWCBRWYT8tftnAO5s4txRcnT8Rt+bm4irH/crr9A6MhtA74zOw9xrKT4CK6LfRT3E8BCCT3ifQO0t7Nw1GHxgPNaEb8LrnBQx3DgQTADVXJnw61HFQZgFA1BBg8eBCGDh1sOgQtWjAP8+eVY97cMmIO5sybj5KKCqwqm4nl3dtjCuP/3v4wmmaEaPUZ45PUARPjWwFwhvPKFPGT5JcXoGrAAEMD6yFUfkcPRw1nEdTmjIy3khs81BIYt1ggiRQzB0gMVZuZ7UlCaf/I4UMpACX7kV2Ng6pucyO+oH0SAHkAjgCkNwgaOlQ9Awdj9uxZWDB/LolfjrkVpZg7pxwV5RUoK5+D+fPLMLJHJ7TgM6lNf5gCoOd2OvTYdxL5kwKQBpUD2AE/PAE4xlhAmKQ5wtwO8HCckIqNfUGSPWyqzEyLORHfR1EwI+NmYjQFoKy0eD+yfx7SyS8cXAA0UOgQHldIoksA5qBC5J9ThjkMC8rLSkxY0KN7t/3ew0OtxljCpJsJtwM8HEcYAZAH4E92gjHkJ/TblKQrBBhsButIJ/fhwCkDOLAADMbMmTPo/lfQ+lvyOyjn/RcyNPAEoE5hK9GNMOk0wu0gD8cRVgAIkV4FZgLdf5/TM477hw7tj9KSIxMApy/BwQRA4wJMmzqVAiDrnyQ+Lb88gDlcX0AB6O4JQF2Cyv2aEiYVEW4HeTiOUDycXkcu99+foeGyQoTftKUfMcSO1uNG7M+DU05QXQGYPGWy8QDSrb8jBGojoGnE3N7DQ63EGwRtjE19id2E24EejgvUSo4k57qJ+wkVBKpwLUAPIJHhQ9ugH1OH9EdZsYi8f6HfwSDSpxcUpgtAenPgdAGYNGnifgLghAMqHJw9uwjxRMLlXTzUQmwmUqkF8X+E24EejgvUNj5oqsecwTG0HsoMIBHwo0MggLFZccwf0Bdzikji2Z/vBVQt+HMgIVB7AA0NfiABUBnAhAnjDeEd0sv9d4RAwjBv3lw0btzY5V081EKoE2AqyRX4DuF2oIfjAKe9vGkxp9hfIsDtMX8mOgczURQLYk1WDKf37Y2KwpkopACkW/RDgSMA6f0B0gVAbQEGDRqMcRQIkd5NAEybgPIyNGrUqNJ7eKi1KCEqJW+S0NoEuvypMgCS35eZiWz+7hbMwJxIBq4IBfBITmtc2b835s6YlhKAqnAjvBvSBcBtYBB5AGPGjDZVjg750yFRKCstRXa2JwB1AJoUtA9RKZ1MuB3s4XhAJf+EMypuI3oDvX1RlEWC+HLIj5/EGuOdZs1xY6/OmDf9wAIguBE+Hc4xmiPwQAKgocFGjx6FkuIiIwAq+EuHRKCkuNgTgLoB1QA0Jiql8YTbwR5qFGrppv7v++9TtZ+p+hPk8hMqBGzBc/r5o6gIx3FFIEjyx7E9GMXvEwnc2r0j5lMAZh5EAKrCTQAEzS9YVQCcpQRg1MhRKJ49y5A9nfzyCrQsKpqFeDy+33t5qHV4mdgv5REfEG4neKgxJBvxJAVA1t02f1XMryo+TYW1L+5vwuP6+QKYFw7iS0EffhyJYUc4Zvrd/65RArd072o8gEMRgHSkC4BmGHYEIL0cwPEAhg8fhtlFhSkPQMQX5BXY9VJ06tQp+Z4eajGuIvZLDDczvk+4neChpmDa8dv28GHCDpDheAWOACjmz0BTbu8d9KM4HsbVoSB+Fk1gWyiOXdyusfd+0ygbN/bphbkzph80BDgYHAHQmALVEYCiWTNTHkBpyeyUAJTMVmhQjtFjxuz/zh5qG+YQrmkT4XaCh5qCyM2l2vVLAGxDHwpAchJMdYpR3K9ONQP9fpTGQ7giFMK7jPl30u3fTYHQFNyab+/XiSxc17sn5k6fcdgC4EACkB4CVBUAVQUKhTOnGwEQ8SUAghGA4llGAEaNGun+3h5qCzQScHfCNS0h3E7yUEOQ5RfBU+Q3zXzVP94Oj6WQoDFFYkDAjqN3dTCIdyNNsMsfhabd1sQammFHg2/+NjsL1/fqfkQegCDyV0cA5AXMnDENc5LWX1BIYAWgCHMoADrP7b091Bq8Q0QI19Sb2EG4neihBiDS27ifv0nojIC1/uonL2EQ+XvR3Z8bCeF6isC70Sx8TLdf8+tpwo2PAhp0M4BPMn34VXYEN/TujHm0yrOKi1NEdiP5wVA9AWAYMHgwZkybknL/Rfp9HgBDgIo5GMlz3d7bQ63BvcQBU5R4l3A70UNNwJQB0OIr5vfL8msgDDXxzUAWrXufoA9zo1F8ORDCTyNRfBSOgIpsZtz5WOSnp/BJZgg7KQi/bBzCTT0KMJ8eQLoAHKoIHEwAHBFwWgNOmzo5Ffc7XoAjAPIAdK7zrqYwM7nuodZgBXHQ5DUIOorIJPkzTS2ACv20nnT7U+QP4rpAxLj924OhpMtPARC4LvKbOfd8mfhVVhC39OqIBQoBqgiAAzfCV4Vz7OcLwCBMmzJpX8FfFaR7ACK/g6rfwMNxg2sDoKrpBMLtZA81ADvyjVx+eQGW/AmiezAT8yN+XEu3/71oI1r8hBlj3864a0v9JQRmiu0MegE899eN4ri+d7f9QoADoSrx02sAhIMJwLBhw40HMHnShJQAqE1AOhwBcEivpc8UbnoiUEug+J/O5sGTBgn9mHC7gIcjhGJ9kV5QeUCM6Bb0ozwcMFV9v4hlk/whU89vZ9ih5ec5mltPc+7togioFmCvygCaNsO1fftRAGZ+rgCkEz1dBKorAEOGJLsEUwDS3f50ASgpsc+Qm5tr35XPbJeeANQS3Ep8bmK+9DoG1RhI2P1+ExoUU5a/W3Ls/CsCYbxDt39HKGpIL7LvJvG3+oUAdvgpADxPHsFuEup/4QhejjfChX0HYW7RbBSSlEXFlUnvwCF6scs2s53na9/UyRSAUaMJCYAl/4gRtjnwkCGDzTaV+peR6OnEdzCb16qoqECHDh3Nu0oAfBq+zHl3oer38HAssV8HoAOliwm3C3j4HKgXnxn2mm66jfNp/Uhmu5+/RQiSOuzPML36isOZuJTkfiuawPZQzE6uKfJzv2L+nSSRIDHQVNufMER4PxzFY/4w1gajWDx0JF3yMswsLkEhUTS7OCUEhtgOSNBSQ9RC7hMc0haihKFAaVExplMAxpD8Y0ZQBIiRwykExPDhI4z7P3HCRCyYNw9lvE8p71PKe5QWOdex4URZeRnaFbS376vhzMygpvoeSeh7JEXAqRERUrUi6dC2KtBx5lgPhwq18m1DVCuNJj4l3C7k4QCwGVPurpPpK7u+RhxIiAgJnR/yYVIsE5dQDN4OJ7Ajko3dFAwV7pkCP1PdRyHguibZVMz/YTSCbydCuJ4hw8pwEENCEcwYMRIVJWUkOeNygyrEN+QXilA6i647j9E2Dd4hpM4rLmUIMBWjTAig+QE0MhDJz1BgGL2AwSoEHDIE0xlulJWWm8lITAhQPBOziaLZMygCM1BWVoyCgnbmfRXuiOR2KHBHGJ3vom3ab5dmmyMOngAcDTxHVDvFiV8Qbhfy4AI16VVmNxlXFp/LStYtmdnjFID2dOmnh/3YSPf/jWgcW0MJWvgALXyAMT7dfR6z00/wPLn84Lb/RGN4MR7BGXEfpif86MPzm3DfOLrn80tLUTaL1pcoNS59Wrwv0CMwXkFRKfeVcVnG7aVECcmb9BpKSjFh6hQMGzMSo8bQ8o+i6z9yGDGUAjAEQ4cNRv9B/TBx0nhDcrX8KyuRV0EPgigumknMwJyy2WhfkG++idOTUdC3EdFTZHfEQKMbV4K2Jb8jz6kKTwAOG+uIQ0reSMHVhDKk6vGV0U0vPlpvbZMoGAFIZmYd045WbnIohLODAXwvHMf/IlFsp0ewi5Z/Dz2HPZlBIkz4TTjwCUOG/4TieD4axoYIz00EGTr4TeGhrqmmtxqU07jhaXBIX5hCMWaR8CK9Jb9gw4VCegI6ZvKMKRgxdiRGjx7OEGAYRo4YSgzBiOFDMGzoIAwaSAEYR4+jfDYqSikAdPvLFAokPY8SCtAcilH7dgXm2ax1t8/pfCcHZpssvtpCmPYQ8poEicO+czzUCFSo34U4pDSVcLuYhypQhlbb/pQAENomC2jH8bf72vgCGB+LYC2t95NRNfJJmCq+TxXz87gdivdJ/E9oCT8lGXYHwvhzKIaHQkGcyJBhciiADjxGnYQiSXINp7UunVuOwlISXgWBxGyS2RLdYjZRLMJze8r1T2J2enlA4UxM0LBgI0dh1AiGAcNVDsBQYBhDgSEjMLjfIIwfNRZzGHIo7CjhdWfRc5jFcEC1ELMkBmXlaNfeCoAhuJZm3X4TeQLmuyS3Od6Ssy91vIeahCYB5Sc+tJRN/IZwu6CHSlDVnmbBoQsrAWCGtrFvcp3bWjKjjwlHTey+OR7CXxKNsJfWnienqvf20ArulCfA9V30En4Wz8It4QCWEaMiYbSheyzLL88iyHvKwo5kvF5WUWFc+RKSURDZi4v4m0uhdBbJOquUrr8lfAkttwrvylQmoPIBlQuoYG9WMSaPnYhRI0n+0ST/KA0PprEBbEHgoAEDMXY078d7lNPSl5P05QwFyikepSpM5DXVVTgv31YDqrDTfI8Uye0zSwyNZ6Rjkt9KAip4InBUoMF+Ditp8kC3C3qoBFk6xa+axce27lPzXj8tYICEbk4SjKXVXxsM4cFwCH+MxbDbH8EunqvS/h0MGUR8FfSpjf9OWvx3YkFcHfRhQciPwZEImlJcNBS4uRdJY8DzR48cxxBgniV9sUIBjcxDi5+ErL+BrL/xDorouhehnO56OYmv0vzZakMgCz6zCBNHj8f4YcMxkW7/RLr9EwYPxIRBAzF+QD+M7NUDU4YMRMWUSZg3bQrmT52ChdOmYsH0aWZQEnVKWsD7DB3QH0G/nRcwkyKQyXdz4n0jkibOT4LvY62/FQYjCh5qEnL/1bbnsJKmDvqMcLuwhxQcASBBmemdLr2aD1/z4o9izH4KY/7NtOp/jicY1yddfLrz22kdhV2Mg+X67/bH8TMKxFXBTNMhaEggCLpiJEaQJAkZohiLmrSqY+iqV1AAUq4+iVxMkpeWCLagrqykEGXFM2mpZ6BCs/tMm4YFEydj7vjxKB87GsWjRmL2sMEo6t8PM7t2xcwOHVBIN35mu3wU5uehMC8PM9q2xdTWrVCY2walHQpQ1rE9Sjt3QnG3zijp0RVlvXqivF9fVAwajDlDhqJzLI42JH0bvlNrfptm/DbZ/B0h9H1k6UX2FOH5LcyMwRRNTwRqFC8Sh53UbFDNB90u7KESbNWftWbWTW/GzDwoGMZKfwAPBIP4U1YC2wM+U5+/l8eq0G8Xj/mEUBff7eE4fhlqhC+T9BoHoH8gZMivwUF0bXkAxk3msY4HMJYuesWcOST/bGPNK0j+ebNmYsEMknzKRCyYNBbzx47AnOGDUDakH+b064P53bthQbt2WNCyJRY2a4IljbOxMh7BeoYnZ1KoTidO4fOeSk/kDOJsei4bVXAZChhs5H7hDK6fRJxIbOC566JhrKZ4rWLosjAQQYU/jHJ6OqWBGGYEIxjNa/bhsR0piLkkew7foRnfIa53IqxnIzG17+YKc0yVbR4OBnXxP6Kk8cPdLuyhChyLpswcYybtFCIBInHcTGL/Kjsb2+nOq8BPMf92xvs76Amo7l9Ne/cE/PhtOIZrSawFkSj6BsLGYiqUcDK9canN9W2YoXuOGzMaC8rKUD6D1n3KVMwbNx7zhw7D/N4kesdOmE/LvbB5S8zLboy5iTgWRyNYRyKeR5G5msS+mcS+lyR/KhDA12mFfxyKUIRC+DWP+TWf5Xfc93/8/SeGLn+ugj/x/D+Q2L8NR/Ee8X0K1it0/Z/huzzEc+5h6LKJonBzNIprIjGcy2utplDMjQYwOxLAdJ4/nu/Z3x9EPgUhm9/FFqZaD6Hq9zVIfgvXfR6q4m+E5vw4oqQJBDWKiNsN6jdMZlNmtERMWSmnYCt1nI1fAyIo11VC355kmJqI4ipa/N/HEthGwuzh9k+Z0feY0v4Al3abmvn+NhHGTSEf5sdICJKnCbenMrvcYxNeyMuww4bFuT+L9yoePgLLho3B3B59UN6hE8patcT8xllYGQvhTFrby0nIOxg+POGP4TWS+zsk4Q95/Z9TZP7IcORviQQ+iMfxIcm6lYTcyefeS3HSc37Ke2vgEd4UVBy7rATt47GEqit3UlS2UvQ+5Lt+EIvg7/EY/poVw1+4/CNDgvfCYXyf93mJgiCP6Hoefx6PX8n7llCYxjHkGUhB6JYZQq4JGTKTVan2+2uG5NR/wO9vBVffKTlXoilf0IQq9r/Sf3JAIWkYuIOokfQs4XaD+g1lNGZuzccXYqZShjLEdxEAxfxy1QO06G2ZEadEEziLBPwBifApSbiX+1TAt5tE2aMlr7eb533G33/nsV8JBzCfIjCQ5GnFY5XxHQHQNaPM/I2JHK535PUGkMijaV3nt2yBNfFsnOgP4QKGGjeSWJuJl6MhvE3y/Z5W/2/0LP4bimIvCQeKifAZ760Whk4rQ9vzUG0R1ONQy8ODvda+azv4VOB99/LZdzIs+hef5w987h9mZWMLvYN7KU7X0gs5i++xjCI0k2IwmOjM92zLb9SM/0GC1zDfRUgKgP0PJJAqYFTBoy1DMNB/pG+YOq5BQS15xxA1kkoJt5s0ANgmrHJLTYZTpiJkWWxLN7niyUzH7Y2YAcfSLT6VVvZlZvIPY1mmfl9NfHdw/w55ADxWgrArmEHLG8UWxsurefzQcATNeX6U11N1XxahQsR2PKc3PYnRYT+KiCX0FIx1p1jcyH1P0K3+Fon+Hq3rP3jPXcEYPiGRZMn3cr86D6mWQW0NLMktSauS92hiF7+BCj1NL0fz/urcJK8hgG38Bv+LJBhm0ENIRPAowwPNfXBG2IelXFdnqRH8Nl35jVryGo15vSivYQQ5KZL6T/RbIURqm6oh+d7u/2u9hwb4ZRatmdSAmwY7bdjTXHJuF/nD3CZ33BEAxf09gn4sJzEfpxX+MBon8fympZ8K+XbSc1A7f0qzcam3MvO/QPKewhBgEi2dCsWyeK3GGWG090cwOJiJ8RGSnjHzkmiQhAjgBrr2j9OreIuk+Qvj7g8pHh/Tbd5JV3o3PQA1LPqM5NJSZDOkF3hdN2IeM8jr4TNJ+DSgqcILlYcI1jviswYysZWE/zASxD/4jhK0FykKt0bCRvCWcNssisE4ejI9+a6t+V3Vo9J4BbyO8cC4vs/91//SYAVgLVGj6VzC7Ub1GspANhNJAOxSvxWP2phU7qeq/DJRwExZqBF9SGoVmu2VxVPmptsrq7cnQKvPjCpC7KRA/IQZ+zJaqFLGwH1pDTsGAxhAUZgQjKKEbvEaEv4LdPNvJwleVUEbSf9XnvMxibCD56vh0B5eewexXdcX8Xlt44aLcHSbdzP+F9TPQIOJ7EfMY4BPeF9j8fmMpnmzA36bPXx/pxbEDHii78V95j38QWyjsP0zFMdvQln4ZiCGOymUF1AkFvLbTKNADOXvDhRQlZmEeB81yAryvZ1ygAZaBvBX4ogL/6qmfOI/hNsN6yVk1WVRjOsv8pPQjkdgM5i1LtrfkhlvFIl5JjPmj6IR05hHjXxEeBP/8hwTGzOD76B7/utEI1xHsVhBoSgPJTCNmbyYGXoDz9OoQI9TDF6PxPEzHvd+rDG2BuOMn8O0nCQT7ycvQgRSHwKFFXKxVbgowbHlCyKchEcIGLiR81hhX1lDcpsEypCeImaeL8hjgnwvrSf38R3lLfDD02MKYkcgivfjcbyTiOG5cAzX8zuexFBBE6WO4Xfsxu/T3BemEASt68/v7/TDaGD4MnFU0m2E2w3rJURsuZfGiqQJgC10oieQzFzq5NOLmXMxLfSjdF8/psVWX37F/KrndwrBZIE/I1TqfhdFYikz72KSXgV4l9Dy38sY9xsJTfkVMbUGIvzeTEsIa70JXs/G8rYtgYW9hzNsmETHjiVAYZAgEMbCmmc4PtDzOesSJ2GXlhQoCdVeEl8C8EmGRkMKMlSyIiCh03vpnbYzpld5ym5fENtD2fhjNBvfpOjeHvbjAn7LhfSKhtKbakkBDYj8PMcJ2RoQDjru/5GmvoQGFnS7cb3Dfh4AyWbJb1v8KYNJIHKYKaeR/FcxNv1NLG5K+u0AnsrgdkAPEUCZegfd+zd47FncfzZd3BuYaZ+Ph/CrWABbSXoNB6aqOI3+qxhemd/EzA4MmWXl/dhlyEKh4Lo8DEH3EXHkFYgw20gEQWJkrerxQrqAWWHSNxKxNQKSGQVJ78VvJK9FwibRTCe/oG8pQdzF/2AXv9NOekr/Y0jwE3pTD2XHcXJWFAN4XFOel6oxaFh4gDiq6XHC7cb1HOkCwN/MlCp0Uuw5hHHqOrr+r9Mt3UlXXRlWrr4IuYuZeSctljK0mvv+jCTfzEz8pOriown8k97CtogyM0nCc2wsrHp1WTpLCmvttbTkkZA4kBUVGUxX4nRwu8RH5Kvkeh8n6LnTBUjhi94pBfPuVhT0DdT+QGImD0pipnc1ZQlpUO2GBk1Rw6od9KD+1rgVHshqgSkUT7Uw3Cfc6f9jvQY/ZcZw4qimhjVaEDOldSNV+KdCJomA3SbXvyOt+OxwAreGAvg7rf+eDJXGM7Nyv4ir+HZ3RsRYbGXwv9I6/ZbH/i8SNgV4nyTJa+JeHr8zqIyt82XtFNvvI44hf2qbJYxDmn1hgeCEBBa2DGIf+Y4L0p5Py6plAbLscu9FeCdkse9tie94D847y7syx4j8/B4fUXy/E8zCeQzFBvO7qkZG/5MRgYaDQxr150jSC4TbA9Q/KCMRykiplmXMcBIEjcgzhm7/qXRF36QLqjrtPYzZjRvLjGlKuU0GVkm8FQU1+1WDGCe2Vf//ncmCLxFDVYWmazCvb627CGJJ4sA01uExlkj2+MoCkE60fahEyGOMys9itznlAOYbmLBJ34D7+C6OqDkiJrJL/AS733oHKlPZEYjgR1mN8MVQENPpYeUF/PBRaGX9Tb8J3rMBQJ32JhDHJOlGDcMLYGZzSv1NwxOzTZ5ACB0yg1hAV/7OkB//iISOv5WtJxDxnfDHwGxzQh4bzjhC+YkvjN9HsnE9Q6mSqB9dg2oxqP+MxKeg2ILbtP+z/uIlgnbq2CTdqMF4AamGQKnfGWhEt31oKIZTKADfjsexjRnweFvZOg+S25TyJ70leQGy9CK8ifm5XwWBhviG/AH8JZqNTcEQljKs6s996j2pwr/U4CI8Lv2/rKeQMT5m1t9JKgugp+n6QPUMcidlTexvxf7t6erPCoVxA2P596NZJsZPxbUeDg9JAdDAqAqdRHiFRvKs9oUNVhjU5uFv0SjupwCv4H/Qn+5/Y4qFvDRBIiCkvLb6jWMW+1dNDadGgJlRg1fK+jcmhjDjrWPM/2oiAc3b77n/NQNbbapxEmzBqC0T0D4bDtjQIBMfkPxPRIKmteTYSATNKBqpGhpC/5OqcBuAANDxPPol/wdK/YiGMZ24BIBWR41/2nB9WtiPK4NB/Daqjje2UM8tQ3s4NKjAz4n3Hauv/hOmkDNZCKhw62vxKE6l2z+RAtCax0QzgqY3oPHS/Nb9t024630ZwFGv9/+8tIlwe7B6AVkSC2Uk9UvPQA8SfmHUjyeiEWwLRkyJu6nHTmZYD4cPW3shEdj3W/X9uzSSEj2DbaEYfkjrfw7JPzUaRkfuU1dt0w9AIk3yywOw8b/GaJRnUPk/rUfQeH8ar+O4JvUR+Cfh9oB1Ho4AqNuvoC66o5n5zowE8MNsWn9mSrmmGuCzamb2cOgwhOf3VJxvS/ytAOwO+LE1EMfPIo1wWdCPmSR/p0DQdJs2IyURxvUnFPtb6x8iNFjI/v9rPcFVRK1IZxJuD1jnIfI7MaVKlvPpZhYHQ7iFIvCnRDTVgs3O3efhiMFvaer4Cf02jZ6I7f4w3os1xpWhMMroefUg+dV12rj6cvsDBJfy0FLNt43XJiGw/2U9w/8RLYlakTRewE8Jtwet07D1yVwnNMpvb38Ey+iGfjUcx0eRsGn2eyxL/2URTchxQNg42mlw4zzbsXzGI4FpA0DLL+JLCEwoQNF9P57ArZEgSmJh9GHYpUFBUgV8+n/8avRjR29yCgMlDiYUqJ9YQdSqNIOod0OImxAgU4V/PlP3PzYQwznMgD/VZJ7BMLaqQYqputqXeffP2LZNvvZV9hTs9qowBOa1ZA1N60Hzm/fwBbCd9/woHDFTimnAkQ8ZD38UiVjQMn4UDuLjkPrRh8yYAbsCAVpQ2zdAdekqrHSaBpvBQ7isCnuMA3tsupjoHZx1vbeWtsRe72OXzvH7kFaqT6Sfp6Vd19J2BNLzqpWgpkr7IJqNR8IhLGHYNZDv14zHmZGY+G0MUnG/n/9Xcnh2bvNzWz2tBfgGwVerfelBwu2B6yysFQkyI4XROjOEImbATZEQ/h7NMpZpGy3P1qBcVKfhihUBZWYNlqnMrEwucXC6B9uBMUQ2EVPCwP1Jl1dWXL3/FFrsDGSSxD4z0OYH0QR+HUngWxSA50IRPK6ux7EYHqcAbCHxn6U38hxJ8kI4gFdJlG9QBL4fDOBdCsFvKFh/JP7K0OV9isLfuPw78Q8e8wH3C/8i/s37/Efgdf7NfR/ymv/h9v/y2O2hqJmqTMTUu+n57DuRzOa57eCgZoBQA0cE5IloXb0WNR+CvoWP38t+Fx3v1PnbbxUidB2ex2v/K5bAE5E4VvH5R9Dz0piIId7X6Yq9P+qty+9gFzGYqJWpPfEPwu3B6xxs4Z/WVf8fQB7j/rkxP54M+Gllo7Sgdlx/9UZzLKzNzBa2W6tDAhKdGdr2B9hnYU0BIj2Inf4AdvlD0IxBe4JRM2Pw7xlm/JBE3xKL4iaS8jy6wGvDmVgcysQJFJ2lfI5ltPCLSerlsThWJohoGKspUOsoVKdy+9k85jxe/0K/HxcQ5/P4C4gLeb8vEBdx2xf5W+MRXEpcwdj62kAIN5L0X+b7fpn3uiOYgZfCYfyGBNzKZ9vDY/ZQnIxo6f35DoIZ5kvr/B7qpadhz3dlRrCT4rmVhLdiR2HjPsfqC9bdt9dQfwBtoxnHfyk+W+IRnEYRnExhys3UaD8HI3+DwNVErU6ahtjtweskTGZj5g2RzH1IwA3RAH5Ma/SJn/E/M7QyryW4HdXGjrzjNxZN9dcqI1DTVVNLIALoN70GM/03CSfrrhFy/xzLwnvZjfHNrCwz5t9d3HaNL4KN/iCWkXzTSOphiRB6xQLoEvKZYbDaE5ostCMJObtPf8wfPgLlAwegvH9/O0tPn96o6NkDFd26orxLF5R16oSyjh1R1qEDSgsKUFLQDsV5eSjOzUVJ27YobtMGs1vnoLhlGxQ3bYF5LVtjDfevbtrETBpyId9jE4XtRXoWP81O4B8Unb18Po1B6BSGitwiv+nnz+17+E120Y3fFuDvpDBsNUOjWS9JZLdhkw13dL46TG2nt/EdejenR3yYGg+gA/epDMaO9KPxGOq9pXfDL4nGRK1O9JozXibcXqDOwdYCaCTaAMaSrBfQxf5LOMFMH7AuPTOkdV01gId1ZU2GZoY1BXbcr9+7aG012McHkRj+mJ2Nd+i+v864fQvJu5mW8kYuLyLR10VDqIj7UUgRmBiOYgiJoNFwW5Hs2byOurlqRFxb1WWfMUgRmD1lKpZUzMH82UWYXzQriULMM5iJucT8whmYN2M65kybgrJJE1E6cTxKxo1F8ZjRKBo5AjOHDsH0wYMwaUA/TB80EJevXoMnLr8Cm889FzetWYmNk8dhZft8PmMUG/m+d5LYr9Nr+QXDk7/FE/iIz2/r6xXiWBiS85mtlyQLbwf3UAGfyhbkIRkRMMdpSaHgd/pZPBsX0wOZGQ8in4Kh2YNUum8bZDVIAVD52jSiTiQ1Tqjz4wfaEEA9AQN0P8OYTat8LT2A9+mW7zFWzmZcFdDZzGzjYlMWQCLsYAb+H0nxPmP2X0fjeJPLJxjD30Jiawz/VSE/QwoNJBrC5HAEY9SXnS52D5Iqj+FFE2Zykd2p2nJKtbVuhyO3z+mnOEyfPhUL58/F3NISzC0rxZyyEpSXW5TNKUWpQbmZvnt2SSkKi4owo7AQM2bO5LkzMGXyZEwYPx7jx4zFyGGDsWzRPDxy/9146dkn8dIzT+CVp7l8cDMeu/pq3LZqAy4aOw3rczvwHcI4h6HGnRSzb4Zj+B0F7kO+yw6Kljwdkd6EBnxOU5/Pb2XLBGz5iARAntQ27jMDmzD8+A1Dnhv43coZznTndxL5FYql2vaL/A1PAG4h6lTaQLi9SJ2CJppQZmvPjLhEBGZM+iHdcWVsubTK1DuY0XcrLqY7rEkv/kMS/JYi8W1mYB1/XdiPc4N+nExBWEKLXhyMGW+iN13pdnTncygWLUkMTX6RTbFRs1aH4KYWwnke3tNWeSXXk9v9dImnTp+OefMXoLSkDGWl5Sgrn4PS8nIUE7OJIqKkrALFxXNQNLsMhbOKUThzNmbOmIVpU2Zg8sSpmDhuEsaNHodx48fi8ssvxpOPPYInHnkQTz/xCLY8/Ri+uuVJfO25p/BtisKrm+/FE1ddhq+sXYUTe/VCCZ97Pd/rCxSw+ygE3+Y3+D9+Lw1zppGQnMJOleqbwlGuK0Qy35EwYspv86dIFm4P+LGI5/Xn+foeqtpTd2wJn506LO2bNAzI9W9G1KnE/6huzyhkPABmTg391TGQiQ0k8bdJ7B0kuXqjfULL92kgYhqp/Jox/HcSWXiGlut2Wr/LQkGcxOMXcn06reNQnteT+9rTfdWsuY14bafLqmPV7VDjyuxycX2m7EEFkDbzJ0chliCRLAZJK2gEYNp0zKcAlJeWoYICMCeJCv4u57K8bA7K6BWUaIrw2YUomjUTswqnUwCmYfq0yZg6ZQImjBuNUcOGYMnSRdj88P145JEH8MiD9+Hxh2n5+fvxxzbj6acexIvPP4rXXnoSr7/yLL710rNYOGuGGYKrL133SSTtfC5PIomv5LvfRSK/lojjN/GomZ1oTyABZESM26+xClUeoOnRJRJ/C0ZwHz2ApQyzhkaCDLtU+JpszmuE2JLf8Yaq/l/1FHQsMyYSdTIVEH8m3F6s1sMIACHXUwKwlpn5642a4Y/E2/QCXiGhtzDDP0yyX0HrrrEBlvKY2eEgxnJ/P27vRDLkMMZvQkumqbFTbqwga85Mba25hhxTxk6ONiwBMO3YA9yuBi7JOQiSsIOUCFYApk2ZjAXzK0j6YqIkhQqFBKWlmFteRve/BEWlRZhVPBOFs4lZ0xkGTMOUaZMwkfH92HGjMGHSGHzp2svxxJMP4rFH7qcHcD8e3Xw3Hn3gHjz08L14+HEKwxOb8cSzD+Olrz+H2+7ZhHh2wrxPhM/djJDIaX6DqdEI5jAcUI3EFfR0HuD616PZ+GWiCf7JkEiDempYNLn+/41k4xmes4zfbUQsglZ6L0N6vj+/nxU9+60amABcRtTpVEK4vVidgEipGYA08q8y9BcbN8Z1tOjnMH7XbD2lkTCmxUIYw/WB9AjURLUtM24zkjNB2MkqrAUXdD1LdjtclTKy2SbSK4MnM7lEwOmAZOq2td+cazO/c01jEeUBUADmz59rrHwp4/4SE/+XYs4cegSCEYAyzCopQWExXf/ZRNEsTJ/J+H/aVIyfNBHDR47A2vVr8MTjdPsf34xnnngIjz16H56g5ZcH8NiD9+NhegQPPURReOwhvPjyc5gydZJ9JpGVzyGvRSKmyUvVS6+LL4j+DHXGaUZgEnt1OIrLKAQPUix/xHDhb+EE/pVoia+Hs3EGPaaRPEbfWmUf+haZJL5tiKVvYGG/YYPAtwg6inU/XUO4vWCth7qYaqKJOC1xDt3a/oznx9MbGEaL34vWv5M/glxfCM2YUdUxRYOF2BhVGVXuvDIvr5VOcCMKdmYh6xEok8vC7cvgluT2GSoJQ3JfajuXfj+t7WSGAPMWkfxzGffPMbF/WcVcVMydhzkVhMoEGAoUF5cyBKAnUFSMWbMoAAwdpk6egtGjRmHe3Arce8/deP7pJ/H8M0/gyScfwaNPPYxHn3yYQvAAnnmQuP9+PP3AZnz1madw7dVfQuPsxuZdgySpLLbPvIN9VkHPKs+nKb9jB8b4Q4IxTPcHsZDf8aRwJq6hl3R7ojFOoShM4PeV96C5EX18t0yVdXApi2/FU16RI4r23esx1J7muPf0q6kUIb5DuL1orYaNvy1ZI8x8cWZwVcepZFrTgdn5AdNIWQkkQ/pvhxhcF5HTUem4JFLb086rhOQ2Hy3mJJLYlAGQ6GUk/5yKClTMm4d5xJw5FfQMyikAIn8xSugFzJYHMHMmpk6dinFjx6JkdhHuvGMTXnrxObzw3NN4YcvTeJYi8MzTjzHufwRPP/kQnpYIPMrlYw/jmccfxfQpU+39DTkP/B6C9knsNGRXW37LLvQU+jHWHx4KY0QwjL50//O4T9/VlnUkz+Xy865dTzGPqFepC6E5y9xettZCxHYyoNZN5uRScLYf78wpAZg8eTLmzlUIUGaWIr6g9XIKgshfTNe/tLSEy2J6AEWYMWMGxo8fTzEowlfuvB2vf/NreO1rXyVewldf3IIXX3gGL7/4LF7c8ji2UASefepRUxuw5anHcNP11yARj7k+z34QmZOegb6VCj/l4mu672x6Btl8fnWz1jYjpPKGtGy4OGpTex3vVEioVNPtpWslFNtad37fNvM7zTLVBgGYOHGiIXwFLf+CBQvoDcxP/ZYAyOqXlBSnyC/3f9KkSfQCZuDWW2/GWz/8Hn74gzfwgze/je+98U2Kwav42qsv4tWXn8dXX3gaX32eXsFzT+FZCsDXX/0qpk+d4vosrnAEQDDfcp/HkIK+ZzKkaeB4laCzVH9Tg5xl+GjCEYBFixZh4cKFBo4AzJmj6r8y4wFoKQGQ+z9tmqr/puHKKy7Dj956E+/85C38+O038eMff5+/38CPKAbf+dZrRgQcyCP4+msv46IvnI+sLFvyX30oblf1JmHWFc/LKyD8EgceI0gsXM9vEPgtoQF26n26j3D7ALUSKqAzhXQH2O6271hCAjB9+nQsW7YMJ5xwQsoDkPsvAZAHIPKnC4As/0UXno9v0u1/+0ffNwLwk5/8kPg+fvqTH+Cnb/8AP/jet/Ct179mIOJ/77uv4+qrLqfrHzf3PRTPR+UoTlWmGbvPEQEhVbAnuJ/fAKDhvY7b4J7HOiWIOlkoWBuhdgAq0JMAyAtwrL8T/zsC4BQCivynnXoynn/uGXyX7r7w1lvfxU/eoSfwzvfxs3ffMgLwEwrD2z96k6HBd/Hm998wGDVyhLmnqdmo8hwHgoTCluQ7NSSCEwrYBk5OteahiEo9wwlEg0pqJPRrwu1jeDgESAAKCwuxfPly4/7LA3Csv4UVABUCzpgxjcctxeb778YrLz2PVxjjf+PrL+ON73yDIkDX/4dv4G2Kwbs//gHepVfw03d+hPd+9g5F4aeo4LXk7ZhykUP0etILU6tuN20ZkmigAnAh0SDTQOIDwu2jeKgmJAAq0V+6dKkhv2P9HRGQ5RdmTJ+GExbNxx2334KnnlTV3iN45ulH6Qk8hZdfeg7feO0VfIfu/ltvfgfvvP19CsAPSfwf41e//DkWUVjS75d+/2pBHkNVJPc5wtBAyX8b0aCTujjuJNw+jodqwCkDWLJkSaXSf6cGQNZfAjFvbhluvOEaPP7YQ3j0kc14+OF78Mgj9+KJJx7EU+rw89TjeOXF5/Dtb34N33/jG6YM4He//SXWrF6Vdi9r+Q/JA6hE/CrnVdqXRPr++g31lanXJf7VTYuITwm3j3RckW6dDga3c48VsrOzTTWfCgCt5bcegARA2xUenHDCIlx77VUk/gN4+CE1570HDz54l8HDXH/0wfvw5KMP4dknH8cLW57ESy88Q0/gDbz4whbk5OSY+0honGa5Wj+0+noV8GnMPoHXSGJfQSCv1bAEQM18a/3gHscynUy4fSgPn4POnTsnS/8Xpqr+ysvLSP7ZjPtnYcOGtbh1002G/Ord99Dme4m78cAD9+ABLh984G48/OA9eIxewWMPbzbHvfzS89x3L6/dqcr9FP87xD0UAdCxgoi/rwAwtb1hkf/HRBvCS1WS10bgMNCxY0cT+6sAUFZfHYBKS4vpBZRh4zlnYNNtN+F+klzEf/h+kv9+Wn/igc1cPsDfFAV5BSoYfJCi8NTTj+P22zehffsCc31j7Svd83AEwEMSvyA6EF46QPoi4fbhPBwAPXv2NPG/jflV31+MFSuW4bLLLjLkv+POW3D3PXfggfvu2o/8Dz90v7H0Wtc2/b7++mtQULCP/J4A1Bh+Q9SbDj5HM11CuH1ADy7o3bu3EYAy9f2fNwenn34qrrvuGuP233TL9biVInDnnbfinrvuwP333In7KQTC5qQQCJv5W8stjP/Hjx9nruuQf38B8HAYUCu/noSXqpkuJtw+pIcq6NWzBxYumI+VtPpq2nsH3ffbNt2MW2+9EbfecgNuufl6bOK6qv++cucm3PWV23D3XbfjnrvvwL0UhPvuVUHgA3jm2adw4onrEYvFUgV9wqHW+XvYD2rv4pH/MJIaSLh9UA9p6N2rJ84752zcftutxqrfecetXL/FkP7mm64zAqClxGATvYLbCImBuv9KLB588H58+ctXY8qUyYhEIqnrivge+Y8YPyc8t/8I0pmE24f1kMT0aVOw5dkn8cjDD9Cy35Ek962G6CK9yH/TjdeapQO7/Qbcc89duPrqK5Gfn+d6bQ9HhLeJjoSXjjCtInYTbh+5wWPBgnl49ZUXTQwvt17kt17AzSkvQA2ABAmBXb/OjAFw6aUXIy8v11xnn8X3rH4N4HWiLeGlGkrlxEeE28dusBBhTz3lRDOAhwRA8b08AEECIC9AIYAjANdf9yWKwHU87g5ccskXSX5r+XUdzS+wX0+9KvfzUC08Q3iNfI5CGkfU2VGGjwbUSk+FeM88/bipypMAbLr1JkN+RwTk7svy32DIfy1/32gmEmnWrJm5hshvC/v8XAaqiID7fT0cELcTYcJLRyn1INSSyu3jNxhYVz0DnTp2wHNbnsRTTzxsRuy96yubjNt/2ybBCsHtt93EMOB63EIhuG3TLRg3zlbzVYZt4efTtFsmBPBCgUOEpu5qsL36jnVqSdTpSUcOByK9Y62dTjkd2hfgWY3X9+QjePiBe3DvXfIAbqCVvz4VAqhGQPH+7bffZsYATL+es+7hiKDBPBpcf/7jnTReep0dbvxwkS4C+t2hfXuS/1E88+TDeHDz3bj77tuN9bd1/zeQ/Lfinru/gk2bbsbkyXYMf+c6zjU8HBHUum804aXjlFYSUmC3P6fewWmY41jv/LxcM3efQgB17LnHCIAt+FPpv5r5nnTiBrSp1KNvXyOf9Gt7OGR8lWgQY/jV9jSSeI9w+5PqJRwBGDFiOLY8+wSeePwh05FH1YCK+SUAsvwb1q9NNe5xhMOBJwBHhC8Rmu/CS7UkqVzgYcLtz6o3cIjvQFV5r7zyAh57dLPxANS0966v3M5w4N5K5HfOdYhf9Toeqo1/EgsIL9XSdCqxlXD78+o8HBI7BL7qqitMI6BHHpYA3Gv68l9/3TUYOXKEadOvYzxLX2P4OqFaKC/V8qThld8i3P7EOgvHeqdb8MsuuxSvvGwF4MknHjUl/l27dkmdo9qCdMHwcFhQK1TN0hslvFRHUiPieuITwu1PrXNwBECDcjqEvuSSi+kBfNXM43fnHbehe7duZrsjEo5gpF/HwyFBZUtTCS/V0aTpyNQjy+3PrVOoSmj9vvKKy/Gt17+Or9y5j/waX88RAOcc27rP8wIOAZrC7maiGeGlOp70J95A7CHc/uw6BZFaSzXq+fprr2HxCYvQrFlTuy/tGAf2t+cFHAJ+RshweKmepUnEDwi3P71OQIR2xuXXkN/r16/f7xgPh43txNVEE8JL9TRpWjINPvpvwi0T1Go4IYCEICsr6/Am6fDgBs3K22Dm5vNSRkZXYjNRK+cjOBAcD8Ajfo3hD8RqIkB4qQGm6USdmKjUienTvQAt3Y718Ln4H3El0YrwUgNP6r+tUYd+SbhllloDRwTShcDtOA8HhOr07yW8QTq9tF9S4c9ZxJ8It8zjoe5C/fWfJtRvxEteOmhqTWhwB2/0oboPEf95YgrhJS8dUsohziNUUOSWuTzUXqgFqCz+ZMJLXjqi1II4hXiXcMtsHmoPNDbE/YTn6nupxlOcmE+8QqipqFsG9HB8oHIbNeLxeut56ZikEcQm4m+EW4b0cGzwXWI9oXIbL3npmKc84kTi20S96XlYy/EX4jZiLOEnvOSl454yiSGE3FDNAe+WcT0cPtRwR6X5y4g2hJe8VGtTFqE+5LcSmhnWLUN7+HxoJqivEScTarrtJS/VuaQpolQVdR3xDuGFCQeHylS2EIrrvVl1vVSvkpocDyJOJ14gFMu6kaAhYSfxE0LeUimhMhUvealBJMWyaqF2MaGqxYbQBFkDtsoTuodYQfQhNMmLl7zU4JOqsjTLzEnEfYQGNtUw1G5EqguQddfMOS8TVxEVhDrheJNneslL1Ug+ooAYQ6i3ogY5VeggC/p3oraUJ6j13W+JNwiNsaDm03Ln+xLe6Dpe8lINJ1lQTUk1kNDYdWuIS4m7CRWgqXGMmi3/npBQqApN1ri6g59o7MRthEZNUocodZN+m3iNeIS4kVCvSU2Qobr47kRTwkt1KmVk/D/0Gv7BagsGDwAAAABJRU5ErkJggg==" },
}
-- ==== 10_theme.lua ====
-- MM2 Fucker By psych0pat3 interface. Native Luau UI, rounded glass panels, animated, seven live themes.
V.Theme = (function()
    local TweenService = V.Services.TweenService
    local UIS = V.Services.UserInputService
    local Players = V.Services.Players
    local TextService = game:GetService("TextService")
    local T = {}

    local function pickFont(name, fallback)
        local ok, font = pcall(function()
            return Enum.Font[name]
        end)
        if ok and font then
            return font
        end
        return fallback
    end

    local FONT = {
        Body = pickFont("BuilderSans", Enum.Font.Gotham),
        Medium = pickFont("BuilderSansMedium", Enum.Font.GothamMedium),
        Bold = pickFont("BuilderSansBold", Enum.Font.GothamBold),
        Black = pickFont("BuilderSansExtraBold", Enum.Font.GothamBlack),
    }

    local EASE_OUT = Enum.EasingStyle.Quint
    local EASE_SOFT = Enum.EasingStyle.Quad
    local EASE_BACK = Enum.EasingStyle.Back
    local EASE_SINE = Enum.EasingStyle.Sine
    local DIR_OUT = Enum.EasingDirection.Out

    local PALETTES = {
        Emerald = {
            Bg = Color3.fromRGB(9, 10, 14), BgTop = Color3.fromRGB(17, 20, 27), Top = Color3.fromRGB(15, 17, 24),
            Side = Color3.fromRGB(11, 13, 19), Card = Color3.fromRGB(21, 24, 33), CardHover = Color3.fromRGB(29, 33, 45),
            Accent = Color3.fromRGB(46, 255, 122), AccentAlt = Color3.fromRGB(26, 200, 180), AccentBlue = Color3.fromRGB(84, 180, 255),
            Text = Color3.fromRGB(240, 244, 252), Sub = Color3.fromRGB(138, 148, 170), Stroke = Color3.fromRGB(39, 45, 61),
        },
        Rose = {
            Bg = Color3.fromRGB(16, 9, 14), BgTop = Color3.fromRGB(31, 17, 27), Top = Color3.fromRGB(26, 14, 22),
            Side = Color3.fromRGB(19, 11, 16), Card = Color3.fromRGB(36, 21, 31), CardHover = Color3.fromRGB(52, 30, 45),
            Accent = Color3.fromRGB(255, 108, 178), AccentAlt = Color3.fromRGB(255, 160, 210), AccentBlue = Color3.fromRGB(255, 120, 140),
            Text = Color3.fromRGB(254, 242, 248), Sub = Color3.fromRGB(184, 150, 168), Stroke = Color3.fromRGB(68, 42, 57),
        },
        Violet = {
            Bg = Color3.fromRGB(11, 9, 18), BgTop = Color3.fromRGB(21, 17, 34), Top = Color3.fromRGB(18, 15, 29),
            Side = Color3.fromRGB(13, 11, 22), Card = Color3.fromRGB(25, 21, 40), CardHover = Color3.fromRGB(35, 29, 56),
            Accent = Color3.fromRGB(168, 110, 255), AccentAlt = Color3.fromRGB(110, 150, 255), AccentBlue = Color3.fromRGB(90, 170, 255),
            Text = Color3.fromRGB(242, 240, 252), Sub = Color3.fromRGB(152, 146, 178), Stroke = Color3.fromRGB(46, 40, 70),
        },
        Crimson = {
            Bg = Color3.fromRGB(14, 9, 10), BgTop = Color3.fromRGB(28, 16, 18), Top = Color3.fromRGB(23, 14, 16),
            Side = Color3.fromRGB(17, 11, 12), Card = Color3.fromRGB(32, 19, 22), CardHover = Color3.fromRGB(46, 27, 31),
            Accent = Color3.fromRGB(255, 82, 92), AccentAlt = Color3.fromRGB(255, 140, 90), AccentBlue = Color3.fromRGB(255, 160, 120),
            Text = Color3.fromRGB(252, 240, 242), Sub = Color3.fromRGB(176, 144, 150), Stroke = Color3.fromRGB(62, 38, 43),
        },
        Ocean = {
            Bg = Color3.fromRGB(8, 12, 17), BgTop = Color3.fromRGB(15, 24, 34), Top = Color3.fromRGB(13, 20, 29),
            Side = Color3.fromRGB(10, 15, 22), Card = Color3.fromRGB(19, 28, 40), CardHover = Color3.fromRGB(27, 40, 56),
            Accent = Color3.fromRGB(64, 200, 255), AccentAlt = Color3.fromRGB(80, 130, 255), AccentBlue = Color3.fromRGB(110, 170, 255),
            Text = Color3.fromRGB(238, 246, 252), Sub = Color3.fromRGB(138, 158, 178), Stroke = Color3.fromRGB(36, 52, 70),
        },
        Sunset = {
            Bg = Color3.fromRGB(15, 11, 10), BgTop = Color3.fromRGB(30, 20, 16), Top = Color3.fromRGB(25, 17, 14),
            Side = Color3.fromRGB(18, 13, 11), Card = Color3.fromRGB(35, 24, 20), CardHover = Color3.fromRGB(50, 34, 27),
            Accent = Color3.fromRGB(255, 150, 64), AccentAlt = Color3.fromRGB(255, 92, 120), AccentBlue = Color3.fromRGB(255, 200, 100),
            Text = Color3.fromRGB(252, 244, 236), Sub = Color3.fromRGB(178, 156, 140), Stroke = Color3.fromRGB(66, 46, 36),
        },
        Mono = {
            Bg = Color3.fromRGB(10, 10, 11), BgTop = Color3.fromRGB(21, 21, 23), Top = Color3.fromRGB(17, 17, 19),
            Side = Color3.fromRGB(13, 13, 15), Card = Color3.fromRGB(24, 24, 27), CardHover = Color3.fromRGB(34, 34, 38),
            Accent = Color3.fromRGB(236, 240, 246), AccentAlt = Color3.fromRGB(170, 178, 190), AccentBlue = Color3.fromRGB(200, 206, 216),
            Text = Color3.fromRGB(248, 249, 252), Sub = Color3.fromRGB(150, 154, 164), Stroke = Color3.fromRGB(48, 49, 54),
        },
    }
    T.ThemeNames = { "Emerald", "Rose", "Violet", "Crimson", "Ocean", "Sunset", "Mono" }
    local C = {}
    for k, v in pairs(PALETTES.Emerald) do
        C[k] = v
    end
    C.Red = Color3.fromRGB(255, 92, 92)
    C.Yellow = Color3.fromRGB(255, 210, 80)
    C.Blue = Color3.fromRGB(92, 166, 255)
    C.Orange = Color3.fromRGB(255, 165, 70)
    T.Colors = C

    local function Mix(a, b, t)
        return a:Lerp(b, math.clamp(t or 0.5, 0, 1))
    end
    T.Mix = Mix

    function T.SetTheme(name)
        local p = PALETTES[name] or PALETTES.Emerald
        if not PALETTES[name] then
            name = "Emerald"
        end
        for k, v in pairs(p) do
            C[k] = v
        end
        C.Red = name == "Crimson" and Color3.fromRGB(255, 170, 120) or Color3.fromRGB(255, 92, 92)
        C.Yellow = name == "Sunset" and Color3.fromRGB(255, 210, 110) or Color3.fromRGB(255, 210, 80)
        C.Blue = name == "Ocean" and Color3.fromRGB(100, 200, 255) or Color3.fromRGB(92, 166, 255)
        C.Orange = Color3.fromRGB(255, 165, 70)
        C.CardRaised = p.Card:Lerp(p.Text, 0.06)
        C.CardSunken = p.Bg:Lerp(p.Card, 0.4)
        C.AccentSoft = p.Card:Lerp(p.Accent, 0.18)
        C.OnAccent = p.Bg
        T.CurrentTheme = name
        return name
    end

    function T.AnimationsEnabled()
        return V.Config and V.Config.General and V.Config.General.Animations ~= false
    end

    local function New(className, props, children)
        local inst = Instance.new(className)
        -- Roblox auto-localizes text by default; the interface must stay English on every locale.
        if className == "TextLabel" or className == "TextButton" or className == "TextBox" then
            inst.AutoLocalize = false
        end
        if props then
            for k, v in pairs(props) do
                if k ~= "Parent" then
                    inst[k] = v
                end
            end
        end
        if children then
            for _, child in ipairs(children) do
                if child then
                    child.Parent = inst
                end
            end
        end
        if props and props.Parent then
            inst.Parent = props.Parent
        end
        return inst
    end

    local function Corner(parent, radius)
        return New("UICorner", { CornerRadius = UDim.new(0, radius or 10), Parent = parent })
    end

    local function Stroke(parent, color, thickness, transparency)
        return New("UIStroke", {
            Color = color or C.Stroke,
            Thickness = thickness or 1,
            Transparency = transparency or 0.2,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = parent,
        })
    end

    local function Gradient(parent, colorA, colorB, rotation)
        local g = New("UIGradient", { Parent = parent })
        g.Color = ColorSequence.new(colorA, colorB)
        g.Rotation = rotation or 0
        return g
    end

    local function FadeGradient(parent, color, keys, rotation)
        local g = New("UIGradient", { Parent = parent })
        g.Color = ColorSequence.new(color)
        local points = {}
        for index, pairValue in ipairs(keys) do
            points[index] = NumberSequenceKeypoint.new(pairValue[1], pairValue[2])
        end
        g.Transparency = NumberSequence.new(points)
        g.Rotation = rotation or 0
        return g
    end

    local function Shadow(parent, opts)
        opts = opts or {}
        local ok, shadow = pcall(function()
            local s = Instance.new("UIShadow")
            s.BlurRadius = UDim.new(0, opts.Blur or 16)
            s.Transparency = opts.Transparency or 0.55
            s.Color = opts.Color or Color3.fromRGB(0, 0, 0)
            s.Offset = opts.Offset or UDim2.fromOffset(0, 6)
            local spread = opts.Spread
            if type(spread) == "number" then
                s.Spread = UDim2.fromOffset(spread, spread)
            elseif spread ~= nil then
                s.Spread = spread
            end
            s.Enabled = true
            s.Parent = parent
            return s
        end)
        if ok then
            return shadow
        end
        return nil
    end

    local function Scale(parent, initial)
        return New("UIScale", { Scale = initial or 1, Parent = parent })
    end

    local function Pad(parent, top, right, bottom, left)
        return New("UIPadding", {
            Parent = parent,
            PaddingTop = UDim.new(0, top or 0),
            PaddingRight = UDim.new(0, right or 0),
            PaddingBottom = UDim.new(0, bottom or 0),
            PaddingLeft = UDim.new(0, left or 0),
        })
    end

    local function Tween(inst, time, goal, style)
        if not inst then
            return nil
        end
        if not T.AnimationsEnabled() then
            for k, v in pairs(goal) do
                pcall(function()
                    inst[k] = v
                end)
            end
            return nil
        end
        local tween = TweenService:Create(inst, TweenInfo.new(time, style or EASE_SOFT, DIR_OUT), goal)
        tween:Play()
        return tween
    end

    local function LoopTween(inst, time, goal, style, reverses)
        if not inst or not T.AnimationsEnabled() then
            return nil
        end
        local info = TweenInfo.new(time, style or EASE_SINE, Enum.EasingDirection.InOut, -1, reverses ~= false)
        local tween = TweenService:Create(inst, info, goal)
        tween:Play()
        return tween
    end

    local function HoverScale(btn, hoverScale)
        local sc = btn:FindFirstChildOfClass("UIScale") or Scale(btn, 1)
        btn.MouseEnter:Connect(function()
            Tween(sc, 0.14, { Scale = hoverScale or 1.04 }, EASE_OUT)
        end)
        btn.MouseLeave:Connect(function()
            Tween(sc, 0.16, { Scale = 1 }, EASE_OUT)
        end)
        btn.MouseButton1Down:Connect(function()
            Tween(sc, 0.07, { Scale = 0.96 }, EASE_SOFT)
        end)
        btn.MouseButton1Up:Connect(function()
            Tween(sc, 0.16, { Scale = hoverScale or 1.04 }, EASE_BACK)
        end)
        return sc
    end

    local function FormatKeyLabel(key)
        key = tostring(key or "None")
        if #key > 12 then
            return key:sub(1, 12) .. ".."
        end
        return key
    end

    local function TextWidth(text, size, font)
        local w = 0
        pcall(function()
            local sz = TextService:GetTextSize(tostring(text), size, font, Vector2.new(4000, 100))
            if sz and sz.X then
                w = sz.X
            end
        end)
        if w <= 0 then
            w = #tostring(text) * size * 0.58
        end
        return math.ceil(w)
    end

    local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local B64_LOOKUP = {}
    for index = 1, #B64_CHARS do
        B64_LOOKUP[B64_CHARS:sub(index, index)] = index - 1
    end
    local function DecodeBase64(text)
        local out, buffer, bits = {}, 0, 0
        for index = 1, #text do
            local ch = text:sub(index, index)
            if ch == "=" then
                break
            end
            local value = B64_LOOKUP[ch]
            if value then
                buffer = buffer * 64 + value
                bits = bits + 6
                if bits >= 8 then
                    bits = bits - 8
                    local power = 2 ^ bits
                    local byte = math.floor(buffer / power)
                    buffer = buffer - byte * power
                    out[#out + 1] = string.char(byte)
                end
            end
        end
        return table.concat(out)
    end

    local assetCache = {}
    local ASSET_CANDIDATES = {
        "assets/%s",
        "MM2-Fucker-By-psych0pat3/assets/%s",
        "mm2_fucker/assets/%s",
    }
    local function AssetUrl(relPath)
        local cached = assetCache[relPath]
        if cached ~= nil then
            return cached
        end
        if type(getcustomasset) == "function" then
            -- Embedded bytes win over files left on disk by older builds; the folder
            -- is versioned so an updated icon can never be shadowed by a stale copy.
            local entry = V.AssetData and V.AssetData[relPath]
            if entry and entry.B64 and type(writefile) == "function" then
                -- Versioned path first; some executors reject newly created
                -- version subfolders, so fall back to the flat assets folder.
                local paths = {
                    "mm2_fucker/assets/" .. tostring(V.Version or "0") .. "/" .. relPath,
                    "mm2_fucker/assets/" .. relPath,
                }
                local bytes = DecodeBase64(entry.B64)
                for _, path in ipairs(paths) do
                    local wrote = pcall(writefile, path, bytes)
                    if wrote then
                        local ok, res = pcall(getcustomasset, path)
                        if ok and type(res) == "string" and res ~= "" then
                            assetCache[relPath] = res
                            return res
                        end
                    end
                end
            end
            for _, pattern in ipairs(ASSET_CANDIDATES) do
                local ok, res = pcall(getcustomasset, string.format(pattern, relPath))
                if ok and type(res) == "string" and res ~= "" then
                    assetCache[relPath] = res
                    return res
                end
            end
        end
        assetCache[relPath] = ""
        return ""
    end
    T.AssetUrl = AssetUrl

    local TAB_ICONS = {
        Settings = "icons/settings.png",
        ESP = "icons/esp.png",
        Innocent = "icons/innocent.png",
        Sheriff = "icons/sheriff.png",
        Fling = "icons/fling.png",
        Trade = "icons/trade.png",
        Trades = "icons/trade.png",
        Misc = "icons/misc.png",
        AutoFarm = "icons/autofarm.png",
        ["Auto Farm"] = "icons/autofarm.png",
        Murder = "icons/murder.png",
    }

    local notifySeq = 0
    function T.Notify(screen, title, text, duration)
        if not screen or not screen.Parent then
            return
        end
        duration = tonumber(duration) or 3.0
        local holder = screen:FindFirstChild("MM2FuckerNotifications")
        if not holder then
            holder = New("Frame", {
                Name = "MM2FuckerNotifications",
                Parent = screen,
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 292, 1, 0),
                Position = UDim2.new(1, -14, 0, 14),
                AnchorPoint = Vector2.new(1, 0),
                ZIndex = 200,
            })
            New("UIListLayout", {
                Parent = holder,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
            })
        end
        -- Keep the toast stack short so repeated key presses never flood the screen.
        local existing = {}
        for _, child in ipairs(holder:GetChildren()) do
            if child:IsA("CanvasGroup") or child:IsA("Frame") then
                existing[#existing + 1] = child
            end
        end
        while #existing >= 4 do
            local oldest = table.remove(existing, 1)
            if oldest and oldest.Parent then
                oldest:Destroy()
            end
        end
        notifySeq = notifySeq + 1
        local card = New("CanvasGroup", {
            Parent = holder,
            Size = UDim2.new(1, 0, 0, 58),
            BackgroundColor3 = C.Card,
            BackgroundTransparency = 0.03,
            BorderSizePixel = 0,
            LayoutOrder = notifySeq,
            ZIndex = 201,
            GroupTransparency = 0,
        })
        Corner(card, 14)
        do
            -- Gradient lives on a child frame: UIGradient on a CanvasGroup tints the whole group on some clients.
            local bg = New("Frame", {
                Parent = card, BackgroundColor3 = C.Card, BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1), ZIndex = 0,
            })
            Corner(bg, 14)
            Gradient(bg, Mix(C.Card, C.BgTop, 0.35), C.Card, 90)
        end
        Stroke(card, Mix(C.Stroke, C.Accent, 0.35), 1, 0.2)
        Shadow(card, { Blur = 16, Transparency = 0.62, Offset = UDim2.fromOffset(0, 5) })
        local badge = New("Frame", {
            Parent = card, BackgroundColor3 = Mix(C.Accent, C.Card, 0.82), BorderSizePixel = 0,
            Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(22, 22), ZIndex = 2,
        })
        Corner(badge, 8)
        Stroke(badge, C.Accent, 1, 0.5)
        local badgeDot = New("Frame", {
            Parent = badge, BackgroundColor3 = C.Accent, BorderSizePixel = 0,
            Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(7, 7), ZIndex = 3,
        })
        Corner(badgeDot, 4)
        Gradient(badgeDot, C.Accent, C.AccentAlt, 45)
        New("TextLabel", {
            Parent = card, BackgroundTransparency = 1,
            Position = UDim2.fromOffset(43, 9), Size = UDim2.new(1, -55, 0, 17),
            Font = FONT.Bold, TextSize = 12, TextColor3 = C.Text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(title or V.ShortName or "MM2 Fucker"), ZIndex = 2,
        })
        New("TextLabel", {
            Parent = card, BackgroundTransparency = 1,
            Position = UDim2.fromOffset(43, 27), Size = UDim2.new(1, -55, 0, 15),
            Font = FONT.Medium, TextSize = 10, TextColor3 = C.Sub,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(text or ""), ZIndex = 2,
        })
        local progress = New("Frame", {
            Parent = card, BackgroundColor3 = C.Accent, BorderSizePixel = 0,
            Position = UDim2.new(0, 12, 1, -7), Size = UDim2.new(1, -24, 0, 2), ZIndex = 3,
        })
        Corner(progress, 1)
        Gradient(progress, C.Accent, C.AccentAlt, 0)
        local cardScale = Scale(card, 1)
        if T.AnimationsEnabled() then
            card.GroupTransparency = 1
            cardScale.Scale = 0.94
            Tween(card, 0.18, { GroupTransparency = 0 }, EASE_OUT)
            Tween(cardScale, 0.26, { Scale = 1 }, EASE_BACK)
            TweenService:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
        else
            progress.Visible = false
        end
        task.delay(duration, function()
            if not card.Parent then
                return
            end
            if T.AnimationsEnabled() then
                Tween(card, 0.18, { GroupTransparency = 1 }, EASE_SOFT)
                Tween(cardScale, 0.18, { Scale = 0.94 }, EASE_SOFT)
                task.delay(0.2, function()
                    if card.Parent then
                        card:Destroy()
                    end
                end)
            else
                card:Destroy()
            end
        end)
        return card
    end

    function T.Prompt(screen, title, defaultValue, subtitle, placeholder)
        if not screen or not screen.Parent then
            return nil
        end
        local previous = screen:FindFirstChild("MM2FuckerPrompt")
        if previous then
            previous:Destroy()
        end
        local overlay = New("TextButton", {
            Name = "MM2FuckerPrompt", Parent = screen, Text = "", AutoButtonColor = false,
            BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.5,
            BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 300,
        })
        local card = New("CanvasGroup", {
            Parent = overlay, BackgroundColor3 = C.Card, BorderSizePixel = 0,
            Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(340, 176), ZIndex = 301, GroupTransparency = 0,
        })
        Corner(card, 20)
        do
            local bg = New("Frame", {
                Parent = card, BackgroundColor3 = C.Card, BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1), ZIndex = 0,
            })
            Corner(bg, 20)
            Gradient(bg, Mix(C.Card, C.BgTop, 0.4), C.Card, 90)
        end
        Stroke(card, Mix(C.Stroke, C.Accent, 0.45), 1.2, 0.2)
        Shadow(card, { Blur = 30, Transparency = 0.35, Offset = UDim2.fromOffset(0, 12) })
        local cardScale = Scale(card, 1)
        local badge = New("Frame", {
            Parent = card, BackgroundColor3 = C.Accent, BorderSizePixel = 0,
            Position = UDim2.fromOffset(18, 16), Size = UDim2.fromOffset(30, 30), ZIndex = 2,
        })
        Corner(badge, 10)
        Gradient(badge, C.Accent, C.AccentAlt, 45)
        New("TextLabel", {
            Parent = badge, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
            Font = FONT.Black, TextSize = 13, TextColor3 = C.Bg,
            Text = string.upper(tostring(title or "P"):sub(1, 1)), ZIndex = 3,
        })
        New("TextLabel", {
            Parent = card, BackgroundTransparency = 1,
            Position = UDim2.fromOffset(58, 14), Size = UDim2.new(1, -76, 0, 19),
            Font = FONT.Bold, TextSize = 14, TextColor3 = C.Text,
            TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(title or "Name"), ZIndex = 2,
        })
        New("TextLabel", {
            Parent = card, BackgroundTransparency = 1,
            Position = UDim2.fromOffset(58, 33), Size = UDim2.new(1, -76, 0, 15),
            Font = FONT.Medium, TextSize = 10, TextColor3 = C.Sub,
            TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(subtitle or "Enter a name"), ZIndex = 2,
        })
        local box = New("TextBox", {
            Parent = card, BackgroundColor3 = C.Bg, BackgroundTransparency = 0.12, BorderSizePixel = 0,
            ClearTextOnFocus = false, Position = UDim2.fromOffset(18, 64), Size = UDim2.new(1, -36, 0, 38),
            Font = FONT.Medium, TextSize = 12, TextColor3 = C.Text,
            PlaceholderText = tostring(placeholder or "Profile name"), PlaceholderColor3 = C.Sub,
            Text = tostring(defaultValue or ""), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 302,
        })
        Corner(box, 11)
        local boxStroke = Stroke(box, C.Stroke, 1, 0.3)
        Pad(box, 0, 12, 0, 12)
        box.Focused:Connect(function()
            Tween(boxStroke, 0.14, { Color = C.Accent, Transparency = 0.05 }, EASE_OUT)
        end)
        box.FocusLost:Connect(function()
            Tween(boxStroke, 0.16, { Color = C.Stroke, Transparency = 0.3 }, EASE_OUT)
        end)
        local function makeBtn(label, rightOffset, width, accent)
            local btn = New("TextButton", {
                Parent = card, BackgroundColor3 = accent and C.Accent or C.CardHover,
                BackgroundTransparency = accent and 0 or 0.1, BorderSizePixel = 0, AutoButtonColor = false,
                Position = UDim2.new(1, -rightOffset, 0, 122), AnchorPoint = Vector2.new(1, 0),
                Size = UDim2.fromOffset(width, 36), Font = FONT.Bold, TextSize = 11,
                TextColor3 = accent and C.Bg or C.Text, Text = label, ZIndex = 302,
            })
            Corner(btn, 12)
            if accent then
                Gradient(btn, C.Accent, C.AccentAlt, 0)
                Shadow(btn, { Blur = 14, Transparency = 0.72, Color = C.Accent, Offset = UDim2.fromOffset(0, 3) })
            else
                Stroke(btn, C.Stroke, 1, 0.35)
            end
            Scale(btn, 1)
            HoverScale(btn, 1.03)
            return btn
        end
        local saveBtn = makeBtn("Save", 18, 104, true)
        local cancelBtn = makeBtn("Cancel", 132, 100, false)
        local result = nil
        local function close(value)
            if not overlay.Parent then
                return
            end
            result = value
            overlay:Destroy()
        end
        local function submit()
            local text = tostring(box.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
            if text ~= "" then
                close(text)
            else
                Tween(boxStroke, 0.1, { Color = C.Red, Transparency = 0.05 }, EASE_SOFT)
                task.delay(0.4, function()
                    if box.Parent then
                        local focused = false
                        pcall(function()
                            focused = box:IsFocused()
                        end)
                        if not focused then
                            Tween(boxStroke, 0.2, { Color = C.Stroke, Transparency = 0.3 }, EASE_OUT)
                        end
                    end
                end)
            end
        end
        cancelBtn.Activated:Connect(function()
            close(nil)
        end)
        saveBtn.Activated:Connect(submit)
        box.FocusLost:Connect(function(enterPressed)
            if enterPressed then
                submit()
            end
        end)
        if T.AnimationsEnabled() then
            overlay.BackgroundTransparency = 1
            card.GroupTransparency = 1
            cardScale.Scale = 0.9
            Tween(overlay, 0.18, { BackgroundTransparency = 0.5 }, EASE_OUT)
            Tween(card, 0.18, { GroupTransparency = 0 }, EASE_OUT)
            Tween(cardScale, 0.28, { Scale = 1 }, EASE_BACK)
        end
        task.defer(function()
            pcall(function()
                box:CaptureFocus()
            end)
        end)
        local deadline = os.clock() + 30
        while result == nil and overlay.Parent and os.clock() < deadline do
            task.wait(0.05)
        end
        if overlay.Parent then
            overlay:Destroy()
        end
        return result
    end

    function T.CreateWindow(opts)
        opts = opts or {}
        local parent = opts.Parent
        local Screen = New("ScreenGui", {
            Name = opts.Name or "MM2Fucker",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 999,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            Enabled = true,
        })
        Screen.Parent = parent

        local Win = {
            Screen = Screen,
            IsCapturing = false,
            Tabs = {},
            CurrentTab = nil,
            Minimized = false,
            Visible = true,
            VisibleToken = 0,
            Width = 660,
            Height = 440,
            HeaderHeight = 54,
            SidebarWidth = 156,
            ActiveKeybind = nil,
            ActivePopup = nil,
            Cleanup = {},
            Destroyed = false,
        }

        local Root = New("CanvasGroup", {
            Name = "Root",
            Parent = Screen,
            BackgroundColor3 = C.Bg,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(Win.Width, Win.Height),
            Active = true,
            ZIndex = 1,
            GroupTransparency = 0,
        })
        Win.Root = Root
        Corner(Root, 24)
        do
            local backdrop = New("Frame", {
                Name = "Backdrop", Parent = Root, BackgroundColor3 = C.Bg, BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1), ZIndex = 0, Active = false,
            })
            Corner(backdrop, 24)
            Gradient(backdrop, C.BgTop, C.Bg, 90)
        end
        local rootStroke = Stroke(Root, Mix(C.Stroke, C.Text, 0.08), 1.2, 0.3)
        do
            local g = New("UIGradient", { Parent = rootStroke, Rotation = 45 })
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Mix(C.Accent, C.Text, 0.25)),
                ColorSequenceKeypoint.new(0.34, C.Stroke),
                ColorSequenceKeypoint.new(0.68, C.Stroke),
                ColorSequenceKeypoint.new(1, Mix(C.AccentAlt, C.Text, 0.2)),
            })
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(0.36, 0.68),
                NumberSequenceKeypoint.new(0.68, 0.68),
                NumberSequenceKeypoint.new(1, 0.25),
            })
        end
        Shadow(Root, { Blur = 42, Transparency = 0.32, Offset = UDim2.fromOffset(0, 12) })
        local rootScale = Scale(Root, 1)

        -- Ambient aurora: stacked low-alpha discs build a true soft radial glow (no opaque blob),
        -- wrapped with a rotating arc ring, an expanding sonar ring and slow organic drift.
        local function circleFrame(parent, diameter, color, transparency, zIndex)
            local circle = New("Frame", {
                Parent = parent, BackgroundColor3 = color, BackgroundTransparency = transparency,
                BorderSizePixel = 0, Position = UDim2.fromScale(0.5, 0.5),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(diameter, diameter), ZIndex = zIndex or 1,
            })
            Corner(circle, math.floor(diameter / 2))
            return circle
        end
        local GLOW_LAYERS = {
            { 1.00, 0.030 }, { 0.90, 0.035 }, { 0.80, 0.040 }, { 0.70, 0.048 },
            { 0.60, 0.056 }, { 0.50, 0.066 }, { 0.40, 0.078 }, { 0.30, 0.092 },
        }
        local function makeGlow(color, colorAlt, position, size, driftTo, strength)
            local holder = New("Frame", {
                Parent = Root, Name = "AmbientOrb", BackgroundTransparency = 1, BorderSizePixel = 0,
                Position = position, Size = UDim2.fromOffset(size, size), ZIndex = 1,
            })
            local gain = (strength or 1) * 1.35
            for index, layer in ipairs(GLOW_LAYERS) do
                local t = (index - 1) / (#GLOW_LAYERS - 1)
                local tint = Mix(color, colorAlt, t * 0.75)
                if index >= #GLOW_LAYERS - 1 then
                    tint = Mix(tint, C.Text, 0.12)
                end
                local alpha = math.min(0.94, layer[2] * gain)
                circleFrame(holder, math.floor(size * layer[1]), tint, 1 - alpha, 1)
            end
            local ringSize = math.floor(size * 0.78)
            local spinRing = New("Frame", {
                Parent = holder, BackgroundTransparency = 1, BorderSizePixel = 0,
                Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(ringSize, ringSize), ZIndex = 2,
            })
            Corner(spinRing, math.floor(ringSize / 2))
            local ring = New("UIStroke", {
                Parent = spinRing, Color = colorAlt, Thickness = 1.6,
                Transparency = 0.34, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            })
            do
                local g = New("UIGradient", { Parent = ring })
                g.Color = ColorSequence.new(colorAlt, color)
                g.Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.05),
                    NumberSequenceKeypoint.new(0.35, 0.3),
                    NumberSequenceKeypoint.new(0.7, 0.88),
                    NumberSequenceKeypoint.new(1, 1),
                })
            end
            local pulseRing = New("Frame", {
                Parent = holder, BackgroundTransparency = 1, BorderSizePixel = 0,
                Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(ringSize, ringSize), ZIndex = 2,
            })
            Corner(pulseRing, math.floor(ringSize / 2))
            local pulseStroke = New("UIStroke", {
                Parent = pulseRing, Color = color, Thickness = 1.2,
                Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            })
            local holderScale = Scale(holder, 1)
            local pulseScale = Scale(pulseRing, 0.55)
            if T.AnimationsEnabled() then
                LoopTween(holder, 8.5, { Position = driftTo }, EASE_SINE, true)
                LoopTween(holderScale, 6.2, { Scale = 1.09 }, EASE_SINE, true)
                LoopTween(pulseScale, 4.2, { Scale = 1.12 }, EASE_SINE, true)
                LoopTween(pulseStroke, 4.2, { Transparency = 1 }, EASE_SINE, true)
                TweenService:Create(spinRing, TweenInfo.new(22, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false), { Rotation = 360 }):Play()
            end
            return holder
        end
        makeGlow(C.Accent, C.AccentAlt, UDim2.fromOffset(-150, -150), 350, UDim2.fromOffset(-96, -108), 1.0)
        makeGlow(C.AccentBlue, C.AccentAlt, UDim2.new(1, -190, 1, -200), 330, UDim2.new(1, -140, 1, -152), 1.0)
        makeGlow(C.AccentAlt, C.Accent, UDim2.new(1, -150, 0, 84), 250, UDim2.new(1, -116, 0, 116), 0.9)
        makeGlow(C.Accent, C.AccentBlue, UDim2.fromOffset(-110, 1, -120), 210, UDim2.fromOffset(-70, 1, -86), 0.8)
        -- Floating sparks tied to the accent palette.
        local sparkSpecs = {
            { 0.12, 0.30, 5, 0.55, 3.4 }, { 0.26, 0.72, 4, 0.5, 4.3 },
            { 0.44, 0.86, 5, 0.58, 3.9 }, { 0.78, 0.16, 4, 0.5, 4.6 },
            { 0.90, 0.58, 6, 0.6, 3.6 }, { 0.66, 0.92, 4, 0.48, 4.1 },
            { 0.36, 0.10, 3, 0.45, 4.8 }, { 0.56, 0.62, 3, 0.5, 5.1 },
        }
        for index, spec in ipairs(sparkSpecs) do
            local spark = circleFrame(Root, spec[3], index % 2 == 0 and C.AccentAlt or C.Accent, spec[4], 2)
            spark.Position = UDim2.fromScale(spec[1], spec[2])
            spark.AnchorPoint = Vector2.new(0.5, 0.5)
            if T.AnimationsEnabled() then
                local sScale = Scale(spark, 1)
                local info = TweenInfo.new(spec[5], Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
                TweenService:Create(spark, info, { Position = UDim2.fromScale(spec[1] + 0.01, spec[2] - 0.03) }):Play()
                TweenService:Create(spark, info, { BackgroundTransparency = math.min(0.96, spec[4] + 0.28) }):Play()
                TweenService:Create(sScale, info, { Scale = 1.6 }):Play()
            end
        end

        local Header = New("Frame", {
            Name = "Header", Parent = Root, BackgroundColor3 = C.Top, BackgroundTransparency = 0.12,
            BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, Win.HeaderHeight), ZIndex = 5,
            ClipsDescendants = true,
        })
        Win.Header = Header
        local headerTint = New("UIGradient", { Parent = Header, Rotation = 90 })
        headerTint.Color = ColorSequence.new(C.Top, Mix(C.Top, C.Bg, 0.35))

        local sheen = New("Frame", {
            Parent = Header, BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.93,
            BorderSizePixel = 0, Position = UDim2.fromOffset(-170, 0),
            Size = UDim2.fromOffset(120, Win.HeaderHeight), Rotation = 20, ZIndex = 6,
        })
        do
            local g = New("UIGradient", { Parent = sheen, Rotation = 0 })
            g.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.55),
                NumberSequenceKeypoint.new(1, 1),
            })
        end
        if T.AnimationsEnabled() then
            local info = TweenInfo.new(2.4, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, false, 2.2)
            TweenService:Create(sheen, info, { Position = UDim2.fromOffset(Win.Width + 90, 0) }):Play()
        else
            sheen.Visible = false
        end

        local headerDivider = New("Frame", {
            Parent = Header, BackgroundColor3 = C.Stroke, BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), ZIndex = 7,
        })
        do
            local g = New("UIGradient", { Parent = headerDivider, Rotation = 0 })
            g.Color = ColorSequence.new(Mix(C.Accent, C.Stroke, 0.55), C.Stroke)
            g.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.45),
                NumberSequenceKeypoint.new(0.45, 0.35),
                NumberSequenceKeypoint.new(1, 0.85),
            })
        end

        -- Real MM2 logo badge (assets/images/mm2_logo.png), round with a live accent halo.
        local logoGlow = New("Frame", {
            Parent = Header, BackgroundColor3 = C.Accent, BackgroundTransparency = 0.78, BorderSizePixel = 0,
            Position = UDim2.fromOffset(5, 1), Size = UDim2.fromOffset(52, 52), ZIndex = 2,
        })
        Corner(logoGlow, 26)
        local logoGlowScale = Scale(logoGlow, 1)
        if T.AnimationsEnabled() then
            LoopTween(logoGlowScale, 2.2, { Scale = 1.12 }, EASE_SINE, true)
            LoopTween(logoGlow, 2.2, { BackgroundTransparency = 0.9 }, EASE_SINE, true)
        end
        local logo = New("Frame", {
            Parent = Header, BackgroundColor3 = C.Bg, BorderSizePixel = 0,
            Position = UDim2.fromOffset(11, 7), Size = UDim2.fromOffset(40, 40), ZIndex = 3,
            ClipsDescendants = false,
        })
        Corner(logo, 20)
        Gradient(logo, Mix(C.CardHover, C.Accent, 0.25), C.Bg, 45)
        Stroke(logo, C.Accent, 1.6, 0.15)
        local logoScale = Scale(logo, 1)
        Shadow(logo, { Blur = 14, Transparency = 0.65, Color = C.Accent, Offset = UDim2.fromOffset(0, 2) })
        local logoUrl = AssetUrl("images/mm2_logo.png")
        if logoUrl ~= "" then
            New("ImageLabel", {
                Parent = logo, BackgroundTransparency = 1, BorderSizePixel = 0,
                Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(38, 38), Image = logoUrl, ImageColor3 = Color3.fromRGB(255, 255, 255),
                ScaleType = Enum.ScaleType.Fit, ZIndex = 4,
            })
        else
            local logoText = New("TextLabel", {
                Parent = logo, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
                Font = FONT.Black, TextSize = 12, TextColor3 = C.Accent, Text = "MM2", ZIndex = 4,
            })
            Gradient(logoText, C.Accent, C.AccentAlt, 35)
        end
        logo.MouseEnter:Connect(function()
            Tween(logoScale, 0.16, { Scale = 1.08 }, EASE_BACK)
        end)
        logo.MouseLeave:Connect(function()
            Tween(logoScale, 0.16, { Scale = 1 }, EASE_OUT)
        end)

        local brandText = tostring(opts.Title or V.Brand or "MM2 Fucker By psych0pat3")
        local titleLabel = New("TextLabel", {
            Parent = Header, BackgroundTransparency = 1, Position = UDim2.fromOffset(60, 8),
            Size = UDim2.fromOffset(250, 20), Font = FONT.Bold, TextSize = 15, TextColor3 = C.Text,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = brandText, ZIndex = 4,
        })
        local subDot = New("Frame", {
            Parent = Header, BackgroundColor3 = C.Accent, BorderSizePixel = 0,
            Position = UDim2.fromOffset(60, 32), Size = UDim2.fromOffset(5, 5), ZIndex = 4,
        })
        Corner(subDot, 3)
        local subLabel = New("TextLabel", {
            Parent = Header, BackgroundTransparency = 1, Position = UDim2.fromOffset(70, 27),
            Size = UDim2.fromOffset(300, 15), Font = FONT.Medium, TextSize = 10, TextColor3 = C.Sub,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = tostring(opts.Subtitle or "Murder Mystery 2 cheat suite"), ZIndex = 4,
        })

        local keyHintPill = New("Frame", {
            Parent = Header, BackgroundColor3 = C.Card, BackgroundTransparency = 0.3, BorderSizePixel = 0,
            Position = UDim2.new(1, -78, 0, 14), AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.fromOffset(126, 26), ZIndex = 4,
        })
        Corner(keyHintPill, 13)
        Stroke(keyHintPill, C.Stroke, 1, 0.45)
        local keyDot = New("Frame", {
            Parent = keyHintPill, BackgroundColor3 = C.Accent, BorderSizePixel = 0,
            Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
            Size = UDim2.fromOffset(6, 6), ZIndex = 5,
        })
        Corner(keyDot, 3)
        local keyHint = New("TextLabel", {
            Parent = keyHintPill, BackgroundTransparency = 1, Position = UDim2.fromOffset(21, 0),
            Size = UDim2.new(1, -29, 1, 0), Font = FONT.Medium, TextSize = 9, TextColor3 = C.Sub,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            Text = "", ZIndex = 5,
        })
        Win.KeyHint = keyHint
        Win.KeyHintPill = keyHintPill

        local function iconBar(parent, w, h, rot)
            local b = New("Frame", {
                Parent = parent, BackgroundColor3 = C.Sub, BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(w, h), Rotation = rot or 0, ZIndex = 5,
            })
            Corner(b, math.floor(math.min(w, h) / 2))
            return b
        end
        local function iconButton(xOffset, kind)
            local btn = New("TextButton", {
                Parent = Header, BackgroundColor3 = C.Card, BackgroundTransparency = 0.3,
                BorderSizePixel = 0, AutoButtonColor = false,
                Position = UDim2.new(1, xOffset, 0, 13), Size = UDim2.fromOffset(28, 28),
                Text = "", ZIndex = 4,
            })
            Corner(btn, 10)
            local st = Stroke(btn, C.Stroke, 1, 0.45)
            local sc = Scale(btn, 1)
            local bars = {}
            if kind == "close" then
                bars.x1 = iconBar(btn, 11, 2, 45)
                bars.x2 = iconBar(btn, 11, 2, -45)
            else
                bars.h = iconBar(btn, 10, 2, 0)
                bars.v = iconBar(btn, 2, 10, 0)
                bars.v.Visible = false
            end
            local function setBars(color)
                for _, b in pairs(bars) do
                    b.BackgroundColor3 = color
                end
            end
            btn.MouseEnter:Connect(function()
                if kind == "close" then
                    Tween(btn, 0.14, { BackgroundColor3 = C.Red, BackgroundTransparency = 0 }, EASE_OUT)
                    Tween(st, 0.14, { Color = C.Red, Transparency = 0.2 }, EASE_OUT)
                    setBars(Color3.fromRGB(255, 255, 255))
                else
                    Tween(btn, 0.14, { BackgroundColor3 = C.CardHover, BackgroundTransparency = 0.1 }, EASE_OUT)
                    Tween(st, 0.14, { Color = C.Accent, Transparency = 0.5 }, EASE_OUT)
                    setBars(C.Accent)
                end
                Tween(sc, 0.14, { Scale = 1.08 }, EASE_OUT)
            end)
            btn.MouseLeave:Connect(function()
                Tween(btn, 0.16, { BackgroundColor3 = C.Card, BackgroundTransparency = 0.3 }, EASE_OUT)
                Tween(st, 0.16, { Color = C.Stroke, Transparency = 0.45 }, EASE_OUT)
                setBars(C.Sub)
                Tween(sc, 0.16, { Scale = 1 }, EASE_OUT)
            end)
            btn.MouseButton1Down:Connect(function()
                Tween(sc, 0.07, { Scale = 0.92 }, EASE_SOFT)
            end)
            btn.MouseButton1Up:Connect(function()
                Tween(sc, 0.14, { Scale = 1.06 }, EASE_BACK)
            end)
            return btn, bars
        end
        local minBtn, minBars = iconButton(-72, "min")
        local closeBtn = iconButton(-40, "close")

        local dragging, dragStart = false, nil
        local dragConns = {}
        local function stopDrag()
            dragging, dragStart = false, nil
            for _, c in ipairs(dragConns) do
                c:Disconnect()
            end
            table.clear(dragConns)
        end
        Header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = { Input = input.Position, Pos = Root.Position }
                local moveConn = UIS.InputChanged:Connect(function(moveInput)
                    if not dragging or not dragStart then
                        return
                    end
                    if moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch then
                        local delta = moveInput.Position - dragStart.Input
                        Root.Position = UDim2.new(
                            dragStart.Pos.X.Scale, dragStart.Pos.X.Offset + delta.X,
                            dragStart.Pos.Y.Scale, dragStart.Pos.Y.Offset + delta.Y
                        )
                    end
                end)
                local endConn = UIS.InputEnded:Connect(function(endInput)
                    if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
                        stopDrag()
                    end
                end)
                dragConns[#dragConns + 1] = moveConn
                dragConns[#dragConns + 1] = endConn
            end
        end)

        local Sidebar = New("Frame", {
            Name = "Sidebar", Parent = Root, BackgroundColor3 = C.Side, BackgroundTransparency = 0.35,
            BorderSizePixel = 0, Position = UDim2.fromOffset(0, Win.HeaderHeight),
            Size = UDim2.new(0, Win.SidebarWidth, 1, -Win.HeaderHeight), ZIndex = 3,
        })
        Win.Sidebar = Sidebar
        do
            local g = New("UIGradient", { Parent = Sidebar, Rotation = 90 })
            g.Color = ColorSequence.new(Mix(C.Side, C.BgTop, 0.25), C.Side)
        end
        New("UIListLayout", {
            Parent = Sidebar,
            Padding = UDim.new(0, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
        })
        Pad(Sidebar, 10, 10, 10, 10)
        local sideLine = New("Frame", {
            Parent = Root, BackgroundColor3 = C.Stroke, BorderSizePixel = 0,
            Position = UDim2.fromOffset(Win.SidebarWidth - 1, Win.HeaderHeight),
            Size = UDim2.new(0, 1, 1, -Win.HeaderHeight), ZIndex = 4,
        })
        FadeGradient(sideLine, C.Stroke, { { 0, 0.75 }, { 0.5, 0.4 }, { 1, 0.8 } }, 90)

        local Content = New("Frame", {
            Name = "Content", Parent = Root, BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.fromOffset(Win.SidebarWidth, Win.HeaderHeight),
            Size = UDim2.new(1, -Win.SidebarWidth, 1, -Win.HeaderHeight), ZIndex = 3,
        })
        Win.Content = Content

        -- Crisp inner rim drawn above everything so the window edge reads as one glass panel.
        local rim = New("Frame", {
            Parent = Root, BackgroundTransparency = 1, BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1), ZIndex = 500, Active = false,
        })
        Corner(rim, 24)
        New("UIStroke", {
            Parent = rim, Color = Color3.fromRGB(255, 255, 255), Thickness = 1,
            Transparency = 0.9, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })

        function Win:SetKeyHint(text)
            keyHint.Text = tostring(text or "")
        end

        function Win:ToggleVisible(force)
            local newState = force
            if newState == nil then
                newState = not Win.Visible
            end
            Win.VisibleToken = (Win.VisibleToken or 0) + 1
            local token = Win.VisibleToken
            Win.Visible = newState
            if newState then
                Screen.Enabled = true
                if T.AnimationsEnabled() then
                    Root.GroupTransparency = 1
                    rootScale.Scale = 0.93
                    Tween(Root, 0.22, { GroupTransparency = 0 }, EASE_OUT)
                    Tween(rootScale, 0.3, { Scale = 1 }, EASE_BACK)
                else
                    Root.GroupTransparency = 0
                    rootScale.Scale = 1
                end
            else
                if Win.ActivePopup then
                    Win.ActivePopup.Close()
                end
                if Win.ActiveKeybind then
                    Win.ActiveKeybind.Listening = false
                    Win.ActiveKeybind:Refresh()
                    Win.ActiveKeybind = nil
                    Win.IsCapturing = false
                end
                if T.AnimationsEnabled() then
                    Tween(Root, 0.16, { GroupTransparency = 1 }, EASE_SOFT)
                    Tween(rootScale, 0.16, { Scale = 0.94 }, EASE_SOFT)
                    task.delay(0.17, function()
                        if not Win.Destroyed and Win.VisibleToken == token and not Win.Visible then
                            Screen.Enabled = false
                        end
                    end)
                else
                    Screen.Enabled = false
                end
            end
            return newState
        end

        function Win:Destroy()
            Win.Destroyed = true
            Win.IsCapturing = false
            stopDrag()
            for _, c in ipairs(Win.Cleanup) do
                pcall(function()
                    c:Disconnect()
                end)
            end
            table.clear(Win.Cleanup)
            if Screen then
                pcall(function()
                    Screen:Destroy()
                end)
            end
        end

        minBtn.Activated:Connect(function()
            Win.Minimized = not Win.Minimized
            if Win.Minimized then
                minBars.v.Visible = true
                Win.KeyHintPill.Visible = false
                if T.AnimationsEnabled() then
                    local tok = Win.VisibleToken
                    Tween(Root, 0.22, { Size = UDim2.fromOffset(380, Win.HeaderHeight) }, EASE_OUT)
                    task.delay(0.23, function()
                        if Win.Destroyed or not Win.Minimized or Win.VisibleToken ~= tok then
                            return
                        end
                        Content.Visible = false
                        Sidebar.Visible = false
                    end)
                else
                    Content.Visible = false
                    Sidebar.Visible = false
                    Root.Size = UDim2.fromOffset(380, Win.HeaderHeight)
                end
            else
                minBars.v.Visible = false
                Win.KeyHintPill.Visible = true
                Content.Visible = true
                Sidebar.Visible = true
                Tween(Root, 0.24, { Size = UDim2.fromOffset(Win.Width, Win.Height) }, EASE_BACK)
            end
            if Win.ActivePopup then
                Win.ActivePopup.Close()
            end
        end)
        closeBtn.Activated:Connect(function()
            Win:ToggleVisible(false)
        end)

        function Win:Tab(tabOpts)
            tabOpts = tabOpts or {}
            local title = tostring(tabOpts.Title or "Tab")
            local Tab = { Window = Win, Title = title, Order = #Win.Tabs + 1 }

            local btn = New("TextButton", {
                Parent = Sidebar, BackgroundTransparency = 1, BorderSizePixel = 0,
                AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 36),
                Text = "", LayoutOrder = Tab.Order, ZIndex = 4,
            })
            Corner(btn, 12)
            local hoverBg = New("Frame", {
                Parent = btn, BackgroundColor3 = C.Card, BackgroundTransparency = 1,
                BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1,
            })
            Corner(hoverBg, 12)
            local selBg = New("Frame", {
                Parent = btn, BackgroundColor3 = C.Accent, BackgroundTransparency = 1,
                BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2,
            })
            Corner(selBg, 12)
            Gradient(selBg, C.Accent, C.AccentAlt, 0)
            local selStroke = New("UIStroke", {
                Parent = selBg, Color = C.Accent, Thickness = 1, Transparency = 1,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            })
            local iconBg = New("Frame", {
                Parent = btn, BackgroundColor3 = Mix(C.CardHover, C.Text, 0.02), BorderSizePixel = 0,
                Position = UDim2.fromOffset(7, 5), Size = UDim2.fromOffset(26, 26), ZIndex = 3,
            })
            Corner(iconBg, 9)
            local iconStroke = Stroke(iconBg, C.Stroke, 1, 0.4)
            local iconActive = New("Frame", {
                Parent = iconBg, BackgroundColor3 = C.Accent, BackgroundTransparency = 1,
                BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 4,
            })
            Corner(iconActive, 9)
            Gradient(iconActive, C.Accent, C.AccentAlt, 45)
            local iconUrl = AssetUrl(TAB_ICONS[title] or "icons/misc.png")
            local iconTint
            local ICON_WHITE = Color3.fromRGB(255, 255, 255)
            if iconUrl ~= "" then
                iconTint = New("ImageLabel", {
                    Parent = iconBg, BackgroundTransparency = 1, BorderSizePixel = 0,
                    Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
                    Size = UDim2.fromOffset(19, 19), Image = iconUrl, ImageColor3 = ICON_WHITE,
                    ImageTransparency = 0, ScaleType = Enum.ScaleType.Fit, ZIndex = 5,
                })
            else
                iconTint = New("TextLabel", {
                    Parent = iconBg, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
                    Font = FONT.Bold, TextSize = 11, TextColor3 = ICON_WHITE, TextTransparency = 0.12,
                    Text = string.upper(title:sub(1, 1)), ZIndex = 5,
                })
            end
            -- Every tab icon stays pure white on every state; only opacity changes so the
            -- active tab is crisp white on the accent pill instead of dark.
            local function tweenIcon(duration, alpha, style)
                if iconTint:IsA("ImageLabel") then
                    Tween(iconTint, duration, { ImageTransparency = alpha }, style)
                else
                    Tween(iconTint, duration, { TextTransparency = alpha }, style)
                end
            end
            local label = New("TextLabel", {
                Parent = btn, BackgroundTransparency = 1, Position = UDim2.fromOffset(41, 0),
                Size = UDim2.new(1, -53, 1, 0), Font = FONT.Medium, TextSize = 11,
                TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
                Text = title, ZIndex = 5,
            })
            local indicator = New("Frame", {
                Parent = btn, BackgroundColor3 = C.AccentAlt, BorderSizePixel = 0,
                Position = UDim2.new(1, -12, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(5, 5), ZIndex = 6, BackgroundTransparency = 1,
            })
            Corner(indicator, 3)
            local indicatorScale = Scale(indicator, 0.4)
            local iconScale = Scale(iconBg, 1)
            -- Keep the legacy field names used by tooling and probes.
            Tab.TabButton = btn
            Tab.TabIndicator = indicator

            local layer = New("CanvasGroup", {
                Parent = Content, BackgroundTransparency = 1, BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 0),
                GroupTransparency = 0, Visible = false, ZIndex = 3,
            })
            local page = New("ScrollingFrame", {
                Parent = layer, BackgroundTransparency = 1, BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 0),
                ScrollBarThickness = 3, ScrollBarImageColor3 = Mix(C.Stroke, C.Text, 0.15),
                ScrollBarImageTransparency = 0.25,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Visible = true, Active = true,
            })
            New("UIListLayout", {
                Parent = page, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
            })
            Pad(page, 10, 10, 24, 14)
            Tab.Page = page
            Tab.Layer = layer
            Win.Tabs[#Win.Tabs + 1] = Tab

            local function paintTab()
                local selected = Win.CurrentTab == Tab
                Tween(selBg, 0.18, { BackgroundTransparency = selected and 0.84 or 1 }, EASE_OUT)
                Tween(selStroke, 0.18, { Transparency = selected and 0.5 or 1 }, EASE_OUT)
                Tween(iconActive, 0.18, { BackgroundTransparency = selected and 0 or 1 }, EASE_OUT)
                Tween(iconBg, 0.18, { BackgroundColor3 = selected and Mix(C.CardHover, C.Accent, 0.25) or Mix(C.CardHover, C.Text, 0.02) }, EASE_OUT)
                Tween(iconStroke, 0.18, { Color = selected and C.Accent or C.Stroke, Transparency = selected and 0.2 or 0.4 }, EASE_OUT)
                tweenIcon(0.18, 0, EASE_OUT)
                Tween(label, 0.16, { TextColor3 = selected and C.Text or C.Sub }, EASE_OUT)
                Tween(indicator, 0.18, { BackgroundTransparency = selected and 0 or 1 }, EASE_OUT)
                Tween(indicatorScale, 0.26, { Scale = selected and 1 or 0.4 }, EASE_BACK)
                if selected then
                    label.Font = FONT.Bold
                else
                    label.Font = FONT.Medium
                end
            end
            Tab.Paint = paintTab
            paintTab()

            btn.MouseEnter:Connect(function()
                if Win.CurrentTab ~= Tab then
                    Tween(hoverBg, 0.16, { BackgroundTransparency = 0.45 }, EASE_OUT)
                    Tween(iconScale, 0.2, { Scale = 1.1 }, EASE_BACK)
                    tweenIcon(0.16, 0, EASE_OUT)
                    Tween(label, 0.16, { TextColor3 = C.Text }, EASE_OUT)
                end
            end)
            btn.MouseLeave:Connect(function()
                Tween(hoverBg, 0.18, { BackgroundTransparency = 1 }, EASE_OUT)
                Tween(iconScale, 0.18, { Scale = 1 }, EASE_OUT)
                if Win.CurrentTab ~= Tab then
                    Tween(label, 0.16, { TextColor3 = C.Sub }, EASE_OUT)
                end
            end)
            btn.MouseButton1Down:Connect(function()
                Tween(iconScale, 0.08, { Scale = 0.92 }, EASE_SOFT)
            end)
            btn.MouseButton1Up:Connect(function()
                Tween(iconScale, 0.16, { Scale = 1.06 }, EASE_BACK)
            end)
            btn.Activated:Connect(function()
                Win:SelectTab(Tab)
            end)
            Tab.BindVisual = paintTab
            Tab.IsSelected = function()
                return Win.CurrentTab == Tab
            end

            local function card(height)
                local row = New("Frame", {
                    Parent = page, BackgroundColor3 = C.Card, BackgroundTransparency = 0.04,
                    BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, height),
                })
                Corner(row, 14)
                local rowStroke = Stroke(row, C.Stroke, 1, 0.6)
                local edge = New("Frame", {
                    Parent = row, BackgroundColor3 = C.Accent, BackgroundTransparency = 1,
                    BorderSizePixel = 0, Position = UDim2.new(0, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(3, 22), ZIndex = 2,
                })
                Corner(edge, 2)
                Gradient(edge, C.Accent, C.AccentAlt, 90)
                Shadow(row, { Blur = 10, Transparency = 0.82, Offset = UDim2.fromOffset(0, 3) })
                row.MouseEnter:Connect(function()
                    Tween(row, 0.16, { BackgroundColor3 = C.CardHover }, EASE_OUT)
                    Tween(rowStroke, 0.16, { Color = Mix(C.Stroke, C.Accent, 0.55), Transparency = 0.35 }, EASE_OUT)
                    Tween(edge, 0.16, { BackgroundTransparency = 0.15 }, EASE_OUT)
                end)
                row.MouseLeave:Connect(function()
                    Tween(row, 0.18, { BackgroundColor3 = C.Card }, EASE_OUT)
                    Tween(rowStroke, 0.18, { Color = C.Stroke, Transparency = 0.6 }, EASE_OUT)
                    Tween(edge, 0.18, { BackgroundTransparency = 1 }, EASE_OUT)
                end)
                return row, rowStroke
            end

            function Tab:Header(titleText, subtitle)
                local holder = New("Frame", {
                    Parent = page, BackgroundTransparency = 1, BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 44),
                })
                New("TextLabel", {
                    Parent = holder, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 0),
                    Size = UDim2.new(1, -48, 0, 23), Font = FONT.Black, TextSize = 18,
                    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = titleText,
                })
                New("TextLabel", {
                    Parent = holder, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 24),
                    Size = UDim2.new(1, -48, 0, 15), Font = FONT.Medium, TextSize = 10,
                    TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd, Text = subtitle or "",
                })
                local badge = New("Frame", {
                    Parent = holder, BackgroundColor3 = C.Accent, BackgroundTransparency = 0.86,
                    BorderSizePixel = 0, Position = UDim2.new(1, -40, 0, 4),
                    Size = UDim2.fromOffset(40, 40),
                })
                Corner(badge, 13)
                Stroke(badge, C.Accent, 1, 0.55)
                Gradient(badge, Mix(C.Accent, C.Bg, 0.82), Mix(C.Accent, C.Bg, 0.94), 90)
                local badgeIcon = AssetUrl(TAB_ICONS[tostring(titleText)] or "icons/misc.png")
                if badgeIcon ~= "" then
                    New("ImageLabel", {
                        Parent = badge, BackgroundTransparency = 1, BorderSizePixel = 0,
                        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
                        Size = UDim2.fromOffset(24, 24), Image = badgeIcon,
                        ImageColor3 = Color3.fromRGB(255, 255, 255), ImageTransparency = 0,
                        ScaleType = Enum.ScaleType.Fit, ZIndex = 2,
                    })
                else
                    New("TextLabel", {
                        Parent = badge, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
                        Font = FONT.Black, TextSize = 15, TextColor3 = Color3.fromRGB(255, 255, 255),
                        Text = string.upper(tostring(titleText):sub(1, 1)),
                    })
                end
                return holder
            end

            function Tab:Section(titleText)
                local upper = string.upper(tostring(titleText or ""))
                local holder = New("Frame", {
                    Parent = page, BackgroundTransparency = 1, BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 24),
                })
                local bar = New("Frame", {
                    Parent = holder, BackgroundColor3 = C.Accent, BorderSizePixel = 0,
                    Position = UDim2.fromOffset(2, 6), Size = UDim2.fromOffset(3, 12),
                })
                Corner(bar, 2)
                Gradient(bar, C.Accent, C.AccentAlt, 90)
                local titleLabel = New("TextLabel", {
                    Parent = holder, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
                    Size = UDim2.fromOffset(300, 24), Font = FONT.Bold, TextSize = 10,
                    TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left, Text = upper,
                })
                local lineX = 12 + TextWidth(upper, 10, FONT.Bold) + 10
                local line = New("Frame", {
                    Parent = holder, BackgroundColor3 = C.Stroke, BorderSizePixel = 0,
                    Position = UDim2.fromOffset(lineX, 12), Size = UDim2.new(1, -lineX, 0, 1),
                })
                FadeGradient(line, C.Stroke, { { 0, 0.35 }, { 1, 1 } }, 0)
                return holder
            end

            function Tab:Divider()
                local line = New("Frame", {
                    Parent = page, BackgroundColor3 = C.Stroke, BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 1),
                })
                FadeGradient(line, C.Stroke, { { 0, 0.7 }, { 0.5, 0.35 }, { 1, 0.7 } }, 0)
                return line
            end

            function Tab:Label(text, color)
                local holder = New("Frame", {
                    Parent = page, BackgroundColor3 = Mix(C.Card, C.Bg, 0.35),
                    BackgroundTransparency = 0.35, BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                })
                Corner(holder, 11)
                local holderStroke = Stroke(holder, C.Stroke, 1, 0.65)
                local dot = New("Frame", {
                    Parent = holder, BackgroundColor3 = color or C.Accent, BorderSizePixel = 0,
                    Position = UDim2.fromOffset(11, 11), Size = UDim2.fromOffset(5, 5), ZIndex = 2,
                })
                Corner(dot, 3)
                Gradient(dot, C.Accent, C.AccentAlt, 45)
                Pad(holder, 9, 12, 9, 23)
                local label = New("TextLabel", {
                    Parent = holder, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 0),
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    Font = FONT.Medium, TextSize = 10, TextColor3 = color or C.Sub,
                    TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Text = text,
                })
                local function sync()
                    local hasText = label.Text ~= nil and label.Text ~= ""
                    holder.Visible = hasText
                    if hasText then
                        holder.AutomaticSize = Enum.AutomaticSize.Y
                        holder.Size = UDim2.new(1, 0, 0, 0)
                    else
                        holder.AutomaticSize = Enum.AutomaticSize.None
                        holder.Size = UDim2.new(1, 0, 0, 0)
                    end
                end
                label:GetPropertyChangedSignal("Text"):Connect(sync)
                sync()
                return label
            end

            local ROW_H = 50

            -- Locked widget: dim overlay with a padlock pill, blocks all pointer input.
            local function applyLock(row, Widget, w)
                if not w.Locked then
                    return
                end
                Widget.Locked = true
                local overlay = New("Frame", {
                    Parent = row, Name = "LockOverlay", BackgroundColor3 = C.Bg, BackgroundTransparency = 0.45,
                    BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 25, Active = true,
                })
                Corner(overlay, 12)
                local pill = New("Frame", {
                    Parent = overlay, BackgroundColor3 = C.Card, BackgroundTransparency = 0.05,
                    BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
                    Size = UDim2.fromOffset(72, 24), ZIndex = 26,
                })
                Corner(pill, 8)
                Stroke(pill, C.Stroke, 1, 0.3)
                New("Frame", {
                    Parent = pill, BackgroundColor3 = C.Sub, BorderSizePixel = 0,
                    Position = UDim2.fromOffset(10, 4), Size = UDim2.fromOffset(10, 2), ZIndex = 27,
                })
                New("Frame", {
                    Parent = pill, BackgroundColor3 = C.Sub, BorderSizePixel = 0,
                    Position = UDim2.fromOffset(10, 5), Size = UDim2.fromOffset(2, 5), ZIndex = 27,
                })
                New("Frame", {
                    Parent = pill, BackgroundColor3 = C.Sub, BorderSizePixel = 0,
                    Position = UDim2.fromOffset(18, 5), Size = UDim2.fromOffset(2, 5), ZIndex = 27,
                })
                local body = New("Frame", {
                    Parent = pill, BackgroundColor3 = C.Sub, BorderSizePixel = 0,
                    Position = UDim2.fromOffset(8, 10), Size = UDim2.fromOffset(14, 10), ZIndex = 27,
                })
                Corner(body, 2)
                New("Frame", {
                    Parent = body, BackgroundColor3 = C.Card, BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(3, 4), ZIndex = 28,
                })
                New("TextLabel", {
                    Parent = pill, BackgroundTransparency = 1, Position = UDim2.fromOffset(22, 0),
                    Size = UDim2.new(1, -24, 1, 0), Font = FONT.Bold, TextSize = 9,
                    TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Center,
                    Text = "LOCKED", ZIndex = 28,
                })
            end

            function Tab:Toggle(w)
                local value = w.Value == true
                local row = card(ROW_H)
                New("TextLabel", {
                    Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 8),
                    Size = UDim2.new(1, -122, 0, 17), Font = FONT.Bold, TextSize = 12,
                    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = w.Title or "",
                })
                New("TextLabel", {
                    Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 26),
                    Size = UDim2.new(1, -122, 0, 14), Font = FONT.Medium, TextSize = 10,
                    TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd, Text = w.Desc or "",
                })
                local switch = New("TextButton", {
                    Parent = row, BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
                    Position = UDim2.new(1, -8, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
                    Size = UDim2.fromOffset(58, 34), ZIndex = 3,
                })
                local track = New("Frame", {
                    Parent = switch, BackgroundColor3 = Mix(C.Stroke, C.Bg, 0.25), BorderSizePixel = 0,
                    Position = UDim2.new(1, -8, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
                    Size = UDim2.fromOffset(42, 24),
                })
                Corner(track, 12)
                local trackStroke = Stroke(track, Mix(C.Stroke, C.Text, 0.12), 1, 0.4)
                local fill = New("Frame", {
                    Parent = track, BackgroundColor3 = C.Accent, BackgroundTransparency = 1,
                    BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2,
                })
                Corner(fill, 12)
                Gradient(fill, C.Accent, C.AccentAlt, 0)
                local knob = New("Frame", {
                    Parent = track, BackgroundColor3 = C.Text, BorderSizePixel = 0,
                    Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(18, 18), ZIndex = 3,
                })
                Corner(knob, 9)
                Shadow(knob, { Blur = 6, Transparency = 0.55, Offset = UDim2.fromOffset(0, 2) })
                local knobScale = Scale(knob, 1)
                local Widget = { Kind = "Toggle" }
                local function paint(animate)
                    local knobPos = UDim2.fromOffset(value and 21 or 3, 3)
                    local fillTrans = value and 0 or 1
                    local strokeColor = value and C.Accent or Mix(C.Stroke, C.Text, 0.12)
                    local strokeTrans = value and 0.6 or 0.4
                    if animate then
                        Tween(knob, 0.2, { Position = knobPos }, EASE_OUT)
                        Tween(knobScale, 0.24, { Scale = value and 1.08 or 1 }, EASE_BACK)
                        Tween(fill, 0.18, { BackgroundTransparency = fillTrans }, EASE_OUT)
                        Tween(trackStroke, 0.18, { Color = strokeColor, Transparency = strokeTrans }, EASE_OUT)
                    else
                        knob.Position = knobPos
                        fill.BackgroundTransparency = fillTrans
                        trackStroke.Color = strokeColor
                        trackStroke.Transparency = strokeTrans
                    end
                    Widget.Value = value
                end
                function Widget:Set(newValue, silent)
                    local v = newValue == true
                    if v == value then
                        paint(false)
                        return
                    end
                    value = v
                    paint(true)
                    if not silent and w.Callback then
                        task.spawn(w.Callback, value)
                    end
                end
                function Widget:Get()
                    return value
                end
                switch.MouseEnter:Connect(function()
                    Tween(knobScale, 0.14, { Scale = 1.12 }, EASE_OUT)
                end)
                switch.MouseLeave:Connect(function()
                    Tween(knobScale, 0.16, { Scale = 1 }, EASE_OUT)
                end)
                switch.Activated:Connect(function()
                    if w.Locked then
                        return
                    end
                    Widget:Set(not value)
                end)
                paint(false)
                applyLock(row, Widget, w)
                return Widget
            end

            function Tab:Slider(w)
                local minV = w.Min or 0
                local maxV = w.Max or 100
                local step = w.Step or 1
                local value = math.clamp(tonumber(w.Value) or minV, minV, maxV)
                local decimals = w.Decimals or 0
                local row = card(64)
                New("TextLabel", {
                    Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 7),
                    Size = UDim2.new(1, -114, 0, 17), Font = FONT.Bold, TextSize = 12,
                    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = w.Title or "",
                })
                New("TextLabel", {
                    Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 24),
                    Size = UDim2.new(1, -114, 0, 14), Font = FONT.Medium, TextSize = 10,
                    TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd, Text = w.Desc or "",
                })
                local valuePill = New("Frame", {
                    Parent = row, BackgroundColor3 = C.CardHover, BackgroundTransparency = 0.15,
                    BorderSizePixel = 0, Position = UDim2.new(1, -16, 0, 8),
                    AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(66, 21), ZIndex = 2,
                })
                Corner(valuePill, 10)
                Stroke(valuePill, C.Stroke, 1, 0.4)
                local valueLabel = New("TextLabel", {
                    Parent = valuePill, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
                    Font = FONT.Bold, TextSize = 10, TextColor3 = C.Accent,
                    TextXAlignment = Enum.TextXAlignment.Center, Text = "", ZIndex = 3,
                })
                local hit = New("TextButton", {
                    Parent = row, BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
                    Position = UDim2.fromOffset(10, 38), Size = UDim2.new(1, -20, 0, 22), ZIndex = 3,
                })
                local track = New("Frame", {
                    Parent = hit, BackgroundColor3 = Mix(C.Stroke, C.Bg, 0.2), BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(1, 0, 0, 5),
                })
                Corner(track, 3)
                local fill = New("Frame", {
                    Parent = track, BackgroundColor3 = C.Accent, BorderSizePixel = 0,
                    Size = UDim2.new(0, 0, 1, 0),
                })
                Corner(fill, 3)
                Gradient(fill, C.Accent, C.AccentAlt, 0)
                local knob = New("Frame", {
                    Parent = hit, BackgroundColor3 = C.Text, BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.fromOffset(14, 14), ZIndex = 4,
                })
                Corner(knob, 7)
                Stroke(knob, C.Accent, 2.5, 0.05)
                Shadow(knob, { Blur = 10, Transparency = 0.5, Color = C.Accent, Offset = UDim2.fromOffset(0, 2) })
                local knobScale = Scale(knob, 1)
                local Widget = { Kind = "Slider" }
                local function formatVal(v)
                    if decimals > 0 then
                        return string.format("%." .. decimals .. "f", v)
                    end
                    return tostring(math.floor(v + 0.5))
                end
                local function paint()
                    local alpha = maxV > minV and (value - minV) / (maxV - minV) or 0
                    fill.Size = UDim2.new(alpha, 0, 1, 0)
                    knob.Position = UDim2.new(alpha, 0, 0.5, 0)
                    valueLabel.Text = w.Format and w.Format(value) or formatVal(value)
                    Widget.Value = value
                end
                local function setFromX(x)
                    local abs = track.AbsolutePosition.X
                    local width = math.max(1, track.AbsoluteSize.X)
                    local alpha = math.clamp((x - abs) / width, 0, 1)
                    local raw = minV + (maxV - minV) * alpha
                    local stepped = math.floor(raw / step + 0.5) * step
                    stepped = math.clamp(stepped, minV, maxV)
                    if decimals == 0 then
                        stepped = math.floor(stepped + 0.5)
                    end
                    if stepped ~= value then
                        value = stepped
                        paint()
                        if w.Callback then
                            task.spawn(w.Callback, value)
                        end
                    end
                end
                local draggingSlider = false
                hit.MouseEnter:Connect(function()
                    Tween(knobScale, 0.14, { Scale = 1.22 }, EASE_OUT)
                end)
                hit.MouseLeave:Connect(function()
                    if not draggingSlider then
                        Tween(knobScale, 0.16, { Scale = 1 }, EASE_OUT)
                    end
                end)
                hit.InputBegan:Connect(function(input)
                    if w.Locked then
                        return
                    end
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        draggingSlider = true
                        Tween(knobScale, 0.14, { Scale = 1.32 }, EASE_OUT)
                        setFromX(input.Position.X)
                        local moveConn = UIS.InputChanged:Connect(function(moveInput)
                            if draggingSlider and (moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch) then
                                setFromX(moveInput.Position.X)
                            end
                        end)
                        local endConn
                        endConn = UIS.InputEnded:Connect(function(endInput)
                            if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
                                draggingSlider = false
                                Tween(knobScale, 0.18, { Scale = 1 }, EASE_OUT)
                                moveConn:Disconnect()
                                endConn:Disconnect()
                            end
                        end)
                        Win.Cleanup[#Win.Cleanup + 1] = moveConn
                        Win.Cleanup[#Win.Cleanup + 1] = endConn
                    end
                end)
                function Widget:Set(newValue, silent)
                    local v = math.clamp(tonumber(newValue) or minV, minV, maxV)
                    if decimals == 0 then
                        v = math.floor(v + 0.5)
                    end
                    local changed = v ~= value
                    value = v
                    paint()
                    if changed and not silent and w.Callback then
                        task.spawn(w.Callback, value)
                    end
                end
                function Widget:Get()
                    return value
                end
                paint()
                applyLock(row, Widget, w)
                return Widget
            end

            function Tab:Keybind(w)
                local value = tostring(w.Value or "None")
                local row = card(ROW_H)
                New("TextLabel", {
                    Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 8),
                    Size = UDim2.new(1, -146, 0, 17), Font = FONT.Bold, TextSize = 12,
                    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = w.Title or "",
                })
                New("TextLabel", {
                    Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 26),
                    Size = UDim2.new(1, -146, 0, 14), Font = FONT.Medium, TextSize = 10,
                    TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd, Text = w.Desc or "",
                })
                local btn = New("TextButton", {
                    Parent = row, BackgroundColor3 = C.CardHover, BackgroundTransparency = 0.1,
                    BorderSizePixel = 0, AutoButtonColor = false,
                    Position = UDim2.new(1, -14, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
                    Size = UDim2.fromOffset(102, 30), Font = FONT.Bold, TextSize = 11,
                    TextColor3 = C.Text, Text = value, ZIndex = 3,
                })
                Corner(btn, 10)
                local btnStroke = Stroke(btn, C.Stroke, 1, 0.35)
                local btnScale = Scale(btn, 1)
                local Widget = { Kind = "Keybind", Listening = false, KeyboardOnly = w.KeyboardOnly == true }
                local pulsing = false
                local pulseId = 0
                local function stopPulse()
                    if not pulsing and btnScale.Scale == 1 then
                        return
                    end
                    pulsing = false
                    pulseId = pulseId + 1
                    if btn.Parent then
                        Tween(btnScale, 0.15, { Scale = 1 }, EASE_OUT)
                    end
                end
                local function startPulse()
                    if pulsing or not Widget.Listening or not T.AnimationsEnabled() then
                        return
                    end
                    pulsing = true
                    pulseId = pulseId + 1
                    local id = pulseId
                    task.spawn(function()
                        local up = true
                        while pulsing and pulseId == id and Widget.Listening and not Win.Destroyed and btn.Parent do
                            Tween(btnScale, 0.32, { Scale = up and 1.04 or 1 }, EASE_SINE)
                            up = not up
                            task.wait(0.34)
                        end
                        if pulseId == id then
                            pulsing = false
                            if btn.Parent then
                                Tween(btnScale, 0.15, { Scale = 1 }, EASE_OUT)
                            end
                        end
                    end)
                end
                local function paint()
                    btn.Text = Widget.Listening and "Press a key..." or FormatKeyLabel(value)
                    btn.TextColor3 = Widget.Listening and C.Accent or C.Text
                    btnStroke.Color = Widget.Listening and C.Accent or C.Stroke
                    btnStroke.Transparency = Widget.Listening and 0.05 or 0.35
                    Widget.Value = value
                    if Widget.Listening then
                        startPulse()
                    else
                        stopPulse()
                    end
                end
                function Widget:Set(newValue, silent)
                    local nextValue = tostring(newValue or "None")
                    local changed = nextValue ~= Widget.Value
                    value = nextValue
                    paint()
                    if changed and not silent and w.Callback then
                        task.spawn(w.Callback, value)
                    end
                end
                function Widget:Get()
                    return value
                end
                function Widget:Listen()
                    if w.Locked then
                        return
                    end
                    if Win.IsCapturing then
                        if Win.ActiveKeybind and Win.ActiveKeybind ~= Widget then
                            Win.ActiveKeybind.Listening = false
                            Win.ActiveKeybind:Refresh()
                        end
                        if Win.ActiveKeybind == Widget then
                            Widget.Listening = false
                            Win.IsCapturing = false
                            Win.ActiveKeybind = nil
                            paint()
                            return
                        end
                    end
                    Widget.Listening = true
                    Win.IsCapturing = true
                    Win.ActiveKeybind = Widget
                    paint()
                end
                function Widget:Refresh()
                    paint()
                end
                btn.MouseEnter:Connect(function()
                    if not Widget.Listening then
                        Tween(btn, 0.14, { BackgroundColor3 = Mix(C.CardHover, C.Text, 0.05) }, EASE_OUT)
                        Tween(btnStroke, 0.14, { Color = Mix(C.Stroke, C.Accent, 0.5), Transparency = 0.35 }, EASE_OUT)
                    end
                end)
                btn.MouseLeave:Connect(function()
                    if not Widget.Listening then
                        Tween(btn, 0.16, { BackgroundColor3 = C.CardHover }, EASE_OUT)
                        Tween(btnStroke, 0.16, { Color = C.Stroke, Transparency = 0.35 }, EASE_OUT)
                    end
                end)
                btn.Activated:Connect(function()
                    if w.Locked then
                        return
                    end
                    Widget:Listen()
                end)
                paint()
                applyLock(row, Widget, w)
                return Widget
            end

            function Tab:Dropdown(w)
                local values = {}
                for _, v in ipairs(w.Values or {}) do
                    values[#values + 1] = tostring(v)
                end
                if #values == 0 then
                    values = { "None" }
                end
                local value = tostring(w.Value or values[1])
                if not table.find(values, value) then
                    value = values[1]
                end
                local row = card(ROW_H)
                New("TextLabel", {
                    Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 8),
                    Size = UDim2.new(1, -156, 0, 17), Font = FONT.Bold, TextSize = 12,
                    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = w.Title or "",
                })
                New("TextLabel", {
                    Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 26),
                    Size = UDim2.new(1, -156, 0, 14), Font = FONT.Medium, TextSize = 10,
                    TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd, Text = w.Desc or "",
                })
                local btn = New("TextButton", {
                    Parent = row, BackgroundColor3 = C.CardHover, BackgroundTransparency = 0.1,
                    BorderSizePixel = 0, AutoButtonColor = false,
                    Position = UDim2.new(1, -14, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
                    Size = UDim2.fromOffset(116, 30), Text = "", ZIndex = 3,
                })
                Corner(btn, 10)
                local btnStroke = Stroke(btn, C.Stroke, 1, 0.35)
                local valueText = New("TextLabel", {
                    Parent = btn, BackgroundTransparency = 1, Position = UDim2.fromOffset(11, 0),
                    Size = UDim2.new(1, -34, 1, 0), Font = FONT.Bold, TextSize = 10,
                    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd, Text = value, ZIndex = 4,
                })
                local chevL = New("Frame", {
                    Parent = btn, BackgroundColor3 = C.Sub, BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -17, 0.5, 0),
                    Size = UDim2.fromOffset(6, 1.5), Rotation = 42, ZIndex = 4,
                })
                Corner(chevL, 1)
                local chevR = New("Frame", {
                    Parent = btn, BackgroundColor3 = C.Sub, BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -13, 0.5, 0),
                    Size = UDim2.fromOffset(6, 1.5), Rotation = -42, ZIndex = 4,
                })
                Corner(chevR, 1)
                local Widget = { Kind = "Dropdown" }
                local popup = nil
                local catcher = nil
                local function closePopup()
                    if catcher then
                        catcher:Destroy()
                        catcher = nil
                    end
                    if popup then
                        popup:Destroy()
                        popup = nil
                    end
                    Tween(chevL, 0.18, { Rotation = 42 }, EASE_OUT)
                    Tween(chevR, 0.18, { Rotation = -42 }, EASE_OUT)
                    Tween(btnStroke, 0.18, { Color = C.Stroke, Transparency = 0.35 }, EASE_OUT)
                    if Win.ActivePopup == Widget then
                        Win.ActivePopup = nil
                    end
                end
                local function paint()
                    valueText.Text = value
                    Widget.Value = value
                end
                local function openPopup()
                    if Win.ActivePopup then
                        Win.ActivePopup.Close()
                    end
                    local rootAbs = Root.AbsolutePosition
                    local btnAbs = btn.AbsolutePosition
                    local btnSize = btn.AbsoluteSize
                    local rows = math.min(#values, 7)
                    local rowH = 28
                    local height = rows * rowH + math.max(0, rows - 1) * 3 + 12
                    local width = math.max(132, math.floor(btnSize.X))
                    local x = math.clamp(btnAbs.X - rootAbs.X + btnSize.X - width, 6, math.max(6, Win.Width - width - 6))
                    local below = btnAbs.Y - rootAbs.Y + btnSize.Y + 6
                    local above = btnAbs.Y - rootAbs.Y - height - 6
                    local y = below
                    local openAbove = false
                    if below + height > Win.Height - 6 and above >= 6 then
                        y = above
                        openAbove = true
                    end
                    if not openAbove then
                        y = math.clamp(y, 6, math.max(6, Win.Height - height - 6))
                    end
                    catcher = New("TextButton", {
                        Parent = Root, BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
                        BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 149,
                    })
                    catcher.Activated:Connect(closePopup)
                    popup = New("CanvasGroup", {
                        Parent = Root, BackgroundColor3 = C.Top, BorderSizePixel = 0,
                        Position = UDim2.fromOffset(x + width * 0.5, openAbove and (y + height) or y),
                        AnchorPoint = Vector2.new(0.5, openAbove and 1 or 0),
                        Size = UDim2.fromOffset(width, height), ZIndex = 150, GroupTransparency = 0,
                    })
                    Corner(popup, 14)
                    do
                        local bg = New("Frame", {
                            Parent = popup, BackgroundColor3 = C.Top, BorderSizePixel = 0,
                            Size = UDim2.fromScale(1, 1), ZIndex = 0,
                        })
                        Corner(bg, 14)
                        Gradient(bg, Mix(C.Top, C.Card, 0.45), C.Top, 90)
                    end
                    Stroke(popup, Mix(C.Stroke, C.Accent, 0.3), 1, 0.25)
                    Shadow(popup, { Blur = 22, Transparency = 0.35, Offset = UDim2.fromOffset(0, 8) })
                    local popupScale = Scale(popup, 1)
                    local list = New("ScrollingFrame", {
                        Parent = popup, BackgroundTransparency = 1, BorderSizePixel = 0,
                        Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12),
                        CanvasSize = UDim2.new(0, 0, 0, 0),
                        AutomaticCanvasSize = Enum.AutomaticSize.Y,
                        ScrollingDirection = Enum.ScrollingDirection.Y,
                        ScrollBarThickness = 3, ScrollBarImageColor3 = C.Stroke,
                        ZIndex = 151, Active = true,
                    })
                    New("UIListLayout", {
                        Parent = list, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder,
                    })
                    for index, option in ipairs(values) do
                        local isSelected = option == value
                        local optionBtn = New("TextButton", {
                            Parent = list, BackgroundColor3 = isSelected and C.CardHover or C.CardHover,
                            BackgroundTransparency = isSelected and 0.25 or 1,
                            BorderSizePixel = 0, AutoButtonColor = false,
                            Size = UDim2.new(1, -5, 0, rowH),
                            Font = isSelected and FONT.Bold or FONT.Medium, TextSize = 10.5,
                            TextColor3 = isSelected and C.Accent or C.Text,
                            TextXAlignment = Enum.TextXAlignment.Left, Text = "   " .. option,
                            ZIndex = 152, LayoutOrder = index,
                        })
                        Corner(optionBtn, 9)
                        if isSelected then
                            local dot = New("Frame", {
                                Parent = optionBtn, BackgroundColor3 = C.Accent, BorderSizePixel = 0,
                                Position = UDim2.new(1, -14, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
                                Size = UDim2.fromOffset(5, 5), ZIndex = 153,
                            })
                            Corner(dot, 3)
                        end
                        optionBtn.MouseEnter:Connect(function()
                            Tween(optionBtn, 0.1, { BackgroundColor3 = C.CardHover, BackgroundTransparency = 0.1 }, EASE_OUT)
                        end)
                        optionBtn.MouseLeave:Connect(function()
                            Tween(optionBtn, 0.12, { BackgroundColor3 = C.CardHover, BackgroundTransparency = isSelected and 0.25 or 1 }, EASE_OUT)
                        end)
                        optionBtn.Activated:Connect(function()
                            closePopup()
                            Widget:Set(option)
                        end)
                    end
                    if T.AnimationsEnabled() then
                        popup.GroupTransparency = 1
                        popupScale.Scale = 0.92
                        Tween(popup, 0.14, { GroupTransparency = 0 }, EASE_OUT)
                        Tween(popupScale, 0.2, { Scale = 1 }, EASE_BACK)
                    end
                    Win.ActivePopup = Widget
                end
                Widget.Close = closePopup
                Widget.Open = function()
                    if w.Locked then
                        return
                    end
                    if not popup then
                        Tween(chevL, 0.2, { Rotation = -42 }, EASE_OUT)
                        Tween(chevR, 0.2, { Rotation = 42 }, EASE_OUT)
                        Tween(btnStroke, 0.2, { Color = C.Accent, Transparency = 0.3 }, EASE_OUT)
                        openPopup()
                    end
                end
                function Widget:Set(newValue, silent)
                    newValue = tostring(newValue)
                    if not table.find(values, newValue) then
                        return
                    end
                    local changed = newValue ~= value
                    value = newValue
                    paint()
                    if changed and not silent and w.Callback then
                        task.spawn(w.Callback, value)
                    end
                end
                function Widget:Get()
                    return value
                end
                btn.MouseEnter:Connect(function()
                    if not popup then
                        Tween(btn, 0.14, { BackgroundColor3 = Mix(C.CardHover, C.Text, 0.05) }, EASE_OUT)
                        Tween(btnStroke, 0.14, { Color = Mix(C.Stroke, C.Accent, 0.5), Transparency = 0.35 }, EASE_OUT)
                    end
                end)
                btn.MouseLeave:Connect(function()
                    if not popup then
                        Tween(btn, 0.16, { BackgroundColor3 = C.CardHover }, EASE_OUT)
                        Tween(btnStroke, 0.16, { Color = C.Stroke, Transparency = 0.35 }, EASE_OUT)
                    end
                end)
                btn.Activated:Connect(function()
                    if w.Locked then
                        return
                    end
                    if popup then
                        closePopup()
                    else
                        Tween(chevL, 0.2, { Rotation = -42 }, EASE_OUT)
                        Tween(chevR, 0.2, { Rotation = 42 }, EASE_OUT)
                        Tween(btnStroke, 0.2, { Color = C.Accent, Transparency = 0.3 }, EASE_OUT)
                        openPopup()
                    end
                end)
                paint()
                applyLock(row, Widget, w)
                return Widget
            end

            function Tab:Button(w)
                local accent = w.Accent == true
                local btn = New("TextButton", {
                    Parent = page,
                    BackgroundColor3 = accent and C.Accent or C.Card,
                    BackgroundTransparency = accent and 0 or 0.04,
                    BorderSizePixel = 0, AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 0, 38),
                    Font = FONT.Bold, TextSize = 12,
                    TextColor3 = accent and C.Bg or C.Text,
                    Text = w.Title or "Button",
                })
                Corner(btn, 12)
                local btnStroke
                local btnShadow
                if accent then
                    Gradient(btn, C.Accent, C.AccentAlt, 0)
                    pcall(function()
                        New("UIStroke", {
                            Parent = btn, Color = Color3.fromRGB(255, 255, 255), Thickness = 1,
                            Transparency = 0.72, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                            BorderStrokePosition = Enum.BorderStrokePosition.Inner,
                        })
                    end)
                    btnShadow = Shadow(btn, { Blur = 16, Transparency = 0.75, Color = C.Accent, Offset = UDim2.fromOffset(0, 4) })
                else
                    btnStroke = Stroke(btn, C.Stroke, 1, 0.5)
                    Shadow(btn, { Blur = 10, Transparency = 0.85, Offset = UDim2.fromOffset(0, 3) })
                end
                local btnScale = Scale(btn, 1)
                btn.MouseEnter:Connect(function()
                    Tween(btnScale, 0.14, { Scale = accent and 1.02 or 1.012 }, EASE_OUT)
                    if accent then
                        if btnShadow then
                            pcall(function()
                                Tween(btnShadow, 0.14, { Transparency = 0.55 }, EASE_OUT)
                            end)
                        end
                    else
                        Tween(btn, 0.14, { BackgroundColor3 = C.CardHover }, EASE_OUT)
                        Tween(btnStroke, 0.14, { Color = Mix(C.Stroke, C.Accent, 0.55), Transparency = 0.35 }, EASE_OUT)
                    end
                end)
                btn.MouseLeave:Connect(function()
                    Tween(btnScale, 0.16, { Scale = 1 }, EASE_OUT)
                    if accent then
                        if btnShadow then
                            pcall(function()
                                Tween(btnShadow, 0.16, { Transparency = 0.75 }, EASE_OUT)
                            end)
                        end
                    else
                        Tween(btn, 0.16, { BackgroundColor3 = C.Card }, EASE_OUT)
                        Tween(btnStroke, 0.16, { Color = C.Stroke, Transparency = 0.5 }, EASE_OUT)
                    end
                end)
                btn.MouseButton1Down:Connect(function()
                    Tween(btnScale, 0.07, { Scale = 0.98 }, EASE_SOFT)
                end)
                btn.MouseButton1Up:Connect(function()
                    Tween(btnScale, 0.14, { Scale = accent and 1.02 or 1.012 }, EASE_BACK)
                end)
                if w.Callback then
                    btn.Activated:Connect(function()
                        if w.Locked then
                            return
                        end
                        task.spawn(w.Callback)
                    end)
                end
                if w.Locked then
                    applyLock(btn, { Kind = "Button" }, w)
                end
                return btn
            end

            function Tab:PlayerList(w)
                local holder = New("Frame", {
                    Parent = page, BackgroundColor3 = C.Card, BackgroundTransparency = 0.04,
                    BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 232),
                })
                Corner(holder, 14)
                Stroke(holder, C.Stroke, 1, 0.55)
                Shadow(holder, { Blur = 10, Transparency = 0.82, Offset = UDim2.fromOffset(0, 3) })
                New("TextLabel", {
                    Parent = holder, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 10),
                    Size = UDim2.new(1, -32, 0, 17), Font = FONT.Bold, TextSize = 12,
                    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = w.Title or "Select Player",
                })
                local selectedLabel = New("TextLabel", {
                    Parent = holder, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 27),
                    Size = UDim2.new(1, -32, 0, 14), Font = FONT.Medium, TextSize = 10,
                    TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd, Text = "No player selected",
                })
                local listFrame = New("Frame", {
                    Parent = holder, BackgroundColor3 = C.Bg, BackgroundTransparency = 0.25,
                    BorderSizePixel = 0, Position = UDim2.fromOffset(10, 48),
                    Size = UDim2.new(1, -20, 0, 172),
                })
                Corner(listFrame, 11)
                Stroke(listFrame, C.Stroke, 1, 0.65)
                local scroll = New("ScrollingFrame", {
                    Parent = listFrame, BackgroundTransparency = 1, BorderSizePixel = 0,
                    Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8),
                    ScrollBarThickness = 3, ScrollBarImageColor3 = Mix(C.Stroke, C.Text, 0.15),
                    ScrollBarImageTransparency = 0.25,
                    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollingDirection = Enum.ScrollingDirection.Y, Active = true,
                })
                New("UIListLayout", {
                    Parent = scroll, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder,
                })
                local selected = tostring(w.Value or "")
                local Widget = { Kind = "PlayerList" }
                local rowButtons = {}
                local signature = ""

                local function paintSelection()
                    for name, entry in pairs(rowButtons) do
                        local isSel = name == selected
                        if entry.Selected ~= isSel then
                            entry.Selected = isSel
                            Tween(entry.SelBg, 0.16, { BackgroundTransparency = isSel and 0.8 or 1 }, EASE_OUT)
                            Tween(entry.SelStroke, 0.16, { Transparency = isSel and 0.5 or 1 }, EASE_OUT)
                            Tween(entry.Name, 0.14, { TextColor3 = isSel and C.Accent or C.Text }, EASE_OUT)
                        end
                    end
                    if selected ~= "" then
                        selectedLabel.Text = "Selected: " .. selected
                        selectedLabel.TextColor3 = C.Accent
                    else
                        selectedLabel.Text = "No player selected"
                        selectedLabel.TextColor3 = C.Sub
                    end
                    Widget.Value = selected
                end

                local function selectPlayer(name)
                    selected = name
                    paintSelection()
                    if w.Callback then
                        task.spawn(w.Callback, selected)
                    end
                end

                local function rebuild()
                    if Win.Destroyed or not holder.Parent then
                        return
                    end
                    local myChar = V.LocalPlayer and V.LocalPlayer.Character
                    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
                    local entries, sigParts = {}, {}
                    for _, player in ipairs(Players:GetPlayers()) do
                        if player ~= V.LocalPlayer then
                            local role = V.Roles and V.Roles.Role and V.Roles.Role(player) or nil
                            local char = player.Character
                            local root = char and char:FindFirstChild("HumanoidRootPart")
                            local dist = 0
                            if root and myRoot then
                                dist = math.floor((root.Position - myRoot.Position).Magnitude + 0.5)
                            end
                            entries[#entries + 1] = { Player = player, Role = role, Distance = dist }
                            sigParts[#sigParts + 1] = player.Name .. ":" .. tostring(role) .. ":" .. tostring(dist)
                                .. ":" .. tostring(V.Roles and V.Roles.IsAlive and V.Roles.IsAlive(player))
                        end
                    end
                    table.sort(entries, function(a, b)
                        return a.Player.Name:lower() < b.Player.Name:lower()
                    end)
                    local signatureNow = table.concat(sigParts, "|")
                    if signatureNow == signature then
                        paintSelection()
                        return
                    end
                    signature = signatureNow
                    for _, child in ipairs(scroll:GetChildren()) do
                        if child:IsA("TextButton") or child:IsA("TextLabel") then
                            child:Destroy()
                        end
                    end
                    table.clear(rowButtons)
                    for index, entry in ipairs(entries) do
                        local targetPlayer = entry.Player
                        local name = targetPlayer.Name
                        local alive = (not V.Roles or not V.Roles.IsAlive) or V.Roles.IsAlive(entry.Player)
                        local roleText = entry.Role and V.Roles.Label(entry.Role) or "Innocent?"
                        if not alive then
                            roleText = "Dead"
                        end
                        local roleColor = entry.Role and V.Roles.Color(entry.Role) or C.Sub
                        local rowBtn = New("TextButton", {
                            Parent = scroll, BackgroundTransparency = 1, BorderSizePixel = 0,
                            AutoButtonColor = false, Size = UDim2.new(1, -4, 0, 32),
                            Text = "", LayoutOrder = index,
                        })
                        local hoverBg = New("Frame", {
                            Parent = rowBtn, BackgroundColor3 = C.CardHover, BackgroundTransparency = 1,
                            BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1,
                        })
                        Corner(hoverBg, 10)
                        local selBg = New("Frame", {
                            Parent = rowBtn, BackgroundColor3 = C.Accent, BackgroundTransparency = 1,
                            BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2,
                        })
                        Corner(selBg, 10)
                        Gradient(selBg, C.Accent, C.AccentAlt, 0)
                        local selStroke = New("UIStroke", {
                            Parent = selBg, Color = C.Accent, Thickness = 1, Transparency = 1,
                            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                        })
                        local ring = New("Frame", {
                            Parent = rowBtn, BackgroundColor3 = alive and roleColor or C.Sub,
                            BackgroundTransparency = 0.82, BorderSizePixel = 0,
                            Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(14, 14), ZIndex = 3,
                        })
                        Corner(ring, 7)
                        local dot = New("Frame", {
                            Parent = rowBtn, BackgroundColor3 = alive and roleColor or C.Sub,
                            BorderSizePixel = 0, Position = UDim2.fromOffset(13, 13),
                            Size = UDim2.fromOffset(6, 6), ZIndex = 4,
                        })
                        Corner(dot, 3)
                        local nameLabel = New("TextLabel", {
                            Parent = rowBtn, BackgroundTransparency = 1,
                            Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -190, 1, 0),
                            Font = FONT.Bold, TextSize = 11, TextColor3 = C.Text,
                            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                            Text = name, ZIndex = 5,
                        })
                        local roleLabel = New("TextLabel", {
                            Parent = rowBtn, BackgroundTransparency = 1,
                            Position = UDim2.new(1, -160, 0, 0), Size = UDim2.fromOffset(52, 32),
                            Font = FONT.Bold, TextSize = 9, TextColor3 = alive and roleColor or C.Sub,
                            TextXAlignment = Enum.TextXAlignment.Right, Text = roleText, ZIndex = 5,
                        })
                        local distLabel = New("TextLabel", {
                            Parent = rowBtn, BackgroundTransparency = 1,
                            Position = UDim2.new(1, -104, 0, 0), Size = UDim2.fromOffset(30, 32),
                            Font = FONT.Medium, TextSize = 9, TextColor3 = C.Sub,
                            TextXAlignment = Enum.TextXAlignment.Right,
                            Text = tostring(entry.Distance) .. "m", ZIndex = 5,
                        })
                        local function rowAction(labelText, xOffset, tip, action)
                            local btn = New("TextButton", {
                                Parent = rowBtn, BackgroundColor3 = C.CardHover, BackgroundTransparency = 0.1,
                                BorderSizePixel = 0, AutoButtonColor = false,
                                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOffset, 0.5, 0),
                                Size = UDim2.fromOffset(26, 22), Font = FONT.Bold, TextSize = 8,
                                TextColor3 = C.Text, Text = labelText, ZIndex = 8, Active = true,
                            })
                            Corner(btn, 7)
                            local stroke = Stroke(btn, C.Stroke, 1, 0.45)
                            btn.MouseEnter:Connect(function()
                                Tween(btn, 0.1, { BackgroundColor3 = C.Accent, BackgroundTransparency = 0.05 }, EASE_OUT)
                                stroke.Transparency = 1
                            end)
                            btn.MouseLeave:Connect(function()
                                Tween(btn, 0.12, { BackgroundColor3 = C.CardHover, BackgroundTransparency = 0.1 }, EASE_OUT)
                                stroke.Transparency = 0.45
                            end)
                            btn.Activated:Connect(function()
                                selectPlayer(name)
                                if action then
                                    task.spawn(action)
                                end
                            end)
                            return btn
                        end
                        local tpBtn = rowAction("TP", -74, "Teleport to " .. name, function()
                            V.Config.Fling.TargetName = name
                            V.Config.Fling.TargetMode = "Selected"
                            local picker = V.UI and V.UI.Widgets and V.UI.Widgets["Fling.TargetName"]
                            if picker and picker.Set then
                                picker:Set(name, true)
                            end
                            if V.Teleport and V.Teleport.TeleportToTarget then
                                local ok, message = V.Teleport.TeleportToTarget()
                                if V.Notify then
                                    if ok then
                                        V.Notify("Teleport", "Teleported to " .. tostring(message), 2)
                                    else
                                        V.Notify("Teleport", tostring(message), 3)
                                    end
                                end
                            end
                        end)
                        local flingBtn = rowAction("FL", -46, "Fling " .. name, function()
                            V.Config.Fling.TargetName = name
                            V.Config.Fling.TargetMode = "Selected"
                            local picker = V.UI and V.UI.Widgets and V.UI.Widgets["Fling.TargetName"]
                            if picker and picker.Set then
                                picker:Set(name, true)
                            end
                            if V.Fling and V.Fling.Start then
                                local ok, message = V.Fling.Start(targetPlayer)
                                if V.Notify then
                                    V.Notify("Fling", ok and ("Flinging " .. name) or tostring(message or "Could not fling"), 2)
                                end
                            end
                        end)
                        rowBtn.MouseEnter:Connect(function()
                            if name ~= selected then
                                Tween(hoverBg, 0.12, { BackgroundTransparency = 0.5 }, EASE_OUT)
                            end
                        end)
                        rowBtn.MouseLeave:Connect(function()
                            Tween(hoverBg, 0.14, { BackgroundTransparency = 1 }, EASE_OUT)
                        end)
                        rowBtn.Activated:Connect(function()
                            selectPlayer(name)
                        end)
                        rowButtons[name] = {
                            Button = rowBtn, Name = nameLabel, Role = roleLabel,
                            Distance = distLabel, RoleColor = roleColor,
                            Teleport = tpBtn, Fling = flingBtn,
                            SelBg = selBg, SelStroke = selStroke, Selected = nil,
                        }
                    end
                    if #entries == 0 then
                        New("TextLabel", {
                            Parent = scroll, BackgroundTransparency = 1,
                            Size = UDim2.new(1, -4, 0, 40),
                            Font = FONT.Medium, TextSize = 10, TextColor3 = C.Sub,
                            Text = "Waiting for players...", LayoutOrder = 1,
                        })
                    end
                    paintSelection()
                end

                function Widget:Set(newValue, silent)
                    selected = tostring(newValue or "")
                    paintSelection()
                end
                function Widget:Get()
                    return selected
                end
                function Widget:Refresh()
                    signature = ""
                    rebuild()
                end

                paintSelection()
                task.spawn(function()
                    rebuild()
                    while V.Alive and not Win.Destroyed and holder.Parent do
                        task.wait(0.5)
                        pcall(rebuild)
                    end
                end)
                return Widget
            end

            return Tab
        end

        function Win:SelectTab(Tab)
            if not Tab then
                return
            end
            if Win.ActivePopup then
                Win.ActivePopup.Close()
            end
            local previous = Win.CurrentTab
            Win.CurrentTab = Tab
            for _, t in ipairs(Win.Tabs) do
                local selected = t == Tab
                t.Page.Visible = selected
                t.Layer.Visible = selected
                if selected and previous ~= Tab then
                    if T.AnimationsEnabled() then
                        t.Layer.GroupTransparency = 1
                        t.Layer.Position = UDim2.fromOffset(18, 0)
                        Tween(t.Layer, 0.22, { GroupTransparency = 0 }, EASE_OUT)
                        Tween(t.Layer, 0.26, { Position = UDim2.fromOffset(0, 0) }, EASE_OUT)
                    else
                        t.Layer.GroupTransparency = 0
                        t.Layer.Position = UDim2.fromOffset(0, 0)
                    end
                end
                if t.Paint then
                    t.Paint()
                end
            end
        end

        local captureConn = UIS.InputBegan:Connect(function(input)
            if not Win.IsCapturing or not Win.ActiveKeybind then
                return
            end
            local widget = Win.ActiveKeybind
            local captured = nil
            if input.UserInputType == Enum.UserInputType.Keyboard then
                local key = input.KeyCode.Name
                if key == "Escape" then
                    widget.Listening = false
                    Win.IsCapturing = false
                    Win.ActiveKeybind = nil
                    widget:Refresh()
                    return
                elseif key == "Backspace" or key == "Delete" then
                    captured = "None"
                else
                    captured = key
                end
            elseif not widget.KeyboardOnly
                and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2) then
                captured = input.UserInputType.Name
            end
            if captured then
                widget.Listening = false
                Win.IsCapturing = false
                Win.ActiveKeybind = nil
                widget:Set(captured)
            end
        end)
        Win.Cleanup[#Win.Cleanup + 1] = captureConn

        if T.AnimationsEnabled() then
            Root.GroupTransparency = 1
            rootScale.Scale = 0.92
            Tween(Root, 0.26, { GroupTransparency = 0 }, EASE_OUT)
            Tween(rootScale, 0.34, { Scale = 1 }, EASE_BACK)
        end
        return Win
    end

    return T
end)()
-- ==== 20_roles.lua ====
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
-- ==== 30_pickup.lua ====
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
-- ==== 35_fling.lua ====
-- MM2 Fucker fling engine (original ConstraintPhysics-v4 contact engine restored in 3.6.0):
-- Spin mode drives a contact spin into the target, Outward mode launches from the open side.
-- Reads the live config keys (PushSpeed -> SpinSpeed, HoldOffset -> ContactOffset) and the legacy
-- SpinSpeed/ContactOffset keys when present, so the current Fling tab drives the engine directly.
-- Every run saves a safe return anchor, restores every touched property on stop, and pauses the fall check.
V.Fling = (function()
    local Players = V.Services.Players
    local RunService = V.Services.RunService
    local UIS = V.Services.UserInputService
    local Workspace = V.Services.Workspace
    local F = {}

    local current = nil
    local returning = nil
    local fallCheckSaved = nil
    local statusText = "Fling: idle"
    local lastResult = nil
    local lastError = nil
    local lastTargetName = nil
    local autoCooldown = 0
    local hasPreSimulation = false

    local function cfg()
        return V.Config.Fling
    end

    local function finite(vec)
        return typeof(vec) == "Vector3"
            and vec.X == vec.X and vec.Y == vec.Y and vec.Z == vec.Z
            and math.abs(vec.X) < 1e6 and math.abs(vec.Y) < 1e6 and math.abs(vec.Z) < 1e6
    end

    local function put(object, property, value)
        pcall(function()
            object[property] = value
        end)
    end

    local function describe(message)
        statusText = "Fling: " .. tostring(message)
    end

    local function rigRoot(char, hum)
        if not char then
            return nil
        end
        local function valid(part)
            return part and part:IsA("BasePart") and part:IsDescendantOf(char)
        end
        local root = char:FindFirstChild("HumanoidRootPart")
        if valid(root) then
            return root
        end
        root = hum and hum.RootPart
        if valid(root) then
            return root
        end
        for _, name in ipairs({ "Torso", "UpperTorso", "LowerTorso" }) do
            root = char:FindFirstChild(name)
            if valid(root) then
                return root
            end
        end
        return valid(char.PrimaryPart) and char.PrimaryPart or nil
    end

    local function anchored(part)
        return part.Anchored or (part.AssemblyRootPart and part.AssemblyRootPart.Anchored)
    end

    local function characterParts(player)
        local char = player and player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = rigRoot(char, hum)
        if not char or not hum or hum.Health <= 0 or not root then
            return nil
        end
        return char, hum, root
    end

    local function pauseFallCheck()
        if fallCheckSaved ~= nil then
            return
        end
        local ok, was = pcall(function()
            local previous = Workspace.FallHeightEnabled
            Workspace.FallHeightEnabled = false
            return previous
        end)
        if ok then
            fallCheckSaved = was == nil and true or was
        else
            fallCheckSaved = false
        end
    end

    local function resumeFallCheck()
        if fallCheckSaved == nil then
            return
        end
        local saved = fallCheckSaved
        fallCheckSaved = nil
        if saved ~= false then
            pcall(function()
                Workspace.FallHeightEnabled = saved
            end)
        end
    end

    local function mapBounds(position)
        if not Workspace.GetChildren then
            return nil
        end
        for _, map in ipairs(Workspace:GetChildren()) do
            if map:IsA("Model") and map:FindFirstChild("Spawns") and map:FindFirstChild("Base") then
                local base = map:FindFirstChild("Base")
                local geometry = base:IsA("Model") and base or map
                local ok, frame, size = pcall(geometry.GetBoundingBox, geometry)
                if ok and finite(size) then
                    local point = frame:PointToObjectSpace(position)
                    if math.abs(point.X) <= size.X / 2 + 12 and math.abs(point.Z) <= size.Z / 2 + 12
                        and math.abs(point.Y) <= size.Y / 2 + 20 then
                        return { Frame = frame, Size = size, Name = map.Name }
                    end
                end
            end
        end
        return nil
    end

    local function launchDirection(position, ownPosition, bounds)
        if bounds then
            local point = bounds.Frame:PointToObjectSpace(position)
            local xDistance, zDistance = bounds.Size.X / 2 - math.abs(point.X), bounds.Size.Z / 2 - math.abs(point.Z)
            local localDirection = xDistance < zDistance and Vector3.new(point.X >= 0 and 1 or -1, 0, 0)
                or Vector3.new(0, 0, point.Z >= 0 and 1 or -1)
            local worldDirection = bounds.Frame:VectorToWorldSpace(localDirection)
            local flat = Vector3.new(worldDirection.X, 0, worldDirection.Z)
            if flat.Magnitude > 0.01 then
                return flat.Unit
            end
        end
        local delta = position - ownPosition
        local flat = Vector3.new(delta.X, 0, delta.Z)
        return flat.Magnitude > 0.1 and flat.Unit or Vector3.new(1, 0, 0)
    end

    local function outsideBounds(position, bounds)
        if not bounds then
            return false
        end
        local point = bounds.Frame:PointToObjectSpace(position)
        return math.abs(point.X) > bounds.Size.X / 2 + 12
            or math.abs(point.Z) > bounds.Size.Z / 2 + 12
            or point.Y > bounds.Size.Y / 2 + 24
    end

    local function networkPing()
        local ok, ping = pcall(function()
            return V.LocalPlayer:GetNetworkPing()
        end)
        if ok and type(ping) == "number" and ping == ping then
            return math.clamp(ping, 0.01, 0.3)
        end
        return 0.05
    end

    local function clearSpinner(record)
        if record.Spinner then
            pcall(function()
                record.Spinner:Destroy()
            end)
            record.Spinner = nil
        end
        if record.SpinAttachment then
            pcall(function()
                record.SpinAttachment:Destroy()
            end)
            record.SpinAttachment = nil
        end
    end

    local function rememberBodyPart(record, part)
        if not part:IsA("BasePart") or record.BodySeen[part] then
            return
        end
        record.BodySeen[part] = true
        record.BodyProperties[#record.BodyProperties + 1] = {
            Part = part,
            Massless = part.Massless,
            CanCollide = part.CanCollide,
            PhysicalProperties = part.CustomPhysicalProperties,
        }
    end

    local function returnFrame(char, hum, root, frame)
        if not Workspace.Raycast or not Workspace.GetPartBoundsInBox then
            return frame, nil, "Saved start (floor query unavailable)"
        end
        local excluded = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                excluded[#excluded + 1] = p.Character
            end
        end
        local ray, overlap = RaycastParams.new(), OverlapParams.new()
        ray.FilterType, overlap.FilterType = Enum.RaycastFilterType.Exclude, Enum.RaycastFilterType.Exclude
        ray.FilterDescendantsInstances, overlap.FilterDescendantsInstances = excluded, excluded
        ray.RespectCanCollide, ray.IgnoreWater = true, true
        overlap.RespectCanCollide, overlap.MaxParts = true, 30
        local height = (hum.HipHeight or 2) + root.Size.Y / 2 + 0.05
        if hum.RigType == Enum.HumanoidRigType.R6 then
            local leg = char:FindFirstChild("Left Leg")
            height = height + (leg and leg.Size.Y or 2)
        end
        local size = Vector3.new(math.max(0.2, root.Size.X * 0.9), math.max(0.2, height * 2 - 0.25), math.max(0.2, root.Size.Z * 0.9))
        local offsets = {
            Vector3.zero,
            Vector3.new(2, 0, 0), Vector3.new(-2, 0, 0), Vector3.new(0, 0, 2), Vector3.new(0, 0, -2),
            Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0), Vector3.new(0, 0, 4), Vector3.new(0, 0, -4),
        }
        local floorHeight = Workspace.FallenPartsDestroyHeight or -100000
        for _, offset in ipairs(offsets) do
            local point = frame.Position + offset
            local hit = Workspace:Raycast(point + Vector3.new(0, 0.5, 0), Vector3.new(0, -512, 0), ray)
            if hit and hit.Normal.Y > 0.6 and hit.Position.Y > floorHeight + 30 then
                local y = hit.Position.Y + height
                if math.abs(point.Y - y) < 0.7 then
                    y = point.Y
                end
                local destination = CFrame.new(Vector3.new(point.X, y, point.Z)) * frame.Rotation
                local clear = #(Workspace:GetPartBoundsInBox(destination, size, overlap)) == 0
                if clear then
                    return destination, hit.Instance, offset.Magnitude == 0 and "Starting spot grounded" or "Clear landing beside starting spot"
                end
            end
        end
        return nil, nil, "No clear floor beneath starting spot"
    end

    local function captureReturn(char, hum, root)
        local frame, support, status = returnFrame(char, hum, root, root.CFrame)
        if not frame then
            return nil, status
        end
        local anchor = { Frame = frame, Status = status, Grounded = support ~= nil }
        if support and support:IsA("BasePart") and not support:IsA("Terrain") then
            anchor.Support, anchor.LocalFrame = support, support.CFrame:ToObjectSpace(frame)
        end
        return anchor
    end

    local function moveBack(record, frame)
        if record.Character.PivotTo and record.Character.GetPivot and record.RootToPivot then
            record.Character:PivotTo(frame * record.RootToPivot)
        else
            record.Root.CFrame = frame
        end
        record.Root.AssemblyLinearVelocity, record.Root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
    end

    local function restore(record, final)
        if not record then
            return
        end
        clearSpinner(record)
        if final and record.AddedConnection then
            record.AddedConnection:Disconnect()
            record.AddedConnection = nil
        end
        for _, item in ipairs(record.BodyProperties or {}) do
            if item.Part.Parent then
                put(item.Part, "Massless", item.Massless)
                put(item.Part, "CanCollide", item.CanCollide)
                put(item.Part, "CustomPhysicalProperties", item.PhysicalProperties)
            end
        end
        local same = V.LocalPlayer.Character == record.Character and rigRoot(record.Character, record.Humanoid) == record.Root
        if record.Root.Parent then
            put(record.Root, "AssemblyAngularVelocity", Vector3.zero)
            put(record.Root, "AssemblyLinearVelocity", Vector3.zero)
            if same and record.Humanoid.Health > 0 and record.ReturnToStart then
                local anchor = record.ReturnAnchor
                local frame = anchor and anchor.Frame or record.CFrame
                if anchor and anchor.Support and anchor.Support.Parent then
                    frame = anchor.Support.CFrame * anchor.LocalFrame
                end
                local ok, checked, support, status = pcall(returnFrame, record.Character, record.Humanoid, record.Root, frame)
                frame = ok and checked or (anchor and anchor.Frame or record.CFrame)
                local moved, message = pcall(moveBack, record, frame)
                if not moved then
                    record.ReturnStatus = "Return failed: " .. tostring(message)
                else
                    record.ReturnStatus = ok and checked and status or "Saved start used; landing could not be rechecked"
                end
                if final and moved then
                    returning = { Record = record, Frame = frame, Steps = 0, Until = os.clock() + 0.2 }
                    if ok and checked and support and support:IsA("BasePart") and not support:IsA("Terrain") then
                        returning.Support, returning.LocalFrame = support, support.CFrame:ToObjectSpace(frame)
                    end
                end
            end
            put(record.Root, "CanCollide", record.CanCollide)
            put(record.Root, "CollisionGroup", record.CollisionGroup)
            put(record.Root, "CustomPhysicalProperties", record.PhysicalProperties)
            if same and record.Humanoid.Health > 0 then
                put(record.Root, "AssemblyLinearVelocity", Vector3.zero)
                put(record.Root, "AssemblyAngularVelocity", Vector3.zero)
            end
        end
        if record.Humanoid.Parent then
            put(record.Humanoid, "AutoRotate", record.AutoRotate)
            put(record.Humanoid, "PlatformStand", record.PlatformStand)
            if same and record.Humanoid.Health > 0 then
                if final then
                    put(record.Humanoid, "Jump", false)
                end
                pcall(function()
                    record.Humanoid:ChangeState(final and record.ReturnAnchor and record.ReturnAnchor.Grounded
                        and Enum.HumanoidStateType.GettingUp or record.HumanoidState)
                end)
            elseif V.LocalPlayer.Character == record.Character and record.Mode == "Spin" and record.Humanoid.Health > 0 then
                pcall(function()
                    record.Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                end)
            end
        end
    end

    local function observeMotion(record, root, now)
        local motion = record.Motion
        if not motion then
            record.Motion = {
                Root = root, Position = root.Position, At = now,
                MovePosition = root.Position, MoveAt = now, Velocity = Vector3.zero, Samples = 0,
            }
            return false
        end
        local position = root.Position
        local dt = now - motion.At
        if dt <= 1 / 240 then
            return motion.Until ~= nil
        end
        local changedRoot = motion.Root ~= root
        local movementTime = math.max(now - (motion.MoveAt or motion.At), dt)
        local movement = position - (motion.MovePosition or motion.Position)
        local velocity = movement / movementTime
        local speed = velocity.Magnitude
        motion.Position, motion.At = position, now
        motion.Root = root
        if changedRoot or dt > 0.25 or not finite(velocity)
            or movement.Magnitude > 900 * math.min(movementTime, 0.1) + 6
            or (speed > 900 and movement.Magnitude > 6) then
            motion.Velocity, motion.Samples, motion.Until = Vector3.zero, 0, now + 0.35
            motion.Turn, motion.Smooth, motion.Drift = 0, nil, nil
            motion.MovePosition, motion.MoveAt = position, now
            motion.Reason = changedRoot and "root replaced"
                or (dt > 0.25 and "position samples interrupted" or "abrupt position change")
            return true
        end
        if movement.Magnitude >= 0.018 then
            if speed > 900 then
                velocity = velocity.Unit * 900
            end
            local before = motion.Velocity
            local cross = before.X * velocity.Z - before.Z * velocity.X
            local dot = before.X * velocity.X + before.Z * velocity.Z
            local angle = (cross ~= 0 or dot ~= 0) and math.atan2(cross, dot) or 0
            local turn = math.abs(angle) < 0.8 and math.clamp(angle / movementTime, -8, 8) or 0
            motion.Turn = (motion.Turn or 0) * 0.8 + turn * 0.2
            local smooth = motion.Smooth or velocity
            local drift = motion.Drift or velocity
            local pull = (Workspace.Gravity or 196.2) * movementTime
            motion.Falls = (motion.Falls or 0) * 0.8 + (math.abs(velocity.Y - smooth.Y) - math.abs(velocity.Y - smooth.Y + pull)) * 0.2
            local flat = math.abs(angle) < 0.8 and smooth or velocity
            local expected = math.abs(velocity.Y - smooth.Y) < 25 and smooth.Y - (motion.Falls > 0 and pull or 0) or velocity.Y
            motion.Smooth = Vector3.new(flat.X * 0.7 + velocity.X * 0.3, expected * 0.7 + velocity.Y * 0.3, flat.Z * 0.7 + velocity.Z * 0.3)
            motion.Drift = Vector3.new(drift.X * 0.95 + velocity.X * 0.05, 0, drift.Z * 0.95 + velocity.Z * 0.05)
            motion.Velocity = velocity
            motion.MovePosition, motion.MoveAt = position, now
        elseif now - (motion.MoveAt or now) >= 0.12 then
            motion.Velocity, motion.Turn, motion.Smooth, motion.Drift = Vector3.zero, 0, nil, nil
            motion.MovePosition, motion.MoveAt = position, now
        end
        motion.Samples = motion.Samples + 1
        if motion.Until and (now < motion.Until or motion.Samples < 2) then
            return true
        end
        motion.Until, motion.Reason = nil, nil
        return false
    end

    local function sweepLead(motion, elapsed, soonest, latest, drop, gravity, jump)
        local velocity = motion.Smooth or motion.Velocity
        local airborne = drop > 0.75
        local steps = math.clamp(math.ceil(velocity.Magnitude * (latest - soonest) / 1.8), 1, 8)
        local tick = math.floor(elapsed * 45)
        local lead = soonest + (latest - soonest) * (tick % (steps + 1)) / steps
        local other = math.floor(tick / (steps + 1)) % 2 == 1
        local rise, half = velocity.Y * lead, (motion.Turn or 0) * lead / 2
        if airborne and (motion.Falls or 0) > 0 then
            local landing = (velocity.Y + math.sqrt(math.max(velocity.Y * velocity.Y + 2 * gravity * drop, 0))) / gravity
            local after = lead - landing
            rise = after <= 0 and rise - gravity * lead * lead / 2
                or -drop + (other and math.max(jump * after - gravity * after * after / 2, 0) or 0)
        elseif not airborne then
            rise = math.max(rise, 0)
            if other and motion.Drift then
                velocity, half = motion.Drift, 0
            end
        end
        local c, n = math.cos(half), math.sin(half)
        return Vector3.new((velocity.X * c - velocity.Z * n) * lead, rise, (velocity.X * n + velocity.Z * c) * lead)
    end

    local function safeLead(position, lead, lowestY)
        local led = position + lead
        return finite(led) and led.Y >= lowestY and lead.Magnitude <= 150 and led or position
    end

    local function dropBelow(record, targetRoot)
        if not Workspace.Raycast then
            return 0
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { record.Character, record.TargetCharacter }
        params.RespectCanCollide = true
        local hit = Workspace:Raycast(targetRoot.Position, Vector3.new(0, -80, 0), params)
        local hum = record.TargetCharacter:FindFirstChildOfClass("Humanoid")
        local standing = targetRoot.Size.Y / 2 + ((hum and hum.RigType ~= Enum.HumanoidRigType.R6 and hum.HipHeight) or 2)
        return hit and math.max(hit.Distance - standing, 0) or 80
    end

    local function recover(record, now, message, delay, reason)
        if record.Phase ~= "Recover" then
            record.Settle, record.WaitingSince = 3, now
        end
        if record.Settle > 0 then
            record.Settle = record.Settle - 1
            restore(record, false)
        end
        record.Phase = "Recover"
        if not record.AutoRetry then
            describe(message)
            F.Stop("Stopped: " .. tostring(message))
            return
        end
        if record.RecoveryReason ~= reason or not record.RetryAt then
            record.RetryAt = now + (delay or record.RecoveryDuration)
        end
        record.RecoveryReason = reason
        describe(message)
        if reason ~= "BetweenBursts" and now - record.WaitingSince >= 3 then
            F.Stop((tostring(message):gsub(" | Stop remains available", "")) .. " | Fling ended")
        end
    end

    local function chooseContact(record, targetRoot, now)
        if record.Mode == "Spin" then
            return true
        end
        if now < (record.NextPathCheck or 0) then
            return record.PathAvailable
        end
        record.NextPathCheck = now + 0.15
        if not Workspace.Blockcast or not Workspace.GetPartBoundsInBox then
            record.PathAvailable = true
            return true
        end
        local excluded = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                excluded[#excluded + 1] = p.Character
            end
        end
        local ray, overlap = RaycastParams.new(), OverlapParams.new()
        ray.FilterType, overlap.FilterType = Enum.RaycastFilterType.Exclude, Enum.RaycastFilterType.Exclude
        ray.FilterDescendantsInstances, overlap.FilterDescendantsInstances = excluded, excluded
        ray.RespectCanCollide, overlap.RespectCanCollide = true, true
        ray.CollisionGroup, overlap.CollisionGroup = "Default", "Default"
        local preferred = launchDirection(targetRoot.Position, record.CFrame.Position, record.Bounds)
        local side = Vector3.new(-preferred.Z, 0, preferred.X)
        local directions = {
            preferred, side, -side, -preferred,
            (preferred + side).Unit, (preferred - side).Unit,
            (-preferred + side).Unit, (-preferred - side).Unit,
        }
        local chosen, bestScore
        for _, direction in ipairs(directions) do
            local contact = targetRoot.Position - direction * record.ContactOffset + Vector3.new(0, 0.1, 0)
            local blockers = Workspace:GetPartBoundsInBox(CFrame.new(contact), Vector3.new(3, 4, 3), overlap)
            if #blockers == 0 then
                local hit = Workspace:Blockcast(CFrame.new(targetRoot.Position), Vector3.new(3, 3, 3), direction * 8, ray)
                local clearance = hit and math.clamp(hit.Distance, 0, 8) or 8
                if clearance >= 2.5 then
                    local alignment = direction.X * preferred.X + direction.Z * preferred.Z
                    local score = clearance * 2 + alignment * 0.75
                    if not bestScore or score > bestScore then
                        chosen, bestScore = direction, score
                    end
                end
            end
        end
        record.PathAvailable = chosen ~= nil
        if chosen then
            record.Direction = chosen
        end
        return record.PathAvailable
    end

    local function beginBurst(record, now)
        clearSpinner(record)
        record.Humanoid.AutoRotate = false
        record.Humanoid.PlatformStand = true
        record.Root.CanCollide = true
        record.Root.CollisionGroup = "Default"
        record.Root.CustomPhysicalProperties = PhysicalProperties.new(record.Mode == "Spin" and 100 or 35, 0.3, 0.2)
        if record.Mode == "Spin" and record.NoclipSpin then
            for _, item in ipairs(record.BodyProperties or {}) do
                if item.Part.Parent then
                    item.Part.Massless = item.Part ~= record.Root
                    item.Part.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
                    item.Part.CanCollide = item.Part == record.Root
                end
            end
        end
        local attachment = Instance.new("Attachment")
        record.SpinAttachment = attachment
        attachment.Name = "MM2FuckerLaunchAttachment"
        attachment.Parent = record.Root
        local spinner = Instance.new("AngularVelocity")
        record.Spinner = spinner
        spinner.Name = record.Mode == "Spin" and "MM2FuckerContactSpin" or "MM2FuckerLaunchTorque"
        spinner.Attachment0 = attachment
        spinner.RelativeTo = Enum.ActuatorRelativeTo.World
        spinner.MaxTorque = record.Mode == "Spin" and 1000000000 or 8000000
        spinner.AngularVelocity = record.Mode == "Spin" and Vector3.new(0, record.SpinRate, 0)
            or Vector3.new(180, 520, 160)
        spinner.Parent = record.Root
        if record.Mode == "Spin" then
            record.Humanoid:ChangeState(Enum.HumanoidStateType.Physics)
        end
        record.Phase, record.BurstStarted = "Launch", now
        record.RecoveryReason, record.RetryAt = nil, nil
        record.Bursts = (record.Bursts or 0) + 1
        describe((record.Mode == "Spin" and "Spin contact @" or "Launching @")
            .. record.Target.Name .. " / burst " .. record.Bursts)
    end

    local function spinContactDirection(record)
        local direction = record.BaseDirection or record.Direction
        if record.Adaptive and record.Motion and record.Motion.Samples > 0 then
            local velocity = record.Motion.Velocity
            if velocity and finite(velocity) then
                local horizontal = Vector3.new(velocity.X, 0, velocity.Z)
                if horizontal.Magnitude > 12 then
                    direction = horizontal.Unit
                end
            end
        end
        record.Direction = direction
        return direction
    end

    local function applyContact(record, targetRoot, now)
        local elapsed = now - record.BurstStarted
        local direction = record.Mode == "Spin" and spinContactDirection(record) or record.Direction
        local side = Vector3.new(-direction.Z, 0, direction.X)
        local wiggle = math.sin(elapsed * 34) * record.ContactWiggle
        local position = targetRoot.Position - direction * record.ContactOffset + side * wiggle + Vector3.new(0, 0.1, 0)
        local inherited = finite(targetRoot.AssemblyLinearVelocity) and targetRoot.AssemblyLinearVelocity or Vector3.zero
        if inherited.Magnitude > 360 then
            inherited = inherited.Unit * 360
        end
        if record.Mode == "Spin" then
            local contact = record.ContactPart
            if targetRoot ~= record.ContactRoot or now >= (record.NextBodyCheck or 0)
                or not contact or not contact:IsDescendantOf(record.TargetCharacter) or not contact.CanCollide
                or anchored(contact) then
                record.ContactRoot, record.NextBodyCheck = targetRoot, now + 0.2
                contact = nil
                local hasCollidableBody = false
                local bestScore = -math.huge
                local priorities = { CollisionPart = 60, Torso = 50, UpperTorso = 50, LowerTorso = 40, Head = 30, HumanoidRootPart = 20 }
                for _, part in ipairs(record.TargetCharacter:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide and not part:FindFirstAncestorOfClass("Tool") then
                        hasCollidableBody = true
                    end
                    if part:IsA("BasePart") and part.CanCollide and not anchored(part)
                        and not part:FindFirstAncestorOfClass("Tool")
                        and finite(part.Position) and finite(part.Size) and finite(part.AssemblyLinearVelocity)
                        and (part.Position - targetRoot.Position).Magnitude <= 22
                        and math.min(part.Size.X, part.Size.Y, part.Size.Z) > 0 then
                        local score = priorities[part.Name] or 10
                        if part:FindFirstAncestorOfClass("Accessory") then
                            score = score - 20
                        end
                        if score > bestScore then
                            contact, bestScore = part, score
                        end
                    end
                end
                record.ContactPart = contact
                record.HasCollidableBody = hasCollidableBody
            end
            if not contact then
                local collisionless = record.HasCollidableBody == false
                recover(record, now, collisionless
                    and "Waiting: target has no collidable body (possibly noclip)"
                    or "Waiting: target colliders are unavailable for contact", 0.2, "NoContact")
                return
            end
            if not finite(contact.Position) or not finite(contact.AssemblyLinearVelocity) then
                recover(record, now, "Waiting: target body physics unavailable", 0.2, "NoContact")
                return
            end
            if contact ~= record.CheckedCollisionPart or contact.CollisionGroup ~= record.CheckedCollisionGroup then
                record.CheckedCollisionPart, record.CheckedCollisionGroup = contact, contact.CollisionGroup
                local defaultOk, defaultCollides = pcall(function()
                    return Workspace:CollisionGroupsAreCollidable("Default", contact.CollisionGroup)
                end)
                local ownOk, ownCollides = pcall(function()
                    return Workspace:CollisionGroupsAreCollidable(record.CollisionGroup, contact.CollisionGroup)
                end)
                if defaultOk and defaultCollides then
                    record.ContactCollisionGroup = "Default"
                elseif (ownOk and ownCollides) or (not defaultOk and not ownOk) then
                    record.ContactCollisionGroup = record.CollisionGroup
                else
                    record.ContactCollisionGroup = nil
                end
            end
            if not record.ContactCollisionGroup then
                recover(record, now, "Waiting: collision groups prevent physical contact", 0.3, "CollisionGroup")
                return
            end
            if record.Root.CollisionGroup ~= record.ContactCollisionGroup then
                record.Root.CollisionGroup = record.ContactCollisionGroup
            end
            if contact.Position.Y < (Workspace.FallenPartsDestroyHeight or -100000) + 80
                or (contact.Position - targetRoot.Position).Magnitude > 24 then
                recover(record, now, "Waiting: target body is outside safe contact reach", 0.2, "NoContact")
                return
            end
            local turn = elapsed * 30
            local base = record.ContactOffset * 0.78
            local reach = record.ContactWiggle
            position = contact.Position - direction * (base + math.sin(turn) * reach * 1.8)
                + side * (math.cos(turn) * reach * 1.8)
                + Vector3.new(0, math.cos(turn * 0.7) * math.min(reach * 2.7, 0.6) - 0.4, 0)
            if record.Adaptive and record.Motion and record.Motion.Samples > 0 then
                local ping = networkPing()
                local hum = record.TargetCharacter:FindFirstChildOfClass("Humanoid")
                local gravity = Workspace.Gravity
                local jump = not hum and 50 or (hum.UseJumpPower and hum.JumpPower or math.sqrt(2 * gravity * hum.JumpHeight))
                position = safeLead(position, sweepLead(record.Motion, elapsed, math.min(0.08 + ping * 2, 0.4),
                    math.min(0.3 + ping * 6, 0.9), dropBelow(record, targetRoot), gravity, jump),
                    (Workspace.FallenPartsDestroyHeight or -100000) + 80)
            end
            record.LastContactAt = now
            if record.NoclipSpin then
                for _, item in ipairs(record.BodyProperties or {}) do
                    if item.Part.Parent then
                        local contactRoot = item.Part == record.Root
                        if item.Part.CanCollide ~= contactRoot then
                            item.Part.CanCollide = contactRoot
                        end
                        if item.Part.Massless == contactRoot then
                            item.Part.Massless = not contactRoot
                        end
                    end
                end
            end
            record.Root.CFrame = CFrame.new(position) * record.Root.CFrame.Rotation
            record.Root.AssemblyLinearVelocity = direction * record.SpinSpeed + Vector3.new(0, record.SpinSpeed / 2, 0)
            record.ContactSteps = (record.ContactSteps or 0) + 1
        else
            record.Root.CFrame = CFrame.new(position) * CFrame.Angles(elapsed * 24, elapsed * 31, elapsed * 15)
            record.Root.AssemblyAngularVelocity = Vector3.new(180, 520, 160)
            record.Root.AssemblyLinearVelocity = direction * record.LaunchSpeed + Vector3.new(0, record.LiftSpeed, 0) + inherited
            record.ContactSteps = (record.ContactSteps or 0) + 1
        end
    end

    local function targetIsEliminated(record)
        local char = record.Target.Character
        if char ~= record.TargetCharacter then
            return true
        end
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        return not hum or hum.Health <= 0
    end

    local function stepPre(now)
        local record = current
        if not record then
            local pending = returning
            if not pending then
                return
            end
            local r = pending.Record
            if V.LocalPlayer.Character ~= r.Character or rigRoot(r.Character, r.Humanoid) ~= r.Root
                or r.Humanoid.Health <= 0 or now > pending.Until or pending.Steps >= 3 or r.Humanoid.Jump
                or (r.Humanoid.MoveDirection and r.Humanoid.MoveDirection.Magnitude > 0.05) then
                returning = nil
                return
            end
            pending.Steps = pending.Steps + 1
            local ok, result = pcall(function()
                if pending.Support then
                    if not pending.Support.Parent then
                        return false
                    end
                    pending.Frame = pending.Support.CFrame * pending.LocalFrame
                end
                moveBack(r, pending.Frame)
                return true
            end)
            if not ok or result == false then
                returning = nil
            end
            return
        end

        local c = record.Config
        local ok, message = xpcall(function()
            if V.LocalPlayer.Character ~= record.Character or not record.Root.Parent or record.Humanoid.Health <= 0 then
                F.Stop("Fling stopped: your character changed")
                return
            end
            if rigRoot(record.Character, record.Humanoid) ~= record.Root then
                F.Stop("Fling stopped: avatar root changed")
                return
            end
            local direction = record.Humanoid.MoveDirection
            if c.CancelOnMove and direction and direction.Magnitude > 0.05 then
                record.MovingSince = record.MovingSince or now
                local held = now - record.MovingSince
                local waiting = record.Phase == "Recover" and record.RecoveryReason ~= "BetweenBursts"
                if (waiting and held >= 0.1) or (record.KeysReleased and held >= 0.35) or held >= 4 then
                    F.Stop("You moved; fling stopped")
                    return
                end
            else
                record.MovingSince, record.KeysReleased = nil, true
            end

            if targetIsEliminated(record) then
                record.TargetDied = true
                F.Stop("Target eliminated; returned to saved position")
                return
            end
            local targetChar = record.TargetCharacter
            local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
            local targetRoot = rigRoot(targetChar, targetHum)
            if targetRoot and finite(targetRoot.Position) then
                record.LastTargetPosition = targetRoot.Position
                record.Displacement = (targetRoot.Position - record.TargetStart).Magnitude
                record.ObservedExit = record.ObservedExit or outsideBounds(targetRoot.Position, record.Bounds)
                if finite(targetRoot.AssemblyLinearVelocity) then
                    record.MaxSpeed = math.max(record.MaxSpeed, targetRoot.AssemblyLinearVelocity.Magnitude)
                    if record.MaxSpeed > 140 then
                        record.StrongResponse = true
                    end
                end
                if record.StrongResponse and record.Displacement > 250 then
                    F.Stop("Target launched; returned to your spot")
                    return
                end
            end

            local dangerY = (Workspace.FallenPartsDestroyHeight or -100000) + 80
            if record.Humanoid.Health < record.LastHealth then
                record.LastHealth = record.Humanoid.Health
                record.RetryAt = nil
                recover(record, now, "You took damage; returned before retrying", 1.25, "Damage")
                return
            end
            record.LastHealth = record.Humanoid.Health
            local lowHealth = record.Humanoid.Health <= math.max(1, (record.Humanoid.MaxHealth or 100) * 0.25)
            local validTarget = targetHum and targetRoot and targetRoot:IsA("BasePart")
                and finite(targetRoot.Position) and finite(targetRoot.AssemblyLinearVelocity)
            local motionBlocked = validTarget and record.Adaptive and observeMotion(record, targetRoot, now)
            local pursuitLimit = record.Adaptive and c.MaxPursuitDistance or 280
            local targetDistance = validTarget and (targetRoot.Position - record.TargetStart).Magnitude or 0
            local targetUnsafe = not validTarget or targetRoot.Position.Y < dangerY or targetDistance > pursuitLimit
            if lowHealth or targetUnsafe or anchored(record.Root) or (targetRoot and anchored(targetRoot)) then
                local reason = lowHealth and "LowHealth" or (not validTarget and "Unstreamed"
                    or (targetRoot.Position.Y < dangerY and "Void" or (targetDistance > pursuitLimit and "TooFar" or "Anchored")))
                local msg = lowHealth and "Paused: health at or below 25%"
                    or (reason == "Unstreamed" and "Paused: target character is not loaded"
                    or (reason == "Void" and "Waiting for target death: target is near the void"
                    or (reason == "TooFar" and ("Paused: target moved %.0f studs from its start (limit: %d)"):format(targetDistance, pursuitLimit)
                    or "Paused: a character is anchored")))
                recover(record, now, msg, 0.18, reason)
                return
            end
            if motionBlocked then
                recover(record, now, "Waiting for stable tracking: " .. tostring(record.Motion and record.Motion.Reason or "position samples"), 0.18, "Motion")
                return
            end
            if not finite(record.Root.Position) or not finite(record.Root.AssemblyLinearVelocity)
                or record.Root.Position.Y < dangerY
                or (record.Mode ~= "Spin" and record.Root.AssemblyLinearVelocity.Magnitude > 3500) then
                recover(record, now, "Physics recovery: returned before retrying", 0.8, "Physics")
                return
            end
            if not chooseContact(record, targetRoot, now) then
                recover(record, now, "Waiting: no clear contact side near target", 0.18, "Wall")
                return
            end
            if record.Phase == "Recover" then
                if record.Settle > 0 then
                    record.Settle = record.Settle - 1
                    restore(record, false)
                end
                if now < record.RetryAt then
                    return
                end
                if c.MaxBursts > 0 and record.Bursts >= c.MaxBursts then
                    F.Stop("Burst limit reached (" .. tostring(c.MaxBursts) .. ")")
                    return
                end
                beginBurst(record, now)
            elseif now - record.BurstStarted >= (record.Mode == "Spin" and c.SpinBurstDuration or c.BurstDuration) then
                if not c.AutoRetry or (c.MaxBursts > 0 and record.Bursts >= c.MaxBursts) then
                    F.Stop(record.StrongResponse and "Target launched; returned to your spot" or "Burst finished")
                    return
                end
                recover(record, now, "Returned safely; retrying until target is eliminated", nil, "BetweenBursts")
                return
            end
            if record.Mode ~= "Spin" or not hasPreSimulation then
                applyContact(record, targetRoot, now)
            end
        end, debug.traceback)
        if not ok then
            lastError = tostring(message)
            F.Stop("Fling interrupted: " .. tostring(message):sub(1, 120))
        end
    end

    local function postStep(now)
        local record = current
        if not record or record.Mode ~= "Spin" or record.Phase ~= "Launch" then
            return
        end
        local ok, message = xpcall(function()
            local char = record.Target.Character
            local targetRoot = char == record.TargetCharacter and rigRoot(char, char:FindFirstChildOfClass("Humanoid"))
            if targetRoot and finite(targetRoot.Position) and record.Root.Parent then
                applyContact(record, targetRoot, now)
            end
        end, debug.traceback)
        if not ok then
            lastError = tostring(message)
            F.Stop("Fling interrupted: " .. tostring(message):sub(1, 120))
        end
    end

    function F.FindTarget()
        local myChar = V.LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then
            return nil, math.huge
        end
        local camera = workspace.CurrentCamera
        local look = camera and camera.CFrame.LookVector or nil
        local config = cfg()
        -- Selected-by-name mode: the player picked in the Fling list wins over every other rule.
        if config.TargetMode == "Selected" then
            local wanted = tostring(config.TargetName or "")
            if wanted ~= "" then
                local picked = Players:FindFirstChild(wanted)
                if picked and picked ~= V.LocalPlayer and V.Roles.IsAlive(picked) then
                    local pchar = picked.Character
                    local proot = pchar and pchar:FindFirstChild("HumanoidRootPart")
                    if proot then
                        return picked, (proot.Position - myRoot.Position).Magnitude
                    end
                end
                return nil, math.huge
            end
        end
        local roleFilter = config.TargetRole or "Any"
        local candidates = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= V.LocalPlayer and V.Roles.IsAlive(player) then
                local char = player.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    local role = V.Roles.Role(player)
                    if roleFilter == "Any" or role == roleFilter then
                        local distance = (root.Position - myRoot.Position).Magnitude
                        candidates[#candidates + 1] = { Player = player, Root = root, Role = role, Distance = distance }
                    end
                end
            end
        end
        if #candidates == 0 then
            return nil, math.huge
        end
        if config.TargetMode ~= "Role" or roleFilter == "Any" then
            local murderers = {}
            for _, entry in ipairs(candidates) do
                if entry.Role == "Murderer" then
                    murderers[#murderers + 1] = entry
                end
            end
            if #murderers > 0 then
                candidates = murderers
            end
        end
        local best, bestScore, bestDistance = nil, math.huge, math.huge
        for _, entry in ipairs(candidates) do
            local score
            if config.TargetMode == "Crosshair" and look then
                local delta = entry.Root.Position - camera.CFrame.Position
                local dot = delta.Magnitude > 0.01 and look:Dot(delta.Unit) or -1
                score = (1 - dot) * 1000 + entry.Distance * 0.001
            elseif config.TargetMode == "LowestHealth" then
                local hum = entry.Player.Character:FindFirstChildOfClass("Humanoid")
                score = (hum and hum.Health or 100) * 10 + entry.Distance * 0.001
            else
                score = entry.Distance
            end
            if score < bestScore then
                best, bestScore, bestDistance = entry.Player, score, entry.Distance
            end
        end
        return best, bestDistance
    end

    function F.Start(targetPlayer)
        if not V.Alive then
            return false, "Script is unloaded"
        end
        if current then
            if targetPlayer and current.Target == targetPlayer and current.TargetCharacter == targetPlayer.Character then
                return true, statusText
            end
            F.Stop("Switching target; previous position restored")
        end
        local target = targetPlayer
        if not target then
            target = F.FindTarget()
        end
        if not target then
            local wanted = tostring(cfg().TargetName or "")
            if cfg().TargetMode == "Selected" and wanted ~= "" then
                describe("Selected player unavailable: " .. wanted)
            else
                describe("No eligible player to fling")
            end
            return false, statusText
        end
        if target == V.LocalPlayer then
            describe("Select another player")
            return false, statusText
        end
        if not V.Roles.IsAlive(target) then
            describe("Target is not alive")
            return false, statusText
        end
        local char, hum, root = characterParts(V.LocalPlayer)
        local targetChar, _, targetRoot = characterParts(target)
        if not char or not targetChar then
            describe("Both characters must be alive and loaded")
            return false, statusText
        end
        local dangerY = (Workspace.FallenPartsDestroyHeight or -100000) + 80
        if root.Position.Y < dangerY then
            describe("Move to a safe position before flinging")
            return false, statusText
        end
        if targetRoot.Position.Y < dangerY then
            describe("Target is near the void; contact cannot start safely")
            return false, statusText
        end
        if anchored(root) or anchored(targetRoot) or hum.Sit or hum.PlatformStand then
            describe("Fling unavailable while a character is anchored, seated, or disabled")
            return false, statusText
        end
        if not finite(root.Position) or not finite(targetRoot.Position)
            or not finite(root.AssemblyLinearVelocity) or not finite(root.AssemblyAngularVelocity)
            or root.AssemblyLinearVelocity.Magnitude > 3500 or root.AssemblyAngularVelocity.Magnitude > 40 then
            describe("Character physics are unstable; wait for velocity to settle")
            return false, statusText
        end
        local config = cfg()
        local mode = config.Mode == "Outward" and "Outward" or "Spin"
        local anchorOK, anchor, anchorError = pcall(captureReturn, char, hum, root)
        if not anchorOK or not anchor then
            describe("Cannot save a safe return: " .. tostring(anchorOK and anchorError or anchor))
            return false, statusText
        end

        returning = nil
        local record = {
            Character = char, Humanoid = hum, Root = root, CFrame = root.CFrame,
            LinearVelocity = root.AssemblyLinearVelocity, AngularVelocity = root.AssemblyAngularVelocity,
            AutoRotate = hum.AutoRotate, PlatformStand = hum.PlatformStand, HumanoidState = hum:GetState(),
            CanCollide = root.CanCollide, CollisionGroup = root.CollisionGroup,
            PhysicalProperties = root.CustomPhysicalProperties,
            Target = target, TargetCharacter = targetChar, Mode = mode, Started = os.clock(),
            TargetStart = targetRoot.Position, LastTargetPosition = targetRoot.Position,
            LastHealth = hum.Health, Bursts = 0, MaxSpeed = 0, Displacement = 0, ContactSteps = 0,
            Bounds = mapBounds(targetRoot.Position),
            Direction = launchDirection(targetRoot.Position, root.Position, mapBounds(targetRoot.Position)),
            ReturnAnchor = anchor, ReturnToStart = config.ReturnToStart == true,
            Adaptive = mode == "Spin" and config.AdaptivePursuit == true,
            AutoRetry = config.AutoRetry == true,
            NoclipSpin = config.NoclipSpin == true,
            ContactOffset = math.clamp(tonumber(config.ContactOffset) or tonumber(config.HoldOffset) or 1.15, 0.6, 2.2),
            ContactWiggle = math.clamp(tonumber(config.ContactWiggle) or 0.22, 0, 0.8),
            LaunchSpeed = math.clamp(tonumber(config.LaunchSpeed) or 1100, 300, 3000),
            LiftSpeed = math.clamp(tonumber(config.LiftSpeed) or 450, 0, 1500),
            SpinSpeed = math.clamp(tonumber(config.SpinSpeed) or tonumber(config.PushSpeed) or 50000, 5000, 150000),
            SpinRate = math.clamp(tonumber(config.SpinRate) or 240, 30, 900),
            BurstDuration = math.clamp(tonumber(config.BurstDuration) or 0.55, 0.1, 3),
            SpinBurstDuration = math.clamp(tonumber(config.SpinBurstDuration) or tonumber(config.BurstDuration) or 2.0, 0.2, 6),
            RecoveryDuration = math.clamp(tonumber(config.RecoveryDuration) or 0.18, 0.05, 1.5),
            BodyProperties = {}, BodySeen = {},
            Config = {
                CancelOnMove = config.CancelOnMove == true,
                MaxBursts = math.clamp(math.floor(tonumber(config.MaxBursts) or 0), 0, 20),
                MaxPursuitDistance = math.clamp(tonumber(config.MaxPursuitDistance) or 8192, 100, 12000),
                AutoRetry = config.AutoRetry == true,
                BurstDuration = math.clamp(tonumber(config.BurstDuration) or 0.55, 0.1, 3),
                SpinBurstDuration = math.clamp(tonumber(config.SpinBurstDuration) or tonumber(config.BurstDuration) or 2.0, 0.2, 6),
            },
        }
        record.RetryAt = os.clock() + record.RecoveryDuration
        record.BaseDirection = record.Direction
        if char.GetPivot then
            record.RootToPivot = root.CFrame:ToObjectSpace(char:GetPivot())
        end
        if record.Adaptive then
            observeMotion(record, targetRoot, record.Started)
        end
        if mode == "Spin" then
            for _, part in ipairs(char:GetDescendants()) do
                rememberBodyPart(record, part)
            end
            record.AddedConnection = char.DescendantAdded:Connect(function(part)
                if current == record then
                    rememberBodyPart(record, part)
                    if part:IsA("BasePart") and record.Phase == "Launch" and record.NoclipSpin then
                        part.CanCollide, part.Massless = part == record.Root, part ~= record.Root
                        part.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5)
                    end
                end
            end)
        end
        -- Restore collision on other players before the contact burst starts; the
        -- anti-fling shield pauses itself while V.Fling.IsActive() is true.
        if V.AntiFling and V.AntiFling.BeforeFling then
            V.AntiFling.BeforeFling()
        end
        current = record
        lastTargetName = target.Name
        pauseFallCheck()
        local ok, err = pcall(function()
            local now = os.clock()
            chooseContact(record, targetRoot, now)
            beginBurst(record, now)
            applyContact(record, targetRoot, now)
        end)
        if not ok then
            lastError = tostring(err)
            F.Stop("Fling setup failed: " .. tostring(err):sub(1, 120))
            return false, statusText
        end
        return true, statusText
    end

    function F.Stop(message)
        local record = current
        current = nil
        if record then
            record.ReturnStatus = nil
            restore(record, true)
            lastResult = {
                Target = record.Target and record.Target.Name or lastTargetName,
                Mode = record.Mode,
                Displacement = record.Displacement or 0,
                MaxSpeed = record.MaxSpeed or 0,
                Bursts = record.Bursts or 0,
                TargetDied = record.TargetDied == true,
                StrongResponse = record.StrongResponse == true,
                ReturnStatus = record.ReturnStatus,
            }
        end
        resumeFallCheck()
        if record and record.ReturnStatus and tostring(record.ReturnStatus):find("Return failed:", 1, true) then
            describe("Fling stopped | " .. tostring(record.ReturnStatus))
        else
            describe(message or (record and "Fling stopped; returned to starting spot" or "Idle"))
        end
        return true, statusText
    end

    function F.IsActive()
        return current ~= nil
    end

    function F.GetTarget()
        return current and current.Target or nil
    end

    function F.GetStatus()
        return statusText
    end

    function F.GetReport()
        return {
            Active = current ~= nil,
            Phase = current and current.Phase or "Idle",
            Mode = current and current.Mode or cfg().Mode,
            Bursts = current and current.Bursts or 0,
            ContactSteps = current and current.ContactSteps or 0,
            Displacement = current and current.Displacement or 0,
            MaxSpeed = current and current.MaxSpeed or 0,
            LastResult = lastResult,
            LastError = lastError,
        }
    end

    function F.Init()
        local hasPre = RunService.PreSimulation ~= nil
        hasPreSimulation = hasPre
        local preSignal = RunService.PreSimulation or RunService.Heartbeat
        V:Conn(preSignal:Connect(function()
            if not V.Alive then
                return
            end
            stepPre(os.clock())
        end))
        if hasPre then
            V:Conn(RunService.Heartbeat:Connect(function()
                if not V.Alive then
                    return
                end
                postStep(os.clock())
            end))
        end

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
            if key ~= "None" and key == cfg().FlingKey then
                if current then
                    F.Stop("Stopped by keybind")
                else
                    local started, err = F.Start(nil)
                    if not started and V.Notify then
                        V.Notify("Fling", tostring(err or "No target"))
                    end
                end
            end
        end))

        task.spawn(function()
            while V.Alive do
                if cfg().AutoFling and not current and os.clock() >= autoCooldown then
                    local target, distance = F.FindTarget()
                    local range = tonumber(cfg().AutoRange) or 400
                    if target and (range <= 0 or distance <= range) then
                        local started = F.Start(target)
                        autoCooldown = os.clock() + (started and 0.6 or 1.5)
                    end
                end
                task.wait(0.25)
            end
        end)
    end

    function F.Cleanup()
        if current then
            F.Stop("Script unloading")
        end
        returning = nil
        resumeFallCheck()
    end

    return F
end)()
-- ==== 36_antifling.lua ====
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
-- ==== 37_teleport.lua ====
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
-- ==== 38_autofarm.lua ====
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
-- ==== 39_murder.lua ====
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
-- ==== 40_esp.lua ====
-- Drawing-based role ESP: outline boxes, skeleton, role labels, username labels and gun drop markers.
-- No filled boxes and no health readouts: cleaner wallhack, role color carries the information.
V.ESP = (function()
    local Players = V.Services.Players
    local RunService = V.Services.RunService
    local E = {}
    local playerVisuals = {}
    local dropVisuals = {}
    local supported = type(Drawing) == "table" and type(Drawing.new) == "function"
    local uiFont = (Drawing and Drawing.Fonts and Drawing.Fonts.UI) or 0

    local SKELETON = {
        { "Head", "Torso" },
        { "Torso", "Left Arm" },
        { "Torso", "Right Arm" },
        { "Torso", "Left Leg" },
        { "Torso", "Right Leg" },
        { "Head", "UpperTorso" },
        { "UpperTorso", "LowerTorso" },
        { "UpperTorso", "LeftUpperArm" },
        { "LeftUpperArm", "LeftLowerArm" },
        { "LeftLowerArm", "LeftHand" },
        { "UpperTorso", "RightUpperArm" },
        { "RightUpperArm", "RightLowerArm" },
        { "RightLowerArm", "RightHand" },
        { "LowerTorso", "LeftUpperLeg" },
        { "LeftUpperLeg", "LeftLowerLeg" },
        { "LeftLowerLeg", "LeftFoot" },
        { "LowerTorso", "RightUpperLeg" },
        { "RightUpperLeg", "RightLowerLeg" },
        { "RightLowerLeg", "RightFoot" },
    }

    local LIMB_NAMES = {
        "Head", "Torso", "UpperTorso", "LowerTorso",
        "Left Arm", "Right Arm", "LeftUpperArm", "RightUpperArm",
        "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand",
        "Left Leg", "Right Leg", "LeftUpperLeg", "RightUpperLeg",
        "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot",
    }

    local function make(className, props)
        local ok, obj = pcall(function()
            local d = Drawing.new(className)
            if props then
                for k, v in pairs(props) do
                    d[k] = v
                end
            end
            return d
        end)
        if ok then
            return obj
        end
        return nil
    end

    local function removeVisual(visual)
        if not visual then
            return
        end
        for _, obj in pairs(visual) do
            if type(obj) == "table" then
                for _, sub in pairs(obj) do
                    if type(sub) == "userdata" then
                        pcall(function()
                            sub:Remove()
                        end)
                    end
                end
            elseif type(obj) == "userdata" then
                pcall(function()
                    obj:Remove()
                end)
            end
        end
    end

    local function hideAll(visual)
        if visual.Shadow then visual.Shadow.Visible = false end
        if visual.Box then visual.Box.Visible = false end
        if visual.Name then visual.Name.Visible = false end
        if visual.RoleText then visual.RoleText.Visible = false end
        if visual.Bones then
            for _, line in ipairs(visual.Bones) do
                line.Visible = false
            end
        end
    end

    local function createPlayerVisual(player)
        if not supported then
            return nil
        end
        local visual = {
            Player = player,
            -- Double stroke: a dark outer square under the colored outline gives a crisp 2px border.
            Shadow = make("Square", {
                Color = Color3.fromRGB(8, 9, 12),
                Thickness = 3.2,
                Filled = false,
                Transparency = 0.45,
                Visible = false,
            }),
            Box = make("Square", {
                Color = Color3.fromRGB(255, 255, 255),
                Thickness = 1.5,
                Filled = false,
                Transparency = 0,
                Visible = false,
            }),
            Name = make("Text", {
                Text = player.Name,
                Size = 13,
                Center = true,
                Outline = true,
                OutlineColor = Color3.fromRGB(8, 9, 12),
                Color = Color3.fromRGB(255, 255, 255),
                Font = uiFont,
                Visible = false,
            }),
            RoleText = make("Text", {
                Text = "",
                Size = 12,
                Center = true,
                Outline = true,
                OutlineColor = Color3.fromRGB(8, 9, 12),
                Color = Color3.fromRGB(255, 255, 255),
                Font = uiFont,
                Visible = false,
            }),
            Bones = {},
        }
        for i = 1, #SKELETON do
            visual.Bones[i] = make("Line", {
                Color = Color3.fromRGB(255, 255, 255),
                Thickness = 1.1,
                Transparency = 0.15,
                Visible = false,
            })
        end
        playerVisuals[player] = visual
        return visual
    end

    local function removePlayerVisual(player)
        local visual = playerVisuals[player]
        if visual then
            removeVisual(visual)
            playerVisuals[player] = nil
        end
    end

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

    local function createDropVisual(object)
        local visual = {
            Shadow = make("Square", {
                Color = Color3.fromRGB(8, 9, 12),
                Thickness = 3.0,
                Filled = false,
                Transparency = 0.5,
                Visible = false,
            }),
            Box = make("Square", {
                Color = Color3.fromRGB(255, 170, 60),
                Thickness = 1.4,
                Filled = false,
                Visible = false,
            }),
            Label = make("Text", {
                Text = "GUN DROP",
                Size = 12,
                Center = true,
                Outline = true,
                OutlineColor = Color3.fromRGB(8, 9, 12),
                Color = Color3.fromRGB(255, 190, 90),
                Font = uiFont,
                Visible = false,
            }),
        }
        dropVisuals[object] = visual
        return visual
    end

    local function removeDropVisual(object)
        local visual = dropVisuals[object]
        if visual then
            removeVisual(visual)
            dropVisuals[object] = nil
        end
    end

    local function updatePlayer(visual, camera)
        local player = visual.Player
        local cfg = V.Config.ESP
        if not cfg.Enabled or not player.Parent then
            hideAll(visual)
            return
        end
        local char = player.Character
        if not char then
            hideAll(visual)
            return
        end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        if not humanoid or humanoid.Health <= 0 or not hrp or not head then
            hideAll(visual)
            return
        end

        local headPos = head.Position
        local rootPos = hrp.Position
        local topY = headPos.Y + head.Size.Y * 0.5
        local bottomY = rootPos.Y - 3
        local foundLimb = false
        for _, name in ipairs(LIMB_NAMES) do
            local part = char:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                local py = part.Position.Y
                local half = part.Size.Y * 0.5
                if py - half < bottomY or not foundLimb then
                    bottomY = py - half
                end
                if py + half > topY then
                    topY = py + half
                end
                foundLimb = true
            end
        end
        local topPoint = Vector3.new(rootPos.X, topY + 0.35, rootPos.Z)
        local bottomPoint = Vector3.new(rootPos.X, bottomY, rootPos.Z)
        local topScreen, topOn = camera:WorldToViewportPoint(topPoint)
        local bottomScreen, bottomOn = camera:WorldToViewportPoint(bottomPoint)
        if not topOn or not bottomOn or topScreen.Z <= 0 or bottomScreen.Z <= 0 then
            hideAll(visual)
            return
        end
        local height = bottomScreen.Y - topScreen.Y
        if height < 4 then
            hideAll(visual)
            return
        end
        local width = math.clamp(height * 0.48, 7, 1200)
        local left = topScreen.X - width * 0.5
        local top = topScreen.Y
        local role = V.Roles.Role(player)
        local color = V.Roles.Color(role)
        local distance = (camera.CFrame.Position - rootPos).Magnitude
        local showBox = cfg.Boxes == true

        if visual.Shadow then
            visual.Shadow.Position = Vector2.new(left, top)
            visual.Shadow.Size = Vector2.new(width, height)
            visual.Shadow.Visible = showBox and cfg.Outline ~= false
        end
        if visual.Box then
            visual.Box.Color = color
            visual.Box.Position = Vector2.new(left, top)
            visual.Box.Size = Vector2.new(width, height)
            visual.Box.Visible = showBox
        end
        if visual.Name then
            -- Username, not DisplayName: the profile name can be anything and hides who it really is.
            visual.Name.Text = player.Name
            visual.Name.Color = color
            visual.Name.Position = Vector2.new(topScreen.X, top - 17)
            visual.Name.Visible = cfg.Names
        end
        if visual.RoleText then
            local roleLabel = role and V.Roles.Label(role) or "?"
            local distanceText = ("%dm"):format(math.floor(distance + 0.5))
            local text = roleLabel
            if cfg.Distance then
                text = ("%s | %s"):format(roleLabel, distanceText)
            end
            if not cfg.RoleText and cfg.Distance then
                text = distanceText
            end
            visual.RoleText.Text = text
            visual.RoleText.Color = color
            visual.RoleText.Position = Vector2.new(topScreen.X, top + height + 4)
            visual.RoleText.Visible = cfg.RoleText or cfg.Distance
        end

        if visual.Bones then
            for index, pair in ipairs(SKELETON) do
                local line = visual.Bones[index]
                if line then
                    local visible = cfg.Skeleton
                    if visible then
                        local partA = char:FindFirstChild(pair[1])
                        local partB = char:FindFirstChild(pair[2])
                        if partA and partB and partA:IsA("BasePart") and partB:IsA("BasePart") then
                            local aScreen, aOn = camera:WorldToViewportPoint(partA.Position)
                            local bScreen, bOn = camera:WorldToViewportPoint(partB.Position)
                            if aOn and bOn and aScreen.Z > 0 and bScreen.Z > 0 then
                                line.From = Vector2.new(aScreen.X, aScreen.Y)
                                line.To = Vector2.new(bScreen.X, bScreen.Y)
                                line.Color = color
                                line.Visible = true
                            else
                                line.Visible = false
                            end
                        else
                            line.Visible = false
                        end
                    else
                        line.Visible = false
                    end
                end
            end
        end
    end

    local function hideDrop(visual)
        if visual.Shadow then visual.Shadow.Visible = false end
        if visual.Box then visual.Box.Visible = false end
        if visual.Label then visual.Label.Visible = false end
    end

    local function updateDrops(camera)
        local cfg = V.Config.ESP
        local current = V.Pickup and V.Pickup.GetDrops() or {}
        for object, visual in pairs(dropVisuals) do
            if not object.Parent or not current[object] then
                removeDropVisual(object)
            end
        end
        if not cfg.Enabled or not cfg.GunESP then
            for _, visual in pairs(dropVisuals) do
                hideDrop(visual)
            end
            return
        end
        for object in pairs(current) do
            if object.Parent then
                local visual = dropVisuals[object] or createDropVisual(object)
                local part = dropPart(object)
                if visual and part then
                    local screen, onScreen = camera:WorldToViewportPoint(part.Position)
                    local distance = (camera.CFrame.Position - part.Position).Magnitude
                    if onScreen and screen.Z > 0 and distance < 2500 then
                        local size = math.clamp(1100 / math.max(distance, 12), 14, 46)
                        if visual.Shadow then
                            visual.Shadow.Position = Vector2.new(screen.X - size * 0.5, screen.Y - size * 0.5)
                            visual.Shadow.Size = Vector2.new(size, size)
                            visual.Shadow.Visible = true
                        end
                        if visual.Box then
                            visual.Box.Position = Vector2.new(screen.X - size * 0.5, screen.Y - size * 0.5)
                            visual.Box.Size = Vector2.new(size, size)
                            visual.Box.Visible = true
                        end
                        if visual.Label then
                            visual.Label.Text = ("GUN DROP | %dm"):format(math.floor(distance + 0.5))
                            visual.Label.Position = Vector2.new(screen.X, screen.Y - size * 0.5 - 16)
                            visual.Label.Visible = true
                        end
                    else
                        hideDrop(visual)
                    end
                elseif visual then
                    hideDrop(visual)
                end
            end
        end
    end

    function E.Init()
        if not supported then
            E.Supported = false
            return
        end
        E.Supported = true
        V:Conn(Players.PlayerRemoving:Connect(removePlayerVisual))
        V:Conn(RunService.RenderStepped:Connect(function()
            local camera = workspace.CurrentCamera
            if not camera then
                return
            end
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= V.LocalPlayer then
                    local visual = playerVisuals[player] or createPlayerVisual(player)
                    if visual then
                        updatePlayer(visual, camera)
                    end
                end
            end
            for player, visual in pairs(playerVisuals) do
                if not player.Parent then
                    removePlayerVisual(player)
                end
            end
            updateDrops(camera)
        end))
    end

    function E.Cleanup()
        for player in pairs(playerVisuals) do
            removePlayerVisual(player)
        end
        for object in pairs(dropVisuals) do
            removeDropVisual(object)
        end
        table.clear(playerVisuals)
        table.clear(dropVisuals)
    end

    function E.GetStats()
        local totalPlayers, boxes, skeletons, names, dropsCount = 0, 0, 0, 0, 0
        for _, visual in pairs(playerVisuals) do
            totalPlayers = totalPlayers + 1
            if visual.Box and visual.Box.Visible then
                boxes = boxes + 1
            end
            if visual.Name and visual.Name.Visible then
                names = names + 1
            end
            if visual.Bones and visual.Bones[1] and visual.Bones[1].Visible then
                skeletons = skeletons + 1
            end
        end
        for _, visual in pairs(dropVisuals) do
            if visual.Box and visual.Box.Visible then
                dropsCount = dropsCount + 1
            end
        end
        return {
            Supported = E.Supported,
            Players = totalPlayers,
            VisibleBoxes = boxes,
            VisibleSkeletons = skeletons,
            VisibleNames = names,
            VisibleDrops = dropsCount,
        }
    end

    return E
end)()
-- ==== 50_combat.lua ====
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
-- ==== 60_trade.lua ====
-- Trade helper backed by live Supreme Values (supremevalues.com/mm2/values) with disk cache.
V.Trade = (function()
    local T = {}
    local Http = V.Services.HttpService
    local URL = "https://supremevalues.com/mm2/values"
    local CachePath = V.ConfigFolder .. "/values_cache.json"
    local CAT_PRIORITY = {
        godlies = 1, chromas = 2, ancients = 3, sets = 4, pets = 5,
        legendaries = 6, rares = 7, uncommons = 8, commons = 9,
        vintages = 10, uniques = 11, misc = 12,
    }

    T.Prices = nil
    T.Meta = {}
    T.PriceCount = 0
    T.Loaded = false
    T.Fetching = false
    T.FetchedAt = 0
    T.UpdatedAt = "never"
    T.Status = "Values not loaded"
    T.LastError = nil
    T.LastAutoTry = 0
    T.LastOffer = nil
    T.Active = false
    T.Badges = {}
    T.Screen = nil
    T.Panel = nil
    T.Body = nil
    T.StatusLabel = nil

    local function norm(name)
        if type(name) ~= "string" then
            return nil
        end
        local key = name:lower():gsub("&", "and"):gsub("[^%w]", "")
        return key ~= "" and key or nil
    end

    local function isChromaName(name)
        if type(name) ~= "string" then
            return false
        end
        return name:lower():find("^%s*chroma%s+") ~= nil
    end

    local function baseName(name)
        if type(name) ~= "string" then
            return ""
        end
        return (name:gsub("^%s*[Cc][Hh][Rr][Oo][Mm][Aa]%s+", ""))
    end

    local function buildIndex(data)
        local chosen = {}
        local meta = {}
        local count = 0
        for key, entry in pairs(data) do
            if type(entry) == "table" then
                local value = tonumber(entry.value)
                if value and value == value and value >= 0 and value < 1e9 then
                    local category, itemName = tostring(key):match("^([^|]+)|(.+)$")
                    if not category then
                        category = "misc"
                        itemName = tostring(key)
                    end
                    local normalized = norm(itemName)
                    if normalized then
                        local priority = CAT_PRIORITY[category] or 50
                        if category == "chromas" then
                            priority = CAT_PRIORITY.chromas
                        end
                        local current = chosen[normalized]
                        if not current then
                            chosen[normalized] = { value = value, priority = priority, name = itemName }
                            count = count + 1
                        elseif priority < current.priority
                            or (priority == current.priority and value > current.value) then
                            chosen[normalized].value = value
                            chosen[normalized].priority = priority
                            chosen[normalized].name = itemName
                        end
                        meta[normalized] = {
                            category = category,
                            name = itemName,
                        }
                    end
                end
            end
        end
        local prices = {}
        for key, entry in pairs(chosen) do
            prices[key] = entry.value
        end
        return prices, count, meta
    end

    local function httpGetText(url)
        local attempts = {}
        if type(request) == "function" then
            attempts[#attempts + 1] = function()
                local res = request({ Url = url, Method = "GET" })
                if type(res) == "table" then
                    return res.Body or res.body
                end
                return res
            end
        end
        if type(http_request) == "function" then
            attempts[#attempts + 1] = function()
                local res = http_request({ Url = url, Method = "GET" })
                if type(res) == "table" then
                    return res.Body or res.body
                end
                return res
            end
        end
        attempts[#attempts + 1] = function()
            return game:HttpGet(url)
        end
        local lastErr = "no HTTP function"
        for _, fn in ipairs(attempts) do
            local ok, result = pcall(fn)
            if ok and type(result) == "string" and #result > 200 then
                return result
            end
            if ok then
                lastErr = "short response"
            else
                lastErr = tostring(result)
            end
        end
        error("HTTP fetch failed: " .. lastErr)
    end

    local function saveCache()
        pcall(function()
            if type(writefile) ~= "function" then
                return
            end
            if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(V.ConfigFolder) then
                pcall(makefolder, V.ConfigFolder)
            end
            local payload = {
                source = "supremevalues.com",
                updatedAt = T.UpdatedAt,
                fetchedAt = T.FetchedAt,
                count = T.PriceCount,
                prices = T.Prices,
                meta = T.Meta,
            }
            writefile(CachePath, Http:JSONEncode(payload))
        end)
    end

    local function loadCache()
        pcall(function()
            if type(isfile) ~= "function" or type(readfile) ~= "function" then
                return
            end
            if not isfile(CachePath) then
                return
            end
            local text = readfile(CachePath)
            if type(text) ~= "string" or #text == 0 or #text > 500000 then
                return
            end
            local decoded = Http:JSONDecode(text)
            if type(decoded) ~= "table" or type(decoded.prices) ~= "table" then
                return
            end
            local prices = {}
            local meta = {}
            local count = 0
            for key, value in pairs(decoded.prices) do
                local v = tonumber(value)
                if type(key) == "string" and v and v == v and v >= 0 and v < 1e9 then
                    prices[key] = v
                    count = count + 1
                end
            end
            if type(decoded.meta) == "table" then
                for key, entry in pairs(decoded.meta) do
                    if type(key) == "string" and type(entry) == "table" then
                        meta[key] = {
                            category = tostring(entry.category or "misc"),
                            name = tostring(entry.name or key),
                        }
                    end
                end
            end
            if count >= 50 then
                T.Prices = prices
                T.Meta = meta
                T.PriceCount = count
                T.Loaded = true
                T.FetchedAt = tonumber(decoded.fetchedAt) or 0
                T.UpdatedAt = tostring(decoded.updatedAt or "cached")
                T.Status = ("Cached Supreme Values (%d items)"):format(count)
            end
        end)
    end

    function T.GetValue(name, chroma)
        if not T.Prices then
            return nil
        end
        if chroma then
            local chromaKey = norm("Chroma " .. baseName(name))
            if chromaKey and T.Prices[chromaKey] ~= nil then
                return T.Prices[chromaKey]
            end
        end
        local key = norm(name)
        if not key then
            return nil
        end
        if isChromaName(name) then
            local chromaValue = T.Prices[key]
            if chromaValue ~= nil then
                return chromaValue
            end
            local baseKey = norm(baseName(name))
            return baseKey and T.Prices[baseKey] or nil
        end
        return T.Prices[key]
    end

    function T.GetCategory(name)
        local key = norm(name)
        local entry = key and T.Meta[key] or nil
        return entry and entry.category or nil
    end

    local function fetchBlocking()
        local body = httpGetText(URL)
        if type(body) ~= "string" or #body < 1000 or #body > 500000 then
            error("unexpected response size")
        end
        local idPos = body:find('id="sv-all-values"', 1, true)
        if not idPos then
            error("sv-all-values payload missing")
        end
        local gt = body:find(">", idPos, true)
        local close = gt and body:find("</script>", gt, true)
        if not gt or not close then
            error("payload tags malformed")
        end
        local payload = body:sub(gt + 1, close - 1)
        local decoded = Http:JSONDecode(payload)
        if type(decoded) ~= "table" then
            error("payload was not a JSON object")
        end
        local prices, count, meta = buildIndex(decoded)
        if count < 50 then
            error("too few item values: " .. tostring(count))
        end
        T.Meta = meta
        local stamp = body:match("Values Last Updated %- ([^<]+)")
        if stamp then
            stamp = stamp:gsub("^%s+", ""):gsub("%s+$", "")
            if #stamp > 64 then
                stamp = stamp:sub(1, 64)
            end
        end
        T.Prices = prices
        T.PriceCount = count
        T.Loaded = true
        T.FetchedAt = os.time()
        T.UpdatedAt = stamp or os.date("!%Y-%m-%d", os.time())
        T.Status = ("Supreme Values (%d items)"):format(count)
        saveCache()
    end

    function T.Fetch(force, notifyUser)
        if T.Fetching then
            return false
        end
        if not force and T.Loaded and os.time() - T.FetchedAt < 1800 then
            return true
        end
        T.Fetching = true
        T.Status = "Fetching Supreme Values..."
        task.spawn(function()
            local ok, err = pcall(fetchBlocking)
            T.Fetching = false
            if not V.Alive then
                return
            end
            if not ok then
                T.LastError = tostring(err)
                if T.Loaded then
                    T.Status = "Fetch failed - using cached values"
                else
                    T.Status = "Fetch failed"
                end
                if notifyUser and V.Notify then
                    V.Notify("Supreme Values", "Fetch failed: " .. tostring(err):sub(1, 60))
                end
            elseif notifyUser then
                if V.Notify then
                    V.Notify("Supreme Values", ("Loaded %d item values"):format(T.PriceCount))
                end
            end
        end)
        return true
    end

    local function screenParent()
        local ok, hidden = pcall(function()
            return gethui()
        end)
        if ok and hidden ~= nil and typeof(hidden) == "Instance" then
            return hidden
        end
        local gui = V.LocalPlayer:FindFirstChild("PlayerGui")
        if not gui then
            local waitOk, result = pcall(function()
                return V.LocalPlayer:WaitForChild("PlayerGui", 2)
            end)
            if waitOk then
                gui = result
            end
        end
        return gui
    end

    local function ensureOverlay()
        if T.Screen and T.Screen.Parent then
            return true
        end
        local parent = screenParent()
        if not parent then
            return false
        end
        local old = parent:FindFirstChild("MM2FuckerTradeOverlay")
        if old then
            old:Destroy()
        end
        local screen = Instance.new("ScreenGui")
        screen.Name = "MM2FuckerTradeOverlay"
        screen.ResetOnSpawn = false
        screen.IgnoreGuiInset = true
        screen.DisplayOrder = 950
        screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screen.Enabled = false
        screen.Parent = parent
        T.Screen = screen

        local panel = Instance.new("Frame")
        panel.Name = "Panel"
        panel.AnchorPoint = Vector2.new(1, 0.5)
        panel.Position = UDim2.new(1, -16, 0.5, 0)
        panel.Size = UDim2.fromOffset(300, 384)
        panel.BackgroundColor3 = Color3.fromRGB(15, 16, 21)
        panel.BackgroundTransparency = 0.03
        panel.BorderSizePixel = 0
        panel.Parent = screen
        T.Panel = panel
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = panel
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(42, 47, 60)
        stroke.Thickness = 1
        stroke.Transparency = 0.05
        stroke.Parent = panel
        local accent = Instance.new("Frame")
        accent.Position = UDim2.fromOffset(12, 12)
        accent.Size = UDim2.fromOffset(3, 20)
        accent.BackgroundColor3 = Color3.fromRGB(48, 255, 106)
        accent.BorderSizePixel = 0
        accent.Parent = panel
        local title = Instance.new("TextLabel")
        title.AutoLocalize = false
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(22, 10)
        title.Size = UDim2.new(1, -34, 0, 22)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextColor3 = Color3.fromRGB(238, 242, 250)
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Text = "MM2 TRADE VALUES"
        title.Parent = panel
        local status = Instance.new("TextLabel")
        status.AutoLocalize = false
        status.BackgroundTransparency = 1
        status.Position = UDim2.fromOffset(16, 34)
        status.Size = UDim2.new(1, -32, 0, 16)
        status.Font = Enum.Font.Gotham
        status.TextSize = 10
        status.TextColor3 = Color3.fromRGB(138, 147, 166)
        status.TextXAlignment = Enum.TextXAlignment.Left
        status.TextTruncate = Enum.TextTruncate.AtEnd
        status.Text = ""
        status.Parent = panel
        T.StatusLabel = status
        local divider = Instance.new("Frame")
        divider.Position = UDim2.fromOffset(14, 54)
        divider.Size = UDim2.new(1, -28, 0, 1)
        divider.BackgroundColor3 = Color3.fromRGB(42, 47, 60)
        divider.BackgroundTransparency = 0.4
        divider.BorderSizePixel = 0
        divider.Parent = panel
        local body = Instance.new("TextLabel")
        body.AutoLocalize = false
        body.BackgroundTransparency = 1
        body.Position = UDim2.fromOffset(14, 62)
        body.Size = UDim2.new(1, -28, 1, -84)
        body.Font = Enum.Font.Code
        body.TextSize = 13
        body.RichText = true
        body.TextColor3 = Color3.fromRGB(230, 236, 246)
        body.TextXAlignment = Enum.TextXAlignment.Left
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.TextWrapped = false
        body.Text = ""
        body.Parent = panel
        T.Body = body
        local footer = Instance.new("TextLabel")
        footer.AutoLocalize = false
        footer.BackgroundTransparency = 1
        footer.AnchorPoint = Vector2.new(0, 1)
        footer.Position = UDim2.new(0, 14, 1, -8)
        footer.Size = UDim2.new(1, -28, 0, 14)
        footer.Font = Enum.Font.Gotham
        footer.TextSize = 9
        footer.TextColor3 = Color3.fromRGB(110, 118, 136)
        footer.TextXAlignment = Enum.TextXAlignment.Left
        footer.Text = "Source: supremevalues.com/mm2/values"
        footer.Parent = panel
        return true
    end

    local function activeTradeGUI()
        local playerGui = V.LocalPlayer:FindFirstChild("PlayerGui")
        if not playerGui then
            return nil
        end
        for _, name in ipairs({ "TradeGUI", "TradeGUI_Phone" }) do
            local gui = playerGui:FindFirstChild(name)
            if gui and gui:IsA("ScreenGui") and gui.Enabled then
                local ok, your, their = pcall(function()
                    return gui:FindFirstChild("YourOffer", true), gui:FindFirstChild("TheirOffer", true)
                end)
                if ok and your and their then
                    return gui, your, their
                end
            end
        end
        return nil
    end

    local function readSlot(slot)
        local nameFrame = slot:FindFirstChild("ItemName")
        local label = nameFrame and nameFrame:FindFirstChild("Label")
        local colored = nameFrame and nameFrame:FindFirstChild("ColoredName")
        local name = label and label:IsA("TextLabel") and label.Text or ""
        name = name:gsub("^%s+", ""):gsub("%s+$", "")
        local altName = colored and colored:IsA("TextLabel") and colored.Text or ""
        altName = altName:gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" or name == "..." or name == "Loading" then
            if altName ~= "" and altName ~= "..." and altName ~= "Loading" then
                name = altName
            end
        end
        if name == "" or name == "..." or name == "Loading" then
            name = "Unknown item"
        end
        -- Chroma detection: explicit name, colored name, attribute, or a Chroma label in the slot.
        local chroma = isChromaName(name) or isChromaName(altName)
        if not chroma then
            local okAttr, attr = pcall(function()
                return slot:GetAttribute("Chroma") or slot:GetAttribute("IsChroma") or slot:GetAttribute("ChromaName")
            end)
            if okAttr and attr ~= nil and attr ~= false and tostring(attr) ~= "" then
                chroma = true
            end
        end
        if not chroma and slot and slot:IsA("Instance") then
            local okFind, found = pcall(function()
                return slot:FindFirstChild("Chroma", true)
                        or slot:FindFirstChild("ChromaLabel", true)
                        or slot:FindFirstChild("ChromaIcon", true)
            end)
            if okFind and found then
                chroma = true
            end
        end
        if not chroma then
            local okDesc, hit = pcall(function()
                for _, d in ipairs(slot:GetDescendants()) do
                    if d:IsA("TextLabel") and isChromaName(d.Text) then
                        return true
                    end
                end
                return false
            end)
            chroma = okDesc and hit == true
        end
        local container = slot:FindFirstChild("Container")
        local amountLabel = container and container:FindFirstChild("Amount")
        local amountText = amountLabel and amountLabel:IsA("TextLabel") and amountLabel.Text or ""
        local digits = amountText:match("%d+")
        local count = tonumber(digits) or 1
        if count < 1 or count > 9999 then
            count = 1
        end
        return name, count, chroma
    end

    local function parseOffer(offerFrame)
        local items = {}
        local grid = offerFrame and offerFrame:FindFirstChild("Container")
        if not grid then
            return items
        end
        local seen = {}
        for _, slot in ipairs(grid:GetChildren()) do
            local index = slot.Name:match("^NewItem(%d+)$")
            if index and slot:IsA("Frame") and slot.Visible and not seen[index] then
                seen[index] = true
                local name, count, chroma = readSlot(slot)
                items[#items + 1] = { Name = name, Count = count, Chroma = chroma, Slot = slot }
            end
        end
        return items
    end

    local function summarize(items)
        local summary = { Total = 0, Unknown = 0, Count = #items, Lines = {} }
        for _, item in ipairs(items) do
            local value = T.GetValue(item.Name, item.Chroma)
            local lineTotal = value and value * item.Count or nil
            if lineTotal then
                summary.Total = summary.Total + lineTotal
            else
                summary.Unknown = summary.Unknown + 1
            end
            summary.Lines[#summary.Lines + 1] = {
                Name = item.Name,
                Count = item.Count,
                Chroma = item.Chroma == true,
                Value = value,
                Total = lineTotal,
            }
        end
        return summary
    end

    local function esc(text)
        return tostring(text):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    end

    local function shortName(name)
        if #name > 17 then
            return name:sub(1, 16) .. "~"
        end
        return name
    end

    local function valueText(value)
        if value == nil then
            return "?"
        end
        return "$" .. V.FormatNumber(value)
    end

    local function appendOffer(lines, title, summary, color)
        local liveCount = 0
        local chromaCount = 0
        for _, item in ipairs(summary.Lines) do
            liveCount = liveCount + (item.Total and item.Count or 0)
            if item.Chroma then
                chromaCount = chromaCount + item.Count
            end
        end
        local header = ("<font color=\"%s\"><b>%s</b></font>  (%d stacks, %d items"):format(color, title, summary.Count, liveCount)
        if chromaCount > 0 then
            header = header .. (" | <font color=\"#ff7ae0\">%d chroma</font>"):format(chromaCount)
        end
        lines[#lines + 1] = header .. ")"
        if summary.Count == 0 then
            lines[#lines + 1] = "  <font color=\"#8a93a6\">empty</font>"
        end
        for _, item in ipairs(summary.Lines) do
            local price = item.Total and valueText(item.Total) or ("<font color=\"#ff5c5c\">%s</font>"):format("unpriced")
            local nameText = esc(shortName(baseName(item.Name)))
            if item.Chroma then
                nameText = "<font color=\"#ff7ae0\">CHROMA</font> " .. nameText
            end
            lines[#lines + 1] = ("  %-17s x%-3d %s"):format(nameText, item.Count, price)
            if item.Total and item.Count > 1 then
                lines[#lines + 1] = ("      <font color=\"#8a93a6\">%s each</font>"):format(valueText(item.Value))
            end
        end
        local totalLine = ("  %-21s %s"):format("TOTAL", valueText(summary.Total))
        if summary.Unknown > 0 then
            totalLine = totalLine .. ("  <font color=\"#ffb347\">(+%d unpriced)</font>"):format(summary.Unknown)
        end
        lines[#lines + 1] = totalLine
    end

    local function updatePanel(yourSummary, theirSummary)
        if not T.Screen then
            return
        end
        if T.StatusLabel then
            local suffix = T.Fetching and " | fetching..." or ""
            T.StatusLabel.Text = ("%s | updated: %s%s"):format(T.Status, tostring(T.UpdatedAt), suffix)
        end
        local lines = {}
        if not T.Loaded then
            lines[#lines + 1] = "<font color=\"#ffb347\">Values not loaded yet.</font>"
            lines[#lines + 1] = T.Fetching and "Downloading Supreme Values..." or "Enable AutoFetch or press Refresh Values."
            lines[#lines + 1] = ""
        end
        appendOffer(lines, "YOUR OFFER", yourSummary, "#5ca6ff")
        lines[#lines + 1] = ""
        appendOffer(lines, "THEIR OFFER", theirSummary, "#ffb347")
        lines[#lines + 1] = ""
        if T.Loaded then
            local net = theirSummary.Total - yourSummary.Total
            local base = math.max(yourSummary.Total, theirSummary.Total)
            local pct = base > 0 and ("%.0f%%"):format(math.abs(net) / base * 100) or "0%"
            if net > 0 then
                lines[#lines + 1] = ("<font color=\"#30ff6a\"><b>NET +%s in your favor (+%s)</b></font>"):format(valueText(net), pct)
            elseif net < 0 then
                lines[#lines + 1] = ("<font color=\"#ff5c5c\"><b>NET -%s you overpay (-%s)</b></font>"):format(valueText(-net), pct)
            else
                lines[#lines + 1] = "<font color=\"#eef2fa\"><b>NET EVEN</b></font>"
            end
            local verdict = "FAIR TRADE"
            local verdictColor = "#30ff6a"
            if net < 0 and math.abs(net) / math.max(yourSummary.Total, 1) > 0.12 then
                verdict = "DO NOT ACCEPT"
                verdictColor = "#ff5c5c"
            elseif net > 0 and net / math.max(theirSummary.Total, 1) > 0.12 then
                verdict = "GOOD DEAL"
                verdictColor = "#30ff6a"
            elseif math.abs(net) > 0 then
                verdict = "SLIGHT " .. (net > 0 and "WIN" or "LOSS")
                verdictColor = net > 0 and "#a6ff6a" or "#ffb347"
            end
            lines[#lines + 1] = ("<font color=\"%s\"><b>%s</b></font>"):format(verdictColor, verdict)
        end
        if T.Body then
            T.Body.Text = table.concat(lines, "\n")
        end
    end

    local function clearBadges()
        for slot, badge in pairs(T.Badges) do
            if badge and badge.Parent then
                badge:Destroy()
            end
            T.Badges[slot] = nil
        end
    end

    local function updateBadges(yourItems, theirItems)
        if not V.Config.Trade.Badges then
            clearBadges()
            return
        end
        local wanted = {}
        local function handle(items)
            for _, item in ipairs(items) do
                local slot = item.Slot
                wanted[slot] = true
                local badge = T.Badges[slot]
                if not badge or not badge.Parent then
                    badge = Instance.new("TextLabel")
                    badge.AutoLocalize = false
                    badge.Name = "MM2FuckerValueBadge"
                    badge.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
                    badge.BackgroundTransparency = 0.12
                    badge.BorderSizePixel = 0
                    badge.AnchorPoint = Vector2.new(0, 1)
                    badge.Position = UDim2.new(0, 3, 1, -3)
                    badge.Size = UDim2.new(1, -6, 0, 17)
                    badge.ZIndex = 60
                    badge.Font = Enum.Font.GothamBold
                    badge.TextSize = 11
                    badge.TextColor3 = Color3.fromRGB(48, 255, 106)
                    badge.TextScaled = false
                    badge.TextTruncate = Enum.TextTruncate.AtEnd
                    badge.Parent = slot
                    T.Badges[slot] = badge
                end
                local value = T.GetValue(item.Name, item.Chroma)
                if value then
                    local total = value * item.Count
                    local prefix = item.Chroma and "C " or ""
                    badge.Text = prefix .. "$" .. V.FormatNumber(total)
                    if item.Chroma then
                        badge.TextColor3 = Color3.fromRGB(255, 122, 224)
                    elseif total >= 50000 then
                        badge.TextColor3 = Color3.fromRGB(255, 214, 70)
                    else
                        badge.TextColor3 = Color3.fromRGB(48, 255, 106)
                    end
                elseif T.Loaded then
                    badge.Text = "no value"
                    badge.TextColor3 = Color3.fromRGB(255, 150, 90)
                else
                    badge.Text = T.Fetching and "..." or "?"
                    badge.TextColor3 = Color3.fromRGB(150, 158, 176)
                end
            end
        end
        handle(yourItems)
        handle(theirItems)
        local stale = {}
        for slot in pairs(T.Badges) do
            if not wanted[slot] or not slot.Parent then
                stale[#stale + 1] = slot
            end
        end
        for _, slot in ipairs(stale) do
            local badge = T.Badges[slot]
            if badge then
                badge:Destroy()
            end
            T.Badges[slot] = nil
        end
    end

    local function tick()
        local gui, yourFrame, theirFrame = activeTradeGUI()
        if not gui then
            T.Active = false
            if T.Screen then
                T.Screen.Enabled = false
            end
            clearBadges()
            return
        end
        T.Active = true
        if not V.Config.Trade.Enabled then
            if T.Screen then
                T.Screen.Enabled = false
            end
            clearBadges()
            return
        end
        local yourItems = parseOffer(yourFrame)
        local theirItems = parseOffer(theirFrame)
        local yourSummary = summarize(yourItems)
        local theirSummary = summarize(theirItems)
        T.LastOffer = {
            Your = yourSummary,
            Their = theirSummary,
            YourItems = yourItems,
            TheirItems = theirItems,
            At = os.clock(),
        }
        if V.Config.Trade.AutoFetch and not T.Loaded and not T.Fetching and os.time() - T.LastAutoTry > 15 then
            T.LastAutoTry = os.time()
            T.Fetch(false)
        end
        if V.Config.Trade.Panel then
            if ensureOverlay() and T.Screen then
                T.Screen.Enabled = true
                updatePanel(yourSummary, theirSummary)
            end
        elseif T.Screen then
            T.Screen.Enabled = false
        end
        updateBadges(yourItems, theirItems)
    end

    function T.GetStatus()
        return T.Status, T.PriceCount, T.UpdatedAt
    end

    function T.Init()
        loadCache()
        task.spawn(function()
            while V.Alive do
                pcall(tick)
                task.wait(0.25)
            end
        end)
    end

    function T.Cleanup()
        clearBadges()
        if T.Screen then
            pcall(function()
                T.Screen:Destroy()
            end)
        end
        T.Screen = nil
        T.Panel = nil
        T.Body = nil
        T.StatusLabel = nil
        T.Active = false
    end

    -- Exposed for offline smoke tests.
    T._buildIndex = buildIndex
    T._norm = norm
    T._summarize = summarize

    return T
end)()
-- ==== 70_misc.lua ====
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
-- ==== 80_ui.lua ====
-- Window layout and bindings for MM2 Fucker By psych0pat3.
V.UI = (function()
    local UIS = V.Services.UserInputService
    local U = { Setters = {}, Widgets = {}, StatusLabels = {} }

    local function getPath(tbl, path)
        local node = tbl
        for part in tostring(path):gmatch("[^%.]+") do
            if type(node) ~= "table" then
                return nil
            end
            node = node[part]
        end
        return node
    end

    local function setPath(tbl, path, value)
        local parts = {}
        for part in tostring(path):gmatch("[^%.]+") do
            parts[#parts + 1] = part
        end
        local node = tbl
        for i = 1, #parts - 1 do
            if type(node[parts[i]]) ~= "table" then
                node[parts[i]] = {}
            end
            node = node[parts[i]]
        end
        node[parts[#parts]] = value
    end

    local function uiParent()
        -- PlayerGui renders in screenshots and on every executor; hidden UI containers can
        -- swallow the window on some setups, so PlayerGui is the primary host.
        local playerGui = V.LocalPlayer and V.LocalPlayer:FindFirstChild("PlayerGui")
        if playerGui then
            return playerGui
        end
        local ok, hidden = pcall(function()
            return gethui()
        end)
        if ok and hidden ~= nil and typeof(hidden) == "Instance" then
            return hidden
        end
        return nil
    end

    local function copyTable(source)
        local out = {}
        for k, v in pairs(source or {}) do
            out[k] = v
        end
        return out
    end

    local function themeNames()
        local out = {}
        for _, name in ipairs(V.Theme.ThemeNames or {}) do
            out[#out + 1] = name
        end
        return out
    end

    -- Small modal text input used for naming saved config profiles.
    function U.Prompt(title, defaultValue)
        local screen = U.Window and U.Window.Screen
        if not screen then
            return nil
        end
        if V.Theme.Prompt then
            return V.Theme.Prompt(screen, title, defaultValue)
        end
        return nil
    end

    U.LocalConns = {}
    function U.DisconnectLocal()
        for _, conn in ipairs(U.LocalConns or {}) do
            pcall(function() conn:Disconnect() end)
        end
        U.LocalConns = {}
    end

    function U.Build(initialTab)
        local parent = uiParent()
        U.Generation = (U.Generation or 0) + 1
        local generation = U.Generation
        if parent then
            for _, oldName in ipairs({ "MM2Fucker", "MM2FuckerLegacy" }) do
                local prior = parent:FindFirstChild(oldName)
                if prior then
                    pcall(function()
                        prior:Destroy()
                    end)
                end
            end
        end
        if V.Theme.SetTheme then
            V.Theme.SetTheme(V.Config.General.Theme or "Emerald")
        end
        local window = V.Theme.CreateWindow({
            Parent = parent,
            Name = "MM2Fucker",
            Title = V.Brand,
            Subtitle = "Murder Mystery 2 cheat suite",
        })
        U.Window = window

        local function keyHintText()
            return "Menu " .. tostring(V.Config.General.GuiKey)
        end
        window:SetKeyHint(keyHintText())

        function V.Notify(title, text, duration)
            if U.Window and U.Window.Screen then
                V.Theme.Notify(U.Window.Screen, title, text, duration)
            end
        end

        function U.Bind(path, widget)
            U.Widgets[path] = widget
            U.Setters[path] = function(value)
                widget:Set(value, true)
            end
        end

        local function addToggle(tab, path, opts)
            local o = copyTable(opts)
            o.Value = getPath(V.Config, path) == true
            local onChange = opts.OnChange
            o.Callback = function(value)
                setPath(V.Config, path, value)
                if onChange then
                    onChange(value)
                end
                V.SaveConfig()
            end
            local widget = tab:Toggle(o)
            U.Bind(path, widget)
            return widget
        end

        local function addSlider(tab, path, opts)
            local o = copyTable(opts)
            o.Value = tonumber(getPath(V.Config, path)) or opts.Max or 0
            local onChange = opts.OnChange
            o.Callback = function(value)
                setPath(V.Config, path, value)
                if onChange then
                    onChange(value)
                end
                V.SaveConfig()
            end
            local widget = tab:Slider(o)
            U.Bind(path, widget)
            return widget
        end

        local function addKeybind(tab, path, opts)
            local o = copyTable(opts)
            o.Value = tostring(getPath(V.Config, path) or "None")
            local onChange = opts.OnChange
            o.Callback = function(value)
                setPath(V.Config, path, value)
                if onChange then
                    onChange(value)
                end
                V.SaveConfig()
            end
            local widget = tab:Keybind(o)
            U.Bind(path, widget)
            return widget
        end

        local function addDropdown(tab, path, opts)
            local o = copyTable(opts)
            o.Value = tostring(getPath(V.Config, path) or (opts.Values and opts.Values[1]) or "")
            local onChange = opts.OnChange
            o.Callback = function(value)
                setPath(V.Config, path, value)
                if onChange then
                    onChange(value)
                end
                V.SaveConfig()
            end
            local widget = tab:Dropdown(o)
            U.Bind(path, widget)
            return widget
        end

        local function addPlayerList(tab, path, opts)
            local o = copyTable(opts)
            o.Value = tostring(getPath(V.Config, path) or "")
            o.Callback = function(value)
                setPath(V.Config, path, value)
                if type(value) == "string" and value ~= "" then
                    V.Config.Fling.TargetMode = "Selected"
                    local setter = U.Setters["Fling.TargetMode"]
                    if setter then
                        setter("Selected")
                    end
                    if opts.OnChange then
                        opts.OnChange(value)
                    end
                end
                V.SaveConfig()
            end
            local widget = tab:PlayerList(o)
            U.Bind(path, widget)
            return widget
        end

        function U.Rebuild(tabTitle)
            local keep = tabTitle
            if not keep and U.Window and U.Window.CurrentTab then
                keep = U.Window.CurrentTab.Title
            end
            U.DisconnectLocal()
            if U.Window then
                U.Window:Destroy()
                U.Window = nil
            end
            U.Setters = {}
            U.Widgets = {}
            return U.Build(keep)
        end

        function U.SyncFromConfig()
            for path, setter in pairs(U.Setters) do
                setter(getPath(V.Config, path))
            end
            if V.Combat then
                V.Combat.ClearSilentToggle()
            end
            if V.Misc then
                V.Misc.ApplyAll()
            end
            if V.Teleport then
                V.Teleport.SyncLoop()
            end
            if U.Window then
                U.Window:SetKeyHint(keyHintText())
            end
        end

        -- ============================== SETTINGS ==============================
        local settingsTab = window:Tab({ Title = "Settings" })
        settingsTab:Header("Settings", "Interface, themes and saved configs")

        settingsTab:Section("Interface")
        addKeybind(settingsTab, "General.GuiKey", {
            Title = "Menu Toggle Key",
            Desc = "Open or close the menu. Click, then press any key. Backspace clears it.",
            KeyboardOnly = true,
            OnChange = function(value)
                if U.Window then
                    U.Window:SetKeyHint(keyHintText())
                end
                if V.Notify then
                    V.Notify("Menu key", "Open/close key set to " .. tostring(value))
                end
            end,
        })
        addDropdown(settingsTab, "General.Theme", {
            Title = "Color Theme",
            Desc = "Live palette applied to the whole interface",
            Values = themeNames(),
            OnChange = function(value)
                V.Theme.SetTheme(value)
                task.defer(function()
                    U.Rebuild("Settings")
                end)
            end,
        })
        addToggle(settingsTab, "General.Animations", {
            Title = "Animations",
            Desc = "Fluid transitions on the window, tabs, toggles and sliders",
            OnChange = function()
                task.defer(function()
                    U.Rebuild("Settings")
                end)
            end,
        })
        settingsTab:Button({
            Title = "Unload Script",
            Callback = function()
                V.Unload()
            end,
        })

        settingsTab:Section("Saved Configs")
        local profileNames = V.RefreshProfileList and V.RefreshProfileList() or { "Default" }
        U.ProfileName = tostring(V.ActiveProfile or "Default")
        local profileWidget
        profileWidget = settingsTab:Dropdown({
            Title = "Active Profile",
            Desc = "Pick a saved profile then Load or Delete it",
            Values = profileNames,
            Value = U.ProfileName,
            Callback = function(value)
                U.ProfileName = value
            end,
        })
        U.Bind("UI.ProfileName", profileWidget)
        settingsTab:Button({
            Title = "Load Profile",
            Accent = true,
            Callback = function()
                local ok, name = V.LoadProfile(U.ProfileName or "Default")
                if ok then
                    U.ProfileName = name
                    V.Theme.SetTheme(V.Config.General.Theme or "Emerald")
                    U.Rebuild("Settings")
                    if V.Notify then V.Notify("Profiles", "Loaded " .. tostring(name)) end
                elseif V.Notify then
                    V.Notify("Profiles", "Profile not found: " .. tostring(name))
                end
            end,
        })
        settingsTab:Button({
            Title = "Save Current Settings As...",
            Callback = function()
                local name = V.UI.Prompt and V.UI.Prompt("Profile name", U.ProfileName or "Default") or "Default"
                if name and name ~= "" then
                    local ok, clean = V.SaveProfile(name)
                    if ok then
                        U.ProfileName = clean
                        if U.Window then
                            U.Rebuild("Settings")
                            if V.Notify then V.Notify("Profiles", "Saved " .. tostring(clean)) end
                        end
                    elseif V.Notify then
                        V.Notify("Profiles", "Could not save profile")
                    end
                end
            end,
        })
        settingsTab:Button({
            Title = "Delete Selected Profile",
            Callback = function()
                local name = U.ProfileName or "Default"
                if name == "Default" then
                    if V.Notify then V.Notify("Profiles", "The Default profile cannot be deleted") end
                    return
                end
                V.DeleteProfile(name)
                V.RefreshProfileList()
                U.Rebuild("Settings")
                if V.Notify then V.Notify("Profiles", "Deleted " .. tostring(name)) end
            end,
        })
        settingsTab:Button({
            Title = "Reset Everything To Defaults",
            Callback = function()
                V.ResetConfig()
                U.Rebuild("Settings")
                if V.Notify then V.Notify("Config", "Defaults restored") end
            end,
        })
        settingsTab:Label("Active profile: " .. tostring(V.ActiveProfile or "Default") .. " | file: " .. V.ConfigPath)

        -- ================================= ESP ================================
        local espTab = window:Tab({ Title = "ESP" })
        espTab:Header("ESP", "Outline boxes + skeleton - Murderer red, Sheriff blue, Hero yellow, Innocent green")

        espTab:Section("Players")
        addToggle(espTab, "ESP.Enabled", {
            Title = "Master Switch",
            Desc = "Draw role ESP on every living player",
        })
        addToggle(espTab, "ESP.Boxes", {
            Title = "Outline Box",
            Desc = "Role-colored outline box through walls, no fill",
        })
        addToggle(espTab, "ESP.Outline", {
            Title = "Dark Back Stroke",
            Desc = "Thin dark outline behind the colored box for contrast",
        })
        addToggle(espTab, "ESP.Skeleton", {
            Title = "Skeleton",
            Desc = "Bone lines for R6 and R15 rigs",
        })
        addToggle(espTab, "ESP.Names", {
            Title = "Usernames",
            Desc = "Show the player's real username above the box",
        })
        addToggle(espTab, "ESP.RoleText", {
            Title = "Role Label",
            Desc = "Role name below the box",
        })
        addToggle(espTab, "ESP.Distance", {
            Title = "Distance",
            Desc = "Show distance in studs below the box (appended to the role label when enabled)",
        })

        espTab:Section("World")
        addToggle(espTab, "ESP.GunESP", {
            Title = "Gun Drop ESP",
            Desc = "Outline box and distance on dropped guns",
        })

        espTab:Divider()
        espTab:Label("Drawing only: no Highlights, no filled boxes, no health readout, no game rig edits.")

        -- =============================== INNOCENT =============================
        local innocentTab = window:Tab({ Title = "Innocent" })
        innocentTab:Header("Innocent", "Gun pickup and movement")

        innocentTab:Section("Gun Pickup")
        addKeybind(innocentTab, "Innocent.GrabKey", {
            Title = "Grab Gun",
            Desc = "Touch the gun drop without moving your character",
            KeyboardOnly = true,
        })
        addToggle(innocentTab, "Innocent.AutoGrab", {
            Title = "Auto Grab Gun",
            Desc = "Grabs any dropped gun the moment it appears, no teleport",
            OnChange = function(value)
                if value then
                    V.Notify("Gun pickup", "Auto grab armed")
                end
            end,
        })
        addToggle(innocentTab, "Innocent.GrabOnSpawn", {
            Title = "Instant On Drop",
            Desc = "Fire the grab the same tick a gun drops instead of waiting the interval",
        })
        addToggle(innocentTab, "Innocent.PickupRemote", {
            Title = "Pickup Remotes",
            Desc = "Call every discovered pickup RemoteEvent or RemoteFunction with the drop",
        })
        addToggle(innocentTab, "Innocent.PickupPrompt", {
            Title = "Prompt And Click",
            Desc = "Fire ProximityPrompt and ClickDetector attached to the drop",
        })
        addToggle(innocentTab, "Innocent.PickupTouch", {
            Title = "Touch Pickup",
            Desc = "firetouchinterest fallback when no pickup remote answers",
        })
        addSlider(innocentTab, "Innocent.GrabInterval", {
            Title = "Grab Retry Interval",
            Desc = "Retry cadence while the gun is still on the ground",
            Min = 0.03, Max = 0.5, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
        })
        addSlider(innocentTab, "Innocent.GrabHold", {
            Title = "Touch Hold",
            Desc = "How long each touch event stays held before release",
            Min = 0.02, Max = 0.2, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
        })
        U.GrabStatus = innocentTab:Label("")
        innocentTab:Label("Remote scan: ReplicatedStorage and PlayerGui, name-matched pickup remotes")
        U.RemoteStatus = innocentTab:Label("")

        innocentTab:Section("Movement")
        addToggle(innocentTab, "Innocent.SpeedEnabled", {
            Title = "Speed Toggle",
            Desc = "Walk speed hard-capped at 22 to avoid invalid-position kicks",
            OnChange = function(value)
                if V.Misc then V.Misc.SetSpeedEnabled(value) end
            end,
        })
        addSlider(innocentTab, "Innocent.Speed", {
            Title = "Walk Speed",
            Desc = "Allowed range 16 to 22 studs per second",
            Min = 16, Max = 22, Step = 1,
            OnChange = function(value)
                if V.Config.Innocent.SpeedEnabled then
                    V.Misc.SetSpeedEnabled(true)
                end
            end,
        })
        U.SpeedStatus = innocentTab:Label("")

        -- ============================== AUTO FARM =============================
        local farmTab = window:Tab({ Title = "Auto Farm" })
        farmTab:Header("Auto Farm", "Collect map coins smoothly at up to 22 studs per second")

        farmTab:Section("Coin Farm")
        addToggle(farmTab, "AutoFarm.Enabled", {
            Title = "Enable Auto Farm",
            Desc = "Glide to each real Coin_Server, register the touch, rest on the ground, repeat",
            OnChange = function(value)
                if V.Notify then
                    V.Notify("Auto Farm", value and "Started" or "Stopped", 2)
                end
            end,
        })
        addSlider(farmTab, "AutoFarm.Speed", {
            Title = "Farm Speed",
            Desc = "Movement speed toward coins. Hard-capped at 22 to avoid server kicks",
            Min = 16, Max = 22, Step = 1,
            Format = function(value) return string.format("%d studs/s", math.floor(value + 0.5)) end,
        })
        addToggle(farmTab, "AutoFarm.GrabGun", {
            Title = "Auto Grab Gun",
            Desc = "Silently use the gun grabber whenever the gun drops during a round",
        })
        addSlider(farmTab, "AutoFarm.RestTime", {
            Title = "Rest Between Coins",
            Desc = "Stand on the floor this long before moving to the next coin",
            Min = 0.3, Max = 8, Step = 0.1, Decimals = 1,
            Format = function(value) return string.format("%.1fs", value) end,
        })
        addSlider(farmTab, "AutoFarm.MaxDistance", {
            Title = "Search Distance",
            Desc = "Ignore coins further than this from your character",
            Min = 100, Max = 4000, Step = 50,
            Format = function(value) return string.format("%dm", math.floor(value + 0.5)) end,
        })
        farmTab:Button({
            Title = "Reset Coin Counter",
            Callback = function()
                if V.AutoFarm then
                    V.AutoFarm.ResetCount()
                    V.Notify("Auto Farm", "Coin counter reset", 2)
                end
            end,
        })
        U.AutoFarmStatus = farmTab:Label("")
        farmTab:Label("Only real CoinCollected events are counted. Coins that refuse to collect are skipped after a few seconds.")

        -- =============================== SHERIFF ==============================
        local sheriffTab = window:Tab({ Title = "Sheriff" })
        sheriffTab:Header("Sheriff", "Silent Aim and fully tunable humanized Flick Shot")

        sheriffTab:Section("Silent Aim")
        addToggle(sheriffTab, "Sheriff.SilentAimEnabled", {
            Title = "Enable Silent Aim",
            Desc = "Master switch. Key auto-equips the gun and fires at the threat",
            OnChange = function(value)
                if V.Combat then V.Combat.ClearSilentToggle() end
                V.Notify("Silent Aim", value and "Enabled" or "Disabled")
            end,
        })
        addKeybind(sheriffTab, "Sheriff.SilentAimKey", {
            Title = "Silent Aim Key",
            Desc = "Hold or toggle to auto-equip and shoot",
            KeyboardOnly = true,
            OnChange = function()
                if V.Combat then V.Combat.ClearSilentToggle() end
            end,
        })
        addDropdown(sheriffTab, "Sheriff.SilentAimMode", {
            Title = "Silent Aim Mode",
            Desc = "Hold fires while held, Toggle flips each key press",
            Values = { "Hold", "Toggle" },
            OnChange = function()
                if V.Combat then V.Combat.ClearSilentToggle() end
            end,
        })
        addSlider(sheriffTab, "Sheriff.EquipDelay", {
            Title = "Equip Sync Delay",
            Desc = "Wait after equipping from Backpack so the server accepts the shot",
            Min = 0.05, Max = 0.35, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
        })
        addToggle(sheriffTab, "Sheriff.SilentAimWallCheck", {
            Title = "Silent Aim Wall Check",
            Desc = "If a wall blocks the shot, do not fire and do not equip the gun, even while the key is held",
        })
        U.CombatStatus = sheriffTab:Label("")

        local flickLocked = not (V.Combat and V.Combat.IsFlickUnlocked and V.Combat.IsFlickUnlocked())
        sheriffTab:Section("Flick Shot")
        if flickLocked then
            sheriffTab:Label("Flick Shot is locked for this user. Whitelist only: psych0pat3, leligoteurprime, ownerofv1")
        end
        addKeybind(sheriffTab, "Sheriff.FlickKey", {
            Title = "Flick Shot Key",
            Desc = "Fires instantly if a threat is in the crosshair, else flicks the camera and fires",
            KeyboardOnly = true,
            Locked = flickLocked,
        })
        addToggle(sheriffTab, "Sheriff.FlickEnabled", {
            Title = "Flick Shot Enabled",
            Desc = "Allow the flick keybind to fire",
            Locked = flickLocked,
        })
        addToggle(sheriffTab, "Sheriff.FlickWallCheck", {
            Title = "Flick Shot Wall Check",
            Desc = "If a wall blocks the shot, do not fire, do not flick and do not equip the gun",
            Locked = flickLocked,
        })
        addToggle(sheriffTab, "Sheriff.FlickAutoEquip", {
            Title = "Auto Equip Gun",
            Desc = "Pull the gun out of the Backpack before flicking",
            Locked = flickLocked,
        })
        addDropdown(sheriffTab, "Sheriff.FlickMode", {
            Title = "Flick Motion",
            Desc = "Humanized uses eased curves + jitter, Snap jumps in one frame",
            Values = { "Humanized", "Snap" },
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickSpeed", {
            Title = "Flick Speed",
            Desc = "Multiplier on the move duration window",
            Min = 0.25, Max = 3, Step = 0.05, Decimals = 2,
            Format = function(value) return string.format("%.2fx", value) end,
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickMoveMin", {
            Title = "Move Time Min",
            Desc = "Fastest base camera travel time in seconds",
            Min = 0.01, Max = 0.6, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickMoveMax", {
            Title = "Move Time Max",
            Desc = "Slowest base camera travel time in seconds",
            Min = 0.02, Max = 1.0, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickCurve", {
            Title = "Flick Curve",
            Desc = "Ease-out exponent. Higher lands faster and settles softer",
            Min = 1, Max = 8, Step = 0.5, Decimals = 1,
            Format = function(value) return string.format("%.1f", value) end,
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickOvershoot", {
            Title = "Overshoot",
            Desc = "Slight arc past the target before locking. 0 disables",
            Min = 0, Max = 3, Step = 0.05, Decimals = 2,
            Locked = flickLocked,
        })
        addToggle(sheriffTab, "Sheriff.FlickHumanize", {
            Title = "Humanize Motion",
            Desc = "Micro-jitter that decays as the flick lands",
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickJitter", {
            Title = "Jitter Amount",
            Desc = "Wobble amplitude in the humanized flick",
            Min = 0, Max = 3, Step = 0.05, Decimals = 2,
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickJitterFreq", {
            Title = "Jitter Frequency",
            Desc = "Speed of the wobble in radians per second",
            Min = 10, Max = 120, Step = 1,
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickLockTime", {
            Title = "Lock Time",
            Desc = "How long the camera stays on target after the flick",
            Min = 0.02, Max = 0.8, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickFireDelay", {
            Title = "Fire Delay",
            Desc = "Extra pause between the camera lock and the shot. 0 fires on lock",
            Min = 0, Max = 0.5, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
            Locked = flickLocked,
        })
        addToggle(sheriffTab, "Sheriff.FlickReturn", {
            Title = "Return Camera",
            Desc = "Glide the camera back where you were looking after the shot",
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickReturnTime", {
            Title = "Return Time",
            Desc = "Duration of the camera glide back to your original view",
            Min = 0.04, Max = 0.8, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
            Locked = flickLocked,
        })
        addDropdown(sheriffTab, "Sheriff.FlickReturnEase", {
            Title = "Return Easing",
            Desc = "Curve used for the camera glide back",
            Values = { "Smooth", "Linear", "Sharp" },
            Locked = flickLocked,
        })
        addDropdown(sheriffTab, "Sheriff.FlickFirePoint", {
            Title = "Aim Point",
            Desc = "Hitbox used for the flick and the shot",
            Values = { "Auto", "Head", "Chest" },
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickCrosshairRange", {
            Title = "Crosshair Radius",
            Desc = "Pixels from screen center for the instant crosshair shot",
            Min = 20, Max = 400, Step = 5,
            Format = function(value) return string.format("%dpx", math.floor(value + 0.5)) end,
            Locked = flickLocked,
        })
        addSlider(sheriffTab, "Sheriff.FlickCooldown", {
            Title = "Flick Cooldown",
            Desc = "Minimum time between flick shots",
            Min = 0.1, Max = 1.5, Step = 0.02, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
            Locked = flickLocked,
        })

        sheriffTab:Section("Shot Control")
        addSlider(sheriffTab, "Sheriff.ShotDelay", {
            Title = "Silent Aim Delay",
            Desc = "Cooldown between Silent Aim shots in seconds",
            Min = 0.15, Max = 1.5, Step = 0.05, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
        })
        addSlider(sheriffTab, "Sheriff.Range", {
            Title = "Max Range",
            Desc = "Target search radius in studs",
            Min = 100, Max = 6000, Step = 50,
            Format = function(value) return string.format("%dm", math.floor(value + 0.5)) end,
        })
        addDropdown(sheriffTab, "Sheriff.Priority", {
            Title = "Target Priority",
            Desc = "Crosshair picks closest to screen center, Nearest picks distance",
            Values = { "Crosshair", "Nearest" },
        })

        -- =============================== MURDER ===============================
        local murderTab = window:Tab({ Title = "Murder" })
        murderTab:Header("Murder", "Kill All and Kill Aura using the real knife remotes")

        murderTab:Section("Kill All")
        addKeybind(murderTab, "Murder.KillAllKey", {
            Title = "Kill All Key",
            Desc = "Runs Kill All on every living opponent this round",
            KeyboardOnly = true,
        })
        murderTab:Button({
            Title = "Run Kill All Now",
            Accent = true,
            Callback = function()
                if V.Murder then
                    V.Murder.StartKillAll()
                end
            end,
        })
        murderTab:Button({
            Title = "Stop Kill All",
            Callback = function()
                if V.Murder then
                    V.Murder.StopKillAll()
                end
            end,
        })

        murderTab:Section("Kill Aura")
        addToggle(murderTab, "Murder.KillAura", {
            Title = "Enable Kill Aura",
            Desc = "Repeats knife contacts on eligible targets within range",
            OnChange = function(value)
                if V.Murder then
                    V.Murder.SetKillAura(value)
                end
                if V.Notify then
                    V.Notify("Kill Aura", value and "Enabled" or "Disabled", 2)
                end
            end,
        })
        addSlider(murderTab, "Murder.Range", {
            Title = "Aura Range",
            Desc = "Maximum target distance. Top value means the whole server",
            Min = 10, Max = 1000, Step = 10,
            Format = function(value)
                if value >= 1000 then
                    return "Global"
                end
                return string.format("%dm", math.floor(value + 0.5))
            end,
        })
        addSlider(murderTab, "Murder.Interval", {
            Title = "Contact Interval",
            Desc = "Delay between knife contact sends per target",
            Min = 0.05, Max = 1.0, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
        })
        addDropdown(murderTab, "Murder.TargetMode", {
            Title = "Aura Targets",
            Desc = "All hits everyone in range, Nearest only the closest, Selected uses Fling target",
            Values = { "All", "Nearest", "Selected" },
        })
        addToggle(murderTab, "Murder.AutoEquip", {
            Title = "Auto Equip Knife",
            Desc = "Pull the knife out of the Backpack automatically when needed",
        })
        addToggle(murderTab, "Murder.AutoSwing", {
            Title = "Auto Swing",
            Desc = "Fires KnifeStabbed alongside contacts so the swing matches the hit",
        })
        murderTab:Button({
            Title = "Reset Murder Stats",
            Callback = function()
                if V.Murder then
                    V.Murder.ResetStats()
                    V.Notify("Murder", "Stats reset", 2)
                end
            end,
        })
        U.MurderStatus = murderTab:Label("")
        murderTab:Label("Kill All needs the Murderer knife and stops when the round ends or you die.")

        -- ================================ FLING ===============================
        local flingTab = window:Tab({ Title = "Fling" })
        flingTab:Header("Fling", "Fling, teleport to players and anti-fling protection")

        flingTab:Section("Target")
        addPlayerList(flingTab, "Fling.TargetName", {
            Title = "Player List",
            OnChange = function(name)
                V.Notify("Fling target", "Selected " .. tostring(name))
            end,
        })
        addDropdown(flingTab, "Fling.TargetMode", {
            Title = "Target Pick",
            Desc = "Selected uses the list above, others pick automatically",
            Values = { "Selected", "Nearest", "Crosshair" },
        })

        flingTab:Section("Teleport")
        flingTab:Button({
            Title = "Teleport To Target Now",
            Accent = true,
            Callback = function()
                if V.Teleport then
                    local ok, message = V.Teleport.TeleportToTarget()
                    if V.Notify then
                        if ok then
                            V.Notify("Teleport", "Teleported to " .. tostring(message), 2)
                        else
                            V.Notify("Teleport", tostring(message), 3)
                        end
                    end
                end
            end,
        })
        addToggle(flingTab, "Fling.TeleportLoop", {
            Title = "Loop Teleport",
            Desc = "Keep teleporting onto the selected target until turned off",
            OnChange = function()
                if V.Teleport then
                    V.Teleport.SyncLoop()
                end
            end,
        })
        addKeybind(flingTab, "Fling.TeleportKey", {
            Title = "Teleport Key",
            Desc = "Teleport to the selected target once",
            KeyboardOnly = true,
        })
        addKeybind(flingTab, "Fling.LoopTeleportKey", {
            Title = "Loop Teleport Key",
            Desc = "Start or stop the loop teleport",
            KeyboardOnly = true,
        })
        addSlider(flingTab, "Fling.TeleportDelay", {
            Title = "Loop Delay",
            Desc = "Pause between loop teleports. Lower is faster, 0.06s is smooth",
            Min = 0.03, Max = 0.5, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
        })
        U.TeleportStatus = flingTab:Label("")

        flingTab:Section("Fling Controls")
        addKeybind(flingTab, "Fling.FlingKey", {
            Title = "Fling Key",
            Desc = "Start or stop the fling on the selected target",
            KeyboardOnly = true,
        })
        addDropdown(flingTab, "Fling.Mode", {
            Title = "Fling Mode",
            Desc = "Void slams the target straight down through the floor, Spin drives it sideways across the map",
            Values = { "Void", "Spin" },
        })
        addSlider(flingTab, "Fling.SpinRate", {
            Title = "Spin Rate",
            Desc = "Spin spike alternated every physics step during the hit",
            Min = 30, Max = 900, Step = 10,
        })
        addSlider(flingTab, "Fling.PushSpeed", {
            Title = "Push Speed",
            Desc = "Velocity driven into the target every physics step. Higher hits harder and punches through the floor",
            Min = 3000, Max = 100000, Step = 500,
            Format = function(value) return tostring(math.floor(value + 0.5)) end,
        })
        addSlider(flingTab, "Fling.HoldOffset", {
            Title = "Contact Overlap",
            Desc = "How deep your body overlaps the target when the hit starts. Lower sends straighter, higher digs in",
            Min = 0.8, Max = 3, Step = 0.1, Decimals = 1,
            Format = function(value) return string.format("%.2f studs", value * 0.1) end,
        })
        addSlider(flingTab, "Fling.BurstDuration", {
            Title = "Burst Duration",
            Desc = "Seconds each push burst lasts before a short recovery",
            Min = 0.15, Max = 2, Step = 0.05, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
        })
        addSlider(flingTab, "Fling.RecoveryDuration", {
            Title = "Recovery Delay",
            Desc = "Pause before the next burst",
            Min = 0.05, Max = 1, Step = 0.01, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
        })
        flingTab:Button({
            Title = "Fling Selected Player Now",
            Accent = true,
            Callback = function()
                if V.Fling then
                    local ok, message = V.Fling.Start(nil)
                    if not ok then
                        V.Notify("Fling", tostring(message))
                    end
                end
            end,
        })
        flingTab:Button({
            Title = "Stop Fling",
            Callback = function()
                if V.Fling then V.Fling.Stop("Stopped from menu") end
            end,
        })
        U.FlingStatus = flingTab:Label("")
        U.FlingReport = flingTab:Label("")

        flingTab:Section("Automation")
        addToggle(flingTab, "Fling.AutoFling", {
            Title = "Auto Fling",
            Desc = "Restarts the fling whenever an eligible target is in range",
        })
        addSlider(flingTab, "Fling.AutoRange", {
            Title = "Auto Range",
            Desc = "Maximum distance for auto fling, 0 means unlimited",
            Min = 0, Max = 2000, Step = 10,
            Format = function(value) return string.format("%dm", math.floor(value + 0.5)) end,
        })
        addSlider(flingTab, "Fling.MaxBursts", {
            Title = "Max Bursts",
            Desc = "Burst cap per run, 0 means unlimited",
            Min = 0, Max = 10, Step = 1,
            Format = function(value) return value == 0 and "unlimited" or tostring(math.floor(value + 0.5)) end,
        })
        addToggle(flingTab, "Fling.ReturnToStart", {
            Title = "Return To Start",
            Desc = "Glide back to your saved floor spot when the fling stops and retry until dead",
        })
        addToggle(flingTab, "Fling.CancelOnMove", {
            Title = "Cancel On Move",
            Desc = "Stop flinging when you press movement keys",
        })

        flingTab:Section("Anti-Fling")
        addToggle(flingTab, "AntiFling.Enabled", {
            Title = "Enable Anti-Fling",
            Desc = "Remove collision with other players and rewind forced launches",
        })
        addSlider(flingTab, "AntiFling.SpeedMultiplier", {
            Title = "Speed Threshold",
            Desc = "Multiplier on walk and jump speed used to flag a flinger",
            Min = 0.4, Max = 3, Step = 0.05, Decimals = 2,
            Format = function(value) return string.format("%.2fx", value) end,
        })
        addSlider(flingTab, "AntiFling.SpinLimit", {
            Title = "Spin Limit",
            Desc = "Angular velocity in rad/s above which a launch is treated as a fling",
            Min = 10, Max = 300, Step = 5,
        })
        addSlider(flingTab, "AntiFling.ThreatDuration", {
            Title = "Threat Memory",
            Desc = "Seconds a fast loose part stays collision-stripped near you",
            Min = 0.5, Max = 10, Step = 0.5, Decimals = 1,
            Format = function(value) return string.format("%.1fs", value) end,
        })
        addSlider(flingTab, "AntiFling.GracePeriod", {
            Title = "Self Grace",
            Desc = "Stable time required before a new safe frame is recorded",
            Min = 0.1, Max = 3, Step = 0.05, Decimals = 2,
            Format = function(value) return string.format("%.2fs", value) end,
        })
        addSlider(flingTab, "AntiFling.TouchRadius", {
            Title = "Touch Shield Radius",
            Desc = "Kept for config compatibility. Collision is removed for every player",
            Min = 4, Max = 60, Step = 1,
        })
        addSlider(flingTab, "AntiFling.LooseRadius", {
            Title = "Loose Shield Radius",
            Desc = "Radius around you scanned for loose parts moving at fling speed",
            Min = 2, Max = 20, Step = 1,
        })
        U.AntiFlingStatus = flingTab:Label("")

        -- ================================ TRADE ===============================
        local tradeTab = window:Tab({ Title = "Trades" })
        tradeTab:Header("Trades", "Supreme Values overlays inside the trade window")

        tradeTab:Section("Trade Helper")
        addToggle(tradeTab, "Trade.Enabled", {
            Title = "Enable Trade Helper",
            Desc = "Watch TradeGUI offers and show value overlays",
        })
        addToggle(tradeTab, "Trade.Panel", {
            Title = "Offer Value Panel",
            Desc = "Side panel with each offer total and net difference",
        })
        addToggle(tradeTab, "Trade.Badges", {
            Title = "Item Value Badges",
            Desc = "Live value label on every visible offer slot",
        })
        addToggle(tradeTab, "Trade.AutoFetch", {
            Title = "Auto Fetch Values",
            Desc = "Download Supreme Values when a trade opens",
        })
        tradeTab:Button({
            Title = "Refresh Supreme Values Now",
            Accent = true,
            Callback = function()
                V.Trade.Fetch(true, true)
            end,
        })
        U.TradeStatus = tradeTab:Label("")
        tradeTab:Label("Data source: supremevalues.com/mm2/values, cached in " .. tostring(V.ValuesCachePath or V.ConfigPath))

        -- ================================= MISC ===============================
        local miscTab = window:Tab({ Title = "Misc" })
        miscTab:Header("Misc", "Performance tools and legacy toggles")

        miscTab:Section("Performance")
        addToggle(miscTab, "Misc.FpsCapEnabled", {
            Title = "FPS Cap",
            Desc = "Set the engine frame cap through the executor",
            OnChange = function(value)
                local ok = V.Misc.ApplyFpsCap()
                if not ok and V.Notify then
                    V.Notify("FPS Cap", V.Misc.FpsStatus, 4)
                end
            end,
        })
        addSlider(miscTab, "Misc.FpsCap", {
            Title = "FPS Cap Value",
            Desc = "Frame cap applied while FPS Cap is enabled",
            Min = 30, Max = 360, Step = 5,
            OnChange = function(value)
                if V.Config.Misc.FpsCapEnabled then
                    V.Misc.ApplyFpsCap()
                end
            end,
        })
        addToggle(miscTab, "Misc.AntiLag", {
            Title = "Anti-Lag",
            Desc = "Suppress lighting post-effects and shadows",
            OnChange = function()
                V.Misc.ApplyAntiLag()
            end,
        })
        U.FpsStatus = miscTab:Label("")
        miscTab:Section("Teleport")
        miscTab:Button({
            Title = "Teleport To Lobby",
            Accent = true,
            Callback = function()
                if V.Teleport then
                    V.Teleport.TeleportToLobby()
                end
            end,
        })
        miscTab:Button({
            Title = "Teleport To Map",
            Accent = true,
            Callback = function()
                if V.Teleport then
                    V.Teleport.TeleportToMap()
                end
            end,
        })
        miscTab:Label("Lobby moves you to the nearest lobby spawn. Map moves you to the active map spawn.")
        miscTab:Section("Legacy")
        addToggle(miscTab, "Misc.StreamProof", {
            Title = "Stream Proof (non-functional)",
            Desc = "Kept for config compatibility. Has no effect and is ignored by this build",
        })
        U.StreamStatus = miscTab:Label("")

        -- Restore last active tab on rebuild, default to Sheriff for quick combat access.
        local initial = nil
        if initialTab then
            for _, tab in ipairs(window.Tabs) do
                if tab.Title == initialTab then
                    initial = tab
                    break
                end
            end
        end
        window:SelectTab(initial or sheriffTab)

        -- Menu open/close hotkey. Lives on config so the Settings keybind rebinds it live.
        U.LocalConns[#U.LocalConns + 1] = UIS.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            if U.Window and U.Window.IsCapturing then
                return
            end
            local focused = UIS:GetFocusedTextBox()
            if focused then
                return
            end
            local key = input.KeyCode.Name
            local bind = tostring(V.Config.General.GuiKey or "None")
            if key and key ~= "None" and key == bind then
                U.Window:ToggleVisible()
            end
        end)

        local lastText = {}
        local function setLabel(label, key, text)
            if label and label.Parent and lastText[key] ~= text then
                lastText[key] = text
                label.Text = text
            end
        end
        task.spawn(function()
            while V.Alive and U.Generation == generation do
                if U.Window and not U.Window.Destroyed then
                    setLabel(U.CombatStatus, "combat", V.Combat.GetStatus())
                    local grab = V.Pickup.HasGun() and "Gun pickup: holding the gun" or ("Gun pickup: " .. V.Pickup.GetStatus())
                    setLabel(U.GrabStatus, "grab", grab)
                    setLabel(U.RemoteStatus, "remote", V.Pickup.GetRemoteInfo())
                    if V.Fling then
                        local selectedName = tostring(V.Config.Fling.TargetName or "")
                        local prefix = selectedName ~= "" and ("Selected: " .. selectedName .. " | ") or ""
                        setLabel(U.FlingStatus, "fling", prefix .. V.Fling.GetStatus())
                        local rep = V.Fling.GetReport()
                        local reportText = ("Engine: %s | %s | bursts %d | contacts %d | speed %.0f | moved %.0f")
                            :format(tostring(rep.Phase), tostring(rep.Mode), tonumber(rep.Bursts) or 0,
                                tonumber(rep.ContactSteps) or 0, tonumber(rep.MaxSpeed) or 0,
                                tonumber(rep.Displacement) or 0)
                        setLabel(U.FlingReport, "flingreport", reportText)
                    end
                    if V.Teleport then
                        setLabel(U.TeleportStatus, "teleport", V.Teleport.GetStatus())
                    end
                    if V.AntiFling then
                        setLabel(U.AntiFlingStatus, "antifling", V.AntiFling.GetStatus())
                    end
                    if V.AutoFarm then
                        setLabel(U.AutoFarmStatus, "autofarm", (V.AutoFarm.GetStatus()))
                    end
                    if V.Murder then
                        setLabel(U.MurderStatus, "murder", (V.Murder.GetStatus()))
                    end
                    setLabel(U.SpeedStatus, "speed", V.Misc.SpeedStatus)
                    local tradeStatus = V.Trade.Status
                    if V.Trade.Loaded then
                        tradeStatus = ("%s | %d items | updated %s"):format(tradeStatus, V.Trade.PriceCount, tostring(V.Trade.UpdatedAt))
                    end
                    setLabel(U.TradeStatus, "trade", tradeStatus)
                    setLabel(U.StreamStatus, "stream", "Stream proof: disabled in this build")
                    setLabel(U.FpsStatus, "fps", V.Misc.FpsStatus .. " | " .. V.Misc.AntiLagStatus)
                end
                task.wait(0.2)
            end
        end)

        return window
    end

    function U.Cleanup()
        U.DisconnectLocal()
        if U.Window then
            U.Window:Destroy()
            U.Window = nil
        end
        U.Setters = {}
    end

    return U
end)()
-- ==== 99_boot.lua ====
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
