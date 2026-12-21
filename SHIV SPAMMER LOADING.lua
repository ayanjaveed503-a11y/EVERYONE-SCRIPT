-- ══════════════════════════════════════════════════════════════════
--  SHIV SPAMMER  |  2-PAGE RED & YELLOW CINEMATIC LOADING SCREEN
--  Features:
--   • Loading screen fades in smoothly behind the animated effects
--   • Word-by-word animated reveal on both pages
--   • Falling blood rain effect from the top of the screen
--   • Universal Executor Support (Delta, Arceus X, Fluxus, Codex, iOS)
-- ══════════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui")

-- Target hub loadstring URL (replace with your raw URL if needed)
local MAIN_LOADSTRING_URL = "https://raw.githubusercontent.com/ayanjaveed503-a11y/EVERYONE-SCRIPT/refs/heads/main/SHIV%20SPAMMER.lua"

local THEME = {
    BgObsidian = Color3.fromRGB(9, 3, 5),
    BgPanel    = Color3.fromRGB(22, 7, 11),
    BgTrack    = Color3.fromRGB(40, 12, 16),
    RedHot     = Color3.fromRGB(240, 28, 48),
    RedBlood   = Color3.fromRGB(165, 8, 22),
    RedDark    = Color3.fromRGB(100, 6, 16),
    YellowNeon = Color3.fromRGB(255, 224, 54),
    YellowDeep = Color3.fromRGB(245, 150, 12),
    White      = Color3.fromRGB(255, 251, 240),
    Muted      = Color3.fromRGB(235, 198, 138),
}

local function universalHttpGet(url)
    if syn and syn.request then
        return syn.request({ Url = url, Method = "GET" }).Body
    elseif fluxus and fluxus.request then
        return fluxus.request({ Url = url, Method = "GET" }).Body
    elseif request then
        return request({ Url = url, Method = "GET" }).Body
    elseif http_request then
        return http_request({ Url = url, Method = "GET" }).Body
    elseif http and http.request then
        return http.request({ Url = url, Method = "GET" }).Body
    else
        return game:HttpGet(url)
    end
end

local function addCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1.5
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

-- Cleanup previous instance
local oldGui = playerGui:FindFirstChild("ShivSpammerBloodLoader")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "ShivSpammerBloodLoader"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999999
gui.Parent = playerGui

local isCancelled = false
local hasLaunched = false

-- 1. Backdrop Layer (ZIndex 1 - sits behind everything)
local bg = Instance.new("Frame")
bg.Name = "Backdrop"
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = THEME.BgObsidian
bg.BackgroundTransparency = 1
bg.BorderSizePixel = 0
bg.ZIndex = 1
bg.Parent = gui

local bgGrad = Instance.new("UIGradient")
bgGrad.Rotation = 125
bgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(62, 6, 14)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 3, 6)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(72, 34, 4)),
})
bgGrad.Parent = bg

-- Smooth fade-in for the background behind the words & rain
TweenService:Create(bg, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
    BackgroundTransparency = 0
}):Play()

-- 2. Blood Rain Layer (ZIndex 3 - behind cards or over backdrop)
local rainLayer = Instance.new("Frame")
rainLayer.Name = "BloodRainLayer"
rainLayer.Size = UDim2.new(1, 0, 1, 0)
rainLayer.BackgroundTransparency = 1
rainLayer.ClipsDescendants = true
rainLayer.ZIndex = 3
rainLayer.Parent = gui

local function startBloodRain()
    task.spawn(function()
        while rainLayer and rainLayer.Parent and not isCancelled do
            local drop = Instance.new("Frame")
            local w = math.random(2, 5)
            local h = math.random(22, 62)
            local startX = math.random(1, 99) / 100
            local fallTime = math.random(55, 115) / 100

            drop.Size = UDim2.new(0, w, 0, h)
            drop.Position = UDim2.new(startX, 0, 0, -h - 10)
            drop.BackgroundColor3 = (math.random(1, 3) == 1) and THEME.RedHot or THEME.RedBlood
            drop.BackgroundTransparency = math.random(10, 35) / 100
            drop.BorderSizePixel = 0
            drop.ZIndex = 4
            drop.Parent = rainLayer
            addCorner(drop, 99)

            local dropGrad = Instance.new("UIGradient")
            dropGrad.Rotation = 90
            dropGrad.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.85),
                NumberSequenceKeypoint.new(0.45, 0.15),
                NumberSequenceKeypoint.new(1, 0.0),
            })
            dropGrad.Parent = drop

            local fallTween = TweenService:Create(drop, TweenInfo.new(fallTime, Enum.EasingStyle.Linear), {
                Position = UDim2.new(startX, 0, 1.05, 0)
            })
            fallTween:Play()
            fallTween.Completed:Connect(function()
                if drop and drop.Parent then
                    drop:Destroy()
                end
            end)

            task.wait(math.random(3, 8) / 100)
        end
    end)
end

-- Word-by-word reveal helper
local function typeWords(label, fullText, delayPerWord)
    label.Text = ""
    local words = {}
    for w in string.gmatch(fullText, "%S+") do
        table.insert(words, w)
    end
    local current = ""
    for i, w in ipairs(words) do
        if isCancelled or not label or not label.Parent then return end
        current = (i == 1) and w or (current .. " " .. w)
        label.Text = current
        task.wait(delayPerWord or 0.22)
    end
end

-- Build a single loading page card (ZIndex 10 - floats above rain & backdrop)
local function buildPage(pageTag, headlineText, barLabelText, gradColors, iconEmoji)
    local page = Instance.new("Frame")
    page.Name = pageTag
    page.Size = UDim2.new(0, 490, 0, 300)
    page.AnchorPoint = Vector2.new(0.5, 0.5)
    page.Position = UDim2.new(0.5, 0, 0.5, 0)
    page.BackgroundColor3 = THEME.BgPanel
    page.BackgroundTransparency = 0.08
    page.BorderSizePixel = 0
    page.Visible = false
    page.ZIndex = 10
    page.Parent = gui
    addCorner(page, 26)

    local stroke = addStroke(page, THEME.YellowNeon, 2.5, 0.05)
    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.RedHot),
        ColorSequenceKeypoint.new(0.5, THEME.YellowNeon),
        ColorSequenceKeypoint.new(1, THEME.RedHot),
    })
    strokeGrad.Parent = stroke

    task.spawn(function()
        while strokeGrad and strokeGrad.Parent and not isCancelled do
            strokeGrad.Rotation = (strokeGrad.Rotation + 3) % 360
            task.wait(0.03)
        end
    end)

    -- Page Badge
    local badge = Instance.new("Frame")
    badge.Size = UDim2.new(0, 114, 0, 26)
    badge.AnchorPoint = Vector2.new(0.5, 0)
    badge.Position = UDim2.new(0.5, 0, 0, 16)
    badge.BackgroundColor3 = THEME.RedDark
    badge.BorderSizePixel = 0
    badge.ZIndex = 11
    badge.Parent = page
    addCorner(badge, 99)
    addStroke(badge, THEME.YellowNeon, 1.4, 0.15)

    local badgeLbl = Instance.new("TextLabel")
    badgeLbl.Size = UDim2.new(1, 0, 1, 0)
    badgeLbl.BackgroundTransparency = 1
    badgeLbl.Text = pageTag
    badgeLbl.TextColor3 = THEME.YellowNeon
    badgeLbl.TextSize = 11
    badgeLbl.Font = Enum.Font.GothamBlack
    badgeLbl.ZIndex = 12
    badgeLbl.Parent = badge

    -- Brand Header (SHIV SPAMMER)
    local brandLbl = Instance.new("TextLabel")
    brandLbl.Size = UDim2.new(1, -30, 0, 36)
    brandLbl.Position = UDim2.new(0, 15, 0, 50)
    brandLbl.BackgroundTransparency = 1
    brandLbl.Text = ""
    brandLbl.TextColor3 = THEME.YellowNeon
    brandLbl.TextSize = 28
    brandLbl.Font = Enum.Font.GothamBlack
    brandLbl.ZIndex = 11
    brandLbl.Parent = page

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -30, 0, 22)
    subLbl.Position = UDim2.new(0, 15, 0, 88)
    subLbl.BackgroundTransparency = 1
    subLbl.Text = ""
    subLbl.TextColor3 = THEME.White
    subLbl.TextSize = 14
    subLbl.Font = Enum.Font.GothamBold
    subLbl.ZIndex = 11
    subLbl.Parent = page

    -- Bar Title + %
    local barTitle = Instance.new("TextLabel")
    barTitle.Size = UDim2.new(0.76, 0, 0, 24)
    barTitle.Position = UDim2.new(0, 30, 0, 146)
    barTitle.BackgroundTransparency = 1
    barTitle.Text = ""
    barTitle.TextColor3 = THEME.YellowNeon
    barTitle.TextSize = 14
    barTitle.TextXAlignment = Enum.TextXAlignment.Left
    barTitle.TextTruncate = Enum.TextTruncate.AtEnd
    barTitle.Font = Enum.Font.GothamBlack
    barTitle.ZIndex = 11
    barTitle.Parent = page

    local pctLbl = Instance.new("TextLabel")
    pctLbl.Size = UDim2.new(0.24, -30, 0, 24)
    pctLbl.Position = UDim2.new(0.76, 0, 0, 146)
    pctLbl.BackgroundTransparency = 1
    pctLbl.Text = "0%"
    pctLbl.TextColor3 = THEME.White
    pctLbl.TextSize = 14
    pctLbl.TextXAlignment = Enum.TextXAlignment.Right
    pctLbl.Font = Enum.Font.GothamBlack
    pctLbl.ZIndex = 11
    pctLbl.Parent = page

    -- Loading Bar Track
    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -60, 0, 22)
    track.Position = UDim2.new(0, 30, 0, 178)
    track.BackgroundColor3 = THEME.BgTrack
    track.BorderSizePixel = 0
    track.ClipsDescendants = true
    track.ZIndex = 11
    track.Parent = page
    addCorner(track, 99)
    addStroke(track, THEME.YellowDeep, 1.5, 0.15)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.new(1, 1, 1)
    fill.BorderSizePixel = 0
    fill.ClipsDescendants = true
    fill.ZIndex = 12
    fill.Parent = track
    addCorner(fill, 99)

    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = gradColors
    fillGrad.Parent = fill

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, -40, 0, 24)
    statusLbl.Position = UDim2.new(0, 20, 1, -42)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = "Initializing..."
    statusLbl.TextColor3 = THEME.Muted
    statusLbl.TextSize = 12
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.ZIndex = 11
    statusLbl.Parent = page

    return {
        frame = page,
        brandLbl = brandLbl,
        brandText = iconEmoji .. " SHIV SPAMMER " .. iconEmoji,
        subLbl = subLbl,
        subText = headlineText,
        barTitle = barTitle,
        barText = barLabelText,
        fill = fill,
        pctLbl = pctLbl,
        statusLbl = statusLbl,
    }
end

-- Page 1: 🔥AG KA BAAP ZM🔥
local page1 = buildPage(
    "PAGE 1 / 2",
    "STAGE 1  •  RED & YELLOW CORE",
    "🔥AG KA BAAP ZM🔥",
    ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.RedDark),
        ColorSequenceKeypoint.new(0.55, THEME.RedHot),
        ColorSequenceKeypoint.new(1, THEME.YellowNeon),
    }),
    "🔥"
)

-- Page 2: *🔥SHIV SPAMMER LORDING 🔥*
local page2 = buildPage(
    "PAGE 2 / 2",
    "STAGE 2  •  FINAL LOADSTRING PREP",
    "*🔥SHIV SPAMMER LORDING 🔥*",
    ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.YellowDeep),
        ColorSequenceKeypoint.new(0.5, THEME.YellowNeon),
        ColorSequenceKeypoint.new(1, THEME.RedHot),
    }),
    "⚡"
)

local function runPage(pg, duration, doneText, triggerBloodAfterWords)
    pg.frame.Visible = true
    pg.frame.Size = UDim2.new(0, 445, 0, 272)
    TweenService:Create(pg.frame, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 490, 0, 300)
    }):Play()

    -- Reveal words one by one
    typeWords(pg.brandLbl, pg.brandText, 0.22)
    typeWords(pg.subLbl, pg.subText, 0.14)
    typeWords(pg.barTitle, pg.barText, 0.18)

    if triggerBloodAfterWords then
        startBloodRain()
    end

    -- Progress fill
    local tween = TweenService:Create(pg.fill, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(1, 0, 1, 0)
    })
    tween:Play()

    local steps = 28
    for i = 1, steps do
        if isCancelled then return end
        pg.pctLbl.Text = tostring(math.floor((i / steps) * 100)) .. "%"
        task.wait(duration / steps)
    end
    pg.pctLbl.Text = "100%"
    pg.statusLbl.Text = doneText
    task.wait(0.45)
end

local function executeLoadstring()
    if hasLaunched then return end
    hasLaunched = true
    page2.statusLbl.Text = "Launching loadstring..."
    task.wait(0.45)

    if gui and gui.Parent then
        gui:Destroy()
    end

    pcall(function()
        local code = universalHttpGet(MAIN_LOADSTRING_URL)
        if code and #code > 0 then
            loadstring(code)()
        end
    end)
end

task.spawn(function()
    -- Small pause so background fades in behind the UI smoothly
    task.wait(0.35)

    page1.statusLbl.Text = "Revealing Stage 1..."
    runPage(page1, 2.2, "Page 1 Complete — Switching to Page 2...", true)
    if isCancelled then return end

    page1.frame.Visible = false
    task.wait(0.18)

    page2.statusLbl.Text = "Revealing Stage 2..."
    runPage(page2, 2.4, "Ready — Executing Hub...", false)
    if isCancelled then return end

    executeLoadstring()
end)
