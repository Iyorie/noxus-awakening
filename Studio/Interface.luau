return function(env,owner)
local catalog = require(owner.Catalog)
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
local root=frame(gui,0,0,0,0,rgb(18,18,12))
root.Size=UDim2.fromScale(1,1)
-- Hidden labels retain shared editable textures until visible UI takes ownership.
local storage=frame(root,0,0,0,0)
storage.Visible=false
local content=game:GetService("ContentProvider")
local function prepare(parent,name)
    local label=image(parent,0,0,1,1,name)
    if label.Image:match("^rbxassetid://") then
        local status
        content:PreloadAsync({label.Image},function(_,result) status=result end)
        assert(status==Enum.AssetFetchStatus.Success,"Unable to load "..name)
    end
    return label
end
local loading=frame(root,0,0,0,0,rgb(8,7,11))
loading.Name="Preloader"
loading.Size=UDim2.fromScale(1,1)
loading.ZIndex=30
local progress=text(loading,0,0,360,40,"Preparing artwork…",16,true,ink,true)
progress.AnchorPoint=Vector2.new(.5,.5)
progress.Position=UDim2.fromScale(.5,.5)
local track=frame(loading,0,0,220,3,rgb(40,37,53))
track.AnchorPoint=Vector2.new(.5,0)
track.Position=UDim2.new(.5,0,.5,29)
local bar=frame(track,0,0,0,3,purple)
local firstScreen={"Backdrop","HeaderLeft","HeaderRight","UniverseButton","Panel_psy","Art_psy","Rings","Intro00"}
for index,name in firstScreen do
    local ready=false
    while not ready do
        progress.Text=string.format("Loading artwork   %d / %d",index-1,#firstScreen)
        env.Run.Heartbeat:Wait()
        local attempt=Instance.new("Folder")
        attempt.Parent=storage
        local ok,err=pcall(prepare,attempt,name)
        if ok then
            ready=true
            bar.Size=UDim2.fromScale(index/#firstScreen,1)
        else
            attempt:Destroy()
            warn("Noxus artwork preload: "..tostring(err))
            progress.Text="Could not load "..name
            local retry=Instance.new("TextButton")
            retry.Text="Retry"
            retry.Size=UDim2.fromOffset(110,34)
            retry.AnchorPoint=Vector2.new(.5,0)
            retry.Position=UDim2.new(.5,0,.5,45)
            retry.Parent=loading
            retry.Activated:Wait()
            retry:Destroy()
        end
    end
end
local win=frame(root,0,0,1454,875,dark)
win.AnchorPoint=Vector2.new(.5,.5)
win.Position=UDim2.fromScale(.5,.5)
win.ClipsDescendants=true
rounded(win,15)
local scale=make("UIScale",win,{})
local function resize()
    local s=root.AbsoluteSize
    scale.Scale=math.clamp(math.min((s.X-32)/1454,(s.Y-32)/875),0.01,1.5)
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
image(win,0,0,1454,875,"Backdrop")
local starLayer=frame(win,0,0,1454,875)
local rng=Random.new(920)
for i=1,42 do
    local size=rng:NextInteger(1,2)
    local star=frame(starLayer,rng:NextNumber()*1454,rng:NextNumber()*875,size,size,ink,.8)
    local t=env.Tween:Create(star,TweenInfo.new(rng:NextNumber(1.7,3.5)/env.Speed,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true,rng:NextNumber(0,2)),{BackgroundTransparency=.43})
    t:Play()
end
local page=frame(win,0,0,1454,875)
local header=frame(win,0,0,1454,74)
image(header,0,0,727,74,"HeaderLeft")
image(header,727,0,727,74,"HeaderRight")
local prefs={maint=true,sfx=true,music=true,lowq=false,jump=true}
local live,online={},55
for i,e in catalog do live[i]=e.live end
local current,view=9,"detail"
local modal,query,intro,restoreButton
local render,search,settings,playIntro,hide,show
local pageMove,choose,liveUpdate,searchKey,closeIntro
local entered=env.elapsed()
local closed=false
local function dismiss()
    if modal then modal:Destroy() end
    modal,query,searchKey=nil,nil,nil
end
local function navigate(v,i,fly)
    dismiss()
    view,current=v,i or current
    render(fly)
end
local sound=make("Sound",gui,{SoundId="rbxasset://sounds/electronicpingshort.wav",Volume=.12})
local function beep(pitch)
    if prefs.sfx then sound.PlaybackSpeed=pitch or 1; sound:Play() end
end
local toastStack=frame(win,0,0,1454,875)
toastStack.ZIndex=12
local toasts={}
local function notify(message)
    local width=math.clamp(#message*7+48,132,475)
    local v=frame(toastStack,(1454-width)/2,850,width,36,dark,.04)
    rounded(v,10)
    text(v,12,0,16,36,"●",10,true,green)
    text(v,28,0,width-34,36,message,13)
    table.insert(toasts,v)
    if #toasts>3 then table.remove(toasts,1):Destroy() end
    for i,t in toasts do env:animate(t,.42,{Position=UDim2.fromOffset(t.Position.X.Offset,813-43*(#toasts-i))}) end
    task.delay(2.4/env.Speed,function()
        local index=table.find(toasts,v)
        if index then
            table.remove(toasts,index)
            env:animate(v,.3,{Position=v.Position+UDim2.fromOffset(0,18)})
            task.delay(.3/env.Speed,function() v:Destroy() end)
        end
    end)
end
local function activate() beep(.65); notify("Activation needs a license key") end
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
local shine=frame(logo,0,14,2,24,ink,1)
logo.MouseEnter:Connect(function()
    shine.Position=UDim2.fromOffset(6,14);shine.BackgroundTransparency=.45
    env:animate(shine,.8,{Position=UDim2.fromOffset(135,14),BackgroundTransparency=1})
end)
local function badge(parent,x,y,w,title)
    local tag=text(parent,x,y,w,22,title,11,true,green,true)
    tag.BackgroundTransparency=0;tag.BackgroundColor3=rgb(15,43,31);rounded(tag,6)
    return tag
end
local function backButton(asset,fn)
    local w=asset=="HomeButton" and 91 or 109
    image(page,44,91,w,42,asset)
    hit(page,44,91,w,42,asset.."Hit",fn)
end
local function detail(fly)
    local e=catalog[current]
    local info=image(page,921,147,498,633,"Panel_"..e.id)
    info.Position=UDim2.fromOffset(947,147);info.ImageTransparency=1
    env:animate(info,.85,{Position=UDim2.fromOffset(921,147),ImageTransparency=0})
    local stat=text(info,31,182,130,29,"",16,true)
    liveUpdate=function() stat.Text="●  "..live[current].."  live";stat.TextColor3=green end
    liveUpdate()
    backButton("UniverseButton",function() navigate("universe",current,true) end)
    for i,cfg in e.configs do
        hit(info,31,264+(i-1)*54,436,47,"Config"..i,function() beep(1.4);notify("Config copied · "..cfg[1]) end)
    end
    hit(info,386,441,81,29,"Guest",function() notify("Signed in as guest") end)
    local activator=hit(info,31,506,436,54,"Activate",activate)
    local spinner=text(activator,18,10,32,32,"◌",26,true,ink,true)
    spinner.BackgroundColor3=purple;spinner.BackgroundTransparency=0;rounded(spinner,20)
    local spin=env.Tween:Create(spinner,TweenInfo.new(1/env.Speed,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1),{Rotation=360})
    activator.MouseEnter:Connect(function() spin:Play() end)
    activator.MouseLeave:Connect(function() spin:Pause() end)
    hit(info,31,572,213,36,"CopyLoader",function() notify("Loader copied") end)
    hit(info,254,572,213,36,"Discord",function() notify("Opening Discord") end)
    local hero=frame(page,130,277,620,349)
    local art=image(hero,0,0,620,349,"Art_"..e.id)
    rounded(art,4)
    make("UIStroke",art,{Color=Color3.fromHex(e.color),Transparency=.3,Thickness=1})
    if current==9 then
        if not prefs.lowq then
            local rings=image(hero,-90,-55,800,460,"Rings")
            rings.ZIndex=0
            local t=env.Tween:Create(rings,TweenInfo.new(4/env.Speed,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Rotation=3,ImageTransparency=.42})
            t:Play()
        end
        for _,corner in {{-24,-24,1,1},{644,-24,-1,1},{-24,373,1,-1},{644,373,-1,-1}} do
            local x,y,sx,sy=table.unpack(corner)
            frame(hero,x+(sx<0 and -38 or 0),y,38,1.5,ink,.22)
            frame(hero,x,y+(sy<0 and -38 or 0),1.5,38,ink,.22)
        end
    end
    local zoom=make("UIScale",hero,{Scale=fly and e.width/620 or .96})
    if fly then hero.Position=UDim2.fromOffset(738-e.width/2,426-e.width*9/32) end
    env:animate(zoom,fly and 1.3 or .85,{Scale=1})
    env:animate(hero,1.3,{Position=UDim2.fromOffset(130,277)})
    -- Perspective projection of narrow texture strips reproduces the browser card tilt.
    -- Each strip shares the same texture; update only while the pointer spring moves.
    if prefs.lowq then return end
    local strips={}
    local segments=62
    local stripWidth=620/segments
    art.ImageTransparency=1
    art:FindFirstChildOfClass("UIStroke").Enabled=false
    for n=1,segments do
        local slice=image(hero,0,0,stripWidth,349,"Art_"..e.id)
        slice.AnchorPoint=Vector2.new(.5,.5)
        slice.ImageRectOffset=Vector2.new((n-1)*stripWidth,0)
        slice.ImageRectSize=Vector2.new(stripWidth,349)
        strips[n]=slice
    end
    local tilt=Vector2.new(-5,2)
    local previous=Vector2.new(100,100)
    pageMove=function(dt,p)
        local distance=p-Vector2.new(440,452)
        local target=Vector2.new(math.clamp(distance.X/55,-14,14),math.clamp(-distance.Y/42,-10,10))
        tilt=tilt:Lerp(target,1-math.exp(-dt*4.4))
        if (tilt-previous).Magnitude<.008 then return end
        previous=tilt
        local yaw,pitch=math.rad(tilt.X),math.rad(tilt.Y)
        local cy,sy,cx,sx=math.cos(yaw),math.sin(yaw),math.cos(pitch),math.sin(pitch)
        local function project(x,y)
            local z=-x*sy
            local perspective=1000/(1000-y*sx-z*cx)
            return Vector2.new(310+x*cy*perspective,174.5+(y*cx-z*sx)*perspective)
        end
        for n,slice in strips do
            local left=(n-1)*stripWidth-310
            local top=project(left+stripWidth/2,-174.5)
            local bottom=project(left+stripWidth/2,174.5)
            local across=project(left+stripWidth,0)-project(left,0)
            local axis=bottom-top
            local center=(top+bottom)*.5
            slice.Position=UDim2.fromOffset(center.X,center.Y)
            slice.Size=UDim2.fromOffset(across.Magnitude+.85,axis.Magnitude)
            slice.Rotation=-math.deg(math.atan2(axis.X,axis.Y))
        end
    end
end
local function universe(fly)
    local stage=frame(page,0,74,1454,801)
    stage.ClipsDescendants=true;stage.Active=true
    local world=frame(stage,0,0,0,0)
    local worldScale=make("UIScale",world,{Scale=1})
    local start=catalog[current]
    local aim=Vector2.new(738,352)
    local pan=aim-Vector2.new(start.x,start.y)
    world.Position=UDim2.fromOffset(pan.X,pan.Y)
    local velocity=Vector2.zero
    local zoom,zoomTarget=1,1
    local snap=current
    local drag,last,moved,dragEnded=nil,nil,0,-10
    local cards,markers={},{}
    local meta=frame(page,44,645,400,188,rgb(17,15,23),.06)
    rounded(meta,8)
    local stripe=frame(meta,0,0,400,2,purple)
    local subtitle=text(meta,22,16,356,20,"",11,true,muted)
    local title=text(meta,22,39,356,32,"",22,true)
    local chips=text(meta,22,80,356,26,"",13,true,green)
    local open=hit(meta,22,125,356,42,"Open",function() navigate("detail",current,true) end)
    open.BackgroundTransparency=.1;open.BackgroundColor3=purple
    text(open,16,0,220,42,"Open  →",14,true)
    text(open,290,0,63,42,"ENTER",11,true)
    local pager=frame(page,557,793,340,35,dark,.12);rounded(pager,12)
    local function updateFocus(i)
        current=i
        local e=catalog[i]
        stripe.BackgroundColor3=Color3.fromHex(e.color)
        subtitle.Text=e.sub:upper();title.Text=e.name
        chips.Text="● Online     "..(i==9 and "● THIS GAME     " or "").."● "..live[i].." live"
        local x=13
        for j,m in markers do
            local w=i==j and 34 or 11
            env:animate(m,.35,{Size=UDim2.fromOffset(w,11),Position=UDim2.fromOffset(x,12),
                BackgroundColor3=i==j and Color3.fromHex(e.color) or rgb(80,77,91)})
            x+=w+7
            cards[j].sub.Visible=i==j
            cards[j].name.TextTransparency=i==j and 0 or .32
        end
    end
    choose=function(i)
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
        local sub=text(node,(w-240)/2,h+28,240,23,e.sub.."   "..live[i].." live",11,false,muted,true)
        if i==9 then badge(node,(w-84)/2,-26,84,"THIS GAME") end
        cards[i]={node=node,name=name,sub=sub}
        local marker=hit(pager,13+(i-1)*18,12,11,11,e.name,function() choose(i) end)
        marker.BackgroundTransparency=0;rounded(marker,6);markers[i]=marker
        local grow=make("UIScale",node,{Scale=fly and i==current and 620/e.width or .83})
        env:animate(grow,.8+i*.025,{Scale=1})
        -- Card input also starts a pan, including drags originating on an image.
        local function begin(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                drag,last,moved,snap=input,Vector2.new(input.Position.X,input.Position.Y),0,nil
                velocity=Vector2.zero
            end
        end
        btn.InputBegan:Connect(begin)
    end
    stage.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            drag,last,moved,snap=input,Vector2.new(input.Position.X,input.Position.Y),0,nil
            velocity=Vector2.zero
        end
    end)
    local change=env.Input.InputChanged:Connect(function(input)
        if modal or not win.Visible or intro then return end
        if input.UserInputType==Enum.UserInputType.MouseWheel then
            zoomTarget=math.clamp(zoomTarget*1.12^input.Position.Z,.55,1.9)
        elseif drag and (input==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then
            local point=Vector2.new(input.Position.X,input.Position.Y)
            local delta=(point-last)/scale.Scale
            last=point;pan+=delta;moved+=delta.Magnitude;velocity=delta*32
        end
    end)
    local release=env.Input.InputEnded:Connect(function(input)
        if input==drag then drag=nil;if moved>=6 then dragEnded=env.elapsed() end end
    end)
    stage.Destroying:Once(function() change:Disconnect();release:Disconnect() end)
    backButton("HomeButton",function() navigate("detail",9,true) end)
    text(page,48,148,355,30,"Script Universe",24,true)
    local caption=text(page,48,179,550,18,"",12,false,muted)
    for _,v in {{"Prev",27,-1},{"Next",1379,1}} do
        image(page,v[2],420,48,48,v[1])
        hit(page,v[2],420,48,48,v[1],function() beep();choose((current-1+v[3])%#catalog+1) end)
    end
    liveUpdate=function()
        caption.Text=string.format("16 scripts · %d online right now · drag anywhere, scroll zoom",online)
        for i,card in cards do card.sub.Text=catalog[i].sub.."    "..live[i].." live" end
        updateFocus(current)
    end
    liveUpdate()
    pageMove=function(dt,p)
        local a=1-math.exp(-dt*8*env.Speed)
        zoom+=(zoomTarget-zoom)*a
        if snap then
            local e=catalog[snap]
            pan=pan:Lerp(aim-Vector2.new(e.x,e.y)*zoom,a)
        elseif not drag then
            pan+=velocity*dt
            velocity*=math.exp(-7*dt)
        end
        pan=Vector2.new(math.clamp(pan.X,aim.X-780*zoom,aim.X+600*zoom),math.clamp(pan.Y,aim.Y-470*zoom,aim.Y+400*zoom))
        world.Position=UDim2.fromOffset(pan.X,pan.Y);worldScale.Scale=zoom
        local closest,dist=current,math.huge
        local offset=Vector2.new(math.clamp((p.X-727)/727,-1,1),math.clamp((p.Y-475)/400,-1,1))
        for i,e in catalog do
            local d=.55+math.abs(math.sin(e.x*.013+e.y*.007))*.75
            local dx,dy=0,0
            if not prefs.lowq then dx=-offset.X*d*20;dy=-offset.Y*d*12 end
            cards[i].node.Position=UDim2.fromOffset(e.x-e.width/2+dx,e.y-e.width*9/32+dy)
            cards[i].node.Rotation=math.sin(e.x*.01+e.y*.02)*3
            local distance=(pan+Vector2.new(e.x,e.y)*zoom-aim).Magnitude
            if distance<dist then closest,dist=i,distance end
        end
        if not snap and closest~=current then updateFocus(closest) end
    end
end
render=function(fly)
    pageMove,choose,liveUpdate=nil,nil,nil
    page:ClearAllChildren()
    crumbHome.Text=view=="detail" and "Universe" or "Home"
    crumbEnd.Text="›     "..(view=="detail" and catalog[current].name or "Universe")
    starLayer.Visible=not prefs.lowq
    if view=="detail" then detail(fly) else universe(fly) end
end
local function overlay(name)
    dismiss()
    local cover=rect("TextButton",win,0,74,1454,801)
    cover.Name=name;cover.Text="";cover.AutoButtonColor=false;cover.ZIndex=8
    cover.BackgroundColor3=rgb(4,3,7);cover.BackgroundTransparency=1
    env:animate(cover,.4,{BackgroundTransparency=.32})
    cover.Activated:Connect(dismiss)
    modal=cover
    return cover
end
settings=function()
    local cover=overlay("Settings")
    local body=image(cover,999,-2,430,619,"SettingsPanel")
    body.Active=true
    env:animate(body,.55,{Position=UDim2.fromOffset(999,10)})
    hit(body,379,23,30,30,"Close",dismiss)
    for i,key in {"maint","sfx","music","lowq","jump"} do
        local y=123+79*(i-1)
        local toggle=frame(body,343,y,50,28,prefs[key] and purple or rgb(43,40,52))
        rounded(toggle,14)
        local knob=frame(toggle,prefs[key] and 26 or 4,4,20,20,ink);rounded(knob,10)
        hit(toggle,0,0,50,28,key,function()
            prefs[key]=not prefs[key]
            beep()
            env:animate(toggle,.38,{BackgroundColor3=prefs[key] and purple or rgb(43,40,52)})
            env:animate(knob,.38,{Position=UDim2.fromOffset(prefs[key] and 26 or 4,4)})
            if key=="lowq" then render() end
        end)
    end
    hit(body,21,550,188,48,"SignOut",function() dismiss();notify("Signed out") end)
    hit(body,220,550,188,48,"CloseLoader",function() hide(true) end)
end
local order={13,6,2,7,14,9,16,8,10,11,15,3,1,4,12,5}
search=function()
    local cover=overlay("Search")
    local body=frame(cover,431,14,592,451,dark)
    body.Active=true;rounded(body,14)
    env:animate(body,.46,{Position=UDim2.fromOffset(431,26)})
    local bar=frame(body,18,16,556,51,rgb(26,24,32));rounded(bar,9)
    text(bar,15,0,28,51,"⌕",23,true)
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
hide=function(reset)
    dismiss();closed=reset
    root.BackgroundTransparency=1
    win.Visible=false;restoreButton.Visible=true
end
show=function()
    win.Visible=true;root.BackgroundTransparency=0;restoreButton.Visible=false
    if closed then navigate(prefs.jump and "detail" or "universe",9) end
    closed=false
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
    intro=nil;introTick=nil
    if immediate then layer:Destroy();return end
    finishing=layer
    env:animate(layer,.7,{GroupTransparency=1})
    task.delay(.7/env.Speed,function()
        if finishing==layer then finishing=nil end
        layer:Destroy()
    end)
end
playIntro=function()
    closeIntro(true)
    if finishing then finishing:Destroy();finishing=nil end
    dismiss()
    local layer=make("CanvasGroup",root,{Size=UDim2.fromScale(1,1),BackgroundColor3=rgb(8,7,11),BorderSizePixel=0,ZIndex=20,Active=true})
    intro=layer
    local currentSheet,index=-1,-1
    local sheet
    local staged,stagedIndex=nil,-1
    local function stageNext(index)
        if index>15 then return end
        task.defer(function()
            if intro~=layer or currentSheet~=index-1 then return end
            local holder=Instance.new("Folder")
            holder.Name="UpcomingArtwork"
            holder.Parent=layer
            local ok,result=pcall(prepare,holder,string.format("Intro%02d",index))
            if not ok or intro~=layer or currentSheet~=index-1 then
                holder:Destroy()
                return
            end
            result.Visible=false
            staged,stagedIndex=result,index
        end)
    end
    local started=env.elapsed()
    local function step()
        local elapsed=(env.elapsed()-started)*env.Speed
        local frameIndex=math.min(91,math.floor(elapsed*24))
        if frameIndex~=index then
            index=frameIndex
            local nextSheet=math.floor(index/6)
            if currentSheet~=nextSheet then
                if sheet then sheet:Destroy() end
                if staged and stagedIndex==nextSheet then
                    local holder=staged.Parent
                    sheet=staged
                    sheet.Parent=layer
                    sheet.Visible=true
                    holder:Destroy()
                else
                    if staged then staged.Parent:Destroy() end
                    sheet=image(layer,0,0,512,312,string.format("Intro%02d",nextSheet))
                end
                staged,stagedIndex=nil,-1
                sheet.Size=UDim2.fromScale(1,1)
                sheet.ScaleType=Enum.ScaleType.Fit
                sheet.ImageRectSize=Vector2.new(512,312)
                currentSheet=nextSheet
                stageNext(nextSheet+1)
            end
            local slot=index%6
            sheet.ImageRectOffset=Vector2.new(slot%2*512,math.floor(slot/2)*312)
        end
        if elapsed>=3.8 then closeIntro(false) end
    end
    local skip=hit(layer,0,0,142,42,"SkipIntro",function() closeIntro(false) end)
    skip.ZIndex=2;skip.AnchorPoint=Vector2.new(1,1);skip.Position=UDim2.new(1,-30,1,-25)
    text(skip,0,0,142,42,"SKIP INTRO ↗",12,false,muted,true)
    introTick=step;step()
end
env:connect(env.Input.InputBegan,function(input,processed)
    local key=input.KeyCode
    if intro then if key==Enum.KeyCode.Escape then closeIntro(false) end;return end
    if key==Enum.KeyCode.RightShift then if win.Visible then hide(false) else show() end;return end
    if not win.Visible then return end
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
    for i,b in bars do
        local h=prefs.music and 3+14*math.abs(math.sin((now-entered)*(2+i*.6)+i)) or 3
        b.Size=UDim2.fromOffset(3,h)
    end
    if pageMove and not modal then
        local p=(env.Input:GetMouseLocation()-win.AbsolutePosition)/scale.Scale
        pageMove(math.min(dt,.05),p)
    end
end)
owner.Destroying:Once(function() env:destroy();gui:Destroy() end)
render()
playIntro()
storage:Destroy()
loading:Destroy()
end
