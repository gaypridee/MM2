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
