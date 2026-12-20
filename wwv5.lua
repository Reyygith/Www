--[[
    ROB RUSH Hub - Blue x Pink Edition
    Game    : ROB RUSH  (PlaceId 134478737307892)
    Target  : executor mobile (Delta) - Luau murni, tanpa Drawing API
    Fitur   : ESP, player terkaya, Aimbot, Silent Aim, Magic Bullet (target di kendaraan ikut kena),
              Resolver, Auto Fire, Auto Loot bags / barang / MAYAT, Auto Deal, speed car,
              anti flip, anti tabrak, fire rate, no recoil, alert musuh
    DIHAPUS : Fly car
    Kalau gagal load: pesan error tampil merah di layar selama 30 detik.
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local STAGE = "awal"
local function showFatal(e)
    local msg = "[RRHub] gagal load di tahap [" .. STAGE .. "]: " .. tostring(e)
    warn(msg)
    pcall(function()
        local g = Instance.new("ScreenGui")
        g.Name = "RRH_Error"
        g.ResetOnSpawn = false
        g.DisplayOrder = 1000
        local ok = false
        if gethui then ok = pcall(function() g.Parent = gethui() end) end
        if not ok or not g.Parent then
            g.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
        end
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, -20, 0, 150)
        t.Position = UDim2.fromOffset(10, 10)
        t.BackgroundColor3 = Color3.fromRGB(60, 0, 0)
        t.TextColor3 = Color3.new(1, 1, 1)
        t.TextWrapped = true
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.TextYAlignment = Enum.TextYAlignment.Top
        t.TextSize = 13
        t.Text = string.sub(msg, 1, 700)
        t.Parent = g
        task.delay(30, function() g:Destroy() end)
    end)
end

local __ok = xpcall(function()

--------------------------------------------------------------------- services
STAGE = "services"
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RS           = game:GetService("ReplicatedStorage")
local Workspace    = game:GetService("Workspace")

local LP = Players.LocalPlayer
if not LP then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LP = Players.LocalPlayer
end

--------------------------------------------------------------------- reload guard
STAGE = "reload guard"
local ENV = (getgenv and getgenv()) or _G
if ENV.__RRHUB_UNLOAD then pcall(ENV.__RRHUB_UNLOAD) end

ENV.__RRHUB_HOOKED = nil
local ALIVE = true
local conns = {}
local function track(c) conns[#conns + 1] = c return c end

--------------------------------------------------------------------- config
STAGE = "config"
local CFG = {
    esp_on = true, esp_box = true, esp_skel = true, esp_name = true, esp_hp = true,
    esp_money = true, esp_rich = true, esp_party = true, esp_dist = 900,
    esp_line = true, esp_line_pos = "Atas",

    fire_rate = 100, no_recoil = false, no_spread = false,
    bt_on = false, bt_range = 300, bt_angle = 25, bt_part = "Head", bt_wall = true, bt_lead = 100,
    sa_nocar = true, dbg_shots = false,

    car_on = false, car_speed = 150, car_noflip = false, car_nocol = false,
    car_instant = false, car_inst = 120, car_rev = false, car_revspd = 80,
    sa_spread = 0, sa_lead = 100, sa_safe = true,
    sa_magic = true, sa_mrange = 2000, sa_origin = false, sa_pov = true,

    resolver_on = true, res_lead = 100,
    af_on = false, af_fov = 40, af_range = 300, af_wall = true,
    af_btn_x = 0, af_btn_y = 0, af_btn_path = "",
    hit_car = true,
    veh_auto = false, veh_aimbot = true, veh_silent = true, veh_magic = true,
    esp_role = true, esp_police = true, esp_crim = true, show_count = true,
    esp_vis = true,
    loot_on = false, loot_items = false, loot_corpse = false, loot_deal = false, loot_tp = false,
    loot_minrar = "All", loot_min = 0, loot_range = 25, esp_last = true,
    aa_on = true, aa_notify = true,
    ud_on = false, ud_depth = 1.5, ud_mode = "Upside Down", ud_jitter = 1,

    aim_on = false, aim_fov = 160, aim_speed = 45, aim_part = "Head",
    aim_range = 300, aim_wall = true, aim_circle = true,
    aim_lock = false, aim_mobbtn = false, aim_smooth = 55, aim_sticky = false,
    aim_team = "All", aim_nofriend = false, aim_autopred = true, aim_pred = 100,

    sa_on = false, sa_fov = 220, sa_part = "Head", sa_range = 350,
    sa_wall = true, sa_hit = 100, sa_circle = true,

    alert_on = true, alert_dist = 70, alert_sound = true, alert_flash = true,

    ui_scale = 100,
}

--------------------------------------------------------------------- auto save config
STAGE = "auto save config"
local saveConfig
do
local HttpService = game:GetService("HttpService")
local CFG_FILE = "RRHub_Config.json"

local function loadConfig()
    if not (isfile and readfile) then return end
    local ok, data = pcall(function()
        if not isfile(CFG_FILE) then return nil end
        return HttpService:JSONDecode(readfile(CFG_FILE))
    end)
    if ok and type(data) == "table" then
        for k, v in pairs(data) do
            if CFG[k] ~= nil and type(CFG[k]) == type(v) then CFG[k] = v end
        end
    end
end
loadConfig()

local function cfgSnapshot()
    local keys = {}
    for k in pairs(CFG) do keys[#keys + 1] = k end
    table.sort(keys)
    local parts = {}
    for _, k in ipairs(keys) do parts[#parts + 1] = k .. "=" .. tostring(CFG[k]) end
    return table.concat(parts, ";")
end

local lastSnap = cfgSnapshot()   -- hasil load dianggap sudah tersimpan
function saveConfig()
    if not writefile then return end
    local snap = cfgSnapshot()
    if snap == lastSnap then return end
    local ok, json = pcall(function() return HttpService:JSONEncode(CFG) end)
    if ok and pcall(writefile, CFG_FILE, json) then lastSnap = snap end
end

task.spawn(function()
    while ALIVE do
        task.wait(2)
        pcall(saveConfig)
    end
end)
end

--------------------------------------------------------------------- theme
STAGE = "theme"
local C = {
    bg     = Color3.fromRGB(11, 13, 30),
    panel  = Color3.fromRGB(21, 24, 48),
    panel2 = Color3.fromRGB(32, 36, 68),
    blue   = Color3.fromRGB(64, 156, 255),
    cyan   = Color3.fromRGB(70, 224, 255),
    pink   = Color3.fromRGB(255, 72, 176),
    text   = Color3.fromRGB(241, 244, 255),
    sub    = Color3.fromRGB(148, 156, 196),
    gold   = Color3.fromRGB(255, 214, 102),
}

local function new(class, props, kids)
    local o = Instance.new(class)
    if class == "Frame" or class == "TextButton" or class == "TextLabel" or class == "ScrollingFrame" then
        o.BorderSizePixel = 0
    end
    if class == "TextButton" then o.AutoButtonColor = false end
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then o[k] = v end
    end
    for _, c in ipairs(kids or {}) do c.Parent = o end
    if props and props.Parent then o.Parent = props.Parent end
    return o
end
local function corner(p, r) return new("UICorner", { CornerRadius = UDim.new(0, r), Parent = p }) end
local function grad(p, rot, a, b)
    return new("UIGradient", { Color = ColorSequence.new(a or C.blue, b or C.pink), Rotation = rot or 0, Parent = p })
end
local function stroke(p, th, col, tr)
    return new("UIStroke", { Thickness = th, Color = col or C.blue, Transparency = tr or 0, Parent = p })
end

--------------------------------------------------------------------- gui roots
STAGE = "gui roots"
local function makeGui(name, order)
    local g = new("ScreenGui", {
        Name = name, ResetOnSpawn = false, IgnoreGuiInset = true,
        DisplayOrder = order, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local ok = false
    if gethui then ok = pcall(function() g.Parent = gethui() end) end
    if not ok or not g.Parent then g.Parent = LP:WaitForChild("PlayerGui") end
    return g
end

local espGui = makeGui("RRH_Overlay", 2)
local hubGui = makeGui("RRH_Hub", 999)

--------------------------------------------------------------------- helpers
STAGE = "helpers"
local function cam() return Workspace.CurrentCamera end

local function fmt(n)
    n = math.floor(n or 0)
    if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
    if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
    if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
    return tostring(n)
end
local function fmtFull(n)
    local s = tostring(math.floor(n or 0))
    local r = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return "$" .. (r:gsub("^,", ""))
end

local function isTeammate(plr)
    local mine, theirs = LP:GetAttribute("RRParty"), plr:GetAttribute("RRParty")
    return mine ~= nil and mine ~= "" and mine == theirs
end
local function alive(char)
    local h = char and char:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0
end
local function immune(char)
    local u = char and char:GetAttribute("RRImmuneUntil")
    return type(u) == "number" and u > Workspace:GetServerTimeNow()
end
local function holdingGun()
    local ch = LP.Character
    local w = ch and ch:GetAttribute("Weapon")
    return type(w) == "string" and w ~= "" and w ~= "Fists"
end

local function seatOf(char)
    local h = char and char:FindFirstChildOfClass("Humanoid")
    return h and h.SeatPart or nil
end
local function vehicleOf(seat)
    local m = seat and seat:FindFirstAncestorOfClass("Model")
    while m and m.Parent and m.Parent:IsA("Model") do m = m.Parent end
    return m
end

-- Role: Polisi / Kriminal. Dicari dari Team, lalu atribut Player/Character (Team, Role, Job, RRTeam, ...).
local ROLE_KEYS = { "Team", "Role", "Job", "RRTeam", "RRRole", "RRJob", "Faction", "Side" }
local function classifyRole(s)
    if type(s) ~= "string" then return nil end
    s = s:lower()
    if s:find("polic") or s:find("cop") or s:find("swat") or s:find("sheriff") then return "police" end
    if s:find("crim") or s:find("robber") or s:find("thief") or s:find("outlaw") then return "criminal" end
    return nil
end
local ROLE_CACHE = {}
local function roleOf(plr)
    local c = ROLE_CACHE[plr]
    local now = os.clock()
    if c and now - c.t < 1 then return c.role end
    local role
    if plr.Team then role = classifyRole(plr.Team.Name) end
    if not role then
        local ch = plr.Character
        for _, k in ipairs(ROLE_KEYS) do
            role = classifyRole(plr:GetAttribute(k)) or (ch and classifyRole(ch:GetAttribute(k)))
            if role then break end
        end
    end
    ROLE_CACHE[plr] = { t = now, role = role }
    return role
end

--------------------------------------------------------------------- Deteksi anti aim (pemain lain)
STAGE = "Deteksi anti aim (pemain lain)"
local aaNotify, AA, AAFLAG, aaText, visible, VEL, predictedPos, magicTarget, getTarget, candidatesPub
do
-- SPIN = muter sangat cepat | JITTER = bolak-balik arah | UPSIDE = terbalik
-- BURIED = kepala di bawah tanah | DESYNC = kepala jauh dari root
AA, AAFLAG = {}, {}
local aaRay = RaycastParams.new()
aaRay.FilterType = Enum.RaycastFilterType.Exclude
aaRay.IgnoreWater = true

local function aaMark(plr, tag, now)
    local f = AAFLAG[plr]
    if not f then
        f = { tags = {}, lastN = 0 }
        AAFLAG[plr] = f
    end
    local isNew = (f.tags[tag] == nil) or (now - f.tags[tag] > 4)
    f.tags[tag] = now
    if isNew and CFG.aa_notify and aaNotify and now - f.lastN > 6 then
        f.lastN = now
        local nm = (plr.DisplayName ~= "" and plr.DisplayName) or plr.Name
        aaNotify("ANTI-AIM  " .. nm .. "  " .. tag, 2.5)
    end
end

function aaText(plr)
    local f = AAFLAG[plr]
    if not f then return nil end
    local now = os.clock()
    local list = {}
    for tag, t in pairs(f.tags) do
        if now - t < 3 then list[#list + 1] = tag else f.tags[tag] = nil end
    end
    if #list == 0 then AAFLAG[plr] = nil return nil end
    table.sort(list)
    return table.concat(list, "+")
end

local AA_BAD_STATES = {
    [Enum.HumanoidStateType.Ragdoll] = true, [Enum.HumanoidStateType.FallingDown] = true,
    [Enum.HumanoidStateType.Physics] = true, [Enum.HumanoidStateType.Dead] = true,
    [Enum.HumanoidStateType.PlatformStanding] = true,
}
local AA_WIN = 0.5
track(RunService.Heartbeat:Connect(function(dt)
    if not ALIVE or not CFG.aa_on or dt <= 0 then return end
    local now = os.clock()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local ch = plr.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            local head = ch and ch:FindFirstChild("Head")
            if hum and hrp and head and hum.Health > 0 and not hum.SeatPart then
                local look = hrp.CFrame.LookVector
                local yaw = math.deg(math.atan2(-look.X, -look.Z))
                local st = AA[plr]
                if not st or st.hrp ~= hrp then
                    AA[plr] = { hrp = hrp, yaw = yaw, acc = 0, flips = 0, dir = 0, t0 = now, invT = 0, dsT = 0 }
                else
                    -- putaran: SPIN / JITTER
                    local d = (yaw - st.yaw + 180) % 360 - 180
                    st.yaw = yaw
                    st.acc = st.acc + math.abs(d)
                    local dir = (d > 1 and 1) or (d < -1 and -1) or 0
                    if dir ~= 0 then
                        if st.dir ~= 0 and dir ~= st.dir then st.flips = st.flips + 1 end
                        st.dir = dir
                    end
                    if now - st.t0 >= AA_WIN then
                        local rate = st.acc / (now - st.t0)
                        if rate > 540 and st.acc > 270 then
                            aaMark(plr, "SPIN", now)
                        elseif st.flips >= 8 and st.acc > 200 then
                            aaMark(plr, "JITTER", now)
                        end
                        st.acc, st.flips, st.t0 = 0, 0, now
                    end

                    -- terbalik / kepala terkubur / desync
                    local bad = hum.PlatformStand or AA_BAD_STATES[hum:GetState()]
                    local inverted = (not bad) and (hrp.CFrame.UpVector.Y < 0 or head.Position.Y < hrp.Position.Y - 0.2)
                    st.invT = inverted and (st.invT + dt) or 0
                    if st.invT > 0.4 then
                        aaMark(plr, "UPSIDE", now)
                        aaRay.FilterDescendantsInstances = { ch }
                        if Workspace:Raycast(head.Position, Vector3.new(0, 4, 0), aaRay) then
                            aaMark(plr, "BURIED", now)
                        end
                    end
                    local ds = (not bad) and (head.Position - hrp.Position).Magnitude > 7
                    st.dsT = ds and (st.dsT + dt) or 0
                    if st.dsT > 0.3 then aaMark(plr, "DESYNC", now) end
                end
            else
                AA[plr] = nil
            end
        end
    end
end))

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
rayParams.RespectCanCollide = true
function visible(part, origin, point)
    local filter = { part.Parent }
    if LP.Character then filter[#filter + 1] = LP.Character end
    if CFG.hit_car or CFG.veh_auto then
        -- mobil target (dan mobil kita) tidak dianggap tembok, jadi pemain yang lagi nyetir tetap bisa ditembak
        local v1 = vehicleOf(seatOf(part.Parent))
        if v1 then filter[#filter + 1] = v1 end
        local v2 = vehicleOf(seatOf(LP.Character))
        if v2 then filter[#filter + 1] = v2 end
    end
    rayParams.FilterDescendantsInstances = filter
    return Workspace:Raycast(origin, (point or part.Position) - origin, rayParams) == nil
end

local function pickPart(char, mode)
    if mode == "Acak" then mode = (math.random() < 0.35) and "Head" or "Body" end
    local plr = Players:GetPlayerFromCharacter(char)
    local f = plr and AAFLAG[plr]
    local tb = f and f.tags.BURIED
    if tb and os.clock() - tb < 3 then
        -- kepala terkubur: bidik bagian tubuh tertinggi yang masih di atas tanah
        local best
        for _, n in ipairs({ "HumanoidRootPart", "LowerTorso", "LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
            local part = char:FindFirstChild(n)
            if part and (not best or part.Position.Y > best.Position.Y) then best = part end
        end
        if best then return best end
    end
    if mode == "Head" then return char:FindFirstChild("Head") end
    return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
end

-- Resolver: hitung kecepatan asli musuh dari selisih posisi (bukan atribut velocity yang bisa dipalsu),
-- lalu tembak ke posisi prediksi = posisi sekarang + kecepatan x (ping + delay peluru).
VEL = {}  -- [Player] = { hrp, pos, vel }
track(RunService.Heartbeat:Connect(function(dt)
    if dt <= 0 then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        local ch = plr.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if hrp then
            local s = VEL[plr]
            local p = hrp.Position
            if s and s.hrp == hrp then
                local inst = (p - s.pos) / dt
                if inst.Magnitude > 200 then inst = s.vel end -- lonjakan teleport/glitch diabaikan
                s.vel = s.vel:Lerp(inst, 0.35)
                s.pos = p
            else
                VEL[plr] = { hrp = hrp, pos = p, vel = Vector3.zero }
            end
        else
            VEL[plr] = nil
        end
    end
end))

function predictedPos(part, scale)
    local pos = part.Position
    if not CFG.resolver_on then return pos end
    local plr = Players:GetPlayerFromCharacter(part.Parent)
    local s = plr and VEL[plr]
    if not s then return pos end
    local v = Vector3.new(s.vel.X, s.vel.Y * 0.4, s.vel.Z)
    if v.Magnitude < 1.5 then return pos end
    local ok, ping = pcall(function() return LP:GetNetworkPing() end)
    local lead = math.clamp(((ok and ping or 0.08) + 0.05) * (scale or (CFG.res_lead / 100)), 0, 0.35)
    return pos + v * lead
end

-- target terdekat dari crosshair (tengah layar) di dalam FOV.
-- Kalau bagian utama (mis. kepala) terhalang, otomatis pindah ke bagian lain yang kelihatan (badan / root).
local function candidates(char, mode)
    local list, seen = {}, {}
    local function add(part)
        if part and not seen[part] then
            seen[part] = true
            list[#list + 1] = part
        end
    end
    add(pickPart(char, mode))
    add(char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
    add(char:FindFirstChild("HumanoidRootPart"))
    return list
end
candidatesPub = candidates

-- Magic bullet: pilih musuh dengan sudut terkecil dari arah kamera, 360 derajat, tanpa FOV / tembok.
-- Jarak jadi pemecah seri kecil. Bagian = prioritas pertama (kepala, atau bagian tertinggi kalau kepala terkubur).
function magicTarget(mode, range, onlyDrivers)
    local c = cam()
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local from = myRoot and myRoot.Position or (c and c.CFrame.Position)
    if not from then return nil end
    local look = c and c.CFrame.LookVector or Vector3.zAxis
    local best, bestScore = nil, -math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and not isTeammate(plr) then
            local char = plr.Character
            local drv = char ~= nil and seatOf(char) ~= nil   -- lagi nyetir / duduk di kendaraan
            if char and alive(char) and not immune(char) and (CFG.hit_car or CFG.veh_auto or not drv)
                and (not onlyDrivers or drv) then
                local part = candidates(char, mode)[1]
                if part then
                    local d = part.Position - from
                    local dist = d.Magnitude
                    if dist > 0.1 and dist <= range then
                        -- POV: hanya target yang benar-benar terlihat di layar (kalau "sa_pov" nyala)
                        local onScr = true
                        if CFG.sa_pov and c then
                            local v, on = c:WorldToViewportPoint(part.Position)
                            onScr = on and v.Z > 0
                        end
                        if onScr then
                            local score = look:Dot(d / dist) - dist / (range * 20)
                            if drv and CFG.veh_auto then score = score + 3 end   -- pengemudi diprioritaskan
                            if score > bestScore then best, bestScore = part, score end
                        end
                    end
                end
            end
        end
    end
    return best
end

function getTarget(fov, mode, range, wallOrigin, onlyDrivers, plrFilter)
    local c = cam()
    if not c then return nil end
    local center = c.ViewportSize / 2
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local from = myRoot and myRoot.Position or c.CFrame.Position
    local best, bestD = nil, fov
    local bestDrv, bestDrvD = nil, fov   -- pengemudi (dipakai kalau "Auto aim kendaraan" nyala)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and not isTeammate(plr) and (not plrFilter or plrFilter(plr)) then
            local char = plr.Character
            local drv = char ~= nil and seatOf(char) ~= nil
            if char and alive(char) and not immune(char) and (CFG.hit_car or CFG.veh_auto or not drv)
                and (not onlyDrivers or drv) then
                for _, part in ipairs(candidates(char, mode)) do
                    if (part.Position - from).Magnitude <= range then
                        local v, on = c:WorldToViewportPoint(predictedPos(part))
                        if on and v.Z > 0 then
                            local d = (Vector2.new(v.X, v.Y) - center).Magnitude
                            -- bagian pertama (urut prioritas: kepala dulu) yang dalam FOV + kelihatan = wakil pemain ini,
                            -- jadi musuh yang kepalanya kelihatan tidak "turun" ke badan hanya karena badan lebih dekat crosshair
                            if d < fov and (not wallOrigin or visible(part, wallOrigin)) then
                                if drv then
                                    if d < bestDrvD then bestDrv, bestDrvD = part, d end
                                elseif d < bestD then
                                    best, bestD = part, d
                                end
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    if CFG.veh_auto and bestDrv then return bestDrv end   -- pengemudi selalu didahulukan
    if bestDrv and (CFG.hit_car or onlyDrivers) and (not best) then return bestDrv end
    if bestDrv and CFG.hit_car and bestDrvD < bestD then return bestDrv end
    return best
end
end

--------------------------------------------------------------------- bag value (sama seperti InventoryClient game)
STAGE = "bag value (sama seperti InventoryClient game)"
local LootMod
task.spawn(function()
    pcall(function()
        local rc = RS:WaitForChild("RobRushCharacter", 15)
        LootMod = require(rc:WaitForChild("Loot", 15))
    end)
end)

local BAG = {}       -- [Player] = {dirty, items, total}
local Richest        -- Player terkaya (selain kita)

local function calcBag(plr)
    local dirty = tonumber(plr:GetAttribute("RRDirtyCash")) or 0
    local items = 0
    local inv = plr:GetAttribute("RRInv")
    if LootMod and type(inv) == "string" and inv ~= "" then
        local ok, names, n, counts = pcall(LootMod.decode, inv)
        if ok and type(names) == "table" then
            for i = 1, n do
                local id = names[i]
                if id and id ~= "cash_1" then
                    local ok2, w = pcall(LootMod.worth, id, counts[i])
                    if ok2 and tonumber(w) then items = items + w end
                end
            end
        end
    end
    return { dirty = dirty, items = items, total = dirty + items }
end

--------------------------------------------------------------------- ESP
STAGE = "ESP"
local VISC, ESP, createESP, destroyESP, updateESP
do
local BONES15 = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local BONES6 = {
    { "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
    { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

local ROLE_COL = { police = Color3.fromRGB(120, 100, 255), criminal = Color3.fromRGB(255, 60, 60) }
local ROLE_TAG = { police = "[POLISI] ", criminal = "[KRIM] " }
local VIS_COL = Color3.fromRGB(90, 255, 140)
VISC = {}  -- cache vischeck per player (diperbarui tiap 0.1 detik)
ESP = {}
local function newLabel(parent, size)
    return new("TextLabel", {
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = size,
        TextColor3 = C.text, TextStrokeTransparency = 0.35, TextStrokeColor3 = Color3.new(0, 0, 0),
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(200, size + 2), Parent = parent,
    })
end
function createESP(plr)
    local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = espGui })
    local box = new("Frame", { BackgroundTransparency = 1, Parent = holder })
    local bs = stroke(box, 1.5, C.pink, 0)
    local hpBack = new("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Parent = holder })
    local hpFill = new("Frame", { BackgroundColor3 = C.cyan, AnchorPoint = Vector2.new(0, 1), Parent = hpBack })
    local nameL = newLabel(holder, 13)
    local infoL = newLabel(holder, 12)
    local tracer = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.pink, BackgroundTransparency = 0.15,
        Size = UDim2.fromOffset(0, 2), Visible = false, Parent = holder,
    })
    local lines = {}
    for i = 1, #BONES15 do
        lines[i] = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.cyan,
            Size = UDim2.fromOffset(0, 2), Visible = false, Parent = holder,
        })
    end
    ESP[plr] = { holder = holder, box = box, bs = bs, hpBack = hpBack, hpFill = hpFill, nameL = nameL, infoL = infoL, lines = lines, tracer = tracer }
end
function destroyESP(plr)
    local o = ESP[plr]
    if o then o.holder:Destroy() ESP[plr] = nil end
end

local function setLine(f, a, b)
    local d = b - a
    f.Size = UDim2.fromOffset(d.Magnitude, 2)
    f.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
    f.Rotation = math.deg(math.atan2(d.Y, d.X))
    f.Visible = true
end

local function espVisible(plr, head, c)
    local e = VISC[plr]
    local now = os.clock()
    if e and now - e.t < 0.1 then return e.v end
    local v = visible(head, c.CFrame.Position)
    VISC[plr] = { t = now, v = v }
    return v
end

function updateESP(plr, o, c)
    local team = isTeammate(plr)
    if team and not CFG.esp_party then o.holder.Visible = false return end

    local role = roleOf(plr)
    if (role == "police" and not CFG.esp_police) or (role == "criminal" and not CFG.esp_crim) then
        o.holder.Visible = false
        return
    end

    local char = plr.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
    local head = (char and char:FindFirstChild("Head")) or hrp
    if hum and hum.Health <= 0 then o.lastPos = nil o.holder.Visible = false return end

    -- Jauh = karakter sering di-stream keluar oleh Roblox (StreamingEnabled) dan bagian tubuhnya hilang.
    -- Di kondisi itu tampilkan penanda posisi terakhir (maks 8 detik) supaya musuh tidak "hilang" dari ESP.
    local ghost, pos = false, nil
    if hum and hrp and head then
        pos = hrp.Position
        o.lastPos, o.lastT = pos, os.clock()
    elseif CFG.esp_last and o.lastPos and os.clock() - o.lastT < 8 then
        ghost, pos = true, o.lastPos
    else
        o.holder.Visible = false
        return
    end

    local dist = (pos - c.CFrame.Position).Magnitude
    if dist > CFG.esp_dist then o.holder.Visible = false return end

    if ghost then
        local gp = c:WorldToViewportPoint(pos)
        if gp.Z <= 0 then o.holder.Visible = false return end
        o.holder.Visible = true
        o.tracer.Visible = false
        o.hpBack.Visible = false
        o.nameL.Visible = false
        for i = 1, #o.lines do o.lines[i].Visible = false end
        o.box.Visible = true
        o.box.Position = UDim2.fromOffset(gp.X - 4, gp.Y - 4)
        o.box.Size = UDim2.fromOffset(8, 8)
        o.bs.Color = C.sub
        local gnm = (plr.DisplayName ~= "" and plr.DisplayName) or plr.Name
        o.infoL.Position = UDim2.fromOffset(gp.X, gp.Y + 14)
        o.infoL.Text = string.format("%s  ~%dm", gnm, math.floor(dist))
        o.infoL.TextColor3 = C.sub
        return
    end

    local top = c:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0))
    local bot = c:WorldToViewportPoint(hrp.Position - Vector3.new(0, hum.HipHeight + hrp.Size.Y / 2, 0))
    if top.Z <= 0 or bot.Z <= 0 then o.holder.Visible = false return end

    local h = bot.Y - top.Y
    local far = h < 10   -- jauh: box diganti penanda kecil + nama + jarak (tetap tampil walau garis ESP mati)
    local w = h * 0.58
    local cx = (top.X + bot.X) / 2

    local isRich = CFG.esp_rich and Richest == plr
    local roleCol = CFG.esp_role and ROLE_COL[role] or nil
    local vis = CFG.esp_vis and espVisible(plr, head, c)
    local col = isRich and C.gold or (vis and VIS_COL) or (team and C.blue or roleCol or C.pink)

    o.holder.Visible = true

    o.tracer.Visible = CFG.esp_line
    if CFG.esp_line then
        local vs = c.ViewportSize
        local from, to
        local mode = CFG.esp_line_pos
        if mode == "Bawah" then
            from, to = Vector2.new(vs.X / 2, vs.Y), Vector2.new(cx, bot.Y + 22)
        elseif mode == "Tengah" then
            from, to = Vector2.new(vs.X / 2, vs.Y / 2), Vector2.new(cx, (top.Y + bot.Y) / 2)
        else
            from, to = Vector2.new(vs.X / 2, 0), Vector2.new(cx, top.Y - 20)
        end
        o.tracer.BackgroundColor3 = col
        setLine(o.tracer, from, to)
    end

    if far then
        local my = (top.Y + bot.Y) / 2
        o.box.Visible = true
        o.box.Position = UDim2.fromOffset(cx - 4, my - 4)
        o.box.Size = UDim2.fromOffset(8, 8)
        o.bs.Color = col
        o.hpBack.Visible = false
        o.nameL.Visible = false
        for i = 1, #o.lines do o.lines[i].Visible = false end
        local fnm = (plr.DisplayName ~= "" and plr.DisplayName) or plr.Name
        o.infoL.Position = UDim2.fromOffset(cx, my + 14)
        o.infoL.Text = string.format("%s  %dm", fnm, math.floor(dist))
        o.infoL.TextColor3 = col
        return
    end

    o.box.Visible = CFG.esp_box
    o.box.Position = UDim2.fromOffset(cx - w / 2, top.Y)
    o.box.Size = UDim2.fromOffset(w, h)
    o.bs.Color = col

    local showHp = CFG.esp_hp
    o.hpBack.Visible = showHp
    if showHp then
        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        o.hpBack.Position = UDim2.fromOffset(cx - w / 2 - 6, top.Y)
        o.hpBack.Size = UDim2.fromOffset(3, h)
        o.hpFill.Position = UDim2.fromScale(0, 1)
        o.hpFill.Size = UDim2.fromScale(1, ratio)
        o.hpFill.BackgroundColor3 = C.pink:Lerp(C.cyan, ratio)
    end

    o.nameL.Visible = CFG.esp_name
    if CFG.esp_name then
        o.nameL.Position = UDim2.fromOffset(cx, top.Y - 9)
        local nm = (plr.DisplayName ~= "" and plr.DisplayName) or plr.Name
        local aat = CFG.aa_on and aaText(plr) or nil
        o.nameL.Text = (isRich and "* " or "") .. (CFG.esp_role and ROLE_TAG[role] or "") .. nm .. (aat and (" [" .. aat .. "]") or "")
        o.nameL.TextColor3 = col
    end

    local txt = string.format("%dm", math.floor(dist))
    if CFG.esp_money then
        local b = BAG[plr]
        if b then txt = txt .. "  |  $" .. fmt(b.total) end
    end
    o.infoL.Position = UDim2.fromOffset(cx, bot.Y + 9)
    o.infoL.Text = txt
    o.infoL.TextColor3 = isRich and C.gold or C.text

    local bones = char:FindFirstChild("UpperTorso") and BONES15 or BONES6
    for i = 1, #o.lines do
        local f = o.lines[i]
        local pair = CFG.esp_skel and bones[i]
        if pair then
            local p1, p2 = char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2])
            if p1 and p2 then
                local a = c:WorldToViewportPoint(p1.Position)
                local b = c:WorldToViewportPoint(p2.Position)
                if a.Z > 0 and b.Z > 0 then
                    f.BackgroundColor3 = isRich and C.gold or (vis and VIS_COL or C.cyan)
                    setLine(f, Vector2.new(a.X, a.Y), Vector2.new(b.X, b.Y))
                else
                    f.Visible = false
                end
            else
                f.Visible = false
            end
        else
            f.Visible = false
        end
    end
end
end

--------------------------------------------------------------------- FOV circles
STAGE = "FOV circles"
local function makeCircle(col)
    local f = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Visible = false, Parent = espGui,
    })
    corner(f, 9999)
    stroke(f, 1.5, col, 0.1)
    return f
end
local aimCircle = makeCircle(C.pink)
local saCircle = makeCircle(C.blue)

--------------------------------------------------------------------- Aimbot: helper (lock aiming, tombol lock, sticky, filter, prediksi)
STAGE = "Aimbot: helper"
local AIMX = { mobLock = false, sticky = nil, baseFov = 70 }
do
    local FRIEND = setmetatable({}, { __mode = "k" })
    function AIMX.isFriend(plr)
        local v = FRIEND[plr]
        if v == nil then
            FRIEND[plr] = false
            task.spawn(function()
                local ok, r = pcall(function() return LP:IsFriendsWith(plr.UserId) end)
                FRIEND[plr] = (ok and r == true)
            end)
            return false
        end
        return v
    end

    function AIMX.filter(plr)
        if CFG.aim_nofriend and AIMX.isFriend(plr) then return false end
        local t = CFG.aim_team
        if t == "Police" then return roleOf(plr) == "police" end
        if t == "Criminal" then return roleOf(plr) == "criminal" end
        return true
    end

    -- sedang membidik: klik kanan ditahan, atribut Aiming, atau FOV kamera mengecil (zoom ADS)
    function AIMX.isAiming()
        if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return true end
        local ch = LP.Character
        if (ch and (ch:GetAttribute("Aiming") == true or ch:GetAttribute("IsAiming") == true)) or LP:GetAttribute("Aiming") == true then
            return true
        end
        local c = cam()
        if c then
            if c.FieldOfView > AIMX.baseFov then AIMX.baseFov = c.FieldOfView end
            return c.FieldOfView < AIMX.baseFov - 4
        end
        return false
    end

    function AIMX.gate()
        if CFG.aim_lock and not AIMX.isAiming() then return false end
        if CFG.aim_mobbtn and not AIMX.mobLock then return false end
        return true
    end

    function AIMX.pos(part)
        local pos = part.Position
        if CFG.aim_pred <= 0 then return pos end
        local plr = Players:GetPlayerFromCharacter(part.Parent)
        local s = plr and VEL[plr]
        if not s then return pos end
        local v = Vector3.new(s.vel.X, s.vel.Y * 0.4, s.vel.Z)
        if v.Magnitude < 1.5 then return pos end
        local lead
        if CFG.aim_autopred then
            local ok, ping = pcall(function() return LP:GetNetworkPing() end)
            lead = ((ok and ping or 0.08) + 0.05) * (CFG.aim_pred / 100)
        else
            lead = CFG.aim_pred / 1000
        end
        return pos + v * math.clamp(lead, 0, 0.5)
    end

    function AIMX.stickyOk(part, c)
        if not (part and part.Parent) then return false end
        local char = part.Parent
        local plr = Players:GetPlayerFromCharacter(char)
        if not plr or plr == LP or isTeammate(plr) or not AIMX.filter(plr) then return false end
        if not alive(char) or immune(char) then return false end
        local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local from = myRoot and myRoot.Position or c.CFrame.Position
        if (part.Position - from).Magnitude > CFG.aim_range then return false end
        local v, on = c:WorldToViewportPoint(part.Position)
        if not (on and v.Z > 0) then return false end
        if CFG.aim_wall and not visible(part, c.CFrame.Position) then return false end
        return true
    end

    -- tombol lock untuk mobile (tap = lock ON / OFF)
    local btn = new("TextButton", {
        Name = "LockBtn", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -24, 0.4, 0),
        Size = UDim2.fromOffset(56, 56), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1,
        Text = "LOCK", Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = C.sub,
        Visible = false, Parent = hubGui,
    })
    corner(btn, 28)
    local st = stroke(btn, 2, C.pink, 0.1)
    local function paint()
        btn.BackgroundColor3 = AIMX.mobLock and C.pink or C.panel
        btn.TextColor3 = AIMX.mobLock and Color3.new(1, 1, 1) or C.sub
    end
    paint()
    track(btn.Activated:Connect(function()
        AIMX.mobLock = not AIMX.mobLock
        paint()
    end))
    AIMX.btn = btn
end

--------------------------------------------------------------------- UI: root window
STAGE = "UI: root window"
local FAB, Main, applyScale, Header, CloseBtn, Side, selectTab, addTab
do
local vp0 = (cam() and cam().ViewportSize) or Vector2.new(1200, 600)

FAB = new("TextButton", {
    Name = "Toggle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 38, 0.5, 0),
    Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1, Text = "", Parent = hubGui,
})
local disc = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = FAB })
corner(disc, 22)
grad(disc, 45)
stroke(disc, 2, Color3.new(1, 1, 1), 0.35)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "R", Font = Enum.Font.GothamBlack,
    TextSize = 22, TextColor3 = Color3.new(1, 1, 1), Parent = FAB,
})

Main = new("Frame", {
    Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(520, 320), BackgroundColor3 = C.bg, BackgroundTransparency = 0.06,
    Active = true, Visible = false, Parent = hubGui,
})
corner(Main, 16)
local mainStroke = stroke(Main, 2, Color3.new(1, 1, 1), 0)
grad(mainStroke, 35)
local uiScale = new("UIScale", { Parent = Main })

function applyScale()
    local c = cam()
    local vp = c and c.ViewportSize or vp0
    local base = math.clamp(math.min(vp.X / 860, vp.Y / 420), 0.65, 1.15)
    uiScale.Scale = base * (CFG.ui_scale / 100)
end
applyScale()

-- Header
Header = new("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Parent = Main })
local Title = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 5), Size = UDim2.fromOffset(240, 24),
    Font = Enum.Font.GothamBlack, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "ROB RUSH HUB", TextColor3 = Color3.new(1, 1, 1), Parent = Header,
})
grad(Title, 0)
new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 28), Size = UDim2.fromOffset(240, 14),
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Blue x Pink Edition", TextColor3 = C.sub, Parent = Header,
})
CloseBtn = new("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = C.panel2, Text = "X", Font = Enum.Font.GothamBold, TextSize = 14,
    TextColor3 = C.text, Parent = Header,
})
corner(CloseBtn, 15)
new("Frame", { Position = UDim2.new(0, 14, 1, 0), Size = UDim2.new(1, -28, 0, 1), BackgroundColor3 = C.panel2, Parent = Header })

-- Sidebar + content
Side = new("Frame", { Position = UDim2.fromOffset(12, 56), Size = UDim2.fromOffset(112, 252), BackgroundColor3 = C.panel, Parent = Main })
corner(Side, 12)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Side })
new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = Side })

local Content = new("Frame", { Position = UDim2.fromOffset(134, 56), Size = UDim2.fromOffset(374, 252), BackgroundTransparency = 1, Parent = Main })

local pages, tabBtns = {}, {}
local function newPage()
    local p = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.pink, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = Content,
    })
    new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = p })
    new("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6), Parent = p })
    return p
end
function selectTab(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, b in pairs(tabBtns) do
        local on = (n == name)
        b.bg.BackgroundTransparency = on and 0.1 or 1
        b.lbl.TextColor3 = on and Color3.new(1, 1, 1) or C.sub
    end
end
function addTab(name, label, order)
    pages[name] = newPage()
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", LayoutOrder = order, Parent = Side,
    })
    local bg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Parent = btn })
    corner(bg, 10)
    grad(bg, 0)
    local lbl = new("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = label, Font = Enum.Font.GothamBold,
        TextSize = 13, TextColor3 = C.sub, Parent = btn,
    })
    tabBtns[name] = { btn = btn, bg = bg, lbl = lbl }
    track(btn.Activated:Connect(function() selectTab(name) end))
    return pages[name]
end
end

--------------------------------------------------------------------- UI: drag manager (satu untuk semua)
STAGE = "UI: drag manager (satu untuk semua)"
local activeDrag
local function beginDrag(input, onMove, onEnd)
    activeDrag = { input = input, onMove = onMove, onEnd = onEnd }
end
track(UIS.InputChanged:Connect(function(input)
    local d = activeDrag
    if d and (input == d.input or input.UserInputType == Enum.UserInputType.MouseMovement) then
        d.onMove(input.Position)
    end
end))
track(UIS.InputEnded:Connect(function(input)
    local d = activeDrag
    if d and (input == d.input or (input.UserInputType == Enum.UserInputType.MouseButton1 and d.input.UserInputType == Enum.UserInputType.MouseButton1)) then
        activeDrag = nil
        d.onEnd()
    end
end))

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

local function draggable(handle, target, onTap)
    track(handle.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        local origin = input.Position
        local center0 = target.AbsolutePosition + target.AbsoluteSize / 2
        local moved = false
        beginDrag(input, function(pos)
            local dx, dy = pos.X - origin.X, pos.Y - origin.Y
            if not moved and (dx * dx + dy * dy) > 49 then moved = true end
            if moved then
                local size = hubGui.AbsoluteSize
                local x = math.clamp(center0.X + dx, 20, size.X - 20)
                local y = math.clamp(center0.Y + dy, 20, size.Y - 20)
                target.Position = UDim2.new(x / size.X, 0, y / size.Y, 0)
            end
        end, function()
            if not moved and onTap then onTap() end
        end)
    end))
end

--------------------------------------------------------------------- UI: komponen
STAGE = "UI: komponen"
local function section(page, text, order)
    local l = new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack,
        TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(text),
        TextColor3 = Color3.new(1, 1, 1), LayoutOrder = order, Parent = page,
    })
    grad(l, 0)
end

local function card(page, height, order)
    local f = new("Frame", { Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = C.panel, LayoutOrder = order, Parent = page })
    corner(f, 10)
    return f
end

local function toggle(page, label, key, order, onChange)
    local row = card(page, 38, order)
    new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -70, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        Text = label, TextColor3 = C.text, Parent = row,
    })
    local sw = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(42, 22), BackgroundColor3 = C.panel2, Parent = row })
    corner(sw, 11)
    local g = grad(sw, 0)
    local knob = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sw })
    corner(knob, 8)
    local function paint()
        local on = CFG[key]
        g.Enabled = on
        sw.BackgroundColor3 = on and Color3.new(1, 1, 1) or C.panel2
        TweenService:Create(knob, TweenInfo.new(0.15), { Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }):Play()
    end
    paint()
    local btn = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row })
    track(btn.Activated:Connect(function()
        CFG[key] = not CFG[key]
        if onChange then onChange(CFG[key]) end
        paint()
    end))
    return row
end

local function slider(page, label, key, min, max, step, order, suffix, onChange)
    local row = card(page, 52, order)
    new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -90, 0, 18),
        Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        Text = label, TextColor3 = C.text, Parent = row,
    })
    local val = new("TextLabel", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6),
        Size = UDim2.fromOffset(70, 18), Font = Enum.Font.GothamBold, TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.cyan, Text = "", Parent = row,
    })
    local track_ = new("Frame", { Position = UDim2.new(0, 12, 0, 34), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = C.panel2, Parent = row })
    corner(track_, 3)
    local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track_ })
    corner(fill, 3)
    grad(fill, 0)
    local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1), Parent = track_ })
    corner(knob, 8)
    stroke(knob, 2, C.pink, 0)

    local function set(v)
        v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
        CFG[key] = v
        local pct = (v - min) / (max - min)
        fill.Size = UDim2.fromScale(pct, 1)
        knob.Position = UDim2.new(pct, 0, 0.5, 0)
        val.Text = tostring(v) .. (suffix or "")
        if onChange then onChange(v) end
    end
    set(CFG[key])

    local hit = new("TextButton", { Position = UDim2.new(0, 0, 0, 22), Size = UDim2.new(1, 0, 1, -22), BackgroundTransparency = 1, Text = "", Parent = row })
    local function fromX(x)
        local w = track_.AbsoluteSize.X
        if w <= 0 then return end
        set(min + (max - min) * math.clamp((x - track_.AbsolutePosition.X) / w, 0, 1))
    end
    track(hit.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        page.ScrollingEnabled = false
        fromX(input.Position.X)
        beginDrag(input, function(pos) fromX(pos.X) end, function() page.ScrollingEnabled = true end)
    end))
    return row
end

local function segmented(page, label, key, options, order)
    local row = card(page, 62, order)
    new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 18),
        Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        Text = label, TextColor3 = C.text, Parent = row,
    })
    local holder = new("Frame", { Position = UDim2.new(0, 12, 0, 28), Size = UDim2.new(1, -24, 0, 26), BackgroundTransparency = 1, Parent = row })
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), Parent = holder })
    local btns = {}
    local function paint()
        for opt, b in pairs(btns) do
            local on = (CFG[key] == opt)
            b.bg.BackgroundTransparency = on and 0.05 or 1
            b.lbl.TextColor3 = on and Color3.new(1, 1, 1) or C.sub
        end
    end
    local n = #options
    for _, opt in ipairs(options) do
        local btn = new("TextButton", {
            Size = UDim2.new(1 / n, -6 * (n - 1) / n, 1, 0), BackgroundColor3 = C.panel2,
            Text = "", Parent = holder,
        })
        corner(btn, 8)
        local bg = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Parent = btn })
        corner(bg, 8)
        grad(bg, 0)
        local lbl = new("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = opt,
            Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.sub, Parent = btn,
        })
        btns[opt] = { btn = btn, bg = bg, lbl = lbl }
        track(btn.Activated:Connect(function() CFG[key] = opt paint() end))
    end
    paint()
    return row
end

local function dropdown(page, label, key, options, order, onChange)
    local n = #options
    local HEAD, ITEM = 62, 28
    local row = card(page, HEAD, order)
    new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 18),
        Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        Text = label, TextColor3 = C.text, Parent = row,
    })
    local field = new("TextButton", {
        Position = UDim2.new(0, 12, 0, 28), Size = UDim2.new(1, -24, 0, 26), BackgroundColor3 = C.panel2,
        Text = "", AutoButtonColor = false, Parent = row,
    })
    corner(field, 8)
    local fst = stroke(field, 1, C.sub, 0.6)
    local cur = new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -40, 1, 0),
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = C.text, Text = tostring(CFG[key]), Parent = field,
    })
    local arrow = new("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.sub, Text = "v", Parent = field,
    })
    local list = new("Frame", {
        Position = UDim2.new(0, 12, 0, HEAD - 4), Size = UDim2.new(1, -24, 0, n * ITEM),
        BackgroundColor3 = C.panel2, Visible = false, Parent = row,
    })
    corner(list, 8)
    local items = {}
    local open = false
    local function paint()
        cur.Text = tostring(CFG[key])
        for opt, it in pairs(items) do
            it.TextColor3 = (CFG[key] == opt) and C.blue or C.text
        end
    end
    local function setOpen(v)
        open = v
        list.Visible = v
        arrow.Text = v and "^" or "v"
        fst.Color = v and C.blue or C.sub
        fst.Transparency = v and 0 or 0.6
        row.Size = UDim2.new(1, 0, 0, v and (HEAD - 4 + n * ITEM + 6) or HEAD)
    end
    for i, opt in ipairs(options) do
        local it = new("TextButton", {
            Position = UDim2.fromOffset(0, (i - 1) * ITEM), Size = UDim2.new(1, 0, 0, ITEM), BackgroundTransparency = 1,
            Text = "  " .. opt, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = C.text, Parent = list,
        })
        items[opt] = it
        track(it.Activated:Connect(function()
            CFG[key] = opt
            paint()
            setOpen(false)
            if onChange then onChange(opt) end
        end))
    end
    track(field.Activated:Connect(function() setOpen(not open) end))
    paint()
    return row
end

local function button(page, label, order, onClick)
    local row = card(page, 40, order)
    local b = new("TextButton", {
        Size = UDim2.new(1, -24, 0, 28), Position = UDim2.fromOffset(12, 6), BackgroundColor3 = C.panel2,
        Text = label, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text, Parent = row,
    })
    corner(b, 8)
    track(b.Activated:Connect(onClick))
    return row
end

--------------------------------------------------------------------- toast + alert FX
STAGE = "toast + alert FX"
local notify, flash, ping, refreshCount
do
local Toast = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -70), Size = UDim2.fromOffset(340, 42),
    BackgroundColor3 = C.bg, BackgroundTransparency = 0.05, Parent = hubGui,
})
corner(Toast, 12)
local toastStroke = stroke(Toast, 2, Color3.new(1, 1, 1), 0)
grad(toastStroke, 0)
local ToastText = new("TextLabel", {
    BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, TextSize = 14,
    TextColor3 = C.text, Text = "", TextWrapped = true, Parent = Toast,
})
local toastId = 0
function notify(text, dur)
    toastId = toastId + 1
    local id = toastId
    ToastText.Text = text
    TweenService:Create(Toast, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, 16) }):Play()
    task.delay(dur or 2.4, function()
        if id == toastId and ALIVE then
            TweenService:Create(Toast, TweenInfo.new(0.25), { Position = UDim2.new(0.5, 0, 0, -70) }):Play()
        end
    end)
end

local Flash = new("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 1, -20), BackgroundTransparency = 1, Active = false, Parent = hubGui })
local flashStroke = stroke(Flash, 10, C.pink, 1)
function flash()
    flashStroke.Transparency = 0.15
    TweenService:Create(flashStroke, TweenInfo.new(0.7), { Transparency = 1 }):Play()
end

ping = new("Sound", { SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.9, Parent = hubGui })

aaNotify = notify

-- Jumlah pemain (bisa digeser)
local CountPill = new("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(96, 170), Size = UDim2.fromOffset(180, 22),
    BackgroundColor3 = C.bg, BackgroundTransparency = 0.15, Font = Enum.Font.GothamBold, TextSize = 12,
    TextColor3 = C.text, Text = "", Parent = hubGui,
})
corner(CountPill, 11)
stroke(CountPill, 1.5, C.pink, 0.2)
draggable(CountPill, CountPill)
function refreshCount()
    CountPill.Visible = CFG.show_count
    if not CFG.show_count then return end
    local list = Players:GetPlayers()
    local pol, crim = 0, 0
    for _, plr in ipairs(list) do
        local r = roleOf(plr)
        if r == "police" then pol = pol + 1 elseif r == "criminal" then crim = crim + 1 end
    end
    local txt = string.format("Pemain %d/%d", #list, Players.MaxPlayers)
    if pol + crim > 0 then txt = txt .. string.format("  P%d K%d", pol, crim) end
    CountPill.Text = txt
end
end

--------------------------------------------------------------------- Senjata: fire rate + no recoil
STAGE = "Senjata: fire rate + no recoil"
-- Config & GunFeel adalah ModuleScript milik game (dipakai CombatClient), jadi nilainya bisa diubah dari sini.
local WeaponCfg, GF, gfOrig
local origRate = {}

local function applyFireRate()
    if not WeaponCfg then return false end
    local m = CFG.fire_rate / 100
    local ok = pcall(function()
        for _, w in pairs(WeaponCfg) do
            if type(w) == "table" and w.kind == "gun" and type(w.rpm) == "number" then
                local o = origRate[w]
                if not o then
                    o = { rpm = w.rpm, cd = w.rr and w.rr.cd }
                    origRate[w] = o
                end
                w.rpm = o.rpm * m
                if w.rr and o.cd then w.rr.cd = o.cd / m end
            end
        end
    end)
    return ok
end

local function installNoRecoil()
    if not GF or gfOrig then return end
    local orig = { recoilStep = GF.recoilStep, kickShot = GF.kickShot, pointKick = GF.pointKick }
    if type(orig.recoilStep) ~= "function" then return end
    local ok = pcall(function()
        GF.recoilStep = function(...)
            if ALIVE and CFG.no_recoil then return Vector2.zero end
            return orig.recoilStep(...)
        end
        GF.kickShot = function(...)
            if ALIVE and CFG.no_recoil then return end
            return orig.kickShot(...)
        end
        GF.pointKick = function(...)
            if ALIVE and CFG.no_recoil then return end
            return orig.pointKick(...)
        end
    end)
    if ok then gfOrig = orig end
end

-- No Spread: semua angka di config senjata yang namanya mengandung "spread" di-nol-kan (nilai asli disimpan, dipulihkan saat dimatikan).
-- Nama yang berisi recover / decay / return / speed / rate / time / delay dilewati (itu kecepatan pemulihan, bukan besar spread).
local spreadOrig = {}   -- [tabel] = { [kunci] = nilai asli }
local SPREAD_SKIP = { "recover", "decay", "return", "speed", "rate", "time", "delay" }
local function spreadKey(k)
    if type(k) ~= "string" then return false end
    local l = k:lower()
    if not l:find("spread", 1, true) then return false end
    for _, w in ipairs(SPREAD_SKIP) do
        if l:find(w, 1, true) then return false end
    end
    return true
end

local function applyNoSpread()
    if not WeaponCfg then return 0 end
    local on = CFG.no_spread
    local n = 0
    pcall(function()
        local seen = {}
        local function visit(t, depth, inSpread)
            if depth > 5 or seen[t] then return end
            seen[t] = true
            for k, v in pairs(t) do
                local sp = inSpread or spreadKey(k)
                if type(v) == "number" and sp then
                    local rec = spreadOrig[t]
                    if not rec then
                        rec = {}
                        spreadOrig[t] = rec
                    end
                    if rec[k] == nil then rec[k] = v end
                    t[k] = on and 0 or rec[k]
                    n = n + 1
                elseif type(v) == "table" then
                    visit(v, depth + 1, sp)
                end
            end
        end
        visit(WeaponCfg, 0, false)
    end)
    return n
end

local function printSpreadFields()
    print("[RRHub] === field spread di config senjata ===")
    if not WeaponCfg then print("[RRHub] config senjata belum terbaca") return end
    local found = 0
    pcall(function()
        local seen = {}
        local function visit(t, path, depth)
            if depth > 5 or seen[t] then return end
            seen[t] = true
            for k, v in pairs(t) do
                local pth = path .. "." .. tostring(k)
                if type(v) == "number" and tostring(k):lower():find("spread", 1, true) then
                    found = found + 1
                    print(string.format("[RRHub] %s = %s%s", pth, tostring(v), spreadKey(k) and "" or "  (dilewati)"))
                elseif type(v) == "table" then
                    visit(v, pth, depth + 1)
                end
            end
        end
        visit(WeaponCfg, "Config", 0)
    end)
    print("[RRHub] total: " .. found)
end

task.spawn(function()
    local w
    pcall(function() w = RS:WaitForChild("RobRushWeapons", 15) end)
    if not w then return end
    pcall(function() WeaponCfg = require(w:WaitForChild("Config", 15)) end)
    pcall(function() GF = require(w:WaitForChild("GunFeel", 15)) end)
    applyFireRate()
    installNoRecoil()
    if CFG.no_spread then applyNoSpread() end
end)

--------------------------------------------------------------------- Mobil: speed car
STAGE = "Mobil: speed car"
-- Dua jalur: (1) VehicleSeat -> skala MaxSpeed & Torque, (2) boost velocity searah depan saat gas.
-- Jalur 2 yang bikin mobil custom (bukan VehicleSeat) ikut ngebut.
local CAR_CAP = 260            -- batas kecepatan maju (studs/detik)
local carSeatOrig = {}         -- [VehicleSeat] = { maxSpeed, torque }
local controls

task.spawn(function()
    pcall(function()
        local pm = LP:WaitForChild("PlayerScripts", 10):WaitForChild("PlayerModule", 10)
        controls = require(pm):GetControls()
    end)
end)

local function carSeat()
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if seat and seat:IsA("BasePart") then return seat end
    return nil
end

local function restoreVehicleSeats()
    for seat, o in pairs(carSeatOrig) do
        if seat.Parent then
            pcall(function()
                seat.MaxSpeed = o.maxSpeed
                seat.Torque = o.torque
            end)
        end
        carSeatOrig[seat] = nil
    end
end

local function throttleOf(seat)
    local t = 0
    if seat:IsA("VehicleSeat") then t = seat.ThrottleFloat end
    if t == 0 and controls then
        local ok, v = pcall(function() return controls:GetMoveVector() end)
        if ok and v then t = -v.Z end
    end
    if t == 0 then
        if UIS:IsKeyDown(Enum.KeyCode.W) then t = 1
        elseif UIS:IsKeyDown(Enum.KeyCode.S) then t = -1 end
    end
    return t
end

track(RunService.Heartbeat:Connect(function(dt)
    if not ALIVE then return end
    local seat = carSeat()
    if not (CFG.car_on and seat) and next(carSeatOrig) then restoreVehicleSeats() end
    if not seat or not (CFG.car_on or CFG.car_instant or CFG.car_rev) then return end
    pcall(function()
        local m = CFG.car_speed / 100

        if CFG.car_on and seat:IsA("VehicleSeat") then
            local o = carSeatOrig[seat]
            if not o then
                o = { maxSpeed = seat.MaxSpeed, torque = seat.Torque }
                carSeatOrig[seat] = o
            end
            seat.MaxSpeed = o.maxSpeed * m
            seat.Torque = o.torque * m
        end

        local thr = throttleOf(seat)
        if math.abs(thr) <= 0.05 then return end
        local root = seat.AssemblyRootPart or seat
        local look = seat.CFrame.LookVector
        local f = Vector3.new(look.X, 0, look.Z)
        if f.Magnitude < 1e-3 then return end
        f = f.Unit
        local vel = root.AssemblyLinearVelocity
        local cur = vel:Dot(f)

        -- Speed mundur: gas mundur (joystick ke bawah / S). Hanya aktif kalau mobil sudah hampir diam atau lagi mundur
        -- (cur < 8), jadi rem dari kecepatan maju tetap normal. Kalau "No throttle acceleration" nyala, langsung ke target.
        if thr < -0.05 then
            if CFG.car_rev and cur < 8 then
                local target = -math.min(CFG.car_revspd, CAR_CAP)
                if cur > target then
                    local delta = CFG.car_instant and (target - cur)
                        or math.max(target - cur, -160 * math.max(m, 1) * dt)
                    root.AssemblyLinearVelocity = vel + f * delta
                end
            end
            return
        end
        if not (CFG.car_on or CFG.car_instant) then return end

        -- No throttle acceleration: begitu gas ditekan, kecepatan maju langsung ke target (tanpa tahap akselerasi).
        -- Hanya komponen maju yang diubah, jadi setir / grip samping / lompatan tetap normal. Lepas gas = meluncur biasa.
        if CFG.car_instant then
            local target = math.min(CFG.car_inst, CAR_CAP)
            if cur < target then
                root.AssemblyLinearVelocity = vel + f * (target - cur)
            end
            return
        end

        if not CFG.car_on or m <= 1 then return end
        if cur < -1 or cur >= CAR_CAP then return end
        root.AssemblyLinearVelocity = vel + f * math.min((m - 1) * 60 * dt, CAR_CAP - cur)
    end)
end))

--------------------------------------------------------------------- Auto fire (musuh masuk crosshair + kelihatan)
STAGE = "Auto fire (musuh masuk crosshair + kelihatan)"
local canClick, tap, startCalibrate, resetCalibrate, testTap
do
-- Menembak lewat sentuhan virtual (SendTouchEvent), BUKAN klik mouse, supaya layout HP tidak berubah jadi PC.
-- Tombol tembak: hasil kalibrasi (tab Aim) -> disimpan sebagai tombol aslinya, jadi posisinya selalu pas.
local VIM, GuiService
pcall(function()
    VIM = game:GetService("VirtualInputManager")
    GuiService = game:GetService("GuiService")
end)
local hasTouchApi = false
if VIM then hasTouchApi = pcall(function() return VIM.SendTouchEvent end) end

function canClick() return VIM ~= nil and hasTouchApi end

local BAD_NAMES = { "scope", "sight", "aim", "ads", "zoom" }
local btnCache, btnT = nil, 0
local function findFireButton()
    if btnCache and btnCache.Parent and os.clock() - btnT < 5 then return btnCache end
    btnT = os.clock()
    btnCache = nil
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") and d.Visible then
            local n = d.Name:lower()
            local bad = false
            for _, w in ipairs(BAD_NAMES) do
                if n:find(w) then bad = true break end
            end
            if not bad and (n:find("fire") or n:find("shoot")) then btnCache = d break end
        end
    end
    return btnCache
end

local boundBtn
local function pathOf(btn)
    local pg = LP:FindFirstChild("PlayerGui")
    local names, cur = {}, btn
    while cur and cur ~= pg and cur.Parent do
        table.insert(names, 1, cur.Name)
        cur = cur.Parent
    end
    if cur ~= pg then return "" end
    return table.concat(names, "/")
end
local function resolveBtn()
    if CFG.af_btn_path == "" then return nil end
    if boundBtn and boundBtn.Parent then return boundBtn end
    local cur = LP:FindFirstChild("PlayerGui")
    for name in string.gmatch(CFG.af_btn_path, "[^/]+") do
        cur = cur and cur:FindFirstChild(name)
    end
    boundBtn = cur
    return cur
end

local function insetFor(obj)
    local sg = obj and obj:FindFirstAncestorOfClass("ScreenGui")
    if sg and sg.IgnoreGuiInset then return Vector2.zero end
    return GuiService and GuiService:GetGuiInset() or Vector2.zero
end

local function fireScreenPos()
    local b = resolveBtn()
    if b then return b.AbsolutePosition + b.AbsoluteSize / 2 + insetFor(b), b.Name end
    if CFG.af_btn_x > 0 and CFG.af_btn_y > 0 then
        return Vector2.new(CFG.af_btn_x, CFG.af_btn_y) + insetFor(nil), "posisi kalibrasi"
    end
    b = findFireButton()
    if b then return b.AbsolutePosition + b.AbsoluteSize / 2 + insetFor(b), b.Name .. " (otomatis)" end
    return nil
end

local TOUCH_ID = 91
function tap(p)
    pcall(function()
        VIM:SendTouchEvent(TOUCH_ID, 0, p.X, p.Y)
        task.delay(0.05, function()
            pcall(function() VIM:SendTouchEvent(TOUCH_ID, 2, p.X, p.Y) end)
        end)
    end)
end

-- Kalibrasi: tap tombol tembak asli sekali -> script mengikat ke tombol itu (nama + path disimpan)
local calibrating = false
local function guiButtonAt(pos)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local ok, objs = pcall(function() return pg:GetGuiObjectsAtPosition(pos.X, pos.Y) end)
    if not ok then return nil end
    for _, o in ipairs(objs) do
        if o:IsA("GuiButton") and not o:IsDescendantOf(hubGui) and not o:IsDescendantOf(espGui) then return o end
    end
    return nil
end
function startCalibrate()
    calibrating = true
    Main.Visible = false
    notify("Tap tombol tembak di layar sekarang", 4)
end
function resetCalibrate()
    CFG.af_btn_x, CFG.af_btn_y, CFG.af_btn_path = 0, 0, ""
    boundBtn = nil
    notify("Kalibrasi direset", 2.5)
end
track(UIS.InputBegan:Connect(function(input)
    if calibrating and input.UserInputType == Enum.UserInputType.Touch then
        calibrating = false
        local pos = Vector2.new(input.Position.X, input.Position.Y)
        local b = guiButtonAt(pos)
        local path = b and pathOf(b) or ""
        local msg
        if b and path ~= "" then
            CFG.af_btn_path, CFG.af_btn_x, CFG.af_btn_y = path, 0, 0
            boundBtn = b
            msg = "Tombol tembak: " .. b.Name
        else
            CFG.af_btn_path, CFG.af_btn_x, CFG.af_btn_y = "", pos.X, pos.Y
            boundBtn = nil
            msg = "Posisi tersimpan (tombol tidak terdeteksi)"
        end
        print("[RRHub] kalibrasi:", msg, path)
        Main.Visible = true
        notify(msg, 3)
    end
end))
function testTap()
    if not canClick() then notify("Executor tidak support sentuhan virtual", 3) return end
    local p, label = fireScreenPos()
    if not p then notify("Tombol tembak belum ketemu - kalibrasi dulu", 3) return end
    tap(p)
    notify("Tes tap: " .. tostring(label), 2.5)
end

local lastShot, afWarnedBtn, afErr, afNamed = 0, false, false, false
track(RunService.Heartbeat:Connect(function()
    if not ALIVE or not CFG.af_on or not canClick() or not holdingGun() then return end
    local now = os.clock()
    if now - lastShot < 0.1 then return end
    local ok, err = pcall(function()
        local c = cam()
        if not c then return end
        local wall = CFG.af_wall and c.CFrame.Position or nil
        local t = getTarget(CFG.af_fov, "Head", CFG.af_range, wall)
            or getTarget(CFG.af_fov, "Body", CFG.af_range, wall)
        if not t then return end
        local p, label = fireScreenPos()
        if not p then
            if not afWarnedBtn then
                afWarnedBtn = true
                notify("Tombol tembak belum ketemu - kalibrasi dulu di tab Aim", 3.5)
            end
            return
        end
        if not afNamed then
            afNamed = true
            print("[RRHub] auto fire memakai:", label)
        end
        lastShot = now
        tap(p)
    end)
    if not ok and not afErr then afErr = true warn("[RRHub] autofire: " .. tostring(err)) end
end))
end

--------------------------------------------------------------------- Anti-Aim (Upside Down / Lay Flat / Jitter)
STAGE = "Anti-Aim"
local udRestore
do
-- Upside Down : karakter dibalik 180 derajat dan HipHeight diturunkan, jadi kepala berada di bawah permukaan tanah.
-- Lay Flat    : karakter ditidurkan tengkurap (HipHeight 0), kepala menghadap arah jalan.
-- Jitter      : posisi digeser acak (+- Jitter Range) dan arah putar acak tiap frame; geseran dibuang lagi di frame berikutnya
--               supaya posisi aslinya tidak ikut hanyut.
local udHum, udHip, udAuto, udYaw, udOff
function udRestore()
    local hum = udHum
    if hum and hum.Parent then
        pcall(function()
            if udHip then hum.HipHeight = udHip end
            if udAuto ~= nil then hum.AutoRotate = udAuto end
            local hrp = hum.Parent:FindFirstChild("HumanoidRootPart")
            if hrp then
                local p = hrp.Position - (udOff or Vector3.zero)
                hrp.CFrame = CFrame.new(p) * CFrame.Angles(0, udYaw or 0, 0)   -- berdiri tegak lagi
            end
        end)
    end
    udHum, udHip, udAuto, udYaw, udOff = nil, nil, nil, nil, nil
end

track(RunService.Heartbeat:Connect(function()
    if not ALIVE then return end
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not (CFG.ud_on and hum and hrp and hum.Health > 0) or hum.SeatPart then
        if udHum then udRestore() end
        return
    end
    pcall(function()
        if udHum ~= hum then
            udRestore()
            udHum, udHip, udAuto = hum, hum.HipHeight, hum.AutoRotate
            local look = hrp.CFrame.LookVector
            udYaw = math.atan2(-look.X, -look.Z)
        end
        hum.AutoRotate = false
        local md = hum.MoveDirection
        if md.Magnitude > 0.1 then udYaw = math.atan2(-md.X, -md.Z) end
        local base = hrp.Position - (udOff or Vector3.zero)   -- posisi asli tanpa geseran jitter frame lalu
        local mode = CFG.ud_mode
        if mode == "Lay Flat" then
            hum.HipHeight = 0
            hrp.CFrame = CFrame.new(base) * CFrame.Angles(0, udYaw, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
            udOff = nil
        elseif mode == "Jitter" then
            hum.HipHeight = udHip
            local r = CFG.ud_jitter
            local off = Vector3.new((math.random() * 2 - 1) * r, 0, (math.random() * 2 - 1) * r)
            hrp.CFrame = CFrame.new(base + off) * CFrame.Angles(0, math.random() * math.pi * 2, 0)
            udOff = off
        else   -- Upside Down
            hum.HipHeight = math.max(udHip - CFG.ud_depth, 0)
            hrp.CFrame = CFrame.new(base) * CFrame.Angles(0, udYaw, 0) * CFrame.Angles(math.pi, 0, 0)
            udOff = nil
        end
    end)
end))
end

--------------------------------------------------------------------- Mobil: anti flip & anti collide
STAGE = "Mobil: anti flip & anti collide"
local restoreCollide
do
-- Anti flip: kalau mobil miring > ~32 derajat, diputar halus kembali tegak (poros = kursi), roll/pitch diredam.
-- Mulai membetulkan saat miring > ~37 derajat, selesai di < ~18 derajat. Diputar di sekitar pusat massa mobil,
-- sisa putaran guling/jungkir dibuang (yang tersisa cuma putaran setir), dan kalau mobil sudah terbalik total
-- diberi loncatan kecil supaya atapnya tidak menancap ke tanah saat diputar.
do
local FLIP_ON, FLIP_OFF = 0.8, 0.95
local flipSeat, flipBase, flipFixing, flipHop = nil, nil, false, false
track(RunService.Heartbeat:Connect(function(dt)
    local seat = carSeat()
    if not (ALIVE and CFG.car_noflip and seat) then
        flipSeat, flipFixing, flipHop = nil, false, false
        return
    end
    if seat ~= flipSeat then
        flipSeat = seat
        local b = seat.CFrame:VectorToObjectSpace(Vector3.yAxis)   -- "atas" mobil saat kita naik
        if b.Y < 0.7 then b = Vector3.yAxis end                    -- naik saat sudah miring: anggap sumbu Y kursi = atas mobil
        flipBase = b
        flipFixing, flipHop = false, false
    end
    local scf = seat.CFrame
    local up = scf:VectorToWorldSpace(flipBase)
    if up.Y < FLIP_ON then flipFixing = true elseif up.Y > FLIP_OFF then flipFixing, flipHop = false, false end
    if not flipFixing then return end
    pcall(function()
        local root = seat.AssemblyRootPart or seat
        local axis = up:Cross(Vector3.yAxis)
        if axis.Magnitude < 1e-3 then axis = scf.LookVector end   -- terbalik total
        local angle = math.acos(math.clamp(up.Y, -1, 1))
        local step = math.min(angle, math.max(angle * math.min(dt * 10, 1), math.rad(2)))
        local rot = CFrame.fromAxisAngle(axis.Unit, step)
        local pivot = root.AssemblyCenterOfMass
        root.CFrame = CFrame.new(pivot) * rot * CFrame.new(-pivot) * root.CFrame
        if up.Y < 0.1 and not flipHop then
            flipHop = true
            local v = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, 20), v.Z)
        end
        local upNow = seat.CFrame:VectorToWorldSpace(flipBase)   -- sumbu "atas" setelah diputar
        root.AssemblyAngularVelocity = upNow * root.AssemblyAngularVelocity:Dot(upNow)
    end)
end))
end

-- Anti collide: saat nyetir, karakter (pemain / NPC) dan kendaraan lain dibuat tembus di sisi kamu saja (lokal),
-- jadi mobilmu tidak mental / tertahan. Perubahan: kendaraan & humanoid DILACAK lewat DescendantAdded (bukan query
-- ruang yang bisa penuh 500 part di kota padat), radius ikut kecepatan mobil, scan tiap 0.12 dtk, dan hanya part
-- UNANCHORED yang disentuh, jadi map (anchored) tidak mungkin ikut tembus.
do
local COL = {}   -- [part] = true  (CanCollide aslinya true, sedang kita matikan)
local colAll = {}                                   -- [VehicleSeat | Humanoid] = true
local colScan = false
local descCache = setmetatable({}, { __mode = "k" })

local function colTrack(d)
    if d:IsA("VehicleSeat") or d:IsA("Humanoid") then colAll[d] = true end
end
track(Workspace.DescendantAdded:Connect(colTrack))
track(Workspace.DescendantRemoving:Connect(function(d) colAll[d] = nil end))

local function colInitialScan()   -- sekali, dicicil supaya tidak nge-lag
    if colScan then return end
    colScan = true
    task.spawn(function()
        local n = 0
        for _, d in ipairs(Workspace:GetDescendants()) do
            if not ALIVE then return end
            colTrack(d)
            n = n + 1
            if n % 4000 == 0 then task.wait() end
        end
    end)
end

local function descCount(m)
    local n = descCache[m]
    if not n then
        n = #m:GetDescendants()
        descCache[m] = n
    end
    return n
end

-- model mobil dari kursinya: naik ke Model induk selama induknya masih kecil (bukan container berisi banyak mobil)
local function carModelOf(seat)
    local m = seat:FindFirstAncestorOfClass("Model")
    if not m or descCount(m) >= 800 then return nil end
    while m.Parent and m.Parent:IsA("Model") and descCount(m.Parent) < 400 do m = m.Parent end
    return m
end

function restoreCollide(onlyFar, center, far)
    for part in pairs(COL) do
        if not part.Parent then
            COL[part] = nil
        elseif not onlyFar or (part.Position - center).Magnitude > (far or 80) then
            pcall(function() part.CanCollide = true end)
            COL[part] = nil
        end
    end
end

local colLast = 0
track(RunService.Heartbeat:Connect(function()
    if not ALIVE then return end
    local now = os.clock()
    if now - colLast < 0.12 then return end
    colLast = now
    local seat = carSeat()
    if not (CFG.car_nocol and seat) then
        if next(COL) then restoreCollide() end
        return
    end
    colInitialScan()
    pcall(function()
        local root = seat.AssemblyRootPart or seat
        local center = root.Position
        local radius = math.clamp(60 + root.AssemblyLinearVelocity.Magnitude * 0.5, 60, 160)
        local mine = carModelOf(seat)
        local myChar = LP.Character

        local models = {}
        local function consider(m, pos)
            if not m or models[m] or (pos - center).Magnitude > radius then return end
            -- jangan pernah menyentuh mobil / karakter kita sendiri (atau model yang membungkusnya)
            if mine and (m == mine or mine:IsDescendantOf(m) or m:IsDescendantOf(mine)) then return end
            if myChar and (m == myChar or myChar:IsDescendantOf(m) or m:IsDescendantOf(myChar)) then return end
            models[m] = true
        end
        for h in pairs(colAll) do
            if h.Parent then
                if h:IsA("VehicleSeat") then
                    local m = carModelOf(h)
                    if m then consider(m, h.Position) end
                elseif h.Parent ~= myChar then
                    local hr = h.Parent:FindFirstChild("HumanoidRootPart")
                    if hr then consider(h.Parent, hr.Position) end
                    local sp = h.SeatPart   -- kendaraan yang lagi dikemudikan / ditumpangi (termasuk mobil tanpa VehicleSeat)
                    if sp then
                        local m = carModelOf(sp)
                        if m then consider(m, sp.Position) end
                    end
                end
            end
        end

        for m in pairs(models) do
            for _, part in ipairs(m:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide and not part.Anchored and not COL[part] then
                    COL[part] = true
                end
            end
        end
        restoreCollide(true, center, radius + 30)
    end)
end))
-- Humanoid menyalakan CanCollide lagi tiap langkah fisika, jadi dimatikan ulang tiap Stepped
track(RunService.Stepped:Connect(function()
    if not ALIVE or not CFG.car_nocol then return end
    for part in pairs(COL) do
        if part.Parent then part.CanCollide = false end
    end
end))
end
end

--------------------------------------------------------------------- Auto loot (bags / barang) + Auto deal
STAGE = "Auto loot (bags / barang) + Auto deal"
local lootDebug
do
-- Semua ProximityPrompt di Workspace dilacak (DescendantAdded), bukan cuma yang lagi tampil, lalu diklasifikasi dari
-- teks prompt + nama objek: "deal" (jual / dealer), "bag" (bag / duffel / isi RRInv), "item" (barang lain).
-- Rarity minimum dan min worth berlaku untuk bag & barang. Tiap jenis punya toggle sendiri.
-- Opsional "Teleport ke loot": pindah sebentar ke dekat prompt, ambil, lalu balik ke posisi semula (hanya saat jalan kaki).
do
local PROMPTS = {}
local pScan = false
local function pTrack(d)
    if d:IsA("ProximityPrompt") then PROMPTS[d] = true end
end
track(Workspace.DescendantAdded:Connect(pTrack))
track(Workspace.DescendantRemoving:Connect(function(d) PROMPTS[d] = nil end))
local function pInitialScan()   -- sekali, dicicil supaya tidak nge-lag
    if pScan then return end
    pScan = true
    task.spawn(function()
        local n = 0
        for _, d in ipairs(Workspace:GetDescendants()) do
            if not ALIVE then return end
            pTrack(d)
            n = n + 1
            if n % 4000 == 0 then task.wait() end
        end
    end)
end

local RAR_ORDER = {
    { "mythic", 6 }, { "exotic", 6 }, { "legendary", 5 }, { "epic", 4 },
    { "rare", 3 }, { "uncommon", 2 }, { "common", 1 },
}
local RAR_MIN = { All = 0, Unc = 2, Rare = 3, Epic = 4, Leg = 5, Myth = 6 }
local function rankOf(v)
    if type(v) == "number" then return v end
    if type(v) ~= "string" then return nil end
    local s_ = v:lower()
    for _, e in ipairs(RAR_ORDER) do
        if s_:find(e[1], 1, true) then return e[2] end
    end
    return nil
end

local RAR_KEYS = { "Rarity", "Tier", "Rank", "Grade" }
local WORTH_KEYS = { "Worth", "Value", "Price", "Cash", "Money", "Amount", "TotalWorth" }
local ID_KEYS = { "ItemId", "Item", "LootId", "Loot", "Id", "ID" }
local function attrOf(inst, keys)
    local cur, depth = inst, 0
    while cur and cur ~= Workspace and depth < 4 do
        for _, k in ipairs(keys) do
            local v = cur:GetAttribute(k)
            if v ~= nil then return v end
        end
        cur = cur.Parent
        depth = depth + 1
    end
    return nil
end

local function lootInfo(prompt)
    local inst = prompt.Parent
    local model = inst and (inst:FindFirstAncestorOfClass("Model") or inst)
    local rar = rankOf(attrOf(inst, RAR_KEYS))
    local worth = tonumber(attrOf(inst, WORTH_KEYS))
    local id = attrOf(inst, ID_KEYS)
    if model then
        local b = calcBag(model)   -- isi bag (RRInv / RRDirtyCash), sama seperti bag player
        if b and b.total > 0 then worth = b.total end
    end
    if LootMod and id ~= nil then
        if not worth then
            local ok, w = pcall(LootMod.worth, id, 1)
            if ok and tonumber(w) then worth = tonumber(w) end
        end
        if not rar then
            for _, fn in ipairs({ "rarity", "getRarity", "rarityOf" }) do
                local f = LootMod[fn]
                if type(f) == "function" then
                    local ok, r = pcall(f, id)
                    if ok then
                        rar = rankOf(r)
                        if rar then break end
                    end
                end
            end
        end
    end
    return rar, worth, id
end

local HARD_SKIP = { "get in", "get out", "enter", "exit", "drive", "door", "gate", "garage", "shop", "buy", "revive",
    "carry", "arrest", "cuff", "vehicle", "seat", "lock", "ladder", "elevator" }
local DEAL_WORDS = { "deal", "sell", "jual", "fence", "trade", "launder", "cash out", "cashout" }
local BAG_WORDS = { "bag", "duffel", "backpack" }
local CORPSE_WORDS = { "corpse", "mayat", "dead", "remains", "loot body", "search body", "loot player" }
local ITEM_WORDS = { "loot", "pick", "take", "collect", "grab", "item", "search", "steal", "rob", "cash", "money",
    "crate", "chest", "safe", "register", "open" }
local function hasWord(t, list)
    for _, w in ipairs(list) do
        if t:find(w, 1, true) then return true end
    end
    return false
end
-- "deal" | "bag" | "item" | nil
local function classify(p)
    local par = p.Parent
    local mdl = par and par:FindFirstAncestorOfClass("Model")
    local t = ((p.ActionText or "") .. " " .. (p.ObjectText or "") .. " " .. (par and par.Name or "") .. " " ..
        (mdl and mdl.Name or "")):lower()
    if hasWord(t, HARD_SKIP) then return nil end
    if hasWord(t, DEAL_WORDS) then return "deal" end
    -- mayat: model dengan Humanoid mati (karakter pemain / NPC) atau teks prompt yang menyebut corpse / mayat
    local hum = mdl and mdl:FindFirstChildOfClass("Humanoid")
    if (hum and hum.Health <= 0) or hasWord(t, CORPSE_WORDS) then return "corpse" end
    if hasWord(t, BAG_WORDS) then return "bag" end
    if mdl and (mdl:GetAttribute("RRInv") ~= nil or mdl:GetAttribute("RRDirtyCash") ~= nil) then return "bag" end
    if hasWord(t, ITEM_WORDS) then return "item" end
    return nil
end

local function promptPos(p)
    local par = p.Parent
    if par and par:IsA("BasePart") then return par.Position end
    if par and par:IsA("Attachment") then return par.WorldPosition end
    return nil
end

local function firePrompt(p)
    local hd = p.HoldDuration
    p.HoldDuration = 0
    fireproximityprompt(p)
    p.HoldDuration = hd
end

local lootNext, lootLast, tpBusy = {}, 0, false
track(RunService.Heartbeat:Connect(function()
    if not ALIVE or tpBusy or not fireproximityprompt then return end
    if not (CFG.loot_on or CFG.loot_items or CFG.loot_corpse or CFG.loot_deal) then return end
    local now = os.clock()
    if now - lootLast < 0.2 then return end
    lootLast = now
    pInitialScan()
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp or not alive(ch) then return end
    local seated = carSeat() ~= nil
    local minR = RAR_MIN[CFG.loot_minrar] or 0

    local best, bestD, bestKind, bestPos = nil, math.huge, nil, nil
    for p in pairs(PROMPTS) do
        if not p.Parent then
            PROMPTS[p] = nil
        elseif p.Enabled and now >= (lootNext[p] or 0) then
            local pos = promptPos(p)
            if pos then
                local d = (pos - hrp.Position).Magnitude
                if d <= CFG.loot_range and d < bestD then
                    local inReach = d <= p.MaxActivationDistance + 1.5
                    if inReach or (CFG.loot_tp and not seated) then
                        local kind = classify(p)
                        local want = (kind == "bag" and CFG.loot_on) or (kind == "item" and CFG.loot_items)
                            or (kind == "corpse" and CFG.loot_corpse) or (kind == "deal" and CFG.loot_deal)
                        if want then
                            local ok = true
                            if kind == "bag" or kind == "item" then
                                local rar, worth = lootInfo(p)
                                ok = ((minR == 0) or (rar ~= nil and rar >= minR))
                                    and ((CFG.loot_min <= 0) or (worth ~= nil and worth >= CFG.loot_min))
                            end
                            if ok then best, bestD, bestKind, bestPos = p, d, kind, pos end
                        end
                    end
                end
            end
        end
    end
    if not best then return end

    lootNext[best] = now + (bestKind == "deal" and 3 or 1.2)
    local target = best
    if bestD <= target.MaxActivationDistance + 1.5 then
        pcall(firePrompt, target)
    else
        tpBusy = true
        task.spawn(function()
            local home = hrp.CFrame
            pcall(function()
                hrp.CFrame = CFrame.new(bestPos + Vector3.new(0, 3, 0))
                hrp.AssemblyLinearVelocity = Vector3.zero
                task.wait(0.15)
                firePrompt(target)
                task.wait(0.15)
            end)
            pcall(function()
                hrp.CFrame = home
                hrp.AssemblyLinearVelocity = Vector3.zero
            end)
            tpBusy = false
        end)
    end
end))

function lootDebug()
    pInitialScan()
    print("[RRHub] === prompt di sekitar (<= jarak loot) ===")
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    local n = 0
    for p in pairs(PROMPTS) do
        local pos = p.Parent and promptPos(p)
        if pos and hrp and (pos - hrp.Position).Magnitude <= math.max(CFG.loot_range, 30) then
            n = n + 1
            local rar, worth, id = lootInfo(p)
            print(string.format("%s | action=%q object=%q | jenis=%s | rarity=%s worth=%s id=%s",
                p:GetFullName(), p.ActionText, p.ObjectText, tostring(classify(p)), tostring(rar), tostring(worth), tostring(id)))
            local inst = p.Parent
            local model = inst:FindFirstAncestorOfClass("Model") or inst
            for k, v in pairs(model:GetAttributes()) do print("    attr", k, v) end
        end
    end
    notify(n .. " prompt dicetak di console", 2.5)
end
end
end

local installHook, NOCAR, hookWanted   -- diisi di bagian Silent Aim, dipanggil saat toggle dinyalakan
--------------------------------------------------------------------- Halaman: Visual
STAGE = "Halaman: Visual"
local pVisual = addTab("visual", "Visual", 1)
section(pVisual, "ESP Player", 1)
toggle(pVisual, "Aktifkan ESP", "esp_on", 2)
toggle(pVisual, "Box", "esp_box", 3)
toggle(pVisual, "Skeleton", "esp_skel", 4)
toggle(pVisual, "Nama", "esp_name", 5)
toggle(pVisual, "Bar HP", "esp_hp", 6)
toggle(pVisual, "Jarak + uang bag", "esp_money", 7)
toggle(pVisual, "Sorot player terkaya", "esp_rich", 8)
toggle(pVisual, "Tampilkan anggota party", "esp_party", 9)
toggle(pVisual, "Garis (tracer)", "esp_line", 10)
segmented(pVisual, "Posisi garis", "esp_line_pos", { "Atas", "Tengah", "Bawah" }, 11)
slider(pVisual, "Jarak ESP", "esp_dist", 100, 5000, 100, 12, " m")
toggle(pVisual, "Warna + tag Polisi / Kriminal", "esp_role", 13)
toggle(pVisual, "Tampilkan Polisi", "esp_police", 14)
toggle(pVisual, "Tampilkan Kriminal", "esp_crim", 15)
toggle(pVisual, "Jumlah pemain (layar)", "show_count", 16, function() refreshCount() end)
toggle(pVisual, "Vischeck (hijau = kelihatan)", "esp_vis", 17)
toggle(pVisual, "Deteksi anti-aim (tag di nama)", "aa_on", 18)
toggle(pVisual, "Notif anti-aim", "aa_notify", 19)
toggle(pVisual, "Penanda posisi terakhir (musuh jauh)", "esp_last", 20)

--------------------------------------------------------------------- Halaman: Aim
STAGE = "Halaman: Aim"
local pAim = addTab("aim", "Silent Aim", 3)
local pAimbot = addTab("aimbot", "Aimbot", 2)
section(pAimbot, "Aimbot", 1)
toggle(pAimbot, "Aimbot", "aim_on", 2)
toggle(pAimbot, "Lock While Aiming", "aim_lock", 3)
toggle(pAimbot, "Mobile Lock Button", "aim_mobbtn", 4)
slider(pAimbot, "Smoothness", "aim_smooth", 0, 95, 5, 5, "%")
toggle(pAimbot, "Sticky Target", "aim_sticky", 6, function(on)
    if not on then AIMX.sticky = nil end
end)
toggle(pAimbot, "Show FOV", "aim_circle", 7)
slider(pAimbot, "Field of View", "aim_fov", 40, 500, 10, 8, " px")
segmented(pAimbot, "Target Teams", "aim_team", { "All", "Police", "Criminal" }, 9)
segmented(pAimbot, "Hit Part", "aim_part", { "Head", "Body" }, 10)
toggle(pAimbot, "Visible Only", "aim_wall", 11)
toggle(pAimbot, "Exclude Friends", "aim_nofriend", 12)
toggle(pAimbot, "Auto Prediction", "aim_autopred", 13)
slider(pAimbot, "Prediction Strength", "aim_pred", 0, 300, 10, 14, "%")
slider(pAimbot, "Max Range", "aim_range", 50, 700, 10, 15, " m")

section(pAim, "Silent Aim", 9)
toggle(pAim, "Aktifkan Silent Aim", "sa_on", 10, function(on)
    if on then
        local ok, why = installHook()
        if not ok then
            CFG.sa_on = false
            notify("Silent Aim gagal: " .. tostring(why), 3.5)
        end
    end
end)
segmented(pAim, "Target", "sa_part", { "Head", "Body", "Acak" }, 11)
slider(pAim, "FOV", "sa_fov", 40, 600, 10, 12, " px")
slider(pAim, "Hit chance", "sa_hit", 10, 100, 5, 13, "%")
slider(pAim, "Jarak maks", "sa_range", 50, 700, 10, 14, " m")
toggle(pAim, "Cek tembok", "sa_wall", 15)
toggle(pAim, "Tampilkan lingkaran FOV", "sa_circle", 16)

section(pAim, "Resolver (prediksi gerak)", 17)
toggle(pAim, "Aktifkan Resolver", "resolver_on", 18)
slider(pAim, "Kekuatan prediksi", "res_lead", 0, 200, 10, 19, "%")

section(pAim, "Auto Fire", 20)
toggle(pAim, "Aktifkan Auto Fire", "af_on", 21, function(on)
    if on and not canClick() then
        CFG.af_on = false
        notify("Executor tidak support sentuhan virtual", 3)
    end
end)
slider(pAim, "Radius crosshair", "af_fov", 10, 200, 5, 22, " px")
slider(pAim, "Jarak maks", "af_range", 50, 700, 10, 23, " m")
toggle(pAim, "Cek tembok (hanya yang kelihatan)", "af_wall", 24)
button(pAim, "Kalibrasi tombol tembak", 25, startCalibrate)
button(pAim, "Tes tap tombol tembak", 26, testTap)
button(pAim, "Reset kalibrasi", 27, resetCalibrate)

section(pAim, "Target di mobil", 28)
toggle(pAim, "Tembak pemain yang nyetir / di mobil", "hit_car", 29)

section(pAim, "Ketajaman Silent Aim", 30)
slider(pAim, "Spread (0 = tepat tengah)", "sa_spread", 0, 100, 5, 31, "%")
slider(pAim, "Prediksi gerak", "sa_lead", 0, 200, 10, 32, "%")
toggle(pAim, "Kunci titik bidik di dalam hitbox", "sa_safe", 33)

section(pAim, "Magic Bullet", 34)
toggle(pAim, "Magic bullet (pasti kena, tanpa cek tembok)", "sa_magic", 35)
slider(pAim, "Jarak magic", "sa_mrange", 100, 3000, 100, 36, " m")
toggle(pAim, "Hanya target di layar (POV)", "sa_pov", 37)
toggle(pAim, "Origin peluru dekat target (berisiko)", "sa_origin", 38)

section(pAim, "Auto aim kendaraan", 39)
toggle(pAim, "Auto aim musuh yang nyetir / di kendaraan", "veh_auto", 40, function(on)
    if on and CFG.veh_silent then
        local ok, why = installHook()
        if not ok then notify("Hook peluru gagal (" .. tostring(why) .. "), hanya Aimbot yang aktif", 3.5) end
    end
end)
toggle(pAim, "Pakai Aimbot", "veh_aimbot", 41)
toggle(pAim, "Pakai Silent Aim", "veh_silent", 42)
toggle(pAim, "Pakai Magic Bullet", "veh_magic", 43)

section(pAim, "Object mobil", 50)
toggle(pAim, "Hapus object mobil (kena pemain yang nyetir)", "sa_nocar", 51, function(on)
    if not on then NOCAR.restore() end
end)

--------------------------------------------------------------------- Halaman: Bullet Track
STAGE = "Halaman: Bullet Track"
do
local pBT = addTab("bullet", "Bullet Track", 4)
section(pBT, "Bullet Track", 1)
toggle(pBT, "Bullet Track", "bt_on", 2, function(on)
    if on then
        local ok, why = installHook()
        if not ok then
            CFG.bt_on = false
            notify("Bullet Track gagal: " .. tostring(why), 3.5)
        end
    end
end)
segmented(pBT, "Hit Part", "bt_part", { "Head", "Body" }, 3)
slider(pBT, "Track Angle", "bt_angle", 5, 90, 5, 4, " deg")
slider(pBT, "Max Range", "bt_range", 50, 700, 10, 5, " m")
toggle(pBT, "Visible Only", "bt_wall", 6)
slider(pBT, "Prediction Strength", "bt_lead", 0, 200, 10, 7, "%")

section(pBT, "Debug", 10)
toggle(pBT, "Log Shots (console)", "dbg_shots", 11, function(on)
    if on then
        local ok, why = installHook()
        if not ok then
            CFG.dbg_shots = false
            notify("Log gagal: " .. tostring(why), 3.5)
        end
    end
end)
end

--------------------------------------------------------------------- Halaman: Gun Mods + Anti Aim
STAGE = "Halaman: Gun Mods + Anti Aim"
do
local pGun = addTab("weapon", "Gun Mods", 5)
local rateWarned = false
section(pGun, "Gun Mods", 1)
toggle(pGun, "No Spread", "no_spread", 2, function(on)
    local n = applyNoSpread()
    if on and n == 0 then
        CFG.no_spread = false
        notify("No Spread: nilai spread tidak ditemukan di config senjata", 3)
    end
end)

section(pGun, "Lainnya", 10)
slider(pGun, "Fire Rate", "fire_rate", 100, 200, 10, 11, "%", function(v)
    if not applyFireRate() and v > 100 and not rateWarned then
        rateWarned = true
        notify("Config senjata belum terbaca / tidak bisa diubah", 3)
    end
end)
toggle(pGun, "No Recoil", "no_recoil", 12, function(on)
    if on and not gfOrig then
        CFG.no_recoil = false
        notify("No recoil belum siap / tidak bisa dipasang", 3)
    end
end)
button(pGun, "Print Spread Fields (console)", 13, printSpreadFields)

local pAA = addTab("antiaim", "Anti Aim", 6)
section(pAA, "Anti-Aim", 1)
toggle(pAA, "Anti-Aim", "ud_on", 2, function(on)
    if not on then udRestore() end
end)
local aaDepthRow, aaJitterRow
local function aaRefresh()
    aaDepthRow.Visible = (CFG.ud_mode == "Upside Down")
    aaJitterRow.Visible = (CFG.ud_mode == "Jitter")
end
dropdown(pAA, "Anti-Aim Mode", "ud_mode", { "Upside Down", "Lay Flat", "Jitter" }, 3, aaRefresh)
aaDepthRow = slider(pAA, "Depth (buries your head)", "ud_depth", 0, 3, 0.5, 4, " st")
aaJitterRow = slider(pAA, "Jitter Range", "ud_jitter", 0.5, 3, 0.5, 5, " st")
aaRefresh()
end

--------------------------------------------------------------------- Halaman: Vehicle
STAGE = "Halaman: Vehicle"
do
local pVeh = addTab("vehicle", "Vehicle", 9)
section(pVeh, "Vehicle", 1)
toggle(pVeh, "Anti Car Flip", "car_noflip", 2)
toggle(pVeh, "Anti Car Collide", "car_nocol", 3, function(on)
    if not on then restoreCollide() end
end)

section(pVeh, "Speed", 10)
toggle(pVeh, "Speed Car", "car_on", 11, function(on)
    if not on then restoreVehicleSeats() end
end)
slider(pVeh, "Car Speed", "car_speed", 100, 300, 10, 12, "%")
toggle(pVeh, "No Throttle Acceleration", "car_instant", 13)
slider(pVeh, "Instant Speed", "car_inst", 40, 260, 10, 14, " st/s")
toggle(pVeh, "Reverse Speed", "car_rev", 15)
slider(pVeh, "Reverse Speed Value", "car_revspd", 20, 200, 10, 16, " st/s")
end

--------------------------------------------------------------------- Halaman: Info Bag
STAGE = "Halaman: Info Bag"
local refreshInfo
do
local pInfo = addTab("info", "Info Bag", 7)
section(pInfo, "Player terkaya (isi bag)", 1)
local richCard = card(pInfo, 100, 2)
stroke(richCard, 1.5, C.gold, 0.2)
local rTag = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 16),
    Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "TERKAYA SAAT INI", TextColor3 = C.gold, Parent = richCard,
})
local rName = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 24), Size = UDim2.new(1, -24, 0, 22),
    Font = Enum.Font.GothamBlack, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "-", TextColor3 = C.text, Parent = richCard,
})
local rMoney = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 48), Size = UDim2.new(1, -24, 0, 24),
    Font = Enum.Font.GothamBlack, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "$0", TextColor3 = Color3.new(1, 1, 1), Parent = richCard,
})
grad(rMoney, 0)
local rSub = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 76), Size = UDim2.new(1, -24, 0, 16),
    Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "", TextColor3 = C.sub, Parent = richCard,
})

section(pInfo, "Top 5", 3)
local topRows = {}
for i = 1, 5 do
    local row = card(pInfo, 30, 3 + i)
    local nm = new("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.6, -12, 1, 0),
        Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, Text = "", TextColor3 = C.text, Parent = row,
    })
    local mv = new("TextLabel", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0),
        Size = UDim2.new(0.4, -12, 1, 0), Font = Enum.Font.GothamBold, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right, Text = "", TextColor3 = C.cyan, Parent = row,
    })
    topRows[i] = { row = row, nm = nm, mv = mv }
end
local meRow = card(pInfo, 30, 10)
local meL = new("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0),
    Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "", TextColor3 = C.pink, Parent = meRow,
})

local pLoot = addTab("loot", "Auto Loot", 8)
section(pLoot, "Auto Loot", 1)
do
    local function lootToggle(label, key, order)
        toggle(pLoot, label, key, order, function(on)
            if on and not fireproximityprompt then
                CFG[key] = false
                notify("Executor tidak support fireproximityprompt", 3)
            end
        end)
    end
    lootToggle("Auto Loot Bags", "loot_on", 2)
    segmented(pLoot, "Rarities", "loot_minrar", { "All", "Unc", "Rare", "Epic", "Leg", "Myth" }, 3)
    slider(pLoot, "Min Worth", "loot_min", 0, 100000, 500, 4, "")

    section(pLoot, "Lainnya", 10)
    lootToggle("Auto Loot Items", "loot_items", 11)
    lootToggle("Auto Loot Corpse", "loot_corpse", 12)
    lootToggle("Auto Deal", "loot_deal", 13)
    toggle(pLoot, "Teleport to Loot (auto return)", "loot_tp", 14)
    slider(pLoot, "Loot Range", "loot_range", 5, 150, 5, 15, " st")
    button(pLoot, "Print Nearby Prompts (console)", 16, lootDebug)
end

function refreshInfo()
    local list = {}
    for plr, b in pairs(BAG) do
        if plr ~= LP and plr.Parent == Players then list[#list + 1] = { plr = plr, b = b } end
    end
    table.sort(list, function(a, b) return a.b.total > b.b.total end)

    local top = list[1]
    if top and top.b.total > 0 then
        Richest = top.plr
        rName.Text = (top.plr.DisplayName ~= "" and top.plr.DisplayName or top.plr.Name)
        rMoney.Text = fmtFull(top.b.total)
        local d = "?"
        local myR = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local tR = top.plr.Character and top.plr.Character:FindFirstChild("HumanoidRootPart")
        if myR and tR then d = tostring(math.floor((myR.Position - tR.Position).Magnitude)) .. " m" end
        rSub.Text = string.format("Cash kotor %s  |  Item %s  |  Jarak %s", fmt(top.b.dirty), fmt(top.b.items), d)
    else
        Richest = nil
        rName.Text = "-"
        rMoney.Text = "$0"
        rSub.Text = "Belum ada data bag"
    end

    for i = 1, 5 do
        local e, r = list[i], topRows[i]
        if e then
            r.row.Visible = true
            r.nm.Text = "#" .. i .. "  " .. (e.plr.DisplayName ~= "" and e.plr.DisplayName or e.plr.Name)
            r.mv.Text = "$" .. fmt(e.b.total)
        else
            r.row.Visible = false
        end
    end
    local mine = BAG[LP]
    meL.Text = "Bag kamu: " .. (mine and fmtFull(mine.total) or "$0")
end
end

--------------------------------------------------------------------- Halaman: Setelan
STAGE = "Halaman: Setelan"
local pSet = addTab("set", "Setelan", 10)
section(pSet, "Alert musuh mendekat", 1)
toggle(pSet, "Aktifkan alert", "alert_on", 2)
slider(pSet, "Radius alert", "alert_dist", 20, 300, 5, 3, " m")
toggle(pSet, "Suara", "alert_sound", 4)
toggle(pSet, "Kilatan layar", "alert_flash", 5)
section(pSet, "Tampilan", 6)
slider(pSet, "Ukuran UI", "ui_scale", 60, 140, 5, 7, "%", function() applyScale() end)

button(pSet, "Cetak info role (console)", 9, function()
    print("[RRHub] === info role ===")
    print("Team kamu:", LP.Team and LP.Team.Name or "-")
    for k, v in pairs(LP:GetAttributes()) do print("  attr", k, v) end
    for _, plr in ipairs(Players:GetPlayers()) do
        print(plr.Name, "| team:", plr.Team and plr.Team.Name or "-", "| role:", tostring(roleOf(plr)))
    end
    notify("Info role dicetak di console", 2.5)
end)

local unloadRow = card(pSet, 40, 8)
local unloadBtn = new("TextButton", {
    Size = UDim2.new(1, -24, 0, 28), Position = UDim2.fromOffset(12, 6), BackgroundColor3 = C.pink,
    Text = "Matikan script (Unload)", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), Parent = unloadRow,
})
corner(unloadBtn, 8)

--------------------------------------------------------------------- window logic
STAGE = "window logic"
draggable(Header, Main)
draggable(FAB, FAB, function() Main.Visible = not Main.Visible end)
track(CloseBtn.Activated:Connect(function() Main.Visible = false end))
track(UIS.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end))
selectTab("visual")

--------------------------------------------------------------------- Silent Aim (hook remote Combat)
STAGE = "Silent Aim (hook remote Combat)"
local CombatRemote
-- Hook aktif kalau salah satu fitur tembak menyala
function hookWanted()
    return CFG.sa_on or CFG.bt_on or (CFG.veh_auto and (CFG.veh_silent or CFG.veh_magic))
end

-- Hapus object mobil: part mobil yang ada pemain lain (dan mobil kamu) dibuat CanQuery = false di sisi kamu saja.
-- Raycast / peluru tembus bodi mobil, jadi yang kena adalah pemain yang menyetir. Nilai asli dipulihkan saat dimatikan.
NOCAR = { orig = setmetatable({}, { __mode = "k" }), last = 0 }
function NOCAR.wanted()
    return CFG.sa_nocar and (CFG.sa_on or CFG.bt_on or CFG.veh_auto)
end
function NOCAR.restore()
    for part, v in pairs(NOCAR.orig) do
        if part.Parent then pcall(function() part.CanQuery = v end) end
        NOCAR.orig[part] = nil
    end
end
local function nocarVehicleOk(veh)
    -- pengaman: jangan sentuh model besar (mis. folder semua kendaraan) atau yang berisi karakter
    local ok, size = pcall(function() return veh:GetExtentsSize() end)
    if not ok or size.Magnitude > 150 then return false end
    if veh:FindFirstChildWhichIsA("Humanoid", true) then return false end
    return true
end
function NOCAR.step()
    if not (ALIVE and NOCAR.wanted()) then
        if next(NOCAR.orig) then NOCAR.restore() end
        return
    end
    local want = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and not isTeammate(plr) then
            local veh = vehicleOf(seatOf(plr.Character))
            if veh then want[veh] = true end
        end
    end
    local mine = vehicleOf(seatOf(LP.Character))
    if mine then want[mine] = true end
    local keep = {}
    for veh in pairs(want) do
        if nocarVehicleOk(veh) then
            for _, d in ipairs(veh:GetDescendants()) do
                if d:IsA("BasePart") then
                    keep[d] = true
                    if NOCAR.orig[d] == nil then
                        NOCAR.orig[d] = d.CanQuery
                        pcall(function() d.CanQuery = false end)
                    end
                end
            end
        end
    end
    for part, v in pairs(NOCAR.orig) do
        if not keep[part] then
            if part.Parent then pcall(function() part.CanQuery = v end) end
            NOCAR.orig[part] = nil
        end
    end
end
track(RunService.Heartbeat:Connect(function()
    local now = os.clock()
    if now - NOCAR.last < 0.25 then return end
    NOCAR.last = now
    pcall(NOCAR.step)
end))

-- Log tembakan (console) untuk cek isi remote Combat
local function descVal(v, depth)
    local t = typeof(v)
    if t == "Vector3" then
        return string.format("V3(%.1f,%.1f,%.1f)", v.X, v.Y, v.Z)
    elseif t == "Instance" then
        local ok, n = pcall(function() return v:GetFullName() end)
        return "Inst(" .. (ok and tostring(n) or "?") .. ")"
    elseif t == "table" then
        if depth >= 2 then return "{...}" end
        local parts = {}
        for i = 1, math.min(#v, 6) do parts[#parts + 1] = descVal(v[i], depth + 1) end
        return "{" .. table.concat(parts, ", ") .. (#v > 6 and ", ..." or "") .. "}"
    end
    return tostring(v)
end
local function describeArgs(a)
    local out = {}
    for i = 1, (a.n or #a) do out[i] = descVal(a[i], 0) end
    return table.concat(out, " | ")
end

-- Bullet Track: peluru "mengikuti" target. Berbeda dengan Magic Bullet, origin peluru TIDAK diubah dan target harus
-- valid: dalam sudut dari arah tembakmu, dalam jarak, dan (opsional) kelihatan, supaya tembakan tetap masuk akal di server.
local function trackShot(a)
    local c = cam()
    local origin = (typeof(a[2]) == "Vector3") and a[2] or (c and c.CFrame.Position)
    if typeof(origin) ~= "Vector3" then return false end
    local dir
    if typeof(a[3]) == "Vector3" and (a[3] - origin).Magnitude > 1e-3 then
        dir = (a[3] - origin).Unit
    elseif c then
        dir = c.CFrame.LookVector
    end
    if not dir then return false end
    local cosMax = math.cos(math.rad(CFG.bt_angle))
    local best, bestScore
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and not isTeammate(plr) then
            local char = plr.Character
            local drv = char ~= nil and seatOf(char) ~= nil
            if char and alive(char) and not immune(char) and (CFG.hit_car or not drv) then
                for _, part in ipairs(candidatesPub(char, CFG.bt_part)) do
                    local to = part.Position - origin
                    local dist = to.Magnitude
                    if dist > 0.5 and dist <= CFG.bt_range then
                        local cs = dir:Dot(to / dist)
                        if cs >= cosMax and (not CFG.bt_wall or visible(part, origin)) then
                            local score = cs - dist / (CFG.bt_range * 50)
                            if not bestScore or score > bestScore then best, bestScore = part, score end
                            break   -- bagian pertama yang valid (kepala dulu) mewakili pemain ini
                        end
                    end
                end
            end
        end
    end
    if not best then return false end

    local function aimPoint()
        local base = best.Position
        local off = predictedPos(best, CFG.bt_lead / 100) - base
        local lo = best.CFrame:VectorToObjectSpace(off)
        local lim = best.Size * 0.42
        lo = Vector3.new(math.clamp(lo.X, -lim.X, lim.X), math.clamp(lo.Y, -lim.Y, lim.Y), math.clamp(lo.Z, -lim.Z, lim.Z))
        local p = base + best.CFrame:VectorToWorldSpace(lo)
        if CFG.bt_wall and p ~= base and not visible(best, origin, p) then p = base end
        return p
    end

    if typeof(a[3]) == "Vector3" then
        a[3] = aimPoint()
        a[4] = best
        a[5] = nil
    elseif type(a[3]) == "table" then
        local pos, inst, car = {}, {}, {}
        for i = 1, #a[3] do
            pos[i] = aimPoint()
            inst[i] = best
            car[i] = false
        end
        a[3], a[4], a[5] = pos, inst, car
    else
        return false
    end
    return true
end

local function redirectShot(a)
    -- a = table.pack(...) : "shoot", origin, hitPos(s), hitInst(s), carInfo(s)
    -- Bullet Track menggantikan Silent Aim / Magic Bullet biasa (kecuali Auto aim kendaraan menyala)
    if CFG.bt_on and not CFG.veh_auto then return trackShot(a) end
    local origin = a[2]
    local magic = CFG.sa_magic
    local part
    -- Auto aim musuh yang nyetir / di kendaraan: magic bullet dulu, lalu silent aim biasa, khusus pengemudi
    if CFG.veh_auto then
        if CFG.veh_magic then
            part = magicTarget(CFG.sa_part, CFG.sa_mrange, true)
            if part then magic = true end
        end
        if not part and CFG.veh_silent then
            part = getTarget(CFG.sa_fov, CFG.sa_part, CFG.sa_range,
                (CFG.sa_wall and typeof(origin) == "Vector3") and origin or nil, true)
            if part then magic = false end
        end
        if not part and not CFG.sa_on then return false end
    end
    if not part then
        if magic then
            -- Magic bullet: tanpa FOV, tanpa cek tembok, tanpa hit chance. Target = musuh paling dekat arah kamera (360 derajat).
            part = magicTarget(CFG.sa_part, CFG.sa_mrange)
            if not part then return false end
        else
            part = getTarget(CFG.sa_fov, CFG.sa_part, CFG.sa_range, (CFG.sa_wall and typeof(origin) == "Vector3") and origin or nil)
            if not part then return false end
            if math.random(100) > CFG.sa_hit then return false end
        end
    end
    -- opsional: ujung peluru dipindah ke dekat target supaya tidak ada tembok antara origin dan target
    if magic and CFG.sa_origin and typeof(a[2]) == "Vector3" then
        local dir = a[2] - part.Position
        if dir.Magnitude > 1e-3 then a[2] = part.Position + dir.Unit * 4 end
    end

    -- Titik bidik = posisi part + prediksi gerak + spread. Penyebab miss / damage tidak penuh sebelumnya:
    -- prediksi bisa nyasar jauh dari part (musuh lari / di mobil = beberapa stud), jadi server melihat tembakan
    -- lewat di samping hitbox atau kena badan, bukan kepala. Mode "aman" mengunci titik itu di dalam hitbox.
    local wallFrom = (CFG.sa_wall and not magic and typeof(origin) == "Vector3") and origin or nil
    local function aimPoint()
        local s = part.Size
        local base = part.Position
        local k = magic and 0 or math.clamp(CFG.sa_spread / 100, 0, 1) * 0.6   -- 0 = tepat di tengah part
        local off = predictedPos(part, CFG.sa_lead / 100) - base + Vector3.new(
            (math.random() - 0.5) * s.X * k,
            (math.random() - 0.5) * s.Y * k,
            (math.random() - 0.5) * s.Z * k)
        if CFG.sa_safe then
            local lo = part.CFrame:VectorToObjectSpace(off)
            local lim = s * 0.42
            lo = Vector3.new(
                math.clamp(lo.X, -lim.X, lim.X),
                math.clamp(lo.Y, -lim.Y, lim.Y),
                math.clamp(lo.Z, -lim.Z, lim.Z))
            off = part.CFrame:VectorToWorldSpace(lo)
        end
        local p = base + off
        -- titik bidik harus kelihatan dari ujung senjata; kalau tidak, balik ke tengah part (sudah lolos cek tembok)
        if wallFrom and p ~= base and not visible(part, wallFrom, p) then p = base end
        return p
    end

    if typeof(a[3]) == "Vector3" then
        a[3] = aimPoint()
        a[4] = part
        a[5] = nil
    elseif type(a[3]) == "table" then
        local n = #a[3]
        local pos, inst, car = {}, {}, {}
        for i = 1, n do
            pos[i] = aimPoint()
            inst[i] = part
            car[i] = false
        end
        a[3], a[4], a[5] = pos, inst, car
    else
        return false
    end
    return true
end

local hookBusy = false
function installHook()
    if ENV.__RRHUB_HOOKED then return true end
    if hookBusy then return false, "sedang dipasang" end
    hookBusy = true
    local ok, err = pcall(function()
        local w = RS:FindFirstChild("RobRushWeapons") or RS:WaitForChild("RobRushWeapons", 5)
        CombatRemote = w and (w:FindFirstChild("Combat") or w:WaitForChild("Combat", 5))
        if not CombatRemote then error("remote Combat tidak ketemu", 0) end
        if not (hookmetamethod and getnamecallmethod) then error("executor tidak support hookmetamethod", 0) end
        local old
        local ncc = newcclosure or function(f) return f end
        pcall(function()
            track(CombatRemote.OnClientEvent:Connect(function(...)
                if ALIVE and CFG.dbg_shots then
                    print("[RRHub] masuk dari server: " .. describeArgs(table.pack(...)))
                end
            end))
        end)
        old = hookmetamethod(game, "__namecall", ncc(function(self, ...)
            local method = getnamecallmethod()
            if ALIVE and method == "FireServer" and self == CombatRemote and not (checkcaller and checkcaller()) then
                local first = ...
                if first == "shoot" and (hookWanted() or CFG.dbg_shots) then
                    local args = table.pack(...)
                    local before = CFG.dbg_shots and select(2, pcall(describeArgs, args)) or nil
                    local changed = false
                    if hookWanted() then
                        local okR, ch = pcall(redirectShot, args)
                        changed = okR and ch == true
                    end
                    if before then
                        print("[RRHub] shoot asli  : " .. tostring(before))
                        if changed then print("[RRHub] shoot diubah: " .. tostring(select(2, pcall(describeArgs, args)))) end
                    end
                    -- panggilan di atas mengubah state namecall; kembalikan dulu
                    if setnamecallmethod then setnamecallmethod(method) end
                    if changed then
                        return old(self, table.unpack(args, 1, args.n))
                    end
                    return old(self, ...)
                end
            end
            return old(self, ...)
        end))
        if not old then error("hookmetamethod gagal", 0) end
        ENV.__RRHUB_HOOKED = true
    end)
    hookBusy = false
    if ENV.__RRHUB_HOOKED then return true end
    return false, tostring(err)
end
-- config lama yang menyimpan silent aim menyala: pasang hook setelah script siap (tidak menghalangi load)
if hookWanted() or CFG.dbg_shots then
    task.delay(2, function()
        local ok, why = installHook()
        if not ok then
            CFG.sa_on = false
            CFG.bt_on = false
            CFG.dbg_shots = false
            notify("Hook peluru gagal: " .. tostring(why), 3.5)
        end
    end)
end

--------------------------------------------------------------------- Alert musuh mendekat
STAGE = "Alert musuh mendekat"
local DIRS = { "depan", "depan-kanan", "kanan", "belakang-kanan", "belakang", "belakang-kiri", "kiri", "depan-kiri" }
local function dirWord(toPos)
    local c = cam()
    if not c then return "" end
    local look = c.CFrame.LookVector
    local fwd = Vector3.new(look.X, 0, look.Z)
    if fwd.Magnitude < 1e-3 then return "" end
    fwd = fwd.Unit
    local right = fwd:Cross(Vector3.yAxis)
    local d = toPos - c.CFrame.Position
    d = Vector3.new(d.X, 0, d.Z)
    if d.Magnitude < 1e-3 then return "" end
    d = d.Unit
    local ang = math.deg(math.atan2(d:Dot(right), d:Dot(fwd)))
    return DIRS[math.floor(((ang + 22.5) % 360) / 45) + 1]
end

local inside = {}
local function alertStep()
    if not CFG.alert_on then return end
    local myChar = LP.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot or not alive(myChar) then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and not isTeammate(plr) then
            local char = plr.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root and alive(char) then
                local d = (root.Position - myRoot.Position).Magnitude
                if d <= CFG.alert_dist then
                    if not inside[plr] then
                        inside[plr] = true
                        local nm = (plr.DisplayName ~= "" and plr.DisplayName) or plr.Name
                        notify(string.format("MUSUH DEKAT  %s  %dm  %s", nm, math.floor(d), dirWord(root.Position)), 2.6)
                        if CFG.alert_flash then flash() end
                        if CFG.alert_sound then pcall(function() ping:Play() end) end
                    end
                elseif d > CFG.alert_dist + 10 then
                    inside[plr] = nil
                end
            else
                inside[plr] = nil
            end
        end
    end
end

--------------------------------------------------------------------- loop utama
STAGE = "loop utama"
do
local warned = false
local function frame()
    local c = cam()
    if not c then return end

    -- ESP
    for plr, o in pairs(ESP) do
        if not CFG.esp_on or plr.Parent ~= Players then
            o.holder.Visible = false
        else
            updateESP(plr, o, c)
        end
    end
    if CFG.esp_on then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and not ESP[plr] then createESP(plr) end
        end
    end

    -- lingkaran FOV
    local center = UDim2.fromScale(0.5, 0.5)
    aimCircle.Visible = CFG.aim_on and CFG.aim_circle
    AIMX.btn.Visible = CFG.aim_on and CFG.aim_mobbtn
    aimCircle.Size = UDim2.fromOffset(CFG.aim_fov * 2, CFG.aim_fov * 2)
    aimCircle.Position = center
    saCircle.Visible = CFG.sa_on and CFG.sa_circle
    saCircle.Size = UDim2.fromOffset(CFG.sa_fov * 2, CFG.sa_fov * 2)
    saCircle.Position = center
end
track(RunService.RenderStepped:Connect(function()
    local ok, err = pcall(frame)
    if not ok and not warned then warned = true warn("[RRHub] " .. tostring(err)) end
end))

-- Aimbot: dijalankan setelah kamera game
local aimWarned = false
pcall(function() RunService:UnbindFromRenderStep("RRHubAim") end)
local bindOk, bindErr = pcall(RunService.BindToRenderStep, RunService, "RRHubAim", Enum.RenderPriority.Camera.Value + 2, function(dt)
    if not ALIVE or not (CFG.aim_on or (CFG.veh_auto and CFG.veh_aimbot)) or not holdingGun() then
        AIMX.sticky = nil
        return
    end
    local ok, err = pcall(function()
        local c = cam()
        if not c then return end
        -- aimbot penuh (aim_on + lolos syarat lock). Kalau tidak, tetap bisa "Auto aim kendaraan" (khusus pengemudi)
        local full = CFG.aim_on and AIMX.gate()
        if not full and not (CFG.veh_auto and CFG.veh_aimbot) then
            AIMX.sticky = nil
            return
        end
        local origin = CFG.aim_wall and c.CFrame.Position or nil
        local part
        if full then
            if CFG.aim_sticky and AIMX.stickyOk(AIMX.sticky, c) then
                part = AIMX.sticky
            else
                part = getTarget(CFG.aim_fov, CFG.aim_part, CFG.aim_range, origin, false, AIMX.filter)
                AIMX.sticky = part
            end
        else
            AIMX.sticky = nil
            part = getTarget(CFG.aim_fov, CFG.aim_part, CFG.aim_range, origin, true)
        end
        if not part then return end
        local goal = CFrame.lookAt(c.CFrame.Position, AIMX.pos(part))
        local sp = math.clamp(1 - CFG.aim_smooth / 100, 0.02, 1)
        local alpha = 1 - (1 - sp) ^ (math.clamp(dt, 0, 0.1) * 60)
        c.CFrame = c.CFrame:Lerp(goal, alpha)
    end)
    if not ok and not aimWarned then aimWarned = true warn("[RRHub] aim: " .. tostring(err)) end
end)
if not bindOk then warn("[RRHub] aimbot bind gagal: " .. tostring(bindErr)) end

-- Data bag + alert (throttle)
task.spawn(function()
    local t = 0
    while ALIVE do
        local ok, err = pcall(function()
            for _, plr in ipairs(Players:GetPlayers()) do
                BAG[plr] = calcBag(plr)
            end
            for plr in pairs(BAG) do
                if plr.Parent ~= Players then BAG[plr] = nil end
            end
            refreshInfo()
            refreshCount()
        end)
        if not ok then warn("[RRHub] bag: " .. tostring(err)) end
        t = 0
        while ALIVE and t < 1 do
            pcall(alertStep)
            t = t + 0.2
            task.wait(0.2)
        end
    end
end)

track(Players.PlayerRemoving:Connect(function(plr)
    destroyESP(plr)
    BAG[plr] = nil
    VEL[plr] = nil
    ROLE_CACHE[plr] = nil
    VISC[plr] = nil
    AA[plr] = nil
    AAFLAG[plr] = nil
    inside[plr] = nil
    if Richest == plr then Richest = nil end
end))

local vpConn
local function bindViewport()
    if vpConn then vpConn:Disconnect() end
    local c = cam()
    if c then
        vpConn = c:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)
        track(vpConn)
    end
end
bindViewport()
track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() bindViewport() applyScale() end))
end

--------------------------------------------------------------------- unload
STAGE = "unload"
local function unload()
    if not ALIVE then return end
    pcall(saveConfig)
    ALIVE = false
    pcall(function()
        CFG.fire_rate = 100
        applyFireRate()
        CFG.no_spread = false
        applyNoSpread()
        if GF and gfOrig then
            GF.recoilStep, GF.kickShot, GF.pointKick = gfOrig.recoilStep, gfOrig.kickShot, gfOrig.pointKick
        end
    end)
    pcall(restoreVehicleSeats)
    pcall(udRestore)
    pcall(restoreCollide)
    pcall(NOCAR.restore)
    pcall(function() RunService:UnbindFromRenderStep("RRHubAim") end)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for plr in pairs(ESP) do destroyESP(plr) end
    pcall(function() espGui:Destroy() end)
    pcall(function() hubGui:Destroy() end)
    ENV.__RRHUB_UNLOAD = nil
end
ENV.__RRHUB_UNLOAD = unload
track(unloadBtn.Activated:Connect(unload))

Main.Visible = true
notify("ROB RUSH Hub aktif  -  tekan tombol R untuk buka/tutup", 3)

end, function(e) showFatal(debug.traceback(tostring(e), 2)) end)
