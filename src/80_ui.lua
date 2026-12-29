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
