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
