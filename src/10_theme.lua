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
