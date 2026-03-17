local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService  = game:GetService("TeleportService")
local Lighting       = game:GetService("Lighting")
local VirtualUser    = game:GetService("VirtualUser")
local CoreGui        = game:GetService("CoreGui")
local Stats          = game:GetService("Stats")

local Player = Players.LocalPlayer
local Mouse  = Player:GetMouse()
local Camera = workspace.CurrentCamera

for _, v in pairs(CoreGui:GetChildren()) do
    if v.Name:find("Lumia") or v.Name:find("Rayfield") then v:Destroy() end
end
task.wait(0.1)

-- ── GLOBALS ──────────────────────────────────────────────────
_G.NoclipEnabled   = false
_G.InfiniteJump    = false
_G.NoFallDamage    = false
_G.AntiVoid        = false
_G.WalkspeedValue  = 16
_G.IsSpeedBoost    = false
_G.SpinBot         = false
_G.IsGodMode       = false
_G.AutoJump        = false
_G.ClickTP         = false
_G.GhostMode       = false
_G.NoAnimations    = false
_G.AntiAFK         = false
_G.FullBright      = false
_G.FreezeAll       = false
_G.NameESP         = false
_G.HealthESP       = false
_G.BoxESP          = false
_G.DistanceESP     = false
_G.WeaponESP       = false
_G.HeadESP         = false
_G.BodyESP         = false
_G.LineESP         = false
_G.Chams           = false
_G.RainbowLine     = true
_G.XRayVision      = false
_G.RainbowChar     = false
_G.FreezeCamera    = false
_G.SpectatorMode   = false
_G.SlowFall        = false
_G.HighJump        = false
_G.FakeWindows     = false
_G.FakeLinux       = false
_G.FakeIOS         = false
_G.FakePing        = false
_G.FakeFPS         = false
_G.SnakeMode       = false
_G.FlingTarget     = ""
_G.InfiniteStamina = false
_G.LowGravity      = false

-- ── PLATFORM DETECT (baca raw sebelum spoof) ────────────────
local RealPlatform do
    local ok1,touch   = pcall(function() return UserInputService.TouchEnabled    end)
    local ok2,kbd     = pcall(function() return UserInputService.KeyboardEnabled end)
    local ok3,pad     = pcall(function() return UserInputService.GamepadEnabled  end)
    touch = ok1 and touch or false
    kbd   = ok2 and kbd   or false
    pad   = ok3 and pad   or false
    if touch and not kbd then
        RealPlatform = "Mobile"
    elseif pad and not kbd and not touch then
        RealPlatform = "Console"
    else
        RealPlatform = "PC"
    end
end

-- ── RAYFIELD ─────────────────────────────────────────────────
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name            = "LUMIA  V2",
    LoadingTitle    = "LUMIA MOD MENU",
    LoadingSubtitle = "Professional Edition",
    Theme           = "Black",
    ConfigurationSaving = { Enabled = false },
    KeySystem       = false,
})

local lastNotify = 0
local function Notify(title, msg, dur)
    if tick() - lastNotify < 0.3 then return end
    lastNotify = tick()
    Rayfield:Notify({ Title=tostring(title), Content=tostring(msg), Duration=dur or 2, Image=4483362458 })
end

-- ── LIGHTING ORIGINALS ───────────────────────────────────────
local origBrightness     = Lighting.Brightness
local origClockTime      = Lighting.ClockTime
local origFogEnd         = Lighting.FogEnd
local origGlobalShadows  = Lighting.GlobalShadows
local origAmbient        = Lighting.Ambient
local origOutdoorAmbient = Lighting.OutdoorAmbient

-- ============================================================
--  UNIFIED PLATFORM SPOOF + FAKE PING + FAKE FPS
--  (hookmetamethod / getrawmetatable / hookfunction — 3 lapis)
-- ============================================================
local newcc = (typeof(newcclosure) == "function") and newcclosure or function(f) return f end

-- Safely read Enum.Platform values (beberapa executor/versi beda support)
local function safeEnum(path)
    local ok, v = pcall(function()
        local parts = path:split(".")
        local cur = Enum
        for i=2,#parts do cur = cur[parts[i]] end
        return cur
    end)
    return ok and v or nil
end

local PLT = {
    Windows = safeEnum("Enum.Platform.Windows"),
    Linux   = safeEnum("Enum.Platform.Linux"),
    IOS     = safeEnum("Enum.Platform.IOS"),
    Android = safeEnum("Enum.Platform.Android"),
    None    = safeEnum("Enum.Platform.None"),
}
-- Fallback jika Platform enum tidak tersedia
PLT.Windows  = PLT.Windows  or PLT.None
PLT.Linux    = PLT.Linux    or PLT.None
PLT.IOS      = PLT.IOS      or PLT.None

-- Platform spoof values per mode
local platformValues = {
    windows = { Touch=false, Keyboard=true,  Mouse=true,  Gamepad=false, Platform=PLT.Windows },
    linux   = { Touch=false, Keyboard=true,  Mouse=true,  Gamepad=false, Platform=PLT.Linux   },
    ios     = { Touch=true,  Keyboard=false, Mouse=false, Gamepad=false, Platform=PLT.IOS     },
}

local _currentPlatformSpoof = nil  -- "windows" | "linux" | "ios" | nil
local _indexHookActive      = false
local _origIndexHook        = nil
local _origIndexRaw         = nil
local _namecallHookActive   = false
local _origNamecallHook     = nil
local _origNamecallRaw      = nil

-- ── helpers ──────────────────────────────────────────────────
local function _isUIS(self)  return rawequal(self, UserInputService) end
local function _isPlayer(self) return rawequal(self, Player) end
local function _isStats(self)  return rawequal(self, Stats) end

local PING_METHODS = {GetNetworkPing=true, getnetworkping=true, GetPing=true}
local PLAT_METHODS = {GetPlatform=true, getPlatform=true, getplatform=true}

-- ── __index hook (platform properties + Fake FPS) ────────────
local function hookedIndex(self, key)
    if _currentPlatformSpoof then
        local vals = platformValues[_currentPlatformSpoof]
        if vals and _isUIS(self) then
            if key == "TouchEnabled"    then return vals.Touch    end
            if key == "KeyboardEnabled" then return vals.Keyboard end
            if key == "MouseEnabled"    then return vals.Mouse    end
            if key == "GamepadEnabled"  then return vals.Gamepad  end
            if key == "Platform"        then return vals.Platform end
        end
    end
    if _G.FakeFPS then
        if _isStats(self) and key == "FrameTime" then return 0.0005 end  -- 2000+ FPS
    end
    if _origIndexHook then return _origIndexHook(self, key) end
    if type(_origIndexRaw) == "function" then return _origIndexRaw(self, key) end
    return rawget(self, key)
end

local function ApplyIndexHook()
    if _indexHookActive then return end
    local okA = pcall(function()
        _origIndexHook = hookmetamethod(game, "__index", newcc(hookedIndex))
    end)
    if not okA then
        pcall(function()
            local mt = getrawmetatable(game)
            setreadonly(mt, false)
            _origIndexRaw = rawget(mt, "__index")
            mt.__index = newcc(hookedIndex)
            setreadonly(mt, true)
        end)
    end
    _indexHookActive = true
end

local function RemoveIndexHook()
    pcall(function()
        if _origIndexHook then hookmetamethod(game, "__index", _origIndexHook); _origIndexHook = nil end
    end)
    pcall(function()
        if _origIndexRaw then
            local mt = getrawmetatable(game); setreadonly(mt, false)
            mt.__index = _origIndexRaw; setreadonly(mt, true); _origIndexRaw = nil
        end
    end)
    _indexHookActive = false
end

local function RefreshIndexHook()
    if _indexHookActive then RemoveIndexHook(); task.wait(0.05) end
    if (_currentPlatformSpoof ~= nil) or _G.FakeFPS then ApplyIndexHook() end
end

-- ── __namecall hook (GetPlatform + GetNetworkPing) ────────────
local function hookedNamecall(self, ...)
    local ok, method = pcall(function()
        return (getnamecallmethod and getnamecallmethod()) or ""
    end)
    method = (ok and method) or ""

    -- Spoof GetPlatform() → intercept UserInputService:GetPlatform()
    if _currentPlatformSpoof and PLAT_METHODS[method] and _isUIS(self) then
        local vals = platformValues[_currentPlatformSpoof]
        if vals then return vals.Platform end
    end

    -- Fake Ping → intercept Player:GetNetworkPing()
    if _G.FakePing and PING_METHODS[method] and _isPlayer(self) then
        return 0.001  -- 1ms
    end

    if _origNamecallHook then return _origNamecallHook(self, ...) end
    if type(_origNamecallRaw) == "function" then return _origNamecallRaw(self, ...) end
end

local function ApplyNamecallHook()
    if _namecallHookActive then return end
    local okA = pcall(function()
        _origNamecallHook = hookmetamethod(game, "__namecall", newcc(hookedNamecall))
    end)
    if not okA then
        pcall(function()
            local mt = getrawmetatable(game); setreadonly(mt, false)
            _origNamecallRaw = rawget(mt, "__namecall")
            mt.__namecall = newcc(hookedNamecall); setreadonly(mt, true)
        end)
    end
    _namecallHookActive = true
end

local function RemoveNamecallHook()
    pcall(function()
        if _origNamecallHook then hookmetamethod(game, "__namecall", _origNamecallHook); _origNamecallHook = nil end
    end)
    pcall(function()
        if _origNamecallRaw then
            local mt = getrawmetatable(game); setreadonly(mt, false)
            mt.__namecall = _origNamecallRaw; setreadonly(mt, true); _origNamecallRaw = nil
        end
    end)
    _namecallHookActive = false
end

-- ── hookfunction ping (Method C — paling reliable) ───────────
local _pingFuncHooked = false
local _origGetNetworkPing = nil
local function TryHookPingFunction()
    if _pingFuncHooked then return end
    pcall(function()
        local hooker = hookfunction or replaceclosure
        if not hooker then return end
        local orig = Player.GetNetworkPing
        _origGetNetworkPing = orig
        hooker(orig, newcc(function(self)
            if _G.FakePing then return 0.001 end
            return _origGetNetworkPing(self)
        end))
        _pingFuncHooked = true
    end)
end

-- ── Helper: Matikan semua platform spoof ────────────────────
local function ClearPlatformSpoof()
    _currentPlatformSpoof = nil
    _G.FakeWindows = false
    _G.FakeLinux   = false
    _G.FakeIOS     = false
    RefreshIndexHook()
end

-- ── Enable / Disable per platform ───────────────────────────
local function EnableFakeWindows()
    ClearPlatformSpoof()
    _currentPlatformSpoof = "windows"
    _G.FakeWindows = true
    RefreshIndexHook()
    if not _namecallHookActive then ApplyNamecallHook() end
    Notify("FAKE WINDOWS", "Spoofed: "..RealPlatform.." → PC/Windows ✓", 3)
end
local function DisableFakeWindows()
    _G.FakeWindows = false
    if _currentPlatformSpoof == "windows" then
        _currentPlatformSpoof = nil
        RefreshIndexHook()
        if not _G.FakePing then RemoveNamecallHook() end
    end
    Notify("FAKE WINDOWS", "Spoof dinonaktifkan", 2)
end

local function EnableFakeLinux()
    ClearPlatformSpoof()
    _currentPlatformSpoof = "linux"
    _G.FakeLinux = true
    RefreshIndexHook()
    if not _namecallHookActive then ApplyNamecallHook() end
    Notify("FAKE LINUX", "Spoofed: "..RealPlatform.." → Linux/PC ✓", 3)
end
local function DisableFakeLinux()
    _G.FakeLinux = false
    if _currentPlatformSpoof == "linux" then
        _currentPlatformSpoof = nil
        RefreshIndexHook()
        if not _G.FakePing then RemoveNamecallHook() end
    end
    Notify("FAKE LINUX", "Spoof dinonaktifkan", 2)
end

local function EnableFakeIOS()
    ClearPlatformSpoof()
    _currentPlatformSpoof = "ios"
    _G.FakeIOS = true
    RefreshIndexHook()
    if not _namecallHookActive then ApplyNamecallHook() end
    Notify("FAKE iOS", "Spoofed: "..RealPlatform.." → iOS/iPhone ✓", 3)
end
local function DisableFakeIOS()
    _G.FakeIOS = false
    if _currentPlatformSpoof == "ios" then
        _currentPlatformSpoof = nil
        RefreshIndexHook()
        if not _G.FakePing then RemoveNamecallHook() end
    end
    Notify("FAKE iOS", "Spoof dinonaktifkan", 2)
end

-- ── Fake Ping toggle ────────────────────────────────────────
local function EnableFakePing()
    _G.FakePing = true
    -- Pasang semua 3 lapisan hook sekaligus
    if not _namecallHookActive then ApplyNamecallHook() end
    TryHookPingFunction()  -- hookfunction (paling reliable)
    Notify("FAKE PING", "Ping akan terdeteksi <1ms ✓", 3)
end
local function DisableFakePing()
    _G.FakePing = false
    -- Hanya lepas namecall jika platform spoof juga tidak aktif
    if not _currentPlatformSpoof then RemoveNamecallHook() end
    Notify("FAKE PING", "Fake Ping OFF", 2)
end

-- ── Fake FPS toggle ─────────────────────────────────────────
local function EnableFakeFPS()
    _G.FakeFPS = true
    RefreshIndexHook()
    Notify("FAKE FPS", "FPS akan terdeteksi 2000+ ✓", 3)
end
local function DisableFakeFPS()
    _G.FakeFPS = false
    RefreshIndexHook()
    Notify("FAKE FPS", "Fake FPS OFF", 2)
end

-- Auto aktif Fake Windows jika Mobile
task.defer(function()
    task.wait(1.5)
    if RealPlatform == "Mobile" then
        _G.FakeWindows = true
        EnableFakeWindows()
        Notify("AUTO DETECT", "Mobile terdeteksi → Fake Windows aktif!", 4)
    else
        Notify("PLATFORM", "Terdeteksi: "..RealPlatform, 2)
    end
end)

-- ============================================================
--  ESP — Drawing-based
-- ============================================================
local ESPFolder = Instance.new("Folder")
ESPFolder.Name   = "Lumia_ESP"
ESPFolder.Parent = CoreGui

local DrawESP = {}

local function W2S(pos)
    local sp, vis = Camera:WorldToViewportPoint(pos)
    if not vis or sp.Z <= 0 then return nil, nil end
    return sp.X, sp.Y
end

local function GetBounds(char)
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not root then return nil end
    local tx, ty = W2S(root.Position + Vector3.new(0, 3.2, 0))
    if not tx then return nil end
    local bx, by = W2S(root.Position - Vector3.new(0, 3.1, 0))
    if not bx then return nil end
    local sT = math.min(ty, by)
    local sB = math.max(ty, by)
    local cx = (tx+bx)/2
    local h  = sB-sT
    if h < 6 then return nil end
    local w = h*0.55
    return {x=cx-w/2, y=sT, w=w, h=h, cx=cx, botY=sB}
end

local function ML(col, thk)
    local l=Drawing.new("Line"); l.Color=col or Color3.fromRGB(255,255,255)
    l.Thickness=thk or 1; l.Transparency=0; l.Visible=false; return l
end
local function MT(sz, col)
    local t=Drawing.new("Text"); t.Size=sz or 12; t.Font=Drawing.Fonts.Plex
    t.Color=col or Color3.fromRGB(255,255,255); t.Outline=true
    t.OutlineColor=Color3.fromRGB(0,0,0); t.Center=true; t.Visible=false; return t
end

local function NewESP()
    local o={}
    o.bT=ML(Color3.fromRGB(255,50,50),1.2); o.bR=ML(Color3.fromRGB(255,50,50),1.2)
    o.bB=ML(Color3.fromRGB(255,50,50),1.2); o.bL=ML(Color3.fromRGB(255,50,50),1.2)
    o.cs={}; for i=1,8 do o.cs[i]=ML(Color3.fromRGB(255,255,255),2.5) end
    o.hpBG  =ML(Color3.fromRGB(15,15,15),5)
    o.hpFill=ML(Color3.fromRGB(0,255,0),3)
    o.head=Drawing.new("Circle")
    o.head.Thickness=1.5; o.head.Filled=false
    o.head.Color=Color3.fromRGB(255,80,80); o.head.Visible=false
    o.hpTxt  =MT(9,  Color3.fromRGB(255,255,255))
    o.nameTxt=MT(13, Color3.fromRGB(255,255,255))
    o.distTxt=MT(11, Color3.fromRGB(255,220,50))
    o.weapTxt=MT(10, Color3.fromRGB(210,130,255))
    return o
end

local function HideESP(o)
    o.bT.Visible=false;o.bR.Visible=false;o.bB.Visible=false;o.bL.Visible=false
    for i=1,8 do o.cs[i].Visible=false end
    o.hpBG.Visible=false;o.hpFill.Visible=false;o.head.Visible=false
    o.hpTxt.Visible=false;o.nameTxt.Visible=false;o.distTxt.Visible=false;o.weapTxt.Visible=false
end

local function DestroyESP(uid)
    local o=DrawESP[uid]; if not o then return end
    for _,k in ipairs({"bT","bR","bB","bL","hpBG","hpFill","hpTxt","nameTxt","distTxt","weapTxt"}) do
        pcall(function() o[k]:Remove() end)
    end
    for i=1,8 do pcall(function()o.cs[i]:Remove()end) end
    pcall(function() o.head:Remove() end)
    DrawESP[uid]=nil
end

local function GetESP(p)
    if not DrawESP[p.UserId] then DrawESP[p.UserId]=NewESP() end
    return DrawESP[p.UserId]
end

local function UpdateESP()
    local myChar=Player.Character
    local myRoot=myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChild("Torso"))
    local anyESP=_G.BoxESP or _G.HealthESP or _G.NameESP or _G.DistanceESP or _G.WeaponESP or _G.HeadESP
    local active={}

    for _,v in pairs(ESPFolder:GetChildren()) do v:Destroy() end

    for _,p in pairs(Players:GetPlayers()) do
        if p==Player then continue end
        active[p.UserId]=true
        local char=p.Character
        if not char then local o=DrawESP[p.UserId]; if o then HideESP(o) end; continue end

        local hum =char:FindFirstChild("Humanoid")
        local root=char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
        local head=char:FindFirstChild("Head")

        if _G.BodyESP then
            local hl=Instance.new("Highlight"); hl.Adornee=char; hl.Parent=ESPFolder
            hl.FillColor=Color3.fromRGB(255,50,50); hl.OutlineColor=Color3.fromRGB(255,255,255)
            hl.FillTransparency=0.5; hl.OutlineTransparency=0.7
            hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
        end
        if _G.Chams then
            local hl=Instance.new("Highlight"); hl.Adornee=char; hl.Parent=ESPFolder
            hl.FillColor=Color3.fromRGB(0,200,120); hl.OutlineColor=Color3.fromRGB(255,255,255)
            hl.FillTransparency=0.5; hl.OutlineTransparency=0.6
            hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
        end

        if not hum or hum.Health<=0 or not anyESP then
            local o=DrawESP[p.UserId]; if o then HideESP(o) end; continue
        end

        local b=GetBounds(char)
        if not b then local o=DrawESP[p.UserId]; if o then HideESP(o) end; continue end

        local o=GetESP(p)
        local x,y,w,h,cx,bot=b.x,b.y,b.w,b.h,b.cx,b.botY
        local l,r,t,bm=x,x+w,y,bot

        if _G.BoxESP then
            o.bT.From=Vector2.new(l,t);  o.bT.To=Vector2.new(r,t);  o.bT.Visible=true
            o.bR.From=Vector2.new(r,t);  o.bR.To=Vector2.new(r,bm); o.bR.Visible=true
            o.bB.From=Vector2.new(r,bm); o.bB.To=Vector2.new(l,bm); o.bB.Visible=true
            o.bL.From=Vector2.new(l,bm); o.bL.To=Vector2.new(l,t);  o.bL.Visible=true
            local cL=math.clamp(math.min(w,h)*0.26,5,18)
            local cs=o.cs
            cs[1].From=Vector2.new(l,t);  cs[1].To=Vector2.new(l+cL,t);  cs[1].Visible=true
            cs[2].From=Vector2.new(l,t);  cs[2].To=Vector2.new(l,t+cL);  cs[2].Visible=true
            cs[3].From=Vector2.new(r,t);  cs[3].To=Vector2.new(r-cL,t);  cs[3].Visible=true
            cs[4].From=Vector2.new(r,t);  cs[4].To=Vector2.new(r,t+cL);  cs[4].Visible=true
            cs[5].From=Vector2.new(l,bm); cs[5].To=Vector2.new(l+cL,bm); cs[5].Visible=true
            cs[6].From=Vector2.new(l,bm); cs[6].To=Vector2.new(l,bm-cL); cs[6].Visible=true
            cs[7].From=Vector2.new(r,bm); cs[7].To=Vector2.new(r-cL,bm); cs[7].Visible=true
            cs[8].From=Vector2.new(r,bm); cs[8].To=Vector2.new(r,bm-cL); cs[8].Visible=true
        else
            o.bT.Visible=false;o.bR.Visible=false;o.bB.Visible=false;o.bL.Visible=false
            for i=1,8 do o.cs[i].Visible=false end
        end

        if _G.HeadESP and head then
            local hx,hy=W2S(head.Position)
            if hx then
                local d3=myRoot and (head.Position-myRoot.Position).Magnitude or 50
                o.head.Position=Vector2.new(hx,hy)
                o.head.Radius=math.clamp(300/d3,3,22)
                o.head.Color=Color3.fromRGB(255,80,80)
                o.head.Visible=true
            else o.head.Visible=false end
        else o.head.Visible=false end

        if _G.HealthESP then
            local hp=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
            local bThk=math.clamp(w*0.12,4,8)
            local bX=l-bThk-2
            local col=Color3.fromRGB(math.floor(255*(1-hp)),math.floor(255*hp),30)
            o.hpBG.From=Vector2.new(bX,bm); o.hpBG.To=Vector2.new(bX,t)
            o.hpBG.Thickness=bThk; o.hpBG.Visible=true
            local fTop=bm-(h*hp)
            o.hpFill.From=Vector2.new(bX,bm); o.hpFill.To=Vector2.new(bX,fTop)
            o.hpFill.Thickness=bThk-2; o.hpFill.Color=col; o.hpFill.Visible=true
            o.hpTxt.Text=math.floor(hum.Health).."/"..math.floor(hum.MaxHealth)
            o.hpTxt.Position=Vector2.new(bX,bm+2); o.hpTxt.Visible=true
        else o.hpBG.Visible=false;o.hpFill.Visible=false;o.hpTxt.Visible=false end

        local lY=t-2
        if _G.NameESP then
            lY=lY-14; o.nameTxt.Text=p.Name; o.nameTxt.Position=Vector2.new(cx,lY); o.nameTxt.Visible=true
        else o.nameTxt.Visible=false end
        if _G.DistanceESP and myRoot and root then
            local d=math.floor((root.Position-myRoot.Position).Magnitude)
            lY=lY-13; o.distTxt.Text=d.." m"; o.distTxt.Position=Vector2.new(cx,lY); o.distTxt.Visible=true
        else o.distTxt.Visible=false end
        if _G.WeaponESP then
            local tool=char:FindFirstChildOfClass("Tool")
            if tool then lY=lY-13; o.weapTxt.Text="⚔ "..tool.Name; o.weapTxt.Position=Vector2.new(cx,lY); o.weapTxt.Visible=true
            else o.weapTxt.Visible=false end
        else o.weapTxt.Visible=false end
    end

    for uid in pairs(DrawESP) do if not active[uid] then DestroyESP(uid) end end
end

-- ── LINE ESP ─────────────────────────────────────────────────
local LineDrawings={}
local function ClearLines()
    for _,d in pairs(LineDrawings) do pcall(function()d:Remove()end) end; LineDrawings={}
end

local function UpdateLineESP()
    ClearLines(); if not _G.LineESP then return end
    local char=Player.Character; if not char then return end
    local myRoot=char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso"); if not myRoot then return end
    local vp=Camera.ViewportSize
    local from=Vector2.new(vp.X/2,vp.Y)
    local list=Players:GetPlayers(); local total=math.max(#list-1,1); local idx=0
    for _,p in pairs(list) do
        if p~=Player and p.Character then
            local hum=p.Character:FindFirstChild("Humanoid")
            local root=p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Torso")
            if hum and hum.Health>0 and root then
                local sp,vis=Camera:WorldToViewportPoint(root.Position)
                if vis and sp.Z>0 then
                    local tp=Vector2.new(sp.X,sp.Y)
                    local hue=(idx/total+tick()*0.3)%1
                    local col=_G.RainbowLine and Color3.fromHSV(hue,1,1) or Color3.fromHSV(idx/total,0.8,1)
                    local glow=Drawing.new("Line"); glow.From=from; glow.To=tp
                    glow.Color=Color3.fromHSV(hue,0.4,0.5); glow.Thickness=3.5; glow.Transparency=0.65; glow.Visible=true
                    table.insert(LineDrawings,glow)
                    local line=Drawing.new("Line"); line.From=from; line.To=tp
                    line.Color=col; line.Thickness=1.5; line.Transparency=0; line.Visible=true
                    table.insert(LineDrawings,line)
                    local dot=Drawing.new("Circle"); dot.Position=tp; dot.Radius=3.5
                    dot.Color=col; dot.Thickness=1; dot.Filled=true; dot.Visible=true
                    table.insert(LineDrawings,dot)
                    idx=idx+1
                end
            end
        end
    end
end

RunService.Heartbeat:Connect(function() pcall(UpdateESP); pcall(UpdateLineESP) end)

-- ── INFINITE JUMP ────────────────────────────────────────────
UserInputService.JumpRequest:Connect(function()
    if _G.InfiniteJump and Player.Character then
        local hum=Player.Character:FindFirstChild("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- ── AUTO JUMP ────────────────────────────────────────────────
local autoJmpThread=nil
local function AutoJumpLoop()
    while _G.AutoJump do
        pcall(function()
            local hum=Player.Character and Player.Character:FindFirstChild("Humanoid"); if not hum then return end
            local s=hum:GetState()
            if s==Enum.HumanoidStateType.Landed or s==Enum.HumanoidStateType.Running
            or s==Enum.HumanoidStateType.RunningNoPhysics or s==Enum.HumanoidStateType.Idle then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end); task.wait(0.5)
    end; autoJmpThread=nil
end
RunService.Heartbeat:Connect(function()
    if _G.AutoJump then if not autoJmpThread then autoJmpThread=task.spawn(AutoJumpLoop) end
    else autoJmpThread=nil end
end)

-- ── GOD MODE ─────────────────────────────────────────────────
local godConn=nil
local function FixGodMode()
    if _G.IsGodMode then
        if not godConn then
            godConn=RunService.Heartbeat:Connect(function()
                if not _G.IsGodMode then godConn:Disconnect();godConn=nil;return end
                local char=Player.Character; if not char then return end
                local hum=char:FindFirstChild("Humanoid"); if not hum then return end
                hum.Health=hum.MaxHealth; hum.MaxHealth=math.huge; hum.BreakJointsOnDeath=false
                pcall(function()hum:SetStateEnabled(Enum.HumanoidStateType.Dead,false)end)
                pcall(function()hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)end)
            end)
        end
    else
        if godConn then godConn:Disconnect();godConn=nil end
        local hum=Player.Character and Player.Character:FindFirstChild("Humanoid")
        if hum then
            pcall(function()hum:SetStateEnabled(Enum.HumanoidStateType.Dead,true)end)
            pcall(function()hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown,true)end)
            hum.BreakJointsOnDeath=true
        end
    end
end

-- ── NOCLIP ───────────────────────────────────────────────────
local noclipConn=nil
local function FixNoclip()
    if _G.NoclipEnabled then
        if not noclipConn then
            noclipConn=RunService.Stepped:Connect(function()
                if not _G.NoclipEnabled then noclipConn:Disconnect();noclipConn=nil;return end
                local char=Player.Character; if not char then return end
                for _,v in pairs(char:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide=false end end
            end)
        end
    else
        if noclipConn then noclipConn:Disconnect();noclipConn=nil end
        local char=Player.Character
        if char then for _,v in pairs(char:GetDescendants()) do if v:IsA("BasePart") then pcall(function()v.CanCollide=true end) end end end
    end
end


-- ── NO FALL DAMAGE ───────────────────────────────────────────
local function FixNoFallDamage(hum)
    if _G.NoFallDamage then
        pcall(function()hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)end)
        local root=hum.Parent and (hum.Parent:FindFirstChild("HumanoidRootPart") or hum.Parent:FindFirstChild("Torso"))
        if root and root.Velocity.Y<-50 then root.Velocity=Vector3.new(root.Velocity.X,0,root.Velocity.Z) end
    else
        pcall(function()hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown,true)end)
    end
end

-- ── ANTI VOID ────────────────────────────────────────────────
local avConn=nil
local function FixAntiVoid()
    if _G.AntiVoid then
        if not avConn then
            avConn=RunService.Heartbeat:Connect(function()
                if not _G.AntiVoid then avConn:Disconnect();avConn=nil;return end
                local char=Player.Character; if not char then return end
                local root=char:FindFirstChild("HumanoidRootPart")
                if root and root.Position.Y<-100 then root.CFrame=CFrame.new(0,100,0);root.Velocity=Vector3.new(0,0,0);Notify("ANTI VOID","Saved!",1) end
            end)
        end
    else if avConn then avConn:Disconnect();avConn=nil end end
end

-- ── SPEED ────────────────────────────────────────────────────
local function UpdateSpeed()
    local char=Player.Character; if not char then return end
    local hum=char:FindFirstChild("Humanoid"); if not hum then return end
    if _G.IsSpeedBoost then hum.WalkSpeed=_G.WalkspeedValue else hum.WalkSpeed=16 end
end

-- ── LOW GRAVITY ──────────────────────────────────────────────
local function FixLowGravity()
    workspace.Gravity = _G.LowGravity and 30 or 196.2
end

-- ── FREEZE ALL ───────────────────────────────────────────────
local freezeConns={}; local frozenData={}; local freezeActive=false
local function FixFreezeAll()
    if _G.FreezeAll then
        if not freezeActive then
            freezeActive=true
            for _,p in pairs(Players:GetPlayers()) do
                if p~=Player and p.Character then
                    local hum=p.Character:FindFirstChild("Humanoid")
                    local root=p.Character:FindFirstChild("HumanoidRootPart")
                    if hum and root then
                        frozenData[p]={ws=hum.WalkSpeed,jp=hum.JumpPower,anch=root.Anchored}
                        hum.WalkSpeed=0;hum.JumpPower=0;root.Anchored=true
                        freezeConns[p]=RunService.Heartbeat:Connect(function()
                            if not _G.FreezeAll then return end
                            if p.Character then
                                local h=p.Character:FindFirstChild("Humanoid")
                                local r=p.Character:FindFirstChild("HumanoidRootPart")
                                if h and r then h.WalkSpeed=0;h.JumpPower=0;r.Anchored=true end
                            end
                        end)
                    end
                end
            end
        end
    else
        if freezeActive then
            freezeActive=false
            for p,conn in pairs(freezeConns) do
                conn:Disconnect()
                if p.Character then
                    local hum=p.Character:FindFirstChild("Humanoid")
                    local root=p.Character:FindFirstChild("HumanoidRootPart")
                    if hum and root and frozenData[p] then
                        hum.WalkSpeed=frozenData[p].ws or 16
                        hum.JumpPower=frozenData[p].jp or 50
                        root.Anchored=frozenData[p].anch or false
                    end
                end
            end
            freezeConns={};frozenData={}
        end
    end
end

-- ── FULL BRIGHT ──────────────────────────────────────────────
local function FixFullBright()
    if _G.FullBright then
        Lighting.Brightness=3;Lighting.ClockTime=12;Lighting.FogEnd=9e9
        Lighting.GlobalShadows=false
        Lighting.Ambient=Color3.fromRGB(200,200,200);Lighting.OutdoorAmbient=Color3.fromRGB(200,200,200)
    else
        Lighting.Brightness=origBrightness;Lighting.ClockTime=origClockTime;Lighting.FogEnd=origFogEnd
        Lighting.GlobalShadows=origGlobalShadows;Lighting.Ambient=origAmbient;Lighting.OutdoorAmbient=origOutdoorAmbient
    end
end

-- ── X-RAY ────────────────────────────────────────────────────
local xrayOrig={}; local xrayConn=nil
local function EnableXRay()
    if xrayConn then return end; xrayOrig={}
    for _,v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and not v:IsA("Terrain") and v.Parent~=Player.Character then
            xrayOrig[v]=v.LocalTransparencyModifier; v.LocalTransparencyModifier=0.75
        end
    end
    xrayConn=RunService.Heartbeat:Connect(function()
        if not _G.XRayVision then return end
        for _,v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("Terrain") and v.Parent~=Player.Character then
                if xrayOrig[v]==nil then xrayOrig[v]=0 end
                v.LocalTransparencyModifier=0.75
            end
        end
    end)
end
local function DisableXRay()
    if xrayConn then xrayConn:Disconnect();xrayConn=nil end
    for part,orig in pairs(xrayOrig) do if part and part.Parent then part.LocalTransparencyModifier=orig end end
    for _,v in pairs(workspace:GetDescendants()) do if v:IsA("BasePart") and not xrayOrig[v] then v.LocalTransparencyModifier=0 end end
    xrayOrig={}
end

-- ── RAINBOW CHARACTER ────────────────────────────────────────
local rainbowConn=nil
local function FixRainbowChar()
    if _G.RainbowChar then
        if not rainbowConn then
            rainbowConn=RunService.Heartbeat:Connect(function()
                if not _G.RainbowChar then rainbowConn:Disconnect();rainbowConn=nil;return end
                if Player.Character then for _,v in pairs(Player.Character:GetDescendants()) do if v:IsA("BasePart") then v.BrickColor=BrickColor.Random() end end end
            end)
        end
    else if rainbowConn then rainbowConn:Disconnect();rainbowConn=nil end end
end

-- ── CLICK TELEPORT ───────────────────────────────────────────
local clickTPConn=nil
local function FixClickTP()
    if _G.ClickTP then
        if not clickTPConn then
            clickTPConn=Mouse.Button1Down:Connect(function()
                if not _G.ClickTP or not Mouse.Target then return end
                local char=Player.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    char.HumanoidRootPart.CFrame=CFrame.new(Mouse.Hit.X,Mouse.Hit.Y+3,Mouse.Hit.Z)
                    Notify("CLICK TP","Teleported",0.5)
                end
            end)
        end
    else if clickTPConn then clickTPConn:Disconnect();clickTPConn=nil end end
end

-- ── NO ANIMATIONS ────────────────────────────────────────────
local function FixNoAnimations()
    local char=Player.Character; if not char then return end
    local hum=char:FindFirstChild("Humanoid"); if not hum then return end
    for _,s in ipairs({Enum.HumanoidStateType.Running,Enum.HumanoidStateType.RunningNoPhysics,
        Enum.HumanoidStateType.Climbing,Enum.HumanoidStateType.Jumping,
        Enum.HumanoidStateType.Freefall,Enum.HumanoidStateType.Landed}) do
        pcall(function()hum:SetStateEnabled(s,not _G.NoAnimations)end)
    end
    if _G.NoAnimations then local a=hum:FindFirstChild("Animator"); if a then for _,t in pairs(a:GetPlayingAnimationTracks()) do t:Stop() end end end
end

-- ── FREEZE CAMERA ────────────────────────────────────────────
local frzCamConn=nil; local frzCamCF=nil
local function FixFreezeCamera()
    if _G.FreezeCamera then
        if not frzCamConn then
            frzCamCF=Camera.CFrame
            frzCamConn=RunService.RenderStepped:Connect(function()
                if not _G.FreezeCamera then
                    frzCamConn:Disconnect();frzCamConn=nil
                    Camera.CameraType=Enum.CameraType.Custom
                    local hum=Player.Character and Player.Character:FindFirstChild("Humanoid")
                    if hum then Camera.CameraSubject=hum end; return
                end
                Camera.CameraType=Enum.CameraType.Scriptable
                if frzCamCF then Camera.CFrame=frzCamCF end
            end)
        end
    else
        if frzCamConn then frzCamConn:Disconnect();frzCamConn=nil end
        Camera.CameraType=Enum.CameraType.Custom
        local hum=Player.Character and Player.Character:FindFirstChild("Humanoid")
        if hum then Camera.CameraSubject=hum end
    end
end

-- ── SPECTATOR MODE ───────────────────────────────────────────
local specConn=nil; local specTarget=nil
local function FixSpectatorMode()
    if _G.SpectatorMode then
        if not specTarget then
            for _,p in pairs(Players:GetPlayers()) do
                if p~=Player and p.Character then
                    local h=p.Character:FindFirstChild("Humanoid")
                    local r=p.Character:FindFirstChild("HumanoidRootPart")
                    if h and h.Health>0 and r then specTarget=p; break end
                end
            end
        end
        if specTarget and specTarget.Character then
            Camera.CameraType=Enum.CameraType.Scriptable; Camera.CameraSubject=nil
            if not specConn then
                specConn=RunService.RenderStepped:Connect(function()
                    if not _G.SpectatorMode then
                        specConn:Disconnect();specConn=nil;specTarget=nil
                        Camera.CameraType=Enum.CameraType.Custom
                        local hum=Player.Character and Player.Character:FindFirstChild("Humanoid")
                        if hum then Camera.CameraSubject=hum end; return
                    end
                    if not specTarget or not specTarget.Character then return end
                    local r=specTarget.Character:FindFirstChild("HumanoidRootPart"); if not r then return end
                    Camera.CFrame=CFrame.lookAt(r.Position+Vector3.new(0,3,-10),r.Position+Vector3.new(0,2,0))
                end)
            end
        end
    else
        if specConn then specConn:Disconnect();specConn=nil end
        specTarget=nil; Camera.CameraType=Enum.CameraType.Custom
        local hum=Player.Character and Player.Character:FindFirstChild("Humanoid")
        if hum then Camera.CameraSubject=hum end
    end
end

-- ── SPIN BOT ─────────────────────────────────────────────────
local function FixSpinBot(root)
    if _G.SpinBot then root.CFrame=root.CFrame*CFrame.Angles(0,math.rad(30),0) end
end

-- ── GHOST MODE ───────────────────────────────────────────────
local GM={Enabled=false,Conns={},OrigT={},OrigC={}}
local function DisableGhost()
    for _,c in pairs(GM.Conns) do pcall(function()c:Disconnect()end) end; GM.Conns={}
    local char=Player.Character
    if char then
        for part,t in pairs(GM.OrigT) do if part and part.Parent then part.LocalTransparencyModifier=0;pcall(function()part.Transparency=t end) end end
        for part,cc in pairs(GM.OrigC) do if part and part.Parent then part.CanCollide=cc end end
        local hum=char:FindFirstChild("Humanoid")
        if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.Viewer;hum.HealthDisplayDistance=100;hum.NameDisplayDistance=100 end
    end
    GM.OrigT={};GM.OrigC={};GM.Enabled=false
end
local function EnableGhost()
    if GM.Enabled then return end
    local char=Player.Character; if not char then Notify("GHOST","No character!",2);return end
    GM.OrigT={};GM.OrigC={}
    for _,part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            GM.OrigT[part]=part.Transparency; GM.OrigC[part]=part.CanCollide
            part.LocalTransparencyModifier=0.7; pcall(function()part.Transparency=1 end); part.CanCollide=false
        elseif part:IsA("ParticleEmitter") or part:IsA("Trail") then part.Enabled=false end
    end
    local hum=char:FindFirstChild("Humanoid")
    if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;hum.HealthDisplayDistance=0;hum.NameDisplayDistance=0 end
    GM.Enabled=true
    table.insert(GM.Conns, RunService.Heartbeat:Connect(function()
        if not GM.Enabled or not _G.GhostMode then return end
        local ch=Player.Character; if not ch then return end
        for _,part in pairs(ch:GetDescendants()) do
            if part:IsA("BasePart") then part.LocalTransparencyModifier=0.7; if part.Transparency<1 then pcall(function()part.Transparency=1 end) end end
        end
    end))
    Notify("GHOST","Ghost Mode ON — invisible",2)
end
RunService.Heartbeat:Connect(function()
    if _G.GhostMode then if not GM.Enabled then EnableGhost() end
    else if GM.Enabled then DisableGhost() end end
end)

-- ── SLOW FALL ────────────────────────────────────────────────
local sfConn=nil
local function FixSlowFall()
    if _G.SlowFall then
        if not sfConn then
            sfConn=RunService.Heartbeat:Connect(function()
                if not _G.SlowFall then sfConn:Disconnect();sfConn=nil;return end
                local char=Player.Character; if not char then return end
                local root=char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
                local hum=char:FindFirstChild("Humanoid")
                if root and hum then
                    local s=hum:GetState()
                    if (s==Enum.HumanoidStateType.Freefall or s==Enum.HumanoidStateType.FallingDown) and root.Velocity.Y<-3 then
                        root.Velocity=Vector3.new(root.Velocity.X,root.Velocity.Y*0.25,root.Velocity.Z)
                    end
                end
            end)
        end
    else if sfConn then sfConn:Disconnect();sfConn=nil end end
end

-- ── HIGH JUMP ────────────────────────────────────────────────
local HJ={Enabled=false,Conn=nil,Last=0}
local function FixHighJump()
    if _G.HighJump then
        if not HJ.Enabled then
            HJ.Enabled=true; if HJ.Conn then HJ.Conn:Disconnect() end
            HJ.Conn=UserInputService.JumpRequest:Connect(function()
                if not _G.HighJump then return end
                if tick()-HJ.Last<0.2 then return end; HJ.Last=tick()
                local char=Player.Character; if not char then return end
                local root=char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
                local hum=char:FindFirstChild("Humanoid")
                if root and hum and hum.Health>0 then root.Velocity=Vector3.new(root.Velocity.X,100,root.Velocity.Z);hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            end)
        end
    else HJ.Enabled=false; if HJ.Conn then HJ.Conn:Disconnect();HJ.Conn=nil end end
end
RunService.Heartbeat:Connect(function() if _G.HighJump~=HJ.Enabled then FixHighJump() end end)

-- ── SNAKE MODE ───────────────────────────────────────────────
local Snake={Parts={},Hist={},Conn=nil,Len=20}
local function KillSnake()
    for _,p in pairs(Snake.Parts) do pcall(function()p:Destroy()end) end
    Snake.Parts={}; Snake.Hist={}
    if Snake.Conn then Snake.Conn:Disconnect();Snake.Conn=nil end
end
local function StartSnake()
    KillSnake()
    for i=1,Snake.Len do
        local p=Instance.new("Part")
        p.Size=Vector3.new(1.5,1.5,1.5); p.Shape=Enum.PartType.Ball
        p.Material=Enum.Material.Neon; p.CanCollide=false; p.Anchored=true; p.CastShadow=false
        p.BrickColor=BrickColor.new(Color3.fromHSV(i/Snake.Len,1,1)); p.Parent=workspace
        table.insert(Snake.Parts,p)
    end
    Snake.Conn=RunService.Heartbeat:Connect(function()
        if not _G.SnakeMode then KillSnake();return end
        local char=Player.Character; if not char then return end
        local root=char:FindFirstChild("HumanoidRootPart"); if not root then return end
        table.insert(Snake.Hist,1,root.Position)
        if #Snake.Hist>Snake.Len*5 then table.remove(Snake.Hist,#Snake.Hist) end
        local step=math.max(1,math.floor(#Snake.Hist/Snake.Len))
        for i,part in ipairs(Snake.Parts) do
            local idx=math.min(i*step,#Snake.Hist)
            if Snake.Hist[idx] then
                part.Position=Snake.Hist[idx]
                part.BrickColor=BrickColor.new(Color3.fromHSV(((tick()*0.3)+(i/Snake.Len))%1,1,1))
            end
        end
    end)
end
RunService.Heartbeat:Connect(function()
    if _G.SnakeMode then if not Snake.Conn then StartSnake() end
    else if Snake.Conn then KillSnake() end end
end)

-- ── FLING PLAYER ─────────────────────────────────────────────
local function FlingTarget(name)
    local target=nil
    for _,p in pairs(Players:GetPlayers()) do
        if p~=Player and p.Name:lower():find(name:lower()) then target=p;break end
    end
    if not target or not target.Character then Notify("FLING","Player '"..name.."' tidak ditemukan",2);return end
    local root=target.Character:FindFirstChild("HumanoidRootPart"); if not root then return end
    pcall(function()
        local bv=Instance.new("BodyVelocity")
        bv.MaxForce=Vector3.new(math.huge,math.huge,math.huge)
        bv.Velocity=Vector3.new(math.random(-300,300),600,math.random(-300,300))
        bv.Parent=root; task.delay(0.15,function()pcall(function()bv:Destroy()end)end)
    end)
    pcall(function()root.Velocity=Vector3.new(math.random(-200,200),800,math.random(-200,200))end)
    Notify("FLING","Melempar "..target.Name.." 🚀",2)
end
local function FlingAll()
    local count=0
    for _,p in pairs(Players:GetPlayers()) do
        if p~=Player and p.Character then
            local root=p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                pcall(function()
                    local bv=Instance.new("BodyVelocity")
                    bv.MaxForce=Vector3.new(math.huge,math.huge,math.huge)
                    bv.Velocity=Vector3.new(math.random(-300,300),600,math.random(-300,300))
                    bv.Parent=root; task.delay(0.15,function()pcall(function()bv:Destroy()end)end)
                end)
                pcall(function()root.Velocity=Vector3.new(math.random(-200,200),800,math.random(-200,200))end)
                count=count+1
            end
        end
    end
    Notify("FLING ALL","Melempar "..count.." player 🚀",2)
end

-- ── INFINITE STAMINA ─────────────────────────────────────────
local staminaConn=nil
local function FixInfStamina()
    if _G.InfiniteStamina then
        if not staminaConn then
            staminaConn=RunService.Heartbeat:Connect(function()
                if not _G.InfiniteStamina then staminaConn:Disconnect();staminaConn=nil;return end
                local char=Player.Character; if not char then return end
                local hum=char:FindFirstChild("Humanoid"); if not hum then return end
                pcall(function()hum:SetStateEnabled(Enum.HumanoidStateType.RunningNoPhysics,true)end)
                for _,v in pairs(char:GetDescendants()) do
                    if (v:IsA("NumberValue") or v:IsA("IntValue")) and
                       (v.Name:lower():find("stamina") or v.Name:lower():find("sprint") or v.Name:lower():find("energy")) then
                        pcall(function()v.Value=v.Value+(0.5)end)
                    end
                end
            end)
        end
    else if staminaConn then staminaConn:Disconnect();staminaConn=nil end end
end

-- ── ANTI AFK ─────────────────────────────────────────────────
Player.Idled:Connect(function()
    if _G.AntiAFK then
        VirtualUser:Button2Down(Vector2.new(0,0),Camera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.new(0,0),Camera.CFrame)
    end
end)

-- ── CHARACTER ADDED ──────────────────────────────────────────
Player.CharacterAdded:Connect(function()
    task.wait(0.5)
    FixGodMode();FixNoclip();FixNoAnimations();FixHighJump()
    if _G.GhostMode then GM.Enabled=false;EnableGhost() end
    Notify("READY","Character loaded",1)
end)

-- ── MAIN LOOP ────────────────────────────────────────────────
RunService.Heartbeat:Connect(function()
    pcall(function()
        local char=Player.Character; if not char then return end
        local hum=char:FindFirstChild("Humanoid")
        local root=char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then return end
        FixGodMode(); UpdateSpeed(); FixNoclip()
        FixNoFallDamage(hum); FixAntiVoid(); FixFreezeAll()
        FixRainbowChar(); FixClickTP(); FixNoAnimations()
        FixFreezeCamera(); FixSpectatorMode(); FixSlowFall()
        FixSpinBot(root); FixLowGravity(); FixInfStamina()
    end)
end)

-- ============================================================
--  UI TABS
-- ============================================================

-- ── ESP TAB ──────────────────────────────────────────────────
local ESPTab=Window:CreateTab("  ESP",4483362458)
ESPTab:CreateSection("Player ESP")
ESPTab:CreateToggle({Name="Name ESP",            CurrentValue=false,Flag="t_N",  Callback=function(v)_G.NameESP    =v end})
ESPTab:CreateToggle({Name="Health ESP",          CurrentValue=false,Flag="t_H",  Callback=function(v)_G.HealthESP  =v end})
ESPTab:CreateToggle({Name="Box ESP",             CurrentValue=false,Flag="t_B",  Callback=function(v)_G.BoxESP     =v end})
ESPTab:CreateToggle({Name="Head ESP  [circle]",  CurrentValue=false,Flag="t_HE", Callback=function(v)_G.HeadESP    =v end})
ESPTab:CreateToggle({Name="Distance ESP",        CurrentValue=false,Flag="t_D",  Callback=function(v)_G.DistanceESP=v end})
ESPTab:CreateToggle({Name="Weapon ESP",          CurrentValue=false,Flag="t_W",  Callback=function(v)_G.WeaponESP  =v end})
ESPTab:CreateToggle({Name="Body Highlight",      CurrentValue=false,Flag="t_BD", Callback=function(v)_G.BodyESP    =v end})
ESPTab:CreateToggle({Name="Chams (See Through)", CurrentValue=false,Flag="t_C",  Callback=function(v)_G.Chams      =v end})
ESPTab:CreateSection("Line ESP")
ESPTab:CreateToggle({Name="Line ESP (Tracers)",  CurrentValue=false,Flag="t_LE", Callback=function(v)_G.LineESP=v;if not v then ClearLines()end end})
ESPTab:CreateToggle({Name="Rainbow Line Colors", CurrentValue=true, Flag="t_RL", Callback=function(v)_G.RainbowLine=v end})
ESPTab:CreateSection("World")
ESPTab:CreateToggle({Name="X-Ray Vision",CurrentValue=false,Flag="t_XR",Callback=function(v)_G.XRayVision=v;if v then EnableXRay()else DisableXRay()end end})

-- ── MOVEMENT TAB ─────────────────────────────────────────────
local MovTab=Window:CreateTab("  Movement",4483362458)
MovTab:CreateSection("Locomotion")
MovTab:CreateToggle({Name="Noclip",          CurrentValue=false,Flag="t_NC", Callback=function(v)_G.NoclipEnabled=v end})
MovTab:CreateToggle({Name="Infinite Jump",   CurrentValue=false,Flag="t_IJ", Callback=function(v)_G.InfiniteJump =v end})
MovTab:CreateToggle({Name="High Jump",       CurrentValue=false,Flag="t_HJ", Callback=function(v)_G.HighJump     =v end})
MovTab:CreateToggle({Name="Slow Fall",       CurrentValue=false,Flag="t_SF", Callback=function(v)_G.SlowFall     =v end})
MovTab:CreateToggle({Name="No Fall Damage",  CurrentValue=false,Flag="t_NFD",Callback=function(v)_G.NoFallDamage =v end})
MovTab:CreateToggle({Name="Anti Void",       CurrentValue=false,Flag="t_AV", Callback=function(v)_G.AntiVoid     =v end})
MovTab:CreateToggle({Name="Low Gravity",     CurrentValue=false,Flag="t_LG", Callback=function(v)_G.LowGravity   =v;FixLowGravity() end})
MovTab:CreateToggle({Name="Auto Jump",       CurrentValue=false,Flag="t_AJ", Callback=function(v)_G.AutoJump     =v end})
MovTab:CreateSection("Speed")
MovTab:CreateSlider({Name="Walk Speed",Range={16,500},Increment=1,Suffix=" ws",CurrentValue=16,Flag="t_WS",
    Callback=function(v)_G.WalkspeedValue=v;_G.IsSpeedBoost=(v>16) end})
MovTab:CreateSection("Teleport")
MovTab:CreateToggle({Name="Click Teleport",CurrentValue=false,Flag="t_CT",Callback=function(v)_G.ClickTP=v end})
MovTab:CreateButton({Name="Teleport to Nearest Player",Callback=function()
    local char=Player.Character; if not char then Notify("TP","No char",1);return end
    local myR=char:FindFirstChild("HumanoidRootPart"); if not myR then return end
    local near,nd=nil,math.huge
    for _,p in pairs(Players:GetPlayers()) do
        if p~=Player and p.Character then
            local r=p.Character:FindFirstChild("HumanoidRootPart")
            if r then local d=(myR.Position-r.Position).Magnitude; if d<nd then nd=d;near=p end end
        end
    end
    if near and near.Character then
        local r=near.Character:FindFirstChild("HumanoidRootPart")
        if r then myR.CFrame=r.CFrame*CFrame.new(0,0,3);myR.Velocity=Vector3.new(0,0,0);Notify("TP","→ "..near.Name,1) end
    else Notify("TP","No players",1) end
end})

-- ── PLAYER TAB ───────────────────────────────────────────────
local PlrTab=Window:CreateTab("  Player",4483362458)
PlrTab:CreateSection("Survival")
PlrTab:CreateToggle({Name="God Mode",CurrentValue=false,Flag="t_GM",Callback=function(v)_G.IsGodMode=v end})
PlrTab:CreateSection("Automation")
PlrTab:CreateToggle({Name="Auto Jump",                   CurrentValue=false,Flag="t_AJ2",Callback=function(v)_G.AutoJump     =v end})
PlrTab:CreateToggle({Name="Click Teleport",              CurrentValue=false,Flag="t_CT2",Callback=function(v)_G.ClickTP      =v end})
PlrTab:CreateToggle({Name="Ghost Mode  [invisible]",     CurrentValue=false,Flag="t_GH", Callback=function(v)_G.GhostMode    =v end})
PlrTab:CreateToggle({Name="No Animations",               CurrentValue=false,Flag="t_NA", Callback=function(v)_G.NoAnimations =v end})
PlrTab:CreateToggle({Name="Infinite Stamina",            CurrentValue=false,Flag="t_IS", Callback=function(v)_G.InfiniteStamina=v end})

PlrTab:CreateSection("Device Spoof")
PlrTab:CreateLabel("Platform Terdeteksi: "..RealPlatform)
PlrTab:CreateToggle({Name="Fake Windows  [spoof → PC/Windows]",CurrentValue=(RealPlatform=="Mobile"),Flag="t_FW",
    Callback=function(v)
        _G.FakeWindows=v
        if v then
            -- Matikan yang lain di UI (ubah global, hook sudah dihandle)
            _G.FakeLinux=false; _G.FakeIOS=false
            EnableFakeWindows()
        else DisableFakeWindows() end
    end})
PlrTab:CreateToggle({Name="Fake Linux  [spoof → Linux/PC]",CurrentValue=false,Flag="t_FL",
    Callback=function(v)
        _G.FakeLinux=v
        if v then
            _G.FakeWindows=false; _G.FakeIOS=false
            EnableFakeLinux()
        else DisableFakeLinux() end
    end})
PlrTab:CreateToggle({Name="Fake iOS  [spoof → iPhone/iPad]",CurrentValue=false,Flag="t_FI",
    Callback=function(v)
        _G.FakeIOS=v
        if v then
            _G.FakeWindows=false; _G.FakeLinux=false
            EnableFakeIOS()
        else DisableFakeIOS() end
    end})

PlrTab:CreateSection("Performance Spoof")
PlrTab:CreateLabel("Ping/FPS otomatis terspoof saat Map mendeteksi")
PlrTab:CreateToggle({Name="Fake Ping  [otomatis <1ms]",CurrentValue=false,Flag="t_FP",
    Callback=function(v)
        if v then EnableFakePing() else DisableFakePing() end
    end})
PlrTab:CreateToggle({Name="Fake FPS  [otomatis 2000+ FPS]",CurrentValue=false,Flag="t_FF",
    Callback=function(v)
        if v then EnableFakeFPS() else DisableFakeFPS() end
    end})

PlrTab:CreateButton({Name="Cek Platform Saat Ini",Callback=function()
    local uis=UserInputService
    local spoofInfo = _currentPlatformSpoof and (" | Spoof: ".._currentPlatformSpoof) or " | No Spoof"
    Notify("PLATFORM INFO",string.format("Real: %s%s | Touch:%s Key:%s",
        RealPlatform, spoofInfo,
        tostring(pcall(function()return uis.TouchEnabled end) and uis.TouchEnabled or "?"),
        tostring(pcall(function()return uis.KeyboardEnabled end) and uis.KeyboardEnabled or "?")),5)
end})

-- ── COMBAT TAB ───────────────────────────────────────────────
local CombTab=Window:CreateTab("  Combat",4483362458)
CombTab:CreateSection("Fling")
CombTab:CreateInput({Name="Nama Target",PlaceholderText="Username...",RemoveTextAfterFocusLost=false,Flag="t_FN",
    Callback=function(v)_G.FlingTarget=v end})
CombTab:CreateButton({Name="⚡ Fling Target",Callback=function()
    if _G.FlingTarget=="" then Notify("FLING","Ketik nama dulu!",2);return end
    FlingTarget(_G.FlingTarget)
end})
CombTab:CreateButton({Name="💥 Fling ALL Players",Callback=function()FlingAll()end})
CombTab:CreateSection("Fun")
CombTab:CreateToggle({Name="🐍 Snake Mode  [ekor pelangi]",CurrentValue=false,Flag="t_SM",
    Callback=function(v)_G.SnakeMode=v;if not v then KillSnake()end end})
CombTab:CreateSlider({Name="Panjang Ekor Snake",Range={5,50},Increment=1,Suffix=" seg",CurrentValue=20,Flag="t_SL",
    Callback=function(v)Snake.Len=v;if _G.SnakeMode then KillSnake();StartSnake()end end})

-- ── WORLD TAB ────────────────────────────────────────────────
local WorldTab=Window:CreateTab("  World",4483362458)
WorldTab:CreateSection("Lighting")
WorldTab:CreateToggle({Name="Full Bright",CurrentValue=false,Flag="t_FB",Callback=function(v)_G.FullBright=v;FixFullBright()end})
WorldTab:CreateSection("Players")
WorldTab:CreateToggle({Name="Freeze All Players",CurrentValue=false,Flag="t_FA", Callback=function(v)_G.FreezeAll=v end})
WorldTab:CreateSection("Anti")
WorldTab:CreateToggle({Name="Anti AFK",CurrentValue=false,Flag="t_AAFK",Callback=function(v)_G.AntiAFK=v end})

-- ── VISUALS TAB ──────────────────────────────────────────────
local VisTab=Window:CreateTab("  Visuals",4483362458)
VisTab:CreateSection("Character FX")
VisTab:CreateToggle({Name="Rainbow Character",CurrentValue=false,Flag="t_RC",Callback=function(v)_G.RainbowChar =v end})
VisTab:CreateToggle({Name="Spin Bot",         CurrentValue=false,Flag="t_SB",Callback=function(v)_G.SpinBot     =v end})
VisTab:CreateSection("Camera")
VisTab:CreateToggle({Name="Freeze Camera",  CurrentValue=false,Flag="t_FC", Callback=function(v)_G.FreezeCamera =v end})
VisTab:CreateToggle({Name="Spectator Mode", CurrentValue=false,Flag="t_SM2",Callback=function(v)_G.SpectatorMode=v end})

Notify("LUMIA V2","All systems ready ✓",3)
print("[Lumia V2] Loaded OK")
