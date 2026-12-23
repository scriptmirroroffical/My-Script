local Players = game:GetService("Players")
local player = Players.LocalPlayer

local CATALOG_IDS = {
    idle1    = 137273817835971,
    idle2    = 137273817835971,
    run      = 70841708593861,
    walk     = 93952528577974,
    jump     = 79534551779955,
    fall     = 93811344606236,
    climb    = 114158755065309,
    swim     = 99559196758012,
    swimidle = 99559196758012,
}

local RESOLVED_IDS = {}
local ATTR_LAST = "R6ThinkPack_Applied"

local function resolveRawIds()
    local cache = {}
    for key, catId in pairs(CATALOG_IDS) do
        if cache[catId] then
            RESOLVED_IDS[key] = cache[catId]
        else
            local ok, objs = pcall(function()
                return game:GetObjects("rbxassetid://" .. tostring(catId))
            end)
            if ok and objs and objs[1] then
                local anim = objs[1]:FindFirstChildWhichIsA("Animation", true)
                if anim and anim.AnimationId ~= "" then
                    RESOLVED_IDS[key] = anim.AnimationId
                    cache[catId] = anim.AnimationId
                end
                objs[1]:Destroy()
            end
        end
    end
end

local function waitForAnimate(char)
    for _ = 1, 40 do
        local a = char:FindFirstChild("Animate")
        if a and a:FindFirstChild("idle") and a:FindFirstChild("run") and a:FindFirstChild("walk") then
            return a
        end
        task.wait(0.1)
    end
    return nil
end

local function setAnim(obj, id)
    if obj and id then
        obj.AnimationId = id
    end
end

local function ensureAnim(folder, name)
    if not folder then return nil end
    local a = folder:FindFirstChild(name)
    if not a then
        a = Instance.new("Animation")
        a.Name = name
        a.Parent = folder
    end
    return a
end

local function ensureIdleSlots(idleFolder, n)
    if not idleFolder then return end
    n = n or 2
    for i = 1, n do
        ensureAnim(idleFolder, "Animation" .. i)
    end
end

local function stopAllTracks(hum)
    if not hum then return end
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do
        pcall(function() t:Stop(0) end)
    end
end

local function applyR6Think()
    if next(RESOLVED_IDS) == nil then
        resolveRawIds()
    end

    local char = player.Character or player.CharacterAdded:Wait()
    local animate = waitForAnimate(char)
    if not animate then
        warn("[R6Think] Animate not found")
        return false
    end

    local hum = char:FindFirstChildOfClass("Humanoid")
    stopAllTracks(hum)

    local runObj      = ensureAnim(animate:FindFirstChild("run"),      "RunAnim")
    local walkObj     = ensureAnim(animate:FindFirstChild("walk"),     "WalkAnim")
    local jumpObj     = ensureAnim(animate:FindFirstChild("jump"),     "JumpAnim")
    local fallObj     = ensureAnim(animate:FindFirstChild("fall"),     "FallAnim")
    local climbObj    = ensureAnim(animate:FindFirstChild("climb"),    "ClimbAnim")
    local swimObj     = ensureAnim(animate:FindFirstChild("swim"),     "Swim")
    local swimIdleObj = ensureAnim(animate:FindFirstChild("swimidle"), "SwimIdle")
    local idleFolder  = animate:FindFirstChild("idle")

    setAnim(runObj,      RESOLVED_IDS.run)
    setAnim(walkObj,     RESOLVED_IDS.walk)
    setAnim(jumpObj,     RESOLVED_IDS.jump)
    setAnim(fallObj,     RESOLVED_IDS.fall)
    setAnim(climbObj,    RESOLVED_IDS.climb)
    setAnim(swimObj,     RESOLVED_IDS.swim)
    setAnim(swimIdleObj, RESOLVED_IDS.swimidle)

    if idleFolder then
        ensureIdleSlots(idleFolder, 2)
        setAnim(idleFolder:FindFirstChild("Animation1"), RESOLVED_IDS.idle1)
        setAnim(idleFolder:FindFirstChild("Animation2"), RESOLVED_IDS.idle2)
    end
    
    animate.Disabled = true
    task.wait(0.06)
    animate.Disabled = false

    if hum then
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.Landed)
            task.wait(0.03)
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
    end

    pcall(function() player:SetAttribute(ATTR_LAST, true) end)
    return true
end

player.CharacterAdded:Connect(function()
    task.wait(0.6)
    if player:GetAttribute(ATTR_LAST) then
        applyR6Think()
    end
end)

task.defer(function()
    task.wait(0.5)
    applyR6Think()
end)
