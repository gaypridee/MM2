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
