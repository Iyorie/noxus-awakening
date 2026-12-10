return function(env,owner)
local catalog = require(owner.Catalog)
local Motion=require(owner.Motion)
local sequence=Motion.bind(env)
local rgb = Color3.fromRGB
local purple, green = rgb(161,64,241), rgb(61,220,132)
local ink, muted, dark = rgb(244,243,248), rgb(169,166,184), rgb(13,12,18)
local function make(class,parent,props)
    local v=Instance.new(class)
    for k,p in props do v[k]=p end
    v.Parent=parent
    return v
end
local function rect(class,parent,x,y,w,h)
    return make(class,parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundTransparency=1,BorderSizePixel=0})
end
local function frame(parent,x,y,w,h,color,alpha)
    local f=rect("Frame",parent,x,y,w,h)
    if color then f.BackgroundColor3=color; f.BackgroundTransparency=alpha or 0 end
    return f
end
local function rounded(f,r)
    make("UICorner",f,{CornerRadius=UDim.new(0,r)})
end
local function text(parent,x,y,w,h,value,size,bold,color,center)
    local v=rect("TextLabel",parent,x,y,w,h)
    v.Text=value
    v.TextSize=size
    v.TextColor3=color or ink
    v.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham
    v.TextXAlignment=center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
    return v
end
local function image(parent,x,y,w,h,name)
    local v=rect("ImageLabel",parent,x,y,w,h)
    v.Name=name
    env:paint(v,name)
    return v
end
local function hit(parent,x,y,w,h,name,fn)
    local b=rect("TextButton",parent,x,y,w,h)
    b.Name=name
    b.Text=""
    b.AutoButtonColor=false
    rounded(b,7)
    b.BackgroundColor3=ink
    b.MouseEnter:Connect(function() env:animate(b,0.35,{BackgroundTransparency=0.94}) end)
    b.MouseLeave:Connect(function() env:animate(b,0.35,{BackgroundTransparency=1}) end)
    b.Activated:Connect(fn)
    return b
end
local gui=make("ScreenGui",env.PlayerGui,{Name="NoxusAwakening",ResetOnSpawn=false,
    IgnoreGuiInset=true,DisplayOrder=20,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
env.metrics=gui
local root=frame(gui,0,0,0,0)
root.Name="WindowRoot"
root.Size=UDim2.fromScale(1,1)
local gripLeft,gripRight=432,812
local windowFactor,windowSlide=1,0
local windowOffset=Vector2.zero
local win=frame(root,0,0,1454,875,dark)
win.Name="NoxusWindow"
win.AnchorPoint=Vector2.new(.5,.5)
win.ClipsDescendants=true
rounded(win,15)
local scale=make("UIScale",win,{})
local function positionWindow()
    win.Position=UDim2.new(.5,windowOffset.X,.5,windowOffset.Y+windowSlide)
end
local function clampWindow()
    local size=root.AbsoluteSize
    if size.X<=0 or size.Y<=0 then return end
    local factor=scale.Scale/windowFactor
    local visibleGrip=math.min(96*factor,size.X/2)
    local minX=visibleGrip-size.X/2-(gripRight-727)*factor
    local maxX=size.X/2-visibleGrip-(gripLeft-727)*factor
    local minY=-size.Y/2+437.5*factor
    local maxY=size.Y/2+437.5*factor-74*factor
    windowOffset=Vector2.new(
        math.clamp(windowOffset.X,minX,maxX),
        math.clamp(windowOffset.Y,minY,math.max(minY,maxY))
    )
    positionWindow()
end
local function resize()
    local size=root.AbsoluteSize
    scale.Scale=math.clamp(math.min((size.X-32)/1454,(size.Y-32)/875),.01,1.5)*windowFactor
    clampWindow()
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
positionWindow()
local backgrounds=frame(win,0,0,1454,875)
local original=image(backgrounds,0,0,1454,875,"Bg_psy")
local backgroundId="psy"
local function changeBackground(id)
    if backgroundId==id then return end
    backgroundId=id
    local old=original
    original=image(backgrounds,0,0,1454,875,"Bg_"..id)
    local incoming=original
    sequence(incoming,1.5,0,Motion.transition,function(q) incoming.ImageTransparency=1-q end,function()
        old:Destroy()
    end)
end
local rng=Random.new(920)
local function pulse(phase)
    local u=phase%1
    return Motion.sample(Motion.inOut,u<.5 and u*2 or (1-u)*2)
end
local page=frame(win,0,0,1454,875)
local header=frame(win,0,0,1454,74)
header.Name="TitleBar"
header.ZIndex=5
image(header,0,0,727,74,"HeaderLeft")
image(header,727,0,727,74,"HeaderRight")
local prefs={maint=true,sfx=true,music=true,lowq=false,jump=true}
local live,online={},55
for i,e in catalog do live[i]=e.live end
local current,view=9,"detail"
local modal,query,intro,restoreButton
local render,search,settings,playIntro,hide,show
local pageMove,choose,liveUpdate,searchKey,closeIntro
local closed=false
local hiding=false
local dragInput,dragPoint
local grip=frame(header,gripLeft,0,gripRight-gripLeft,74)
grip.Name="WindowDragHandle"
grip.Active=true
grip.ZIndex=3
grip.InputBegan:Connect(function(input)
    local kind=input.UserInputType
    if intro or hiding or not win.Interactable or dragInput then return end
    if kind==Enum.UserInputType.MouseButton1 or kind==Enum.UserInputType.Touch then
        dragInput=input
        dragPoint=Vector2.new(input.Position.X,input.Position.Y)
    end
end)
env:connect(env.Input.InputChanged,function(input)
    if not dragInput then return end
    if dragInput.UserInputType==Enum.UserInputType.Touch then
        if input~=dragInput then return end
    elseif input.UserInputType~=Enum.UserInputType.MouseMovement then
        return
    end
    local point=Vector2.new(input.Position.X,input.Position.Y)
    windowOffset+=point-dragPoint
    dragPoint=point
    clampWindow()
end)
env:connect(env.Input.InputEnded,function(input)
    if input==dragInput or (dragInput and dragInput.UserInputType==Enum.UserInputType.MouseButton1
        and input.UserInputType==Enum.UserInputType.MouseButton1) then
        dragInput=nil
    end
end)
env:connect(env.Input.WindowFocusReleased,function() dragInput=nil end)
local flightRect,flightWidget,departing
local function dismiss()
    if modal then
        local old=modal
        if query and query:IsFocused() then query:ReleaseFocus() end
        old.Interactable=false
        local from=old.BackgroundTransparency
        sequence(old,.6,0,Motion.transition,function(q)
            old.BackgroundTransparency=from+(1-from)*q
        end,function() old:Destroy() end)
        local body=old:FindFirstChild("Dialog")
        if body then
            local pos=body.Position
            local alpha=body.GroupTransparency
            local size=body:FindFirstChildOfClass("UIScale")
            local scaleFrom=size.Scale
            sequence(body,.7,0,Motion.transition,function(q)
                body.GroupTransparency=alpha+(1-alpha)*q
                body.Position=pos-UDim2.fromOffset(0,12*q)
                size.Scale=scaleFrom+(.97-scaleFrom)*q
            end)
        end
    end
    modal,query,searchKey=nil,nil,nil
end
local function navigate(v,i,fly)
    dismiss()
    local nextIndex=i or current
    if view==v and nextIndex==current then return end
    local source=flightWidget and flightWidget(nextIndex)
    flightRect=nil
    if source and (fly or v~=view) then
        flightRect={pos=(source.AbsolutePosition-win.AbsolutePosition)/scale.Scale,size=source.AbsoluteSize/scale.Scale}
    end
    view,current=v,nextIndex
    render(true)
end
local sound=make("Sound",gui,{SoundId="rbxasset://sounds/electronicpingshort.wav",Volume=.12})
local function beep(pitch)
    if prefs.sfx then sound.PlaybackSpeed=pitch or 1; sound:Play() end
end
local toastStack=frame(win,0,0,1454,875)
toastStack.ZIndex=12
local toasts={}
local function notify(message)
    local width=math.clamp(#message*7+47,120,475)
    local item=rect("CanvasGroup",toastStack,1454-width-26,823,width,38)
    local body=frame(item,0,0,width,38,rgb(14,13,19),.06)
    rounded(body,10)
    make("UIStroke",body,{Color=ink,Transparency=.88,Thickness=1})
    text(body,15,0,14,38,"●",9,true,purple)
    text(body,30,0,width-36,38,message,12.5)
    table.insert(toasts,item)
    if #toasts>3 then table.remove(toasts,1):Destroy() end
    for i,t in toasts do
        local y=875-26-38-(#toasts-i)*46
        env:animate(t,.9,{Position=UDim2.fromOffset(t.Position.X.Offset,y)})
    end
    sequence(item,.7,0,Motion.transition,function(q) item.GroupTransparency=1-q end)
    task.delay(2.4/env.Speed,function()
        local index=table.find(toasts,item)
        if not index then return end
        table.remove(toasts,index)
        local pos=item.Position
        sequence(item,.9,0,Motion.transition,function(q)
            item.GroupTransparency=q
            item.Position=pos+UDim2.fromOffset(0,12*q)
        end,function() item:Destroy() end)
    end)
end
local activatePulse
local function activate()
    if activatePulse then activatePulse() end
    beep(.65);notify("Activation needs a license key")
end
local crumb=hit(header,182,18,78,38,"Breadcrumb",function()
    if view=="detail" then navigate("universe") else navigate("detail",9) end
end)
local crumbHome=text(crumb,4,0,75,38,"Universe",12,false,muted)
local crumbEnd=text(header,247,18,435,38,"",12,true)
local count=text(header,867,16,92,42,"",12,true,ink,true)
count.BackgroundColor3=rgb(20,19,25);count.BackgroundTransparency=0;rounded(count,12)
local bars={}
for i=1,3 do
    local bar=frame(header,828+6*(i-1),30,3,14,muted)
    bar.AnchorPoint=Vector2.new(0,1)
    bar.Position=UDim2.fromOffset(829+6*(i-1),45)
    table.insert(bars,bar)
end
hit(header,816,16,42,42,"Music",function() prefs.music=not prefs.music end)
hit(header,968,16,116,42,"Search",function() search() end)
hit(header,1288,21,32,32,"Settings",function() if modal and modal.Name=="Settings" then dismiss() else settings() end end)
hit(header,1337,16,42,42,"Minimize",function() hide(false) end)
hit(header,1388,16,42,42,"Close",function() hide(true) end)
local logo=hit(header,26,10,144,53,"Wordmark",function() end)
local mark=image(logo,4,10,137,34,"Wordmark")
local glow=image(mark,0,0,137,34,"WordmarkGlow")
glow.ImageColor3=rgb(110,150,255);glow.ImageTransparency=1
local shine=image(mark,0,0,137,34,"WordmarkMask")
local mask=make("UIGradient",shine,{Transparency=NumberSequence.new({
    NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.34,1),
    NumberSequenceKeypoint.new(.5,0),NumberSequenceKeypoint.new(.66,1),NumberSequenceKeypoint.new(1,1)})})
shine.ImageTransparency=1
local hover,amplitude,speed,sweep,rock,logoTime=0,0,0,1,0,0
logo.MouseEnter:Connect(function()
    if sweep>=1 and amplitude<.25 then sweep=0 end
    hover=1
end)
logo.MouseLeave:Connect(function() hover=0 end)
local function tickLogo(dt)
    if hover==0 and amplitude==0 and sweep==1 then return end
    dt=math.min(.034,dt*env.Speed)
    logoTime+=dt
    speed+=(20*(hover-amplitude)-8.94*speed)*dt
    amplitude+=speed*dt
    sweep=math.min(1,sweep+dt/1.8)
    rock+=((hover==1 and sweep>.7 and 1 or 0)-rock)*(1-math.exp(-dt*2.2))
    if hover==0 and amplitude<.0008 and math.abs(speed)<.0008 and sweep==1 then amplitude,speed,rock=0,0,0 end
    local a=math.clamp(amplitude,0,1.2)
    local y=-a*1.8-a*rock*1.7*math.sin(logoTime*1.9)
    mark.Position=UDim2.fromOffset(4,10+y)
    mark.Size=UDim2.fromOffset(137*(1+a*.03),34*(1+a*.03))
    mask.Offset=Vector2.new((-46+220*sweep*sweep*(3-2*sweep))/137-.5,0)
    glow.ImageTransparency=1-math.clamp(a*(.2+.1*rock*math.sin(logoTime*1.9+1.1)),0,1)
    shine.ImageTransparency=1-math.clamp(a*1.5,0,1)
end
local function badge(parent,x,y,w,title)
    local tag=text(parent,x,y,w,22,title,11,true,green,true)
    tag.BackgroundTransparency=0;tag.BackgroundColor3=rgb(15,43,31);rounded(tag,6)
    return tag
end
local navFill,navHover,navInk=rgb(15,13,21),rgb(29,26,37),rgb(214,211,224)
local function navigationButton(x,y,w,h,name,radius,fn)
    local button=rect("TextButton",page,x,y,w,h)
    button.Name=name
    button.Text=""
    button.AutoButtonColor=false
    button.BackgroundTransparency=0
    button.BackgroundColor3=navFill
    rounded(button,radius)
    local outline=make("UIStroke",button,{Color=Color3.new(1,1,1),Transparency=.90,Thickness=1,
        ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    button.MouseEnter:Connect(function()
        env:animate(button,.25,{BackgroundColor3=navHover})
        env:animate(outline,.25,{Transparency=.80})
    end)
    button.MouseLeave:Connect(function()
        env:animate(button,.25,{BackgroundColor3=navFill})
        env:animate(outline,.25,{Transparency=.90})
    end)
    button.Activated:Connect(fn)
    return button
end
local function navLine(parent,x1,y1,x2,y2)
    local a,b=Vector2.new(x1,y1),Vector2.new(x2,y2)
    local center=(a+b)/2
    local line=frame(parent,center.X,center.Y,(b-a).Magnitude+1,1.6,navInk)
    line.AnchorPoint=Vector2.new(.5,.5)
    line.Rotation=math.deg(math.atan2(y2-y1,x2-x1))
    rounded(line,1)
end
local function chevron(button,x,y,direction)
    navLine(button,x-2.5*direction,y-4.5,x+2*direction,y)
    navLine(button,x+2*direction,y,x-2.5*direction,y+4.5)
end
local function backButton(name,fn)
    local home=name=="HomeButton"
    local w=home and 91 or 109
    local button=navigationButton(44,91,w,42,name.."Hit",11,fn)
    navLine(button,18,21,28,21)
    navLine(button,18,21,22,17)
    navLine(button,18,21,22,25)
    text(button,36,0,w-42,42,home and "Home" or "Universe",12,true,navInk)
end
local function detail(fly)
    local e=catalog[current]
    changeBackground(e.id)
    local info=frame(page,921,147,498,633)
    info.Name="DetailPanel"
    image(info,0,0,498,633,"Panel_"..e.id)
    local stat=text(info,31,182,130,29,"",16,true)
    liveUpdate=function() stat.Text="●  "..live[current].."  live";stat.TextColor3=green end
    liveUpdate()
    backButton("UniverseButton",function() navigate("universe",current,true) end)
    for i,cfg in e.configs do
        hit(info,31,264+(i-1)*54,436,47,"Config"..i,function() beep(1.4);notify("Config copied · "..cfg[1]) end)
    end
    hit(info,386,441,81,29,"Guest",function() notify("Signed in as guest") end)
    local activator=hit(info,31,506,436,54,"Activate",activate)
    -- The source spinner is an eight-dot ring with angular acceleration on hover.
    local spinner=frame(activator,25,18,18,18,rgb(156,56,239))
    rounded(spinner,9)
    local opacity={1,.2,.9,.2,.8,.2,.7,.2}
    for i,alpha in opacity do
        local angle=(i-1)*math.pi/4
        local r=i%2==1 and 1.2 or .825
        local dot=frame(spinner,9+6*math.cos(angle)-r,9+6*math.sin(angle)-r,r*2,r*2,ink,1-alpha)
        rounded(dot,2)
    end
    local hoverSpin=false
    local velocity,rotation,pressedUntil=0,0,0
    activator.MouseEnter:Connect(function() hoverSpin=true end)
    activator.MouseLeave:Connect(function() hoverSpin=false end)
    activatePulse=function() pressedUntil=env.elapsed()+.7/env.Speed end
    local spinConnection=env.Run.RenderStepped:Connect(function(dt)
        local pressed=env.elapsed()<pressedUntil
        if not pressed and pressedUntil~=0 then pressedUntil=0;activator.BackgroundTransparency=hoverSpin and .94 or 1 end
        dt=math.min(.034,dt*env.Speed)
        velocity+=(((pressed or hoverSpin) and 330 or 0)-velocity)*(1-math.exp(-2.4*dt))
        rotation=(rotation+velocity*dt)%360
        spinner.Rotation=rotation
        if pressed then activator.BackgroundTransparency=.78 end
    end)
    spinner.Destroying:Once(function() spinConnection:Disconnect() end)
    hit(info,31,572,213,36,"CopyLoader",function() notify("Loader copied") end)
    hit(info,254,572,213,36,"Discord",function() notify("Opening Discord") end)
    local sprites,labels,objects={},{},{}
    for _,o in info:GetDescendants() do
        if o:IsA("ImageLabel") then table.insert(sprites,{o,o.ImageTransparency}) end
        if o:IsA("TextLabel") then table.insert(labels,{o,o.TextTransparency}) end
        if o:IsA("GuiObject") and o.BackgroundTransparency<1 then table.insert(objects,{o,o.BackgroundTransparency}) end
    end
    sequence(info,1.1,.15,Motion.enter,function(q)
        info.Position=UDim2.fromOffset(921+30*(1-q),147)
        for _,part in sprites do part[1].ImageTransparency=1-(1-part[2])*q end
        for _,part in labels do part[1].TextTransparency=1-(1-part[2])*q end
        for _,part in objects do part[1].BackgroundTransparency=1-(1-part[2])*q end
    end)
    local hero=frame(page,130,277,620,349)
    local travel=hero
    hero=frame(travel,0,0,620,349)
    hero.Name="FloatingCard"
    local born=env.elapsed()
    local art=image(hero,0,0,620,349,"Art_"..e.id)
    local glare=frame(hero,0,0,620,349)
    glare.ClipsDescendants=true;glare.ZIndex=3
    local reflection=image(glare,-200,-200,400,400,"Glare")
    reflection.ImageTransparency=1
    flightWidget=function() return art end
    rounded(art,4)
    make("UIStroke",art,{Color=Color3.fromHex(e.color),Transparency=.3,Thickness=1})
    if current==9 then
        if not prefs.lowq then
            for i,period in {90,140} do
                local ring=image(hero,-90,-55,800,460,"Orbit"..i)
                ring.ZIndex=0
                env.Tween:Create(ring,TweenInfo.new(period/env.Speed,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1),{Rotation=i==1 and 360 or -360}):Play()
            end
            for i,point in {{96,70},{704,112},{748,352},{48,308},{430,20},{604,440},{150,410}} do
                local spark=frame(hero,point[1]-91.7,point[2]-56.7,3.4,3.4,ink,.8)
                rounded(spark,3)
                env.Tween:Create(spark,TweenInfo.new(2/env.Speed,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true,(i-1)*.8/env.Speed),{BackgroundTransparency=.15}):Play()
            end
        end
        for _,corner in {{-24,-24,1,1},{644,-24,-1,1},{-24,373,1,-1},{644,373,-1,-1}} do
            local x,y,sx,sy=table.unpack(corner)
            frame(hero,x+(sx<0 and -38 or 0),y,38,1.5,ink,.22)
            frame(hero,x,y+(sy<0 and -38 or 0),1.5,38,ink,.22)
        end
    end
    local zoom=make("UIScale",travel,{Scale=1})
    local goal=Vector2.new(130,277)
    local from=flightRect
    local start=from and from.pos or goal+Vector2.new(24.8,13.96)
    local ratio=from and from.size.X/620 or .92
    sequence(travel,from and 1.3 or 1.2,from and 0 or .15,from and Motion.flight or Motion.enter,function(q)
        zoom.Scale=ratio+(1-ratio)*q
        local pos=start:Lerp(goal,q)
        travel.Position=UDim2.fromOffset(pos.X,pos.Y)
    end)
    -- Perspective projection of narrow texture strips reproduces the browser card tilt.
    -- Each strip shares the same texture; update only while the pointer spring moves.
    if prefs.lowq then
        pageMove=function()
            hero.Position=UDim2.fromOffset(0,-5*pulse((env.elapsed()-born)*env.Speed/7))
        end
        return
    end
    local strips,stripEdges={},{}
    local sourceSize=env:imageSize("Art_"..e.id)
    local segments=62
    local stripWidth=620/segments
    art.ImageTransparency=1
    art:FindFirstChildOfClass("UIStroke").Enabled=false
    for n=1,segments do
        local slice=image(hero,0,0,stripWidth,349,"Art_"..e.id)
        slice.AnchorPoint=Vector2.new(.5,.5)
        -- Adjacent slices share two real source pixels as a texture gutter.
        -- The shared pixels close subpixel gaps when native GUI bounds round.
        local left=math.max(0,math.floor((n-1)*sourceSize.X/segments)-2)
        local right=math.min(sourceSize.X,math.floor(n*sourceSize.X/segments)+2)
        slice.ImageRectOffset=Vector2.new(left,0)
        slice.ImageRectSize=Vector2.new(right-left,sourceSize.Y)
        stripEdges[n]=Vector2.new(left,right)*620/sourceSize.X-Vector2.new(310,310)
        strips[n]=slice
    end
    local tilt=Vector2.zero
    local previous=Vector2.new(100,100)
    local sheen=0
    pageMove=function(dt,p)
        hero.Position=UDim2.fromOffset(0,-5*pulse((env.elapsed()-born)*env.Speed/7))
        local distance=p-Vector2.new(440,451.5)
        local proximity=math.clamp(1.05-Vector2.new(distance.X/620,distance.Y/349).Magnitude,0,.85)
        sheen+=(proximity-sheen)*(1-math.exp(-dt*5))
        reflection.ImageTransparency=1-sheen
        reflection.Position=UDim2.fromOffset(310+distance.X-200,174.5+distance.Y-200)
        local target=Vector2.new(math.clamp(distance.X/55,-14,14),math.clamp(-distance.Y/42,-10,10))
        tilt=tilt:Lerp(target,1-math.exp(-dt*4.4))
        if (tilt-previous).Magnitude<.008 then return end
        previous=tilt
        local yaw,pitch=math.rad(tilt.X),math.rad(tilt.Y)
        local cy,sy,cx,sx=math.cos(yaw),math.sin(yaw),math.cos(pitch),math.sin(pitch)
        local function project(x,y)
            local z=-x*sy
            local perspective=1400/(1400-y*sx-z*cx)
            return Vector2.new(310+x*cy*perspective,174.5+(y*cx-z*sx)*perspective)
        end
        for n,slice in strips do
            local edges=stripEdges[n]
            local x=(edges.X+edges.Y)/2
            local top=project(x,-174.5)
            local bottom=project(x,174.5)
            local across=project(edges.Y,0)-project(edges.X,0)
            local axis=bottom-top
            local center=(top+bottom)*.5
            slice.Position=UDim2.fromOffset(center.X,center.Y)
            slice.Size=UDim2.fromOffset(across.Magnitude+1,axis.Magnitude)
            slice.Rotation=-math.deg(math.atan2(axis.X,axis.Y))
        end
    end
end
local function universe(fly)
    local stage=frame(page,0,74,1454,801)
    stage.Name="UniverseStage";stage.ClipsDescendants=true;stage.Active=true
    local world=frame(stage,0,0,0,0)
    world.Name="UniverseWorld"
    local worldScale=make("UIScale",world,{Scale=1})
    local start=catalog[current]
    local aim=Vector2.new(738,352.5)
    local pan=aim-Vector2.new(start.x,start.y)
    world.Position=UDim2.fromOffset(pan.X,pan.Y)
    local velocity=Vector2.zero
    local zoom,zoomTarget,zoomMiddle=1,1,1
    local zoomAnchor=aim
    local snap=nil
    local guide,guideSpeed,panSpeed=pan,Vector2.zero,Vector2.zero
    local smoothPointer=Vector2.zero
    local lastMove=0
    local drag,last,moved,dragEnded=nil,nil,0,-10
    local cards,markers={},{}
    local meta=frame(page,44,624.45,400,208.55)
    local metaArt,metaLive,metaIndex
    local liveX={107.2969,107.2969,107.2969,107.2969,107.2969,107.2969,107.2969,107.2969,221.0312,107.2969,107.2969,107.2969,107.2969,107.2969,107.2969,107.2969}
    local function updateMeta(i)
        if metaIndex==i then
            metaLive.Text="●  "..live[i].." live"
            return
        end
        metaIndex=i
        local old=metaArt
        local group=frame(meta,0,8,400,209)
        metaArt=group
        local backing=frame(group,0,0,400,209,rgb(14,13,19))
        rounded(backing,8)
        local art=image(group,0,0,400,209,"MapPanel_"..catalog[i].id)
        local status=text(group,liveX[i],98.55,85,29,"●  "..live[i].." live",12,true,live[i]>0 and green or muted,true)
        metaLive=status
        hit(group,22,144,104,43,"Open",function() navigate("detail",current,true) end)
        sequence(group,1,0,Motion.enter,function(q)
            if not group.Interactable then return end
            art.ImageTransparency=1-q
            status.TextTransparency=1-q
            group.Position=UDim2.fromOffset(0,8*(1-q))
        end)
        if old then
            old.Interactable=false
            local oldArt=old:FindFirstChildOfClass("ImageLabel")
            local oldBacking=old:FindFirstChildOfClass("Frame")
            local oldStatus=old:FindFirstChildOfClass("TextLabel")
            local alpha=oldArt.ImageTransparency
            sequence(old,.8,0,Motion.transition,function(q)
                oldArt.ImageTransparency=alpha+(1-alpha)*q
                oldStatus.TextTransparency=oldArt.ImageTransparency
                oldBacking.BackgroundTransparency=oldArt.ImageTransparency
            end,function() old:Destroy() end)
        end
    end
    local pager=frame(page,557,793,340,35,dark,.12);rounded(pager,12)
    local function updateFocus(i)
        current=i
        local e=catalog[i]
        updateMeta(i)
        changeBackground(e.id)
        local previous=catalog[(i-2)%#catalog+1].id
        local nextId=catalog[i%#catalog+1].id
        env:preload({"Panel_"..e.id,"Art_"..e.id,"Bg_"..previous,"Bg_"..nextId,"MapPanel_"..previous,"MapPanel_"..nextId})
        local x=13
        for j,m in markers do
            local w=i==j and 34 or 11
            env:animate(m,.35,{Size=UDim2.fromOffset(w,11),Position=UDim2.fromOffset(x,12),
                BackgroundColor3=i==j and Color3.fromHex(e.color) or rgb(80,77,91)})
            x+=w+7
            cards[j].sub.Visible=cards[j].hover
            cards[j].name.TextTransparency=i==j and 0 or .32
        end
    end
    choose=function(i)
        if not snap then guide,guideSpeed,panSpeed=pan,velocity*60,velocity*60 end
        zoomTarget,zoomMiddle=zoom,zoom
        snap=i
        velocity=Vector2.zero
        updateFocus(i)
    end
    for i,e in catalog do
        local w,h=e.width,e.width*9/16
        local node=frame(world,e.x-w/2,e.y-h/2,w,h)
        local art=image(node,0,0,w,h,"Thumb_"..e.id)
        rounded(art,3)
        local btn=hit(node,0,0,w,h,e.name,function()
            if moved<6 and env.elapsed()-dragEnded>.1 then navigate("detail",i,true) end
        end)
        local name=text(node,(w-240)/2,h+9,240,18,e.name,13,true,ink,true)
        local sub=text(node,(w-240)/2,h+28,240,14,e.sub,10,false,muted,true)
        local onlineTag=badge(node,(w-50)/2,h+31,50,live[i].." live")
        onlineTag.TextSize=9;onlineTag.Size=UDim2.fromOffset(50,16);onlineTag.Visible=live[i]>0
        if i==9 then badge(node,(w-84)/2,-26,84,"THIS GAME") end
        cards[i]={node=node,name=name,sub=sub,art=art,online=onlineTag,hover=false}
        local function hoverCard(on)
            cards[i].hover=on;sub.Visible=on
            onlineTag.Position=UDim2.fromOffset((w-50)/2,h+(on and 45 or 31))
            local q=on and 1.05 or 1
            env:animate(art,.6,{Size=UDim2.fromOffset(w*q,h*q),Position=UDim2.fromOffset(w*(1-q)/2,h*(1-q)/2+(on and -3 or 0))})
        end
        btn.MouseEnter:Connect(function() hoverCard(true) end)
        btn.MouseLeave:Connect(function() hoverCard(false) end)
        local marker=hit(pager,13+(i-1)*18,12,11,11,e.name,function() choose(i) end)
        marker.BackgroundTransparency=0;rounded(marker,6);markers[i]=marker
        local grow=make("UIScale",art,{Scale=1})
        if i==current and flightRect then
            local origin=flightRect
            sequence(art,1.3,0,Motion.flight,function(q)
                local offset=(origin.pos-Vector2.new(aim.X-w/2,74+aim.Y-h/2))*(1-q)
                art.Position=UDim2.fromOffset(offset.X,offset.Y)
                grow.Scale=1+(origin.size.X/w-1)*(1-q)
            end)
        else
            sequence(art,1.2,.16+(i-1)*.048,Motion.enter,function(q)
                grow.Scale=.72+.28*q
                art.Position=UDim2.fromOffset(w*(1-grow.Scale)/2,h*(1-grow.Scale)/2)
                art.ImageTransparency=1-q
            end)
        end
        -- Card input also starts a pan, including drags originating on an image.
        local function begin(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                drag,last,moved,snap=input,Vector2.new(input.Position.X,input.Position.Y),0,nil
                velocity=Vector2.zero
            end
        end
        btn.InputBegan:Connect(begin)
    end
    flightWidget=function(i) return cards[i] and cards[i].art end
    stage.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            drag,last,moved,snap=input,Vector2.new(input.Position.X,input.Position.Y),0,nil
            velocity=Vector2.zero
        end
    end)
    local change=env.Input.InputChanged:Connect(function(input)
        if stage.Parent~=page or modal or not win.Visible or intro then return end
        if input.UserInputType==Enum.UserInputType.MouseWheel then
            local point=Vector2.new(input.Position.X,input.Position.Y)-stage.AbsolutePosition
            local size=stage.AbsoluteSize
            if point.X<0 or point.Y<0 or point.X>size.X or point.Y>size.Y then return end
            zoomAnchor=point/scale.Scale
            if snap then velocity=panSpeed/60;snap=nil end
            zoomTarget=math.clamp(zoomTarget*math.exp(input.Position.Z*.15),.6,1.7)
        elseif drag and (input==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then
            local point=Vector2.new(input.Position.X,input.Position.Y)
            local delta=(point-last)/scale.Scale
            last=point;pan+=delta;moved+=math.abs(delta.X)+math.abs(delta.Y);velocity=delta;lastMove=env.elapsed()
        end
    end)
    local release=env.Input.InputEnded:Connect(function(input)
        if input==drag then
            drag=nil
            if env.elapsed()-lastMove>.09 then velocity=Vector2.zero end
            if moved>=6 then dragEnded=env.elapsed() end
        end
    end)
    stage.Destroying:Once(function() change:Disconnect();release:Disconnect() end)
    backButton("HomeButton",function() navigate("detail",9,true) end)
    text(page,48,148,355,30,"Script Universe",24,true)
    local caption=text(page,48,179,550,18,"",12,false,muted)
    for _,v in {{"Prev",27,-1},{"Next",1379,1}} do
        local button=navigationButton(v[2],420,48,48,v[1],12,function()
            beep();choose((current-1+v[3])%#catalog+1)
        end)
        chevron(button,24,24,v[3])
    end
    liveUpdate=function()
        caption.Text=string.format("16 scripts · %d online right now · drag anywhere, scroll zoom",online)
        for i,card in cards do card.online.Text=live[i].." live";card.online.Visible=live[i]>0 end
        updateFocus(current)
    end
    liveUpdate()
    pageMove=function(dt,p)
        dt=math.min(dt*env.Speed,.034)
        local frames=dt*60
        if zoomTarget~=zoom or zoomMiddle~=zoom then
            local gain=1-math.exp(-dt*8)
            zoomMiddle+=(zoomTarget-zoomMiddle)*gain
            local nextZoom=zoom+(zoomMiddle-zoom)*gain
            if math.abs(nextZoom-zoomTarget)<.0005 and math.abs(zoomMiddle-nextZoom)<.0005 then
                nextZoom,zoomMiddle=zoomTarget,zoomTarget
            end
            pan=zoomAnchor-(zoomAnchor-pan)*(nextZoom/zoom)
            zoom=nextZoom
        end
        if snap then
            local e=catalog[snap]
            local target=aim-Vector2.new(e.x,e.y)*zoom
            guideSpeed+=((target-guide)*49-guideSpeed*14)*dt
            guide+=guideSpeed*dt
            panSpeed+=((guide-pan)*49-panSpeed*14)*dt
            pan+=panSpeed*dt
            if (target-pan).Magnitude<.05 and panSpeed.Magnitude<2 and (target-guide).Magnitude<.05 then
                snap=nil;pan=target;velocity=Vector2.zero
            end
        elseif not drag then
            local bounded=Vector2.new(math.clamp(pan.X,aim.X-644*zoom-80,aim.X+460*zoom+80),math.clamp(pan.Y,aim.Y-337*zoom-60,aim.Y+261*zoom+60))
            velocity+=(bounded-pan)*.07*frames
            pan+=velocity*frames
            velocity*=.92^frames
        end
        world.Position=UDim2.fromOffset(pan.X,pan.Y);worldScale.Scale=zoom
        local closest,dist=current,math.huge
        local pointer=Vector2.zero
        if p.X>=0 and p.X<=1454 and p.Y>=74 and p.Y<=875 then
            pointer=Vector2.new((p.X-727)/727,(p.Y-474.5)/400.5)
        end
        smoothPointer=smoothPointer:Lerp(pointer,1-math.exp(-dt*5))
        local offset=smoothPointer
        for i,e in catalog do
            local d=.55+math.abs(math.sin(e.x*.013+e.y*.007))*.75
            local dx,dy=0,0
            if not prefs.lowq then dx=-offset.X*d*20;dy=-offset.Y*d*12 end
            cards[i].node.Position=UDim2.fromOffset(e.x-e.width/2+dx,e.y-e.width*9/32+dy)
            cards[i].node.Rotation=i==9 and -1 or math.sin(e.x*.01+e.y*.02)*3
            local distance=(pan+Vector2.new(e.x,e.y)*zoom-aim).Magnitude
            if distance<dist then closest,dist=i,distance end
        end
        if not snap and closest~=current then updateFocus(closest) end
    end
end
render=function(fly)
    pageMove,choose,liveUpdate,activatePulse=nil,nil,nil,nil
    if departing then departing:Destroy();departing=nil end
    if fly then
        local old=page
        local fade=rect("CanvasGroup",win,0,0,1454,875)
        fade.Name="DepartingPage";fade.Interactable=false
        old.Parent=fade
        if flightRect and flightWidget then
            local shared=flightWidget(current)
            if shared then
                local floated=shared:FindFirstAncestor("FloatingCard")
                if floated then floated.Visible=false else shared.Visible=false end
            end
        end
        departing=fade
        sequence(fade,.9,0,Motion.transition,function(q) fade.GroupTransparency=q end,function()
            fade:Destroy()
            if departing==fade then departing=nil end
        end)
        page=frame(win,0,0,1454,875)
    else
        page:ClearAllChildren()
        flightRect=nil
    end
    flightWidget=nil
    crumbHome.Text=view=="detail" and "Universe" or "Home"
    crumbEnd.Text="›     "..(view=="detail" and catalog[current].name or "Universe")
    if view=="detail" then detail(fly) else universe(fly) end
end
local function overlay(name)
    dismiss()
    local cover=rect("TextButton",win,0,74,1454,801)
    cover.Name=name;cover.Text="";cover.AutoButtonColor=false;cover.ZIndex=8
    cover.BackgroundColor3=rgb(4,3,7);cover.BackgroundTransparency=1
    sequence(cover,.8,0,Motion.transition,function(q) if cover.Interactable then cover.BackgroundTransparency=1-.68*q end end)
    cover.Activated:Connect(dismiss)
    modal=cover
    return cover
end
local function dialog(cover,x,y,w,h)
    local body=rect("CanvasGroup",cover,x,y,w,h)
    body.Name="Dialog";body.Active=true
    local size=make("UIScale",body,{Scale=1})
    sequence(body,1,0,Motion.enter,function(q)
        if not cover.Interactable then return end
        size.Scale=.97+.03*q
        body.Position=UDim2.fromOffset(x+w*(1-size.Scale)/2,y+h*(1-size.Scale)/2-12*(1-q))
    end)
    sequence(body,.8,0,Motion.transition,function(q) if cover.Interactable then body.GroupTransparency=1-q end end)
    return body
end
settings=function()
    local cover=overlay("Settings")
    local body=dialog(cover,999,10,430,619)
    image(body,0,0,430,619,"SettingsPanel")
    hit(body,379,23,30,30,"Close",dismiss)
    for i,key in {"maint","sfx","music","lowq","jump"} do
        local y=123+79*(i-1)
        local toggle=frame(body,343,y,50,28,prefs[key] and rgb(243,242,248) or rgb(43,42,51))
        rounded(toggle,14)
        local knob=frame(toggle,prefs[key] and 26 or 4,4,20,20,prefs[key] and rgb(16,16,20) or rgb(141,139,152));rounded(knob,10)
        hit(toggle,0,0,50,28,key,function()
            prefs[key]=not prefs[key]
            beep()
            env:animate(toggle,.38,{BackgroundColor3=prefs[key] and rgb(243,242,248) or rgb(43,42,51)})
            env:animate(knob,.6,{Position=UDim2.fromOffset(prefs[key] and 26 or 4,4),BackgroundColor3=prefs[key] and rgb(16,16,20) or rgb(141,139,152)})
            if key=="lowq" then render() end
        end)
    end
    hit(body,21,550,188,48,"SignOut",function() dismiss();notify("Signed out") end)
    hit(body,220,550,188,48,"CloseLoader",function() hide(true) end)
end
local order={13,6,2,7,14,9,16,8,10,11,15,3,1,4,12,5}
search=function()
    local cover=overlay("Search")
    local body=dialog(cover,431,26,592,451)
    body.BackgroundColor3=dark;body.BackgroundTransparency=0;rounded(body,14)
    local bar=frame(body,18,16,556,51,rgb(26,24,32));rounded(bar,9)
    local lens=frame(bar,16,17,13,13)
    rounded(lens,7)
    make("UIStroke",lens,{Color=muted,Transparency=.18,Thickness=1.5})
    navLine(bar,27,28,32,33)
    local field=rect("TextBox",bar,44,0,450,51)
    field.Text="";field.PlaceholderText="Search scripts or games..."
    field.TextColor3=ink;field.PlaceholderColor3=muted;field.ClearTextOnFocus=false
    field.TextSize=14;field.Font=Enum.Font.Gotham;field.TextXAlignment=Enum.TextXAlignment.Left
    query=field
    local esc=hit(bar,494,12,44,27,"Escape",dismiss)
    text(esc,0,0,44,27,"ESC",10,true,muted,true)
    local results=rect("ScrollingFrame",body,18,78,556,362)
    results.ScrollBarThickness=4;results.ScrollBarImageColor3=muted
    local matches,rows,selected={},{},1
    local function selectIndex(n)
        selected=math.clamp(n,1,math.max(1,#matches))
        for j,row in rows do row.BackgroundTransparency=j==selected and .91 or .98 end
        local y=(selected-1)*59
        if y<results.CanvasPosition.Y then results.CanvasPosition=Vector2.new(0,y)
        elseif y+55>results.CanvasPosition.Y+362 then results.CanvasPosition=Vector2.new(0,y-307) end
    end
    local function pick()
        if matches[selected] then beep();navigate("detail",matches[selected]) end
    end
    searchKey=function(key)
        if key==Enum.KeyCode.Up then selectIndex(selected-1)
        elseif key==Enum.KeyCode.Down then selectIndex(selected+1) end
    end
    local function filter()
        results:ClearAllChildren();matches,rows={},{}
        local q=field.Text:lower():match("^%s*(.-)%s*$")
        for _,i in order do
            local e=catalog[i]
            if (e.name.." "..e.sub):lower():find(q,1,true) then
                table.insert(matches,i)
                local n=#matches
                local row=hit(results,0,(n-1)*59,551,55,e.name,function() beep();navigate("detail",i) end)
                table.insert(rows,row)
                frame(row,15,14,3,26,Color3.fromHex(e.color))
                text(row,31,7,309,20,e.name,14,true)
                text(row,31,28,309,19,e.sub,11,false,muted)
                if live[i]>0 then text(row,366,0,97,55,"● "..live[i].." online",12,true,green,true) end
                text(row,456,0,85,55,"● Online",12,false,muted,true)
                row.MouseEnter:Connect(function() selectIndex(n) end)
            end
        end
        results.CanvasSize=UDim2.fromOffset(0,59*#matches)
        body.Size=UDim2.fromOffset(592,89+math.clamp(59*#matches,44,362))
        results.Size=UDim2.fromOffset(556,math.clamp(59*#matches,44,362))
        if #matches==0 then text(results,12,0,485,42,"No results",13,false,muted) end
        selectIndex(1)
    end
    field:GetPropertyChangedSignal("Text"):Connect(filter)
    field.FocusLost:Connect(function(enter) if enter then pick() end end)
    filter();task.defer(function() if field.Parent then field:CaptureFocus() end end)
end
local windowGeneration=0
local windowGroup
local function windowMotion(opening)
    windowGeneration+=1
    local generation=windowGeneration
    if not windowGroup then
        windowGroup=rect("CanvasGroup",root,0,0,0,0)
        windowGroup.Size=UDim2.fromScale(1,1)
        win.Parent=windowGroup
    end
    local group=windowGroup
    local from=if opening and not win.Visible then 1 else group.GroupTransparency
    win.Visible=true;win.Interactable=opening
    hiding=not opening
    sequence(group,1,0,Motion.transition,function(q)
        if generation~=windowGeneration then return end
        local out=from+((opening and 0 or 1)-from)*q
        group.GroupTransparency=out
        windowFactor=1-.05*out
        windowSlide=16*out
        resize()
    end,function()
        if generation~=windowGeneration then return end
        win.Parent=root;win.Visible=opening
        group:Destroy();windowGroup=nil
        windowFactor,windowSlide=1,0
        resize()
    end)
end
hide=function(reset)
    dragInput=nil
    dismiss();closed=reset
    restoreButton.Visible=true
    windowMotion(false)
end
show=function()
    restoreButton.Visible=false
    if closed then navigate(prefs.jump and "detail" or "universe",9) end
    closed=false
    windowMotion(true)
end
restoreButton=hit(root,14,14,189,40,"OpenNoxus",show)
restoreButton.AnchorPoint=Vector2.new(.5,1)
restoreButton.Position=UDim2.new(.5,0,1,-28)
restoreButton.BackgroundColor3=dark;restoreButton.BackgroundTransparency=.08;restoreButton.Visible=false
text(restoreButton,0,0,189,40,"Open Noxus   RightShift",13,true,ink,true)
local replay=hit(root,0,0,119,25,"ReplayIntro",function() playIntro() end)
replay.AnchorPoint=Vector2.new(1,1);replay.Position=UDim2.new(1,-12,1,-8)
text(replay,0,0,119,25,"REPLAY INTRO",10,true,muted,true)

-- Intro frames come from the original CSS keyframes sampled on one shared clock.
local introTick,finishing
closeIntro=function(immediate)
    if not intro then return end
    local layer=intro
    local animateFilm=introTick
    intro=nil;introTick=nil
    if immediate then layer:Destroy();return end
    layer.Active=false;layer.Interactable=false
    finishing=layer
    if win.Visible and not windowGroup then
        local reveal=rect("CanvasGroup",root,0,0,0,0)
        reveal.Size=UDim2.fromScale(1,1)
        win.Parent=reveal
        sequence(reveal,.85,0,Motion.ease,function(q) reveal.GroupTransparency=1-q end)
        sequence(reveal,1,0,Motion.enter,function(q)
            if win.Parent==reveal then windowFactor=.96+.04*q;resize() end
        end,function()
            if win.Parent==reveal then win.Parent=root;windowFactor=1;resize() end
            reveal:Destroy()
        end)
    end
    sequence(layer,.7,0,Motion.ease,function(q) animateFilm(1-q) end)
    task.delay(.7/env.Speed,function()
        if finishing==layer then finishing=nil end
        layer:Destroy()
    end)
end
playIntro=function()
    dragInput=nil
    closeIntro(true)
    if finishing then finishing:Destroy();finishing=nil end
    dismiss()
    local layer=make("Frame",root,{Name="Intro",Size=UDim2.fromScale(1,1),BackgroundColor3=rgb(8,7,11),BorderSizePixel=0,ZIndex=20,Active=true})
    intro=layer
    local film=require(owner.IntroFilm).new(env,layer,owner)
    local videoId=owner:GetAttribute("IntroVideoId")
    local movie
    if videoId and tostring(videoId):match("^%d+$") and env.Speed==1 then
        movie=rect("VideoFrame",layer,0,0,0,0)
        movie.Name="ReferenceVideo";movie.ZIndex=2;movie.Size=UDim2.fromScale(1,1)
        movie.AnchorPoint=Vector2.new(.5,.5);movie.Position=UDim2.fromScale(.5,.5)
        make("UIAspectRatioConstraint",movie,{AspectRatio=1486/908})
        movie.Volume=0;movie.Visible=false
        movie.Video="rbxassetid://"..tostring(videoId)
    end
    local skip=hit(layer,0,0,118,39,"SkipIntro",function() closeIntro(false) end)
    skip.ZIndex=3;skip.AnchorPoint=Vector2.new(1,1);skip.Position=UDim2.new(1,-30,1,-25)
    local skipLabel=image(skip,0,0,118,39,"BootSkip")
    local started=env.elapsed()
    local function step(opacity)
        local elapsed=(env.elapsed()-started)*env.Speed
        local alpha=opacity or 1
        layer.BackgroundTransparency=1-alpha
        skipLabel.ImageTransparency=1-alpha
        if movie and movie.IsLoaded and alpha==1 then
            if not movie.Visible then
                movie.TimePosition=math.min(elapsed,movie.TimeLength)
                movie.Visible=true;movie:Play()
            end
        else
            if movie then movie.Visible=false end
            film(elapsed,alpha)
        end
        if elapsed>=3.8 and intro==layer then closeIntro(false) end
    end
    introTick=step;step()
end
env:connect(env.Input.InputBegan,function(input,processed)
    local key=input.KeyCode
    if intro then if key==Enum.KeyCode.Escape then closeIntro(false) end;return end
    if key==Enum.KeyCode.RightShift then if win.Visible and not hiding then hide(false) else show() end;return end
    if not win.Visible or hiding then return end
    if modal then
        if key==Enum.KeyCode.Escape then dismiss() elseif searchKey then searchKey(key) end
    elseif not processed and not env.Input:GetFocusedTextBox() then
        if key==Enum.KeyCode.Slash then search()
        elseif key==Enum.KeyCode.Return then
            if view=="detail" then activate() else navigate("detail",current,true) end
        elseif choose and key==Enum.KeyCode.Left then choose((current-2)%#catalog+1)
        elseif choose and key==Enum.KeyCode.Right then choose(current%#catalog+1) end
    end
end)
local bands={{2.3,3.7,0},{3.1,5.3,1.9},{2.7,4.4,4.1}}
local levels,levelSpeed={3,3,3},{0,0,0}
local mix,mixSpeed,musicTime=1,0,0
local lastStatus=env.elapsed()
env:connect(env.Run.RenderStepped,function(dt)
    if introTick then introTick();return end
    if not win.Visible then return end
    local now=env.elapsed()
    if now-lastStatus>=4.5 then
        lastStatus=now;online=math.clamp(online+rng:NextInteger(-2,2),50,62)
        for i,e in catalog do
            if e.live>0 and rng:NextNumber()<.35 then live[i]=math.max(1,live[i]+(rng:NextInteger(0,1)*2-1)) end
        end
        if liveUpdate then liveUpdate() end
    end
    count.Text="●  "..online.." online"
    local step=math.min(.034,dt*env.Speed)
    tickLogo(dt)
    musicTime+=step
    mixSpeed+=(12*((prefs.music and 1 or 0)-mix)-6.93*mixSpeed)*step
    mix+=mixSpeed*step
    for i,bar in bars do
        local band=bands[i]
        local wave=.5+.5*(.62*math.sin(musicTime*band[1]+band[3])+.38*math.sin(musicTime*band[2]+band[3]*1.7))
        levelSpeed[i]+=(30*(3+(2+12*wave)*mix-levels[i])-10.95*levelSpeed[i])*step
        levels[i]+=levelSpeed[i]*step
        bar.Size=UDim2.fromOffset(3,levels[i])
    end
    if pageMove and not modal then
        local p=(env.Input:GetMouseLocation()+root.AbsolutePosition-win.AbsolutePosition)/scale.Scale
        pageMove(math.min(dt,.05),p)
    end
end)
owner.Destroying:Once(function() gui:Destroy();env:destroy() end)
playIntro()
-- Render the first screen and prewarm the Universe while its intro is on top.
task.defer(function()
    if not gui.Parent then return end
    render()
    local upcoming={"SettingsPanel","MapPanel_psy"}
    for _,entry in catalog do table.insert(upcoming,"Thumb_"..entry.id) end
    for _,entry in catalog do
        local id=entry.id
        for _,prefix in {"Panel_","Art_","MapPanel_","Bg_"} do
            table.insert(upcoming,prefix..id)
        end
    end
    for _,asset in env.assets:GetChildren() do table.insert(upcoming,asset.Name) end
    gui:SetAttribute("AssetsTotal",#env.assets:GetChildren())
    env:preload(upcoming)
    task.spawn(function()
        pcall(env.contentProvider.PreloadAsync,env.contentProvider,{sound})
    end)
end)
end
