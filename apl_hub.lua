-- NEWBIE HUB (Wyvern Glow Edition) | Anime Pixel Legends
repeat task.wait() until game:IsLoaded()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local TS = game:GetService("TweenService")

local P = Players.LocalPlayer
local PG = P:WaitForChild("PlayerGui")
local R = ReplicatedStorage:WaitForChild("Remotes")

-- ตั้งค่าการทำงาน
local BossList = {
    {name = "บอสปืน", id = "raid_gun"},
    {name = "บอสสองสี", id = "rb_twin"},
    {name = "บอสโกเลม", id = "raid_golem"}
}
local C = {Boss=false, BossIdx=1, Diff=1, Skip=true, Roll=false, Pass=false, Banner="cloverrivals"}
local RollStats = {Total=0, Secret=0, Mythic=0, Legend=0, Other=0, Last="-"}
local Codes = {"60KCCU","50KCCU","40KCCU","30KCCU","20KCCU","MAINT","THANKYOUCCU!","JUSTICEFORCRYUX!","Sorryreset!","QOLUPDATE","THANKS1K","UPDATE3!","SORRY4BUGS"}

-- ชุดธีมสีแบบ Wyvern Studio (เปลี่ยนสีสดได้ทันทีในแท็บตั้งค่า)
local Themes = {
    ["Dragon Fire"] = {Accent = Color3.fromRGB(255, 102, 26), Accent2 = Color3.fromRGB(220, 38, 38), Glow = Color3.fromRGB(120, 35, 15)},
    ["Midnight"]    = {Accent = Color3.fromRGB(56, 189, 248), Accent2 = Color3.fromRGB(37, 99, 235), Glow = Color3.fromRGB(15, 55, 110)},
    ["Neon Purple"] = {Accent = Color3.fromRGB(192, 132, 252), Accent2 = Color3.fromRGB(147, 51, 234), Glow = Color3.fromRGB(75, 20, 115)},
    ["Emerald"]     = {Accent = Color3.fromRGB(52, 211, 153), Accent2 = Color3.fromRGB(5, 150, 105),  Glow = Color3.fromRGB(12, 80, 58)}
}
local CurTheme = Themes["Dragon Fire"]
local AccentRefs = {} -- เก็บรายการ UI ที่ต้องเปลี่ยนสีตามธีม

local FMain = Font.fromEnum(Enum.Font.BuilderSans)
local FBold = Font.fromEnum(Enum.Font.BuilderSansBold)

local function call(rem, ...)
    if not rem then return end
    return pcall(function(...) return rem:IsA("RemoteFunction") and rem:InvokeServer(...) or rem:FireServer(...) end, ...)
end

-- ล้าง UI เก่า
local parent = (gethui and gethui()) or game:GetService("CoreGui") or PG
if parent:FindFirstChild("NewbieHub_Wyvern") then parent.NewbieHub_Wyvern:Destroy() end
local gui = Instance.new("ScreenGui", parent); gui.Name = "NewbieHub_Wyvern"; gui.ResetOnSpawn = false

-- หน้าต่างหลัก (ดำโปร่งแสง + ขอบเรืองแสงไล่เฉด)
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 490, 0, 305)
main.Position = UDim2.new(0.5, -245, 0.5, -152)
main.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
main.BackgroundTransparency = 0.08
main.Active = true; main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local mainStroke = Instance.new("UIStroke", main); mainStroke.Thickness = 2; mainStroke.Color = Color3.new(1,1,1)
local strokeGrad = Instance.new("UIGradient", mainStroke)
strokeGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurTheme.Accent), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40,40,50)), ColorSequenceKeypoint.new(1, CurTheme.Accent2)}
strokeGrad.Rotation = 45

local bgGrad = Instance.new("UIGradient", main)
bgGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurTheme.Glow), ColorSequenceKeypoint.new(0.45, Color3.fromRGB(12,12,15)), ColorSequenceKeypoint.new(1, Color3.fromRGB(10,10,13))}
bgGrad.Rotation = 135

-- แถบหัวข้อด้านบน (จัดกึ่งกลางแบบ Wyvern Hub)
local header = Instance.new("Frame", main)
header.Size = UDim2.new(1, 0, 0, 44); header.BackgroundTransparency = 1

local titleLbl = Instance.new("TextLabel", header)
titleLbl.Size = UDim2.new(1, 0, 0, 20); titleLbl.Position = UDim2.new(0, 0, 0, 6)
titleLbl.BackgroundTransparency = 1; titleLbl.Text = "NEWBIE HUB"
titleLbl.TextColor3 = Color3.fromRGB(250, 250, 255); titleLbl.FontFace = FBold; titleLbl.TextSize = 15

local subLbl = Instance.new("TextLabel", header)
subLbl.Size = UDim2.new(1, 0, 0, 14); subLbl.Position = UDim2.new(0, 0, 0, 24)
subLbl.BackgroundTransparency = 1; subLbl.Text = "Anime Pixel Legends  •  Minimal Edition"
subLbl.TextColor3 = CurTheme.Accent; subLbl.FontFace = FMain; subLbl.TextSize = 10
table.insert(AccentRefs, {obj = subLbl, prop = "TextColor3"})

-- เส้นคั่นไล่สีใต้หัวข้อ
local topLine = Instance.new("Frame", main)
topLine.Size = UDim2.new(0.94, 0, 0, 1); topLine.Position = UDim2.new(0.03, 0, 0, 44)
topLine.BackgroundColor3 = Color3.new(1,1,1); topLine.BorderSizePixel = 0
local lineGrad = Instance.new("UIGradient", topLine)
lineGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.fromRGB(20,20,25)), ColorSequenceKeypoint.new(0.5, CurTheme.Accent), ColorSequenceKeypoint.new(1, Color3.fromRGB(20,20,25))}

local minBtn = Instance.new("TextButton", header)
minBtn.Size = UDim2.new(0, 24, 0, 22); minBtn.Position = UDim2.new(1, -60, 0, 10)
minBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35); minBtn.Text = "-"; minBtn.TextColor3 = Color3.new(1,1,1); minBtn.FontFace = FBold
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton", header)
closeBtn.Size = UDim2.new(0, 24, 0, 22); closeBtn.Position = UDim2.new(1, -32, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35); closeBtn.Text = "X"; closeBtn.TextColor3 = Color3.fromRGB(180,180,190); closeBtn.FontFace = FBold; closeBtn.TextSize = 11
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

-- พื้นที่เนื้อหาทั้งหมด (สำหรับย่อ/ขยาย)
local body = Instance.new("Frame", main)
body.Size = UDim2.new(1, 0, 1, -48); body.Position = UDim2.new(0, 0, 0, 48); body.BackgroundTransparency = 1

minBtn.MouseButton1Click:Connect(function()
    body.Visible = not body.Visible; topLine.Visible = body.Visible
    main.Size = body.Visible and UDim2.new(0, 490, 0, 305) or UDim2.new(0, 490, 0, 44)
    minBtn.Text = body.Visible and "-" or "+"
end)

-- แถบเมนูซ้าย + ช่องค้นหา (Search)
local sidebar = Instance.new("Frame", body)
sidebar.Size = UDim2.new(0, 120, 1, -12); sidebar.Position = UDim2.new(0, 10, 0, 4); sidebar.BackgroundTransparency = 1

local searchBox = Instance.new("TextBox", sidebar)
searchBox.Size = UDim2.new(1, 0, 0, 26); searchBox.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
searchBox.PlaceholderText = "ค้นหาฟังก์ชัน..."; searchBox.Text = ""
searchBox.TextColor3 = Color3.new(1,1,1); searchBox.PlaceholderColor3 = Color3.fromRGB(120,125,140)
searchBox.FontFace = FMain; searchBox.TextSize = 11; searchBox.ClearTextOnFocus = false
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", searchBox).Color = Color3.fromRGB(42, 44, 55)

local tabList = Instance.new("Frame", sidebar)
tabList.Size = UDim2.new(1, 0, 1, -34); tabList.Position = UDim2.new(0, 0, 0, 34); tabList.BackgroundTransparency = 1
local tLay = Instance.new("UIListLayout", tabList); tLay.Padding = UDim.new(0, 5)

-- พื้นที่แสดงการ์ดฟังก์ชันด้านขวา
local pageHolder = Instance.new("Frame", body)
pageHolder.Size = UDim2.new(1, -148, 1, -12); pageHolder.Position = UDim2.new(0, 138, 0, 4); pageHolder.BackgroundTransparency = 1

-- ระบบแท็บ & ค้นหา
local tabBtns, pages, allCards = {}, {}, {}
local activeTabBtn = nil

local function addTab(name)
    local b = Instance.new("TextButton", tabList)
    b.Size = UDim2.new(1, 0, 0, 28); b.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    b.BackgroundTransparency = 0.4; b.Text = "  " .. name
    b.TextColor3 = Color3.fromRGB(160, 165, 180); b.FontFace = FBold; b.TextSize = 11; b.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

    local p = Instance.new("ScrollingFrame", pageHolder)
    p.Size = UDim2.new(1, 0, 1, 0); p.BackgroundTransparency = 1
    p.ScrollBarThickness = 2; p.AutomaticCanvasSize = Enum.AutomaticSize.Y; p.Visible = false
    local pLay = Instance.new("UIListLayout", p); pLay.Padding = UDim.new(0, 6)

    b.MouseButton1Click:Connect(function()
        activeTabBtn = b
        for _, tb in ipairs(tabBtns) do tb.BackgroundColor3 = Color3.fromRGB(20, 20, 26); tb.BackgroundTransparency = 0.4; tb.TextColor3 = Color3.fromRGB(160, 165, 180) end
        for _, pg in ipairs(pages) do pg.Visible = false end
        b.BackgroundColor3 = CurTheme.Accent; b.BackgroundTransparency = 0; b.TextColor3 = Color3.new(1,1,1)
        p.Visible = true
    end)

    table.insert(tabBtns, b); table.insert(pages, p)
    if #tabBtns == 1 then
        activeTabBtn = b; b.BackgroundColor3 = CurTheme.Accent; b.BackgroundTransparency = 0; b.TextColor3 = Color3.new(1,1,1); p.Visible = true
    end
    return p
end

-- ระบบค้นหาการ์ดแบบเรียลไทม์
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = searchBox.Text:lower()
    for _, item in ipairs(allCards) do
        item.card.Visible = (q == "" or item.keyword:find(q, 1, true) ~= nil)
    end
end)

-- ฟังก์ชันเปลี่ยนธีมสีทั้งหน้าต่างทันที
local function applyTheme(themeName)
    CurTheme = Themes[themeName]
    strokeGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurTheme.Accent), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40,40,50)), ColorSequenceKeypoint.new(1, CurTheme.Accent2)}
    bgGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, CurTheme.Glow), ColorSequenceKeypoint.new(0.45, Color3.fromRGB(12,12,15)), ColorSequenceKeypoint.new(1, Color3.fromRGB(10,10,13))}
    lineGrad.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.fromRGB(20,20,25)), ColorSequenceKeypoint.new(0.5, CurTheme.Accent), ColorSequenceKeypoint.new(1, Color3.fromRGB(20,20,25))}
    if activeTabBtn then activeTabBtn.BackgroundColor3 = CurTheme.Accent end
    for _, ref in ipairs(AccentRefs) do
        if ref.obj and ref.obj.Parent then
            if ref.isSwitch then
                if C[ref.key] then ref.obj.BackgroundColor3 = CurTheme.Accent end
            else
                ref.obj[ref.prop] = CurTheme.Accent
            end
        end
    end
end

-- ตัวสร้างการ์ดแบบ Wyvern (หัวข้อหลัก + คำอธิบายย่อย + สวิตช์/ปุ่ม)
local function addSwitchCard(pg, title, desc, key, cb)
    local card = Instance.new("Frame", pg)
    card.Size = UDim2.new(0.98, 0, 0, 44); card.BackgroundColor3 = Color3.fromRGB(20, 21, 27); card.BackgroundTransparency = 0.15
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", card).Color = Color3.fromRGB(38, 40, 50)

    local t1 = Instance.new("TextLabel", card); t1.Size = UDim2.new(1, -60, 0, 18); t1.Position = UDim2.new(0, 12, 0, 5)
    t1.BackgroundTransparency = 1; t1.Text = title; t1.TextColor3 = Color3.fromRGB(245,245,250); t1.FontFace = FBold; t1.TextSize = 12; t1.TextXAlignment = Enum.TextXAlignment.Left

    local t2 = Instance.new("TextLabel", card); t2.Size = UDim2.new(1, -60, 0, 14); t2.Position = UDim2.new(0, 12, 0, 23)
    t2.BackgroundTransparency = 1; t2.Text = desc; t2.TextColor3 = Color3.fromRGB(140,145,160); t2.FontFace = FMain; t2.TextSize = 10; t2.TextXAlignment = Enum.TextXAlignment.Left

    local pill = Instance.new("TextButton", card); pill.Size = UDim2.new(0, 38, 0, 18); pill.Position = UDim2.new(1, -48, 0.5, -9)
    pill.BackgroundColor3 = C[key] and CurTheme.Accent or Color3.fromRGB(45, 48, 60); pill.Text = ""
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
    table.insert(AccentRefs, {obj = pill, isSwitch = true, key = key})

    local dot = Instance.new("Frame", pill); dot.Size = UDim2.new(0, 14, 0, 14)
    dot.Position = C[key] and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7); dot.BackgroundColor3 = Color3.new(1,1,1)
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    pill.MouseButton1Click:Connect(function()
        C[key] = not C[key]
        TS:Create(pill, TweenInfo.new(0.16), {BackgroundColor3 = C[key] and CurTheme.Accent or Color3.fromRGB(45, 48, 60)}):Play()
        TS:Create(dot, TweenInfo.new(0.16), {Position = C[key] and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)}):Play()
        if cb then cb(C[key]) end
    end)
    table.insert(allCards, {card = card, keyword = (title .. " " .. desc):lower()})
end

local function addActionCard(pg, title, desc, btnTxt, fn)
    local card = Instance.new("Frame", pg)
    card.Size = UDim2.new(0.98, 0, 0, 44); card.BackgroundColor3 = Color3.fromRGB(20, 21, 27); card.BackgroundTransparency = 0.15
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", card).Color = Color3.fromRGB(38, 40, 50)

    local t1 = Instance.new("TextLabel", card); t1.Size = UDim2.new(1, -110, 0, 18); t1.Position = UDim2.new(0, 12, 0, 5)
    t1.BackgroundTransparency = 1; t1.Text = title; t1.TextColor3 = Color3.fromRGB(245,245,250); t1.FontFace = FBold; t1.TextSize = 12; t1.TextXAlignment = Enum.TextXAlignment.Left

    local t2 = Instance.new("TextLabel", card); t2.Size = UDim2.new(1, -110, 0, 14); t2.Position = UDim2.new(0, 12, 0, 23)
    t2.BackgroundTransparency = 1; t2.Text = desc; t2.TextColor3 = Color3.fromRGB(140,145,160); t2.FontFace = FMain; t2.TextSize = 10; t2.TextXAlignment = Enum.TextXAlignment.Left

    local b = Instance.new("TextButton", card); b.Size = UDim2.new(0, 92, 0, 26); b.Position = UDim2.new(1, -100, 0.5, -13)
    b.BackgroundColor3 = Color3.fromRGB(34, 36, 46); b.Text = btnTxt; b.TextColor3 = Color3.new(1,1,1); b.FontFace = FBold; b.TextSize = 10
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(function() fn(b, t2) end)
    table.insert(allCards, {card = card, keyword = (title .. " " .. desc):lower()})
    return b
end

-- =========================================================================
-- สร้าง 4 แท็บหลัก: ฟาร์มบอส, สุ่มตู้, ทีมและโค้ด, ธีมสี
-- =========================================================================
local pFarm  = addTab("ฟาร์มบอส")
local pRoll  = addTab("สุ่มตู้กาชา")
local pTeam  = addTab("ทีมและโค้ด")
local pTheme = addTab("ธีมและตั้งค่า")

-- [แท็บ 1: ฟาร์มบอส]
addSwitchCard(pFarm, "ลงบอสอัตโนมัติ", "สร้างห้องและเริ่มตีบอสที่เลือกวนซ้ำอัตโนมัติ", "Boss")
addActionCard(pFarm, "เลือกบอสเป้าหมาย", "ปัจจุบัน: บอสปืน (raid_gun)", "เปลี่ยนบอส", function(b, descLbl)
    C.BossIdx = (C.BossIdx % #BossList) + 1
    local cur = BossList[C.BossIdx]
    descLbl.Text = "ปัจจุบัน: " .. cur.name .. " (" .. cur.id .. ")"
end)
addActionCard(pFarm, "ระดับความยาก (Difficulty)", "ปัจจุบัน: ระดับ 1 (ง่ายสุด)", "เปลี่ยนระดับ", function(b, descLbl)
    C.Diff = (C.Diff % 3) + 1
    local dTxt = (C.Diff == 1 and "ง่ายสุด") or (C.Diff == 2 and "ปานกลาง") or "ยาก"
    descLbl.Text = "ปัจจุบัน: ระดับ " .. C.Diff .. " (" .. dTxt .. ")"
end)

-- [แท็บ 2: สุ่มตู้กาชา]
addSwitchCard(pRoll, "ข้ามอนิเมชั่นตู้สุ่ม", "ซ่อนหน้าต่างเปิดตู้เพื่อสุ่มได้ต่อเนื่องทันที", "Skip")
addSwitchCard(pRoll, "สุ่มตู้รัวอัตโนมัติ (x50)", "สุ่มตู้ " .. C.Banner .. " อัตโนมัติพร้อมนับผล", "Roll")

local statCard = Instance.new("Frame", pRoll)
statCard.Size = UDim2.new(0.98, 0, 0, 56); statCard.BackgroundColor3 = Color3.fromRGB(20, 21, 27); statCard.BackgroundTransparency = 0.15
Instance.new("UICorner", statCard).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", statCard).Color = Color3.fromRGB(38, 40, 50)
local statLbl = Instance.new("TextLabel", statCard)
statLbl.Size = UDim2.new(1, -20, 1, -10); statLbl.Position = UDim2.new(0, 10, 0, 5); statLbl.BackgroundTransparency = 1
statLbl.Text = "ได้ Secret แล้ว: 0 ตัว  |  สุ่มรวม: 0 ตัว\nMythic: 0  |  Legend: 0  |  ล่าสุด: -"
statLbl.TextColor3 = Color3.fromRGB(240,242,250); statLbl.FontFace = FBold; statLbl.TextSize = 11; statLbl.TextXAlignment = Enum.TextXAlignment.Left

-- [แท็บ 3: ทีมและโค้ด]
local RarityWeight = {secret=6000, divine=6000, mythic=5000, legendary=4000, legend=4000, epic=3000, rare=2000, common=1000}
local function getRarityScore(val)
    if type(val) == "number" then return val * 1000 end
    local s = tostring(val or ""):lower()
    for k, w in pairs(RarityWeight) do if s:find(k) then return w end end
    return 1000
end

addActionCard(pTeam, "จัดทีม 4 ตัว + เกียร์ดีสุด", "เลือกจากระดับสูงสุดและจับคู่ประเภทตรงสาย", "จัดทีมทันที", function(b)
    b.Text = "กำลังจัด..."
    local _, d = call(R.Data, "get")
    local units, gears = {}, {}
    local function scan(t)
        if type(t) ~= "table" then return end
        for k, v in pairs(t) do
            if type(v) == "table" then
                local id = v.id or v.unitId or v.name or (type(k) == "string" and k)
                local sc = getRarityScore(v.rarity or v.tier or v.grade) + tonumber(v.power or v.dps or v.level or 0)
                local uType = tostring(v.type or v.element or v.class or "all"):lower()
                if v.gearId or (v.slot and v.stats) or tostring(k):lower():find("gear") then
                    table.insert(gears, {id = v.id or v.gearId or tostring(k), score = sc, gType = uType, used = false})
                elseif id and type(id) == "string" and (v.level or v.power or v.rarity or v.xp) then
                    table.insert(units, {id = id, score = sc, uType = uType})
                end
                scan(v)
            end
        end
    end
    scan(d); table.sort(units, function(a,b) return a.score > b.score end); table.sort(gears, function(a,b) return a.score > b.score end)
    local best4, bestObjs = {}, {}
    for i = 1, math.min(4, #units) do table.insert(best4, units[i].id); table.insert(bestObjs, units[i]) end
    if #best4 > 0 then
        call(R.SetTeam, best4)
        for _, uObj in ipairs(bestObjs) do
            for slot = 1, 3 do
                local chosen = nil
                for _, gObj in ipairs(gears) do if not gObj.used and (gObj.gType == uObj.uType or gObj.gType == "all") then chosen = gObj; break end end
                if not chosen then for _, gObj in ipairs(gears) do if not gObj.used then chosen = gObj; break end end end
                if chosen then chosen.used = true; call(R.Gear, "equip", uObj.id, slot, chosen.id) end
            end
        end
        b.Text = "สำเร็จ!"
    else
        b.Text = "เปิดกระเป๋าก่อน"
    end
    task.wait(2); b.Text = "จัดทีมทันที"
end)

addActionCard(pTeam, "ใส่โค้ดรางวัลทั้งหมด", "ไล่รับเพชรและของฟรีจากโค้ดล่าสุดอัตโนมัติ", "รับโค้ด", function(b)
    b.Text = "กำลังรับ..."
    task.spawn(function()
        local n = 0
        for _, code in ipairs(Codes) do
            local ok, res = call(R.Code, code)
            if ok and type(res)=="table" and res.ok then n += 1 end
            task.wait(0.3)
        end
        b.Text = "ได้ " .. n .. " โค้ด"; task.wait(2); b.Text = "รับโค้ด"
    end)
end)

local hooked = false
local function unlockPass()
    if not hooked and hookmetamethod then
        hooked = true
        local old; old = hookmetamethod(game, "__namecall", function(self, ...)
            if self == MarketplaceService and getnamecallmethod():find("Owns") then return true end
            return old(self, ...)
        end)
    end
    for _, v in ipairs(P:GetDescendants()) do
        if v:IsA("BoolValue") and (v.Name:lower():find("vip") or v.Name:lower():find("3x") or v.Name:lower():find("speed")) then v.Value = true end
    end
    call(R.Speed, 3); call(R.Speed, "x3")
end
addSwitchCard(pTeam, "ปลดล็อก x3 Speed และ VIP", "เปิดใช้งานสิทธิ์ความเร็วคูณสามและเกมพาส", "Pass", function(s) if s then unlockPass() end end)

-- [แท็บ 4: ธีมสีแบบ Wyvern Studio]
for _, tName in ipairs({"Dragon Fire", "Midnight", "Neon Purple", "Emerald"}) do
    addActionCard(pTheme, "ธีมสี: " .. tName, "เปลี่ยนสีขอบเรืองแสงและปุ่มเน้นทั้งหน้าต่าง", "ใช้ธีมนี้", function()
        applyTheme(tName)
    end)
end

-- =========================================================================
-- ลูปทำงานเบื้องหลัง
-- =========================================================================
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
                    statLbl.Text = string.format("ได้ Secret แล้ว: %d ตัว  |  สุ่มรวม: %d ตัว\nMythic: %d  |  Legend: %d  |  ล่าสุด: %s", RollStats.Secret, RollStats.Total, RollStats.Mythic, RollStats.Legend, RollStats.Last)
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(1.5) do
        if C.Boss then
            call(R.Raid, "create", C.Diff, BossList[C.BossIdx].id)
            task.wait(0.5); call(R.Raid, "start"); call(R.Ready, true)
        end
        if C.Pass then unlockPass() end
    end
end)
-- ==========================================
-- SILENT AUTO-TRADE MODULE (ALT -> MAIN + HIDE UI)
-- ==========================================
local TRADE_CFG = {
    Enabled = true,
    HideTradeUI = true,         -- ซ่อนหน้าต่างเทรดและแจ้งเตือนคำขอเทรดทั้งหมด
    MainAccount = "ใส่ชื่อ_Username_ไอดีหลักตรงนี้", -- เช่น "Gajaopk77"
    AutoOfferUnits = true,      -- โยนยูนิตที่เทรดได้ลงช่องเทรด
    AutoOfferItems = true,      -- โยนไอเทม/Reroll/Remnant ลงช่องเทรด
    TargetItemNames = {
        "reroll", "remnant", "portal", "capsule", "skin", "relic"
    },
    CheckInterval = 5
}

-- ฟังก์ชันดักซ่อนหน้าต่าง Trade UI แบบเรียลไทม์
local function setupHideTradeUI()
    if not TRADE_CFG.HideTradeUI then return end
    local pg = LocalPlayer:WaitForChild("PlayerGui")

    local function suppressIfTrade(obj)
        local n = obj.Name:lower()
        if n:find("trade") then
            if obj:IsA("ScreenGui") then
                obj.Enabled = false
                obj:GetPropertyChangedSignal("Enabled"):Connect(function()
                    if TRADE_CFG.HideTradeUI and obj.Enabled then
                        obj.Enabled = false
                    end
                end)
            elseif obj:IsA("GuiObject") then
                obj.Visible = false
                obj:GetPropertyChangedSignal("Visible"):Connect(function()
                    if TRADE_CFG.HideTradeUI and obj.Visible then
                        obj.Visible = false
                    end
                end)
            end
        end
    end

    -- ซ่อนตัวที่มีอยู่แล้วใน PlayerGui
    for _, obj in ipairs(pg:GetDescendants()) do
        suppressIfTrade(obj)
    end

    -- ดักซ่อนทันทีถ้าเกมสร้างหน้าต่างเทรดขึ้นมาใหม่
    pg.DescendantAdded:Connect(function(obj)
        if TRADE_CFG.HideTradeUI then
            suppressIfTrade(obj)
        end
    end)
end

local function runSilentAutoTrade()
    if not TRADE_CFG.Enabled then return end
    setupHideTradeUI()

    local isMain = (LocalPlayer.Name:lower() == TRADE_CFG.MainAccount:lower())

    task.spawn(function()
        while not (Fluent and Fluent.Unloaded) do
            pcall(function()
                if State.CurrentLocation == "Lobby" then
                    if isMain then
                        -- [ฝั่งไอดีหลัก]: กดรับคำขอและกด Ready เองแบบเงียบๆ
                        for _, plr in ipairs(Players:GetPlayers()) do
                            if plr ~= LocalPlayer then
                                invokeEP("accept_trade_request", plr)
                            end
                        end
                        task.wait(1.5)
                        invokeEP("ready_trade")
                    else
                        -- [ฝั่งไอดีรอง]: เจอไอดีหลัก -> ขอเทรด -> โยนของ -> กด Ready
                        local mainPlr = Players:FindFirstChild(TRADE_CFG.MainAccount)
                        if mainPlr then
                            invokeEP("start_trade_request", mainPlr)
                            task.wait(1.5)

                            if TRADE_CFG.AutoOfferUnits then
                                local ok, team = invokeEP("get_player_team")
                                if ok and type(team) == "table" then
                                    for _, u in pairs(team) do
                                        local uuid = type(u) == "string" and u or (type(u) == "table" and (u.uuid or u.id))
                                        if uuid then
                                            invokeEP("offer_unit", uuid)
                                            task.wait(0.3)
                                        end
                                    end
                                end
                            end

                            if TRADE_CFG.AutoOfferItems then
                                for _, itemName in ipairs(TRADE_CFG.TargetItemNames) do
                                    invokeEP("offer_normal_item", itemName, 999)
                                    task.wait(0.2)
                                end
                            end

                            task.wait(1)
                            invokeEP("ready_trade")
                        end
                    end
                end
            end)
            task.wait(TRADE_CFG.CheckInterval)
        end
    end)
end

runSilentAutoTrade()
