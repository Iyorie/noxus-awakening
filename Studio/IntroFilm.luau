-- Browser-composited artwork animated with the sampled CSS timeline.
-- Each sprite is uploaded once, so playback requires only GUI property updates.
local Intro={}
local function clamp01(x) return math.clamp(x,0,1) end
function Intro.new(env,layer,owner)
    local data=require(owner.IntroTimeline)
    local motion=require(owner.Motion)
    local function sprite(name,parent)
        local o=Instance.new("ImageLabel")
        o.Name=name
        o.BorderSizePixel=0
        o.BackgroundTransparency=1
        o.AnchorPoint=Vector2.new(.5,.5)
        o.Position=UDim2.fromScale(.5,.5)
        o.Parent=parent or layer
        env:paint(o,name)
        return o
    end
    local stars={}
    for i=0,59 do
        local dot=Instance.new("Frame")
        dot.BorderSizePixel=0
        dot.BackgroundColor3=Color3.fromRGB(219,228,255)
        local corner=Instance.new("UICorner")
        corner.CornerRadius=UDim.new(1,0)
        corner.Parent=dot
        dot.AnchorPoint=Vector2.new(.5,.5)
        dot.Position=UDim2.new((i*73.37%100)/100,(1+i%2)/2,(i*39.71%100)/100,(1+i%2)/2)
        dot.Parent=layer
        stars[i+1]=dot
    end
    local neb=sprite("BootNeb")
    neb.Size=UDim2.fromScale(1,1)
    local orbits={}
    for i=0,2 do orbits[i+1]=sprite("BootOrbit"..i) end
    local beam=sprite("BootBeam")
    local function letters(name,width,height)
        local sprites,cellSizes={},{}
        for i=0,1 do
            local o=sprite(name..i)
            local size=env:imageSize(name..i)
            local cell=Vector2.new(size.X,size.Y/4)
            o.ImageRectSize=cell
            sprites[i+1]=o
            cellSizes[i+1]=cell
        end
        return function(x,y,scale,opacity,blur)
            local index=math.clamp(math.floor(blur/2+.5),0,6)
            local active=math.floor(index/4)+1
            for i,o in sprites do o.Visible=i==active and opacity>.0001 end
            local o=sprites[active]
            o.ImageRectOffset=Vector2.new(0,index%4*cellSizes[active].Y)
            o.Position=UDim2.new(.5,x,.5,y)
            o.Size=UDim2.fromOffset(scale*width,scale*height)
            o.ImageTransparency=1-opacity
        end
    end
    local logo=letters("BootLogo",644,178)
    local brow=letters("BootBrow",300,62)
    local state=letters("BootState",300,62)
    local ready=letters("BootReady",300,62)
    local track=Instance.new("Frame")
    track.AnchorPoint=Vector2.new(.5,.5)
    track.BorderSizePixel=0;track.BackgroundColor3=Color3.new(1,1,1);track.Parent=layer
    local fill=Instance.new("Frame")
    fill.BorderSizePixel=0;fill.BackgroundColor3=Color3.fromRGB(120,151,255);fill.Parent=track
    local blurBar=sprite("BootBar")
    blurBar.ImageRectSize=Vector2.new(192,32)
    local radii={.5,1,2,3,4,6,8,12}
    local sizes={{.66,680,736,447},{.55,570,626,383},{.44,460,516,321}}
    local values=table.create(16)
    return function(t,opacity)
        local alpha=opacity or 1
        local time=math.clamp(t*240,0,#data-1)
        local k=math.floor(time)+1
        local a,b=data[k],data[math.min(k+1,#data)]
        for j=1,16 do values[j]=a[j]+(b[j]-a[j])*(time%1) end
        local width=layer.AbsoluteSize.X
        neb.ImageTransparency=1-values[1]*alpha
        for i,o in orbits do
            local spec=sizes[i]
            local idx=2+(i-1)*3
            local scale=math.min(width*spec[1],spec[2])/spec[2]*values[idx+1]
            o.Size=UDim2.fromOffset(spec[3]*scale,spec[4]*scale)
            o.Rotation=values[idx+2]
            o.ImageTransparency=1-values[idx]*alpha
        end
        for j,dot in stars do
            local i=j-1
            local x=clamp01((t-(i%9)*.1)/3)
            local opacity=if x<=.55 then .8*motion.sample(motion.ease,x/.55) else .8-.55*motion.sample(motion.ease,(x-.55)/.45)
            local size=(1+i%2)*motion.sample(motion.ease,x)
            dot.BackgroundTransparency=1-opacity*alpha;dot.Size=UDim2.fromOffset(size,size)
        end
        beam.Size=UDim2.fromOffset((width*.8+48)*values[15],49)
        beam.ImageTransparency=1-values[14]*alpha
        local opacity,scale,blur=values[11]*alpha,values[12],values[13]
        local font=math.clamp(width*.09,42,112)/112
        local h=64.4*font
        logo(-.5*scale,-18.5*scale,font*scale,opacity,blur)
        brow(0,(-17.5-h-27)*scale,scale,opacity,blur)
        state(0,(-17.5+h+32)*scale,scale,t<2.9 and opacity or 0,blur)
        ready(0,(-17.5+h+32)*scale,scale,t>=2.9 and opacity or 0,blur)
        track.Size=UDim2.fromOffset(160*scale,2*scale)
        track.Position=UDim2.new(.5,0,.5,(h+36)*scale)
        local progress=values[16]
        local soft=blur>=.4 and progress>.99
        track.BackgroundTransparency=1-opacity*24/255
        fill.Size=UDim2.fromScale(progress,1)
        fill.BackgroundTransparency=soft and 1 or 1-opacity
        blurBar.Visible=soft
        if soft then
            local closest=1
            for i=2,#radii do
                if math.abs(radii[i]-blur)<math.abs(radii[closest]-blur) then closest=i end
            end
            blurBar.Position=track.Position
            blurBar.Size=UDim2.fromOffset(192*scale,32*scale)
            blurBar.ImageRectOffset=Vector2.new(0,(closest-1)*32)
            blurBar.ImageTransparency=1-opacity
        end
    end
end
return Intro
