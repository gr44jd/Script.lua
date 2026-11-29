-- HH New Year Ultra | HumanHelper
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Workspace=game:GetService("Workspace")
local LP=Players.LocalPlayer

local C={
    ESP=false, Dist=true, HP=true, Box=false, Skeleton=true,
    Hitbox=false, HitboxExpand=false,
    HitboxX=4, HitboxY=5, HitboxZ=4, HitboxTransp=0.5,
    Aim=false, FOV=250, Smooth=0.25, AimPart="Head",
    Wallbang=false, Noclip=false,
    HitSound=true, Volume=0.5,
}

-- Новогодний звук
local HIT_SOUND_ID="rbxassetid://9118823103"
local hitSound=Instance.new("Sound")
hitSound.SoundId=HIT_SOUND_ID
hitSound.Volume=1
hitSound.Parent=game:GetService("SoundService")
local lastHit=0

-- GUI
local gui=Instance.new("ScreenGui")
gui.Name="HH_NY_Ultra"
gui.ResetOnSpawn=false
gui.Parent=game:GetService("CoreGui")

-- Снег
local snow=Instance.new("Frame")
snow.Size=UDim2.new(1,0,1,0)
snow.BackgroundTransparency=1
snow.Parent=gui
for i=1,25 do
    local p=Instance.new("Frame")
    p.Size=UDim2.new(0,math.random(3,6),0,math.random(3,6))
    p.Position=UDim2.new(math.random(0,100)/100,0,math.random(0,100)/100,0)
    p.BackgroundColor3=Color3.fromRGB(255,255,255)
    p.BackgroundTransparency=0.4
    p.BorderSizePixel=0
    p.Parent=snow
    Instance.new("UICorner",p).CornerRadius=UDim.new(1,0)
    task.spawn(function()
        while p.Parent do
            task.wait(0.05)
            local newY=p.Position.Y.Offset + 2
            if newY > gui.AbsoluteSize.Y then newY = -10 end
            p.Position=UDim2.new(p.Position.X.Scale, p.Position.X.Offset + math.sin(tick())*0.5, 0, newY)
        end
    end)
end

-- Основное окно
local main=Instance.new("Frame")
main.Size=UDim2.new(0,280,0,420)
main.Position=UDim2.new(0,20,0,20)
main.BackgroundColor3=Color3.fromRGB(15,25,40)
main.BorderSizePixel=0
main.Active=true
main.Parent=gui
Instance.new("UICorner",main).CornerRadius=UDim.new(0,16)

local mainStroke=Instance.new("UIStroke")
mainStroke.Color=Color3.fromRGB(100,180,240)
mainStroke.Thickness=1.5
mainStroke.Transparency=0.3
mainStroke.Parent=main

-- Блик
local shine=Instance.new("ImageLabel")
shine.Size=UDim2.new(1,0,1,0)
shine.BackgroundTransparency=1
shine.Image="rbxassetid://1316045217"
shine.ImageTransparency=0.9
shine.ScaleType=Enum.ScaleType.Stretch
shine.Parent=main

-- Гирлянда
local lights=Instance.new("Frame")
lights.Size=UDim2.new(1,0,0,20)
lights.Position=UDim2.new(0,0,0,-8)
lights.BackgroundTransparency=1
lights.Parent=main
for i=1,12 do
    local ball=Instance.new("Frame")
    ball.Size=UDim2.new(0,10,0,10)
    ball.Position=UDim2.new((i-1)/12,0,0.5,-5)
    ball.BackgroundColor3=Color3.fromRGB(math.random(150,255),math.random(50,150),math.random(50,100))
    ball.BorderSizePixel=0
    ball.Parent=lights
    Instance.new("UICorner",ball).CornerRadius=UDim.new(1,0)
    task.spawn(function()
        while ball.Parent do
            task.wait(math.random(2,5)/10)
            ball.BackgroundTransparency = 1
            task.wait(0.2)
            ball.BackgroundTransparency = 0
        end
    end)
end

-- Заголовок
local header=Instance.new("Frame")
header.Size=UDim2.new(1,0,0,45)
header.BackgroundColor3=Color3.fromRGB(20,35,55)
header.BorderSizePixel=0
header.Parent=main
Instance.new("UICorner",header).CornerRadius=UDim.new(0,16)

local title=Instance.new("TextLabel")
title.Size=UDim2.new(1,-70,1,0)
title.Position=UDim2.new(0,18,0,0)
title.BackgroundTransparency=1
title.Text="❄ HH New Year ❄"
title.TextColor3=Color3.fromRGB(200,230,255)
title.Font=Enum.Font.GothamBold
title.TextSize=15
title.TextXAlignment=Enum.TextXAlignment.Left
title.Parent=header

-- Кнопка закрытия
local closeBtn=Instance.new("TextButton")
closeBtn.Size=UDim2.new(0,30,0,30)
closeBtn.Position=UDim2.new(1,-38,0,8)
closeBtn.BackgroundColor3=Color3.fromRGB(200,60,60)
closeBtn.Text="×"
closeBtn.TextColor3=Color3.new(1,1,1)
closeBtn.Font=Enum.Font.GothamBold
closeBtn.TextSize=18
closeBtn.Parent=header
Instance.new("UICorner",closeBtn).CornerRadius=UDim.new(0,6)

-- Иконка (снежинка)
local iconBtn=Instance.new("TextButton")
iconBtn.Size=UDim2.new(0,50,0,50)
iconBtn.Position=UDim2.new(0,20,0,20)
iconBtn.BackgroundColor3=Color3.fromRGB(20,35,55)
iconBtn.Text="❄"
iconBtn.TextColor3=Color3.fromRGB(200,230,255)
iconBtn.Font=Enum.Font.GothamBold
iconBtn.TextSize=28
iconBtn.Visible=false
iconBtn.Parent=gui
Instance.new("UICorner",iconBtn).CornerRadius=UDim.new(0,10)
local iconStroke=Instance.new("UIStroke")
iconStroke.Color=Color3.fromRGB(100,180,240)
iconStroke.Thickness=2
iconStroke.Parent=iconBtn

closeBtn.MouseButton1Click:Connect(function() main.Visible=false iconBtn.Visible=true end)
iconBtn.MouseButton1Click:Connect(function() iconBtn.Visible=false main.Visible=true end)

-- Перетаскивание иконки
local draggingIcon=false
local idS,ido_
iconBtn.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then draggingIcon=true idS=i.Position ido_=iconBtn.Position end
end)
UIS.InputChanged:Connect(function(i)
    if draggingIcon and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
        local d=i.Position-idS iconBtn.Position=UDim2.new(ido_.X.Scale,ido_.X.Offset+d.X,ido_.Y.Scale,ido_.Y.Offset+d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then draggingIcon=false end
end)

-- Вкладки
local tabBar=Instance.new("Frame")
tabBar.Size=UDim2.new(1,-16,0,32)
tabBar.Position=UDim2.new(0,8,0,55)
tabBar.BackgroundColor3=Color3.fromRGB(20,35,55)
tabBar.BorderSizePixel=0
tabBar.Parent=main
Instance.new("UICorner",tabBar).CornerRadius=UDim.new(0,8)
local tl=Instance.new("UIListLayout")
tl.FillDirection=Enum.FillDirection.Horizontal
tl.Padding=UDim.new(0,4)
tl.Parent=tabBar

local tabHolder=Instance.new("Frame")
tabHolder.Size=UDim2.new(1,-16,1,-96)
tabHolder.Position=UDim2.new(0,8,0,94)
tabHolder.BackgroundTransparency=1
tabHolder.Parent=main

local Tabs={}
local function SwitchTab(name)
    for n,t in pairs(Tabs) do
        t.frame.Visible=(n==name)
        t.btn.BackgroundColor3=(n==name) and Color3.fromRGB(100,180,240) or Color3.fromRGB(20,35,55)
        t.btn.TextColor3=(n==name) and Color3.new(1,1,1) or Color3.fromRGB(160,190,210)
    end
end

for _,name in ipairs({"Aim","ESP","Hitbox","Misc"}) do
    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(0,60,1,0)
    btn.BackgroundColor3=Color3.fromRGB(20,35,55)
    btn.Text=name
    btn.TextColor3=Color3.fromRGB(160,190,210)
    btn.Font=Enum.Font.GothamBold
    btn.TextSize=10
    btn.Parent=tabBar
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,6)
    local scroll=Instance.new("ScrollingFrame")
    scroll.Size=UDim2.new(1,0,1,0)
    scroll.BackgroundTransparency=1
    scroll.BorderSizePixel=0
    scroll.ScrollBarThickness=3
    scroll.CanvasSize=UDim2.new(0,0,0,0)
    scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
    scroll.Visible=false
    scroll.Parent=tabHolder
    local list=Instance.new("UIListLayout")
    list.Padding=UDim.new(0,6)
    list.Parent=scroll
    Tabs[name]={btn=btn,frame=scroll}
    btn.MouseButton1Click:Connect(function() SwitchTab(name) end)
end

-- Перетаскивание окна
local dragging=false
local ds,do_
header.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true ds=i.Position do_=main.Position end
end)
UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
        local d=i.Position-ds main.Position=UDim2.new(do_.X.Scale,do_.X.Offset+d.X,do_.Y.Scale,do_.Y.Offset+d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end
end)

-- Компоненты
local function Toggle(parent,label,key)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,0,0,32)
    row.BackgroundColor3=Color3.fromRGB(25,40,60)
    row.BorderSizePixel=0
    row.Parent=parent
    Instance.new("UICorner",row).CornerRadius=UDim.new(0,6)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,-60,1,0)
    l.Position=UDim2.new(0,12,0,0)
    l.BackgroundTransparency=1
    l.Text=label
    l.TextColor3=Color3.fromRGB(220,240,255)
    l.Font=Enum.Font.Gotham
    l.TextSize=11
    l.TextXAlignment=Enum.TextXAlignment.Left
    l.Parent=row
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(0,44,0,22)
    b.Position=UDim2.new(1,-50,0,5)
    b.BackgroundColor3=Color3.fromRGB(40,55,70)
    b.Text="OFF"
    b.TextColor3=Color3.fromRGB(150,170,190)
    b.Font=Enum.Font.GothamBold
    b.TextSize=9
    b.Parent=row
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,4)
    b.MouseButton1Click:Connect(function()
        C[key]=not C[key]
        b.Text=C[key] and "ON" or "OFF"
        b.BackgroundColor3=C[key] and Color3.fromRGB(60,160,100) or Color3.fromRGB(40,55,70)
        b.TextColor3=C[key] and Color3.new(1,1,1) or Color3.fromRGB(150,170,190)
    end)
end

local function Slider(parent,label,key,min,max,def,cb)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,0,0,46)
    row.BackgroundColor3=Color3.fromRGB(25,40,60)
    row.BorderSizePixel=0
    row.Parent=parent
    Instance.new("UICorner",row).CornerRadius=UDim.new(0,6)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,-50,0,14)
    l.Position=UDim2.new(0,12,0,4)
    l.BackgroundTransparency=1
    l.Text=label
    l.TextColor3=Color3.fromRGB(220,240,255)
    l.Font=Enum.Font.Gotham
    l.TextSize=11
    l.TextXAlignment=Enum.TextXAlignment.Left
    l.Parent=row
    local v=Instance.new("TextLabel")
    v.Size=UDim2.new(0,40,0,14)
    v.Position=UDim2.new(1,-50,0,4)
    v.BackgroundTransparency=1
    v.Text=tostring(def)
    v.TextColor3=Color3.fromRGB(150,200,255)
    v.Font=Enum.Font.GothamBold
    v.TextSize=11
    v.TextXAlignment=Enum.TextXAlignment.Right
    v.Parent=row
    local bar=Instance.new("TextButton")
    bar.Size=UDim2.new(1,-24,0,6)
    bar.Position=UDim2.new(0,12,0,28)
    bar.BackgroundColor3=Color3.fromRGB(40,55,70)
    bar.Text=""
    bar.AutoButtonColor=false
    bar.Parent=row
    Instance.new("UICorner",bar).CornerRadius=UDim.new(0,4)
    local fill=Instance.new("Frame")
    fill.Size=UDim2.new((def-min)/(max-min),0,1,0)
    fill.BackgroundColor3=Color3.fromRGB(100,180,240)
    fill.BorderSizePixel=0
    fill.Parent=bar
    Instance.new("UICorner",fill).CornerRadius=UDim.new(0,4)
    local drag=false
    bar.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=true end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            local rel=math.clamp((i.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
            local val=math.floor(min+(max-min)*rel)
            fill.Size=UDim2.new(rel,0,1,0)
            v.Text=tostring(val)
            C[key]=val
            if cb then cb(val) end
        end
    end)
    C[key]=def
end

-- Заполнение вкладок
Toggle(Tabs.Aim.frame,"Aimbot","Aim")
Toggle(Tabs.Aim.frame,"Wallbang","Wallbang")
Toggle(Tabs.Aim.frame,"Hit Sound","HitSound")
Slider(Tabs.Aim.frame,"FOV","FOV",50,800,250)
Slider(Tabs.Aim.frame,"Smooth","Smooth",5,100,25,function(v) C.Smooth=v/100 end)
Slider(Tabs.Aim.frame,"Volume","Volume",1,100,50,function(v) hitSound.Volume=v/100 end)

Toggle(Tabs.ESP.frame,"Distance","Dist")
Toggle(Tabs.ESP.frame,"Health","HP")
Toggle(Tabs.ESP.frame,"Boxes","Box")
Toggle(Tabs.ESP.frame,"Skeleton","Skeleton")

Toggle(Tabs.Hitbox.frame,"Hitbox ESP","Hitbox")
Toggle(Tabs.Hitbox.frame,"Hitbox Expand","HitboxExpand")
Slider(Tabs.Hitbox.frame,"Size X","HitboxX",1,20,4)
Slider(Tabs.Hitbox.frame,"Size Y","HitboxY",1,20,5)
Slider(Tabs.Hitbox.frame,"Size Z","HitboxZ",1,20,4)
Slider(Tabs.Hitbox.frame,"Transparency","HitboxTransp",0,90,50,function(v) C.HitboxTransp=v/100 end)

Toggle(Tabs.Misc.frame,"Noclip","Noclip")

SwitchTab("Aim")

-- FOV
local fovCircle=Instance.new("Frame")
fovCircle.AnchorPoint=Vector2.new(0.5,0.5)
fovCircle.Position=UDim2.new(0.5,0,0.5,0)
fovCircle.Size=UDim2.new(0,C.FOV*2,0,C.FOV*2)
fovCircle.BackgroundTransparency=1
fovCircle.BorderSizePixel=0
fovCircle.Visible=false
fovCircle.Parent=gui
local fovCorner=Instance.new("UICorner")
fovCorner.CornerRadius=UDim.new(1,0)
fovCorner.Parent=fovCircle
local fovStroke=Instance.new("UIStroke")
fovStroke.Color=Color3.fromRGB(150,220,255)
fovStroke.Thickness=1.5
fovStroke.Transparency=0.5
fovStroke.Parent=fovCircle

task.spawn(function()
    while true do
        task.wait(0.2)
        pcall(function()
            if C.Aim then
                fovCircle.Visible=true
                fovCircle.Size=UDim2.new(0,C.FOV*2,0,C.FOV*2)
            else
                fovCircle.Visible=false
            end
        end)
    end
end)

-- ESP
local ed={}
local function Color(p)
    if p.Team then return p.TeamColor.Color end
    return Color3.fromRGB(150,200,255)
end
local function Rm(p)
    if ed[p] then
        for _,v in pairs(ed[p]) do if typeof(v)=="Instance" and v.Parent then v:Destroy() end end
        ed[p]=nil
    end
end
local function Mk(p)
    if p==LP then return end
    Rm(p)
    local ch=p.Character
    if not ch then return end
    local head=ch:FindFirstChild("Head")
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    if not head or not hrp then return end
    local bill=Instance.new("BillboardGui")
    bill.Adornee=head
    bill.Size=UDim2.new(0,160,0,32)
    bill.StudsOffset=Vector3.new(0,2.5,0)
    bill.AlwaysOnTop=true
    bill.Parent=head
    local txt=Instance.new("TextLabel")
    txt.Size=UDim2.new(1,0,1,0)
    txt.BackgroundTransparency=1
    txt.Font=Enum.Font.GothamBold
    txt.TextSize=10
    txt.TextColor3=Color3.fromRGB(255,255,255)
    txt.TextStrokeTransparency=0
    txt.Text=p.Name
    txt.Parent=bill
    local hpBar=Instance.new("Frame")
    hpBar.Size=UDim2.new(0,40,0,3)
    hpBar.Position=UDim2.new(0.5,-20,1,-4)
    hpBar.BackgroundColor3=Color3.fromRGB(0,255,0)
    hpBar.BorderSizePixel=0
    hpBar.Parent=bill
    local box=Instance.new("Frame")
    box.BorderSizePixel=1
    box.BorderColor3=Color3.fromRGB(150,200,255)
    box.BackgroundTransparency=1
    box.Visible=false
    box.Parent=gui
    local skeleton=Instance.new("Folder")
    skeleton.Name="HH_Skeleton"
    skeleton.Parent=gui
    local lines={}
    local parts={"Head","UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","RightUpperArm","RightLowerArm","LeftUpperLeg","LeftLowerLeg","RightUpperLeg","RightLowerLeg"}
    for _,partName in ipairs(parts) do
        local line=Instance.new("Frame")
        line.BackgroundColor3=Color3.fromRGB(150,200,255)
        line.BorderSizePixel=0
        line.Size=UDim2.new(0,1,0,1)
        line.Visible=false
        line.Parent=skeleton
        table.insert(lines,{name=partName,frame=line})
    end
    ed[p]={bill=bill,txt=txt,hp=hpBar,box=box,skeleton=skeleton,lines=lines,char=ch}
end
local function Upd()
    local myCh=LP.Character
    local myH=myCh and myCh:FindFirstChild("HumanoidRootPart")
    local cam=Workspace.CurrentCamera
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP then
            local ch=p.Character
            if ch and ch:FindFirstChild("Head") and ch:FindFirstChild("HumanoidRootPart") then
                if not ed[p] or ed[p].char~=ch then Mk(p) end
                local d=ed[p]
                if d and d.char==ch then
                    local hum=ch:FindFirstChildOfClass("Humanoid")
                    local hrp=ch.HumanoidRootPart
                    local di=myH and math.floor((hrp.Position-myH.Position).Magnitude) or 0
                    local hp=hum and math.floor(hum.Health) or 0
                    local parts={p.Name}
                    if C.Dist then table.insert(parts,"["..di.."m]") end
                    if C.HP then table.insert(parts,"HP:"..hp) end
                    d.txt.Text=table.concat(parts," ")
                    d.hp.Size=UDim2.new(math.clamp(hp/100,0,1),0,0,3)
                    d.hp.BackgroundColor3=Color3.fromRGB(255-math.clamp(hp*2.55,0,255), math.clamp(hp*2.55,0,255), 0)
                    if C.Box then
                        local headPos=ch.Head.Position+Vector3.new(0,0.5,0)
                        local legPos=hrp.Position-Vector3.new(0,2.8,0)
                        local s1,o1=cam:WorldToViewportPoint(headPos)
                        local s2,o2=cam:WorldToViewportPoint(legPos)
                        if o1 and o2 then
                            local h=math.abs(s1.Y-s2.Y)
                            local w=h*0.5
                            d.box.Visible=true
                            d.box.Size=UDim2.new(0,w,0,h)
                            d.box.Position=UDim2.new(0,s1.X-w/2,0,s1.Y)
                        else
                            d.box.Visible=false
                        end
                    else
                        d.box.Visible=false
                    end
                    if C.Skeleton then
                        for _,lineData in ipairs(d.lines) do
                            local part=ch:FindFirstChild(lineData.name)
                            if part then
                                local pos,on=cam:WorldToViewportPoint(part.Position)
                                if on then
                                    lineData.frame.Visible=true
                                    lineData.frame.Position=UDim2.new(0,pos.X,0,pos.Y)
                                else
                                    lineData.frame.Visible=false
                                end
                            else
                                lineData.frame.Visible=false
                            end
                        end
                    else
                        for _,lineData in ipairs(d.lines) do
                            lineData.frame.Visible=false
                        end
                    end
                end
            end
        end
    end
    for p in pairs(ed) do
        if not p.Parent or not p.Character or not p.Character:FindFirstChild("HumanoidRootPart") then Rm(p) end
    end
end
task.spawn(function() while true do task.wait(0.5) pcall(Upd) end end)

-- Hitbox expander
local originalSizes={}
task.spawn(function()
    while true do
        task.wait(1)
        if C.HitboxExpand then
            for _,p in ipairs(Players:GetPlayers()) do
                if p~=LP and p.Character then
                    for _,part in ipairs(p.Character:GetChildren()) do
                        if part:IsA("BasePart") and (part.Name=="Head" or part.Name=="HumanoidRootPart" or part.Name=="Torso" or part.Name=="UpperTorso") then
                            if not originalSizes[part] then originalSizes[part]=part.Size end
                            part.Size=Vector3.new(C.HitboxX,C.HitboxY,C.HitboxZ)
                            part.Transparency=C.HitboxTransp
                            part.CanCollide=false
                        end
                    end
                end
            end
        else
            for part,size in pairs(originalSizes) do
                if part and part.Parent then part.Size=size; part.Transparency=0 end
            end
            originalSizes={}
        end
    end
end)

-- Noclip
RunService.Stepped:Connect(function()
    if C.Noclip then
        local ch=LP.Character
        if ch then
            for _,p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide=false end
            end
        end
    end
end)

-- AIMBOT
local function CanSee(part)
    local cam=Workspace.CurrentCamera
    local rp=RaycastParams.new()
    rp.FilterType=Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances={LP.Character}
    local res=Workspace:Raycast(cam.CFrame.Position,part.Position-cam.CFrame.Position,rp)
    if res and not res.Instance:IsDescendantOf(part.Parent) then return false end
    return true
end
local function IsAlive(hum, char)
    if not hum or hum.Health <= 0 then return false end
    local state = hum:GetState()
    if state == Enum.HumanoidStateType.Dead or 
       state == Enum.HumanoidStateType.Ragdoll or 
       state == Enum.HumanoidStateType.Physics or 
       state == Enum.HumanoidStateType.PlatformStanding then 
        return false 
    end
    if hum.Health < 30 then return false end
    return true
end
local function GetPart(ch)
    local p=ch:FindFirstChild(C.AimPart)
    if p then return p end
    return ch:FindFirstChild("Head") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or ch:FindFirstChild("HumanoidRootPart")
end
local function GetTarget()
    local cam=Workspace.CurrentCamera
    local center=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
    local closest,cd=nil,C.FOV
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character then
            local hum=p.Character:FindFirstChildOfClass("Humanoid")
            if IsAlive(hum, p.Character) then
                local part=GetPart(p.Character)
                if part then
                    local sp,on=cam:WorldToViewportPoint(part.Position)
                    if on then
                        local d=(Vector2.new(sp.X,sp.Y)-center).Magnitude
                        if d<cd then
                            if C.Wallbang or CanSee(part) then closest,cd=part,d end
                        end
                    end
                end
            end
        end
    end
    return closest
end
RunService.RenderStepped:Connect(function()
    if not C.Aim then return end
    local t=GetTarget()
    if t then
        local cam=Workspace.CurrentCamera
        local newCF=CFrame.new(cam.CFrame.Position,t.Position)
        if C.Smooth>=0.99 or C.Wallbang then cam.CFrame=newCF else cam.CFrame=cam.CFrame:Lerp(newCF,C.Smooth) end
    end
end)

-- АВТО-СТРЕЛЬБА + ЗВУК
task.spawn(function()
    while true do
        task.wait(0.05)
        if C.Aim and C.Wallbang then
            local t=GetTarget()
            if t then
                local ch=LP.Character
                if ch then
                    local tool=ch:FindFirstChildOfClass("Tool")
                    if tool then
                        pcall(function()
                            tool:Activate()
                            for _,v in ipairs(tool:GetDescendants()) do
                                if v:IsA("RemoteEvent") then 
                                    pcall(function() v:FireServer(t.Position) end) 
                                    pcall(function() v:FireServer(t) end)
                                end
                                if v:IsA("RemoteFunction") then
                                    pcall(function() v:InvokeServer(t.Position) end)
                                end
                            end
                        end)
                        if C.HitSound and tick()-lastHit > 0.1 then
                            lastHit=tick()
                            hitSound.Volume=C.Volume
                            hitSound:Play()
                        end
                    end
                end
            end
        end
    end
end)

-- НЕ ВКЛЮЧАТЬ ESP АВТОМАТИЧЕСКИ
C.ESP = false

print("[HH] New Year Ultra loaded")
