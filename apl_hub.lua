-- NEWBIE HUB (Minimal Bento UI v2) | Anime Pixel Legends
repeat task.wait() until game:IsLoaded()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local StatsService = game:GetService("Stats")
local TS = game:GetService("TweenService")

local P = Players.LocalPlayer
local PG = P:WaitForChild("PlayerGui")
local R = ReplicatedStorage:WaitForChild("Remotes")

-- รายชื่อบอสและ ID (หากบอสโกเลมในเกมใช้ชื่อ ID อื่น สามารถแก้คำว่า "raid_golem" ตรงนี้ได้)
local BossList = {
    {name = "บอสปืน",    id = "raid_gun"},
    {name = "บอสสองสี",  id = "rb_twin"},
    {name = "บอสโกเลม", id = "raid_golem"}
}

-- ตั้งค่าการทำงาน
local C = {
    Boss = false,
    BossIdx = 1,
    Diff = 1,
    Skip = true,
    Roll = false,
    Pass = false,
    Banner = "cloverrivals"
}

local RollStats = {Total=0, Secret=0, Mythic=0, Legend=0, Other=0, Last="-"}
local Codes = {"60KCCU","50KCCU","40KCCU","30KCCU","20KCCU","MAINT","THANKYOUCCU!","JUSTICEFORCRYUX!","Sorryreset!","QOLUPDATE","THANKS1K","UPDATE3!","SORRY4BUGS"}

-- ฟอนต์ไทยไม่มีหัว & โทนสีหลัก-รอง
local FMain = Font.fromEnum(Enum.Font.BuilderSans)
local FBold = Font.fromEnum(Enum.Font.BuilderSansBold)
local Theme = {
    BgMain   = Color3.fromRGB(13, 14, 18),
    BgSide   = Color3.fromRGB(18, 20, 26),
    CardDark = Color3.fromRGB(22, 24, 31),
    SubCard  = Color3.fromRGB(28, 31, 40),
    Accent   = Color3.fromRGB(226, 232, 240),
    Blue     = Color3.fromRGB(56, 189, 248),
    Secret   = Color3.fromRGB(244, 63, 94),
    TextMain = Color3.fromRGB(248, 250, 252),
    TextSub  = Color3.fromRGB(148, 163, 184),
    Stroke   = Color3.fromRGB(38, 42, 54)
}

local function call(rem, ...)
    if not rem then return end
    return pcall(function(...) return rem:IsA("RemoteFunction") and rem:InvokeServer(...) or rem:FireServer(...) end, ...)
end

-- ล้าง UI เก่า
local parent = (gethui and gethui()) or game:GetService("CoreGui") or PG
if parent:FindFirstChild("NewbieHub_Minimal") then parent.NewbieHub_Minimal:Destroy() end
local gui = Instance.new("ScreenGui", parent); gui.Name = "NewbieHub_Minimal"; gui.ResetOnSpawn = false

-- หน้าต่างหลัก
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 480, 0, 295)
main.Position = UDim2.new(0.5, -240, 0.5, -147)
main.BackgroundColor3 = Theme.BgMain
main.Active = true; main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
local mStroke = Instance.new("UIStroke", main); mStroke.Color = Theme.Stroke; mStroke.Thickness = 1

-- แถบด้านบน
local topBar = Instance.new("Frame", main)
topBar.Size = UDim2.new(1, 0, 0, 34); topBar.BackgroundColor3 = Theme.BgSide; topBar.BorderSizePixel = 0
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

local mark = Instance.new("Frame", topBar)
mark.Size = UDim2.new(0, 8, 0, 8); mark.Position = UDim2.new(0, 14, 0.5, -4)
mark.BackgroundColor3 = Theme.Blue; mark.Rotation = 45
Instance.new("UICorner", mark).CornerRadius = UDim.new(0, 2)

local topTitle = Instance.new("TextLabel", topBar)
topTitle.Size = UDim2.new(1, -110, 1, 0); topTitle.Position = UDim2.new(0, 30, 0, 0)
topTitle.BackgroundTransparency = 1; topTitle.Text = "NEWBIE HUB  |  ANIME PIXEL LEGENDS"
topTitle.TextColor3 = Theme.TextMain; topTitle.FontFace = FBold; topTitle.TextSize = 11
topTitle.TextXAlignment = Enum.TextXAlignment.Left

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 24, 0, 22); minBtn.Position = UDim2.new(1, -58, 0.5, -11)
minBtn.BackgroundColor3 = Theme.SubCard; minBtn.Text = "-"; minBtn.TextColor3 = Theme.TextMain
minBtn.FontFace = FBold; minBtn.TextSize = 14
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 5)

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 24, 0, 22); closeBtn.Position = UDim2.new(1, -30, 0.5, -11)
closeBtn.BackgroundColor3 = Theme.SubCard; closeBtn.Text = "X"; closeBtn.TextColor3 = Theme.TextSub
closeBtn.FontFace = FBold; closeBtn.TextSize = 11
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

-- แถบเมนูซ้าย
local sidebar = Instance.new("Frame", main)
sidebar.Size = UDim2.new(0, 96, 1, -34); sidebar.Position = UDim2.new(0, 0, 0, 34)
sidebar.BackgroundColor3 = Theme.BgSide; sidebar.BorderSizePixel = 0
local sLay = Instance.new("UIListLayout", sidebar); sLay.Padding = UDim.new(0, 4); sLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
local sPad = Instance.new("UIPadding", sidebar); sPad.PaddingTop = UDim.new(0, 8)

local avatarThumb = ""
pcall(function() avatarThumb = Players:GetUserThumbnailAsync(P.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)

local miniProfile = Instance.new("Frame", main)
miniProfile.Size = UDim2.new(0, 84, 0, 32); miniProfile.Position = UDim2.new(0, 6, 1, -38)
miniProfile.BackgroundColor3 = Theme.SubCard
Instance.new("UICorner", miniProfile).CornerRadius = UDim.new(0, 6)

local miniAvatar = Instance.new("ImageLabel", miniProfile)
miniAvatar.Size = UDim2.new(0, 22, 0, 22); miniAvatar.Position = UDim2.new(0, 5, 0.5, -11)
miniAvatar.BackgroundColor3 = Theme.CardDark; miniAvatar.Image = avatarThumb
Instance.new("UICorner", miniAvatar).CornerRadius = UDim.new(1, 0)

local miniName = Instance.new("TextLabel", miniProfile)
miniName.Size = UDim2.new(1, -32, 1, 0); miniName.Position = UDim2.new(0, 30, 0, 0)
miniName.BackgroundTransparency = 1; miniName.Text = P.Name; miniName.TextColor3 = Theme.TextSub
miniName.FontFace = FMain; miniName.TextSize = 10; miniName.TextTruncate = Enum.TextTruncate.AtEnd; miniName.TextXAlignment = Enum.TextXAlignment.Left

local contentArea = Instance.new("Frame", main)
contentArea.Size = UDim2.new(1, -108, 1, -44); contentArea.Position = UDim2.new(0, 102, 0, 40)
contentArea.BackgroundTransparency = 1

minBtn.MouseButton1Click:Connect(function()
    local open = not contentArea.Visible
    contentArea.Visible = open; sidebar.Visible = open; miniProfile.Visible = open
    main.Size = open and UDim2.new(0, 480, 0, 295) or UDim2.new(0, 480, 0, 34)
    minBtn.Text = open and "-" or "+"
end)

local tabBtns, tabIndicators, pages = {}, {}, {}
local function addTab(labelTxt)
    local b = Instance.new("TextButton", sidebar)
    b.Size = UDim2.new(0.88, 0, 0, 28); b.BackgroundColor3 = Theme.BgSide
    b.Text = "   " .. labelTxt; b.TextColor3 = Theme.TextSub
    b.FontFace = FBold; b.TextSize = 11; b.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

    local ind = Instance.new("Frame", b)
    ind.Size = UDim2.new(0, 3, 0, 14); ind.Position = UDim2.new(0, 2, 0.5, -7)
    ind.BackgroundColor3 = Theme.Blue; ind.Visible = false
    Instance.new("UICorner", ind).CornerRadius = UDim.new(1, 0)

    local p = Instance.new("ScrollingFrame", contentArea)
    p.Size = UDim2.new(1, 0, 1, 0); p.BackgroundTransparency = 1
    p.ScrollBarThickness = 2; p.AutomaticCanvasSize = Enum.AutomaticSize.Y; p.Visible = false

    b.MouseButton1Click:Connect(function()
        for i, tb in ipairs(tabBtns) do
            tb.BackgroundColor3 = Theme.BgSide; tb.TextColor3 = Theme.TextSub
            tabIndicators[i].Visible = false
        end
        for _, pgItem in ipairs(pages) do pgItem.Visible = false end
        b.BackgroundColor3 = Theme.SubCard; b.TextColor3 = Theme.TextMain; ind.Visible = true
        p.Visible = true
    end)

    table.insert(tabBtns, b); table.insert(tabIndicators, ind); table.insert(pages, p)
    if #tabBtns == 1 then
        b.BackgroundColor3 = Theme.SubCard; b.TextColor3 = Theme.TextMain; ind.Visible = true; p.Visible = true
    end
    return p
end

local pHome = addTab("หน้าหลัก")
local pFarm = addTab("ฟาร์มบอส")
local pRoll = addTab("สุ่มตู้")
local pTeam = addTab("ทีมและโค้ด")

-- =========================================================================
-- [หน้า 1: Bento Dashboard]
-- =========================================================================
local profileCard = Instance.new("Frame", pHome)
profileCard.Size = UDim2.new(0.99, 0, 0, 52); profileCard.BackgroundColor3 = Theme.CardDark
Instance.new("UICorner", profileCard).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", profileCard).Color = Theme.Stroke

local bigAvatar = Instance.new("ImageLabel", profileCard)
bigAvatar.Size = UDim2.new(0, 38, 0, 38); bigAvatar.Position = UDim2.new(0, 7, 0.5, -19)
bigAvatar.BackgroundColor3 = Theme.SubCard; bigAvatar.Image = avatarThumb
Instance.new("UICorner", bigAvatar).CornerRadius = UDim.new(0, 6)

local helloLbl = Instance.new("TextLabel", profileCard)
helloLbl.Size = UDim2.new(1, -56, 0, 20); helloLbl.Position = UDim2.new(0, 54, 0, 7)
helloLbl.BackgroundTransparency = 1; helloLbl.Text = "สวัสดี, " .. P.DisplayName
helloLbl.TextColor3 = Theme.TextMain; helloLbl.FontFace = FBold; helloLbl.TextSize = 14
helloLbl.TextXAlignment = Enum.TextXAlignment.Left

local subHello = Instance.new("TextLabel", profileCard)
subHello.Size = UDim2.new(1, -56, 0, 16); subHello.Position = UDim2.new(0, 54, 0, 27)
subHello.BackgroundTransparency = 1; subHello.Text = "@" .. P.Name .. "  •  สถานะระบบพร้อมทำงาน"
subHello.TextColor3 = Theme.TextSub; subHello.FontFace = FMain; subHello.TextSize = 11
subHello.TextXAlignment = Enum.TextXAlignment.Left

local serverCard = Instance.new("Frame", pHome)
serverCard.Size = UDim2.new(0.54, 0, 0, 182); serverCard.Position = UDim2.new(0, 0, 0, 60)
serverCard.BackgroundColor3 = Theme.CardDark
Instance.new("UICorner", serverCard).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", serverCard).Color = Theme.Stroke
local sGrad = Instance.new("UIGradient", serverCard)
sGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Theme.CardDark), ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 48, 44))}
sGrad.Rotation = 135

local sTitle = Instance.new("TextLabel", serverCard)
sTitle.Size = UDim2.new(1, -16, 0, 18); sTitle.Position = UDim2.new(0, 10, 0, 7)
sTitle.BackgroundTransparency = 1; sTitle.Text = "ข้อมูลเซิร์ฟเวอร์"
sTitle.TextColor3 = Theme.TextMain; sTitle.FontFace = FBold; sTitle.TextSize = 12; sTitle.TextXAlignment = Enum.TextXAlignment.Left

local function makeStatBox(parentFrame, titleTxt, valTxt, pos, size, valCol)
    local box = Instance.new("Frame", parentFrame)
    box.Size = size; box.Position = pos; box.BackgroundColor3 = Theme.BgMain; box.BackgroundTransparency = 0.25
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    local t1 = Instance.new("TextLabel", box); t1.Size = UDim2.new(1, -10, 0, 15); t1.Position = UDim2.new(0, 6, 0, 4)
    t1.BackgroundTransparency = 1; t1.Text = titleTxt; t1.TextColor3 = Theme.TextSub; t1.FontFace = FMain; t1.TextSize = 9; t1.TextXAlignment = Enum.TextXAlignment.Left
    local t2 = Instance.new("TextLabel", box); t2.Size = UDim2.new(1, -10, 0, 16); t2.Position = UDim2.new(0, 6, 0, 19)
    t2.BackgroundTransparency = 1; t2.Text = valTxt; t2.TextColor3 = valCol or Theme.TextMain; t2.FontFace = FBold; t2.TextSize = 11; t2.TextXAlignment = Enum.TextXAlignment.Left
    return t2
end

local playerCountLbl = makeStatBox(serverCard, "ผู้เล่นในห้อง", #Players:GetPlayers() .. " / " .. Players.MaxPlayers, UDim2.new(0, 8, 0, 30), UDim2.new(0.46, 0, 0, 40))
local pingLbl = makeStatBox(serverCard, "ความหน่วง (Ping)", "0 ms", UDim2.new(0.51, 0, 0, 30), UDim2.new(0.45, 0, 0, 40))
local timeLbl = makeStatBox(serverCard, "เวลาเปิดใช้งาน", "00:00:00", UDim2.new(0, 8, 0, 76), UDim2.new(0.46, 0, 0, 40))
local modeLbl = makeStatBox(serverCard, "โหมดปัจจุบัน", "ปกติ", UDim2.new(0.51, 0, 0, 76), UDim2.new(0.45, 0, 0, 40))

local copyBtn = Instance.new("TextButton", serverCard)
copyBtn.Size = UDim2.new(0.92, 0, 0, 44); copyBtn.Position = UDim2.new(0.04, 0, 0, 126)
copyBtn.BackgroundColor3 = Theme.SubCard; copyBtn.Text = "คัดลอกรหัสห้อง (JobId)"
copyBtn.TextColor3 = Theme.Accent; copyBtn.FontFace = FBold; copyBtn.TextSize = 11
Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", copyBtn).Color = Theme.Stroke
copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then setclipboard(game.JobId) end
    copyBtn.Text = "คัดลอกเรียบร้อยแล้ว"; task.wait(1.5); copyBtn.Text = "คัดลอกรหัสห้อง (JobId)"
end)

local execCard = Instance.new("Frame", pHome)
execCard.Size = UDim2.new(0.43, 0, 0, 64); execCard.Position = UDim2.new(0.56, 0, 0, 60)
execCard.BackgroundColor3 = Theme.CardDark
Instance.new("UICorner", execCard).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", execCard).Color = Theme.Stroke
local eGrad = Instance.new("UIGradient", execCard)
eGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.fromRGB(75, 28, 32)), ColorSequenceKeypoint.new(1, Theme.CardDark)}
eGrad.Rotation = 35

local execName = (identifyexecutor and identifyexecutor()) or "Delta Mobile"
local eTitle = Instance.new("TextLabel", execCard)
eTitle.Size = UDim2.new(1, -16, 0, 18); eTitle.Position = UDim2.new(0, 10, 0, 8)
eTitle.BackgroundTransparency = 1; eTitle.Text = execName
eTitle.TextColor3 = Theme.TextMain; eTitle.FontFace = FBold; eTitle.TextSize = 12; eTitle.TextXAlignment = Enum.TextXAlignment.Left

local eDesc = Instance.new("TextLabel", execCard)
eDesc.Size = UDim2.new(1, -16, 0, 28); eDesc.Position = UDim2.new(0, 10, 0, 28)
eDesc.BackgroundTransparency = 1; eDesc.Text = "รองรับคำสั่งทั้งหมดของ NEWBIE HUB"
eDesc.TextColor3 = Theme.TextSub; eDesc.FontFace = FMain; eDesc.TextSize = 10; eDesc.TextWrapped = true; eDesc.TextXAlignment = Enum.TextXAlignment.Left

-- กล่องขวาล่าง: สถิติการสุ่มตู้ (เน้นยอด Secret ชัดเจน)
local rollDashCard = Instance.new("Frame", pHome)
rollDashCard.Size = UDim2.new(0.43, 0, 0, 112); rollDashCard.Position = UDim2.new(0.56, 0, 0, 130)
rollDashCard.BackgroundColor3 = Theme.CardDark
Instance.new("UICorner", rollDashCard).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", rollDashCard).Color = Theme.Stroke
local rGrad = Instance.new("UIGradient", rollDashCard)
rGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Theme.CardDark), ColorSequenceKeypoint.new(1, Color3.fromRGB(68, 54, 22))}
rGrad.Rotation = 135

local rTitle = Instance.new("TextLabel", rollDashCard)
rTitle.Size = UDim2.new(1, -16, 0, 18); rTitle.Position = UDim2.new(0, 10, 0, 6)
rTitle.BackgroundTransparency = 1; rTitle.Text = "สถิติการสุ่มตู้"
rTitle.TextColor3 = Theme.TextMain; rTitle.FontFace = FBold; rTitle.TextSize = 12; rTitle.TextXAlignment = Enum.TextXAlignment.Left

local dashSecretLbl = makeStatBox(rollDashCard, "ได้ Secret แล้ว", "0 ตัว", UDim2.new(0, 8, 0, 28), UDim2.new(0.44, 0, 0, 35), Theme.Secret)
local dashTotalLbl  = makeStatBox(rollDashCard, "สุ่มรวมทั้งหมด", "0 ตัว", UDim2.new(0.50, 0, 0, 28), UDim2.new(0.45, 0, 0, 35))
local dashMythicLbl = makeStatBox(rollDashCard, "Mythic / Leg", "0 / 0", UDim2.new(0, 8, 0, 68), UDim2.new(0.44, 0, 0, 35))
local dashLastLbl   = makeStatBox(rollDashCard, "ตัวล่าสุด", "-", UDim2.new(0.50, 0, 0, 68), UDim2.new(0.45, 0, 0, 35))

-- =========================================================================
-- ตัวสร้างคอมโพเนนต์แท็บย่อย
-- =========================================================================
local function setupPageList(pg)
    local l = Instance.new("UIListLayout", pg); l.Padding = UDim.new(0, 6)
end
setupPageList(pFarm); setupPageList(pRoll); setupPageList(pTeam)

local function addSubHead(pg, txt)
    local l = Instance.new("TextLabel", pg); l.Size = UDim2.new(1, 0, 0, 18); l.BackgroundTransparency = 1
    l.Text = txt; l.TextColor3 = Theme.TextSub; l.FontFace = FBold; l.TextSize = 11; l.TextXAlignment = Enum.TextXAlignment.Left
end

local function addSwitch(pg, txt, key, cb)
    local card = Instance.new("Frame", pg); card.Size = UDim2.new(0.99, 0, 0, 34); card.BackgroundColor3 = Theme.CardDark
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)
    Instance.new("UIStroke", card).Color = Theme.Stroke

    local lbl = Instance.new("TextLabel", card); lbl.Size = UDim2.new(1, -55, 1, 0); lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = txt; lbl.TextColor3 = Theme.TextMain; lbl.FontFace = FMain; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left

    local pill = Instance.new("TextButton", card); pill.Size = UDim2.new(0, 38, 0, 18); pill.Position = UDim2.new(1, -48, 0.5, -9)
    pill.BackgroundColor3 = C[key] and Theme.Blue or Theme.SubCard; pill.Text = ""
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local dot = Instance.new("Frame", pill); dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = C[key] and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7); dot.BackgroundColor3 = Theme.TextMain
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    pill.MouseButton1Click:Connect(function()
        C[key] = not C[key]
        TS:Create(pill, TweenInfo.new(0.16), {BackgroundColor3 = C[key] and Theme.Blue or Theme.SubCard}):Play()
        TS:Create(dot, TweenInfo.new(0.16), {Position = C[key] and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)}):Play()
        if cb then cb(C[key]) end
    end)
end

local function addBtn(pg, txt, fn)
    local b = Instance.new("TextButton", pg); b.Size = UDim2.new(0.99, 0, 0, 32); b.BackgroundColor3 = Theme.SubCard
    b.Text = txt; b.TextColor3 = Theme.TextMain; b.FontFace = FBold; b.TextSize = 11
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    Instance.new("UIStroke", b).Color = Theme.Stroke
    b.MouseButton1Click:Connect(function() fn(b) end)
    return b
end

-- =========================================================================
-- [แท็บ 2: ฟาร์มบอส - เลือกบอสปืน / บอสสองสี / บอสโกเลม + ระดับความยาก]
-- =========================================================================
addSubHead(pFarm, "ตั้งค่าดันเจี้ยนบอส (Raid)")
addSwitch(pFarm, "ลงบอสอัตโนมัติ", "Boss")

addBtn(pFarm, "เลือกบอส: บอสปืน (raid_gun)", function(b)
    C.BossIdx = (C.BossIdx % #BossList) + 1
    local cur = BossList[C.BossIdx]
    b.Text = "เลือกบอส: " .. cur.name .. " (" .. cur.id .. ")"
end)

addBtn(pFarm, "ระดับความยาก: 1 (ง่ายสุด)", function(b)
    C.Diff = (C.Diff % 3) + 1
    local dName = (C.Diff == 1 and "ง่ายสุด") or (C.Diff == 2 and "ปานกลาง") or "ยาก"
    b.Text = "ระดับความยาก: " .. C.Diff .. " (" .. dName .. ")"
end)

-- =========================================================================
-- [แท็บ 3: สุ่มตู้ - พร้อมกล่องรายงานยอด Secret ที่สุ่มได้]
-- =========================================================================
addSubHead(pRoll, "ระบบสุ่มตู้กาชา")
addSwitch(pRoll, "ข้ามอนิเมชั่นตู้สุ่ม", "Skip")
addSwitch(pRoll, "สุ่มตู้รัวอัตโนมัติ (x50)", "Roll")

addSubHead(pRoll, "สรุปผลสุ่มที่ผ่านมา")
local rollSummaryCard = Instance.new("TextLabel", pRoll)
rollSummaryCard.Size = UDim2.new(0.99, 0, 0, 56); rollSummaryCard.BackgroundColor3 = Theme.CardDark
rollSummaryCard.TextColor3 = Theme.TextMain; rollSummaryCard.FontFace = FBold; rollSummaryCard.TextSize = 11
rollSummaryCard.Text = "สุ่มที่ผ่านมาได้ Secret แล้ว: 0 ตัว\nรวมทั้งหมด: 0 ตัว | Mythic: 0 | Legend: 0"
Instance.new("UICorner", rollSummaryCard).CornerRadius = UDim.new(0, 7)
Instance.new("UIStroke", rollSummaryCard).Color = Theme.Stroke

-- =========================================================================
-- [แท็บ 4: ทีมและโค้ด - จัดทีม + เกียร์ที่ดีที่สุดตามระดับและประเภท]
-- =========================================================================
addSubHead(pTeam, "จัดทีมและเกียร์อัตโนมัติ (อิงระดับ & ประเภท)")

-- ตารางให้คะแนนระดับ (Rarity Weight) และประเภท (Type/Element Weight)
local RarityWeight = {secret=6000, divine=6000, mythic=5000, legendary=4000, legend=4000, epic=3000, rare=2000, common=1000}
local function getRarityScore(val)
    if type(val) == "number" then return val * 1000 end
    local s = tostring(val or ""):lower()
    for k, w in pairs(RarityWeight) do
        if s:find(k) then return w end
    end
    return 1000
end

addBtn(pTeam, "จัดทีม 4 ตัว + เกียร์ดีสุด (ตามระดับ & ประเภท)"
end)

addBtn(pTeam, "ใส่โค้ดรางวัลทั้งหมดอัตโนมัติ", function(b)
    b.Text = "กำลังตรวจสอบโค้ด..."
    task.spawn(function()
        local n = 0
        for _, code in ipairs(Codes) do
            local ok, res = call(R.Code, code)
            if ok and type(res)=="table" and res.ok then n += 1 end
            task.wait(0.3)
        end
        b.Text = "รับรางวัลสำเร็จ " .. n .. " โค้ด"; task.wait(2); b.Text = "ใส่โค้ดรางวัลทั้งหมดอัตโนมัติ"
    end)
end)

addSubHead(pTeam, "สิทธิพิเศษ (Gamepasses)")
local hooked = false
local function unlockPass()
    if not hooked and hookmetamethod then
        hooked = true
        local old; old = hookmetamethod(game, "__namecall", function(self, ...)
            if self == MS and getnamecallmethod():find("Owns") then return true end
            return old(self, ...)
        end)
    end
    for _, v in ipairs(P:GetDescendants()) do
        if v:IsA("BoolValue") and (v.Name:lower():find("vip") or v.Name:lower():find("3x") or v.Name:lower():find("speed")) then v.Value = true end
    end
    call(R.Speed, 3); call(R.Speed, "x3")
end
addSwitch(pTeam, "ปลดล็อก x3 Speed และ VIP", "Pass", function(s) if s then unlockPass() end end)

-- =========================================================================
-- ลูปอัปเดตข้อมูล Dashboard และระบบทำงานเบื้องหลัง
-- =========================================================================
local startTime = os.time()
task.spawn(function()
    while task.wait(1) do
        local elapsed = os.time() - startTime
        timeLbl.Text = string.format("%02d:%02d:%02d", math.floor(elapsed/3600), math.floor((elapsed%3600)/60), elapsed%60)
        playerCountLbl.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
        pcall(function() pingLbl.Text = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()) .. " ms" end)
        modeLbl.Text = (C.Boss and BossList[C.BossIdx].name) or (C.Roll and "สุ่มตู้รัว") or "ปกติ"
    end
end)

local rg = PG:FindFirstChild("RollBrawl")
if rg then
    rg.DescendantAdded:Connect(function(o)
        if C.Skip and o:IsA("GuiObject") and o.Name ~= "RollBrawl" and (o.Name:lower():find("anim") or o.Name:lower():find("roll") or o.Name:lower():find("reveal")) then
            task.defer(function() o.Visible = false end)
        end
    end)
end

task.spawn(function()
    while task.wait(0.35) do
        if C.Roll then
            local ok, res = call(R.Roll, 50, C.Banner, nil, nil, "normal")
            if ok and type(res)=="table" then
                local list = res.units or res.results or res.rewards or res
                if type(list)=="table" then
                    for k, v in pairs(list) do
                        local nm = type(v)=="table" and (v.id or v.name or v[1]) or (type(v)=="string" and k~="ok" and v)
                        local rr = type(v)=="table" and (v.rarity or v.tier or nm) or nm
                        if nm then
                            RollStats.Total += 1; RollStats.Last = tostring(nm)
                            local l = tostring(rr):lower()
                            if l:find("secret") or l:find("divine") then RollStats.Secret += 1
                            elseif l:find("mythic") then RollStats.Mythic += 1
                            elseif l:find("legend") then RollStats.Legend += 1
                            else RollStats.Other += 1 end
                        end
                    end
                    dashSecretLbl.Text = RollStats.Secret .. " ตัว"
                    dashTotalLbl.Text  = RollStats.Total .. " ตัว"
                    dashMythicLbl.Text = RollStats.Mythic .. " / " .. RollStats.Legend
                    dashLastLbl.Text   = RollStats.Last
                    rollSummaryCard.Text = string.format(
                        "สุ่มที่ผ่านมาได้ Secret แล้ว: %d ตัว\nรวมทั้งหมด: %d ตัว | Mythic: %d | Legend: %d",
                        RollStats.Secret, RollStats.Total, RollStats.Mythic, RollStats.Legend
                    )
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(1.5) do
        if C.Boss then
            local targetId = BossList[C.BossIdx].id
            call(R.Raid, "create", C.Diff, targetId)
            task.wait(0.5)
            call(R.Raid, "start")
            call(R.Ready, true)
        end
        if C.Pass then unlockPass() end
    end
end)
