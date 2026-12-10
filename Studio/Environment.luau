-- Embedded textures are uploaded once and kept in a bounded cache between screens.
local Env = {}
Env.__index = Env

local IDLE_BYTES = 14 * 1024 * 1024
local WARM_FRAME_BUDGET = 0.002
local WARM_WORKERS = 3

function Env.new(owner)
    local self = setmetatable({}, Env)
    self.Speed = math.clamp(owner:GetAttribute("PlaybackSpeed") or 1, 0.25, 3)
    self.Input = game:GetService("UserInputService")
    self.Run = game:GetService("RunService")
    self.Tween = game:GetService("TweenService")
    self.PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    self.assets = owner:WaitForChild("Images")
    self.encoding = game:GetService("EncodingService")
    self.assetService = game:GetService("AssetService")
    self.contentProvider = game:GetService("ContentProvider")
    self.cache = {}
    self.prepared = {}
    self.static = {}
    self.ready = {}
    self.readyCount = 0
    self.staticCount = 0
    self.requested = {}
    self.connections = {}
    self.queue = {}
    self.queueHead = 1
    self.workers = 0
    self.elapsed = os.clock
    return self
end

function Env:connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(self.connections,c)
    return c
end

function Env:animate(item, seconds, properties, style)
    local t = self.Tween:Create(item,TweenInfo.new(seconds/self.Speed,style or Enum.EasingStyle.Quint,Enum.EasingDirection.Out),properties)
    t:Play()
    return t
end

local function assetUri(data)
    local id=data:GetAttribute("AssetId")
    if id and tostring(id)~="" then
        local value=tostring(id)
        return value:match("^rbxassetid://%d+$") and value or "rbxassetid://"..value
    end
end

function Env:imageSize(name)
    local data=assert(self.assets:FindFirstChild(name),"Missing Noxus image "..name)
    return Vector2.new(data.Width.Value,data.Height.Value)
end

function Env:trim(limit)
    local unused,bytes={},0
    for name,entry in self.cache do
        if entry.users==0 then
            table.insert(unused,{name=name,entry=entry})
            bytes+=entry.bytes
        end
    end
    if bytes<=limit then return end
    table.sort(unused,function(a,b) return a.entry.touched<b.entry.touched end)
    for _,candidate in unused do
        self.cache[candidate.name]=nil
        candidate.entry.image:Destroy()
        bytes-=candidate.entry.bytes
        if bytes<=limit then break end
    end
end

function Env:markReady(name)
    if self.closed or self.ready[name] then return end
    self.ready[name]=true
    self.readyCount+=1
    if self.metrics then self.metrics:SetAttribute("AssetsPreloaded",self.readyCount) end
end

function Env:compressed(name,data)
    local packed=self.prepared[name]
    if not packed then
        packed=self.encoding:Base64Decode(buffer.fromstring(table.concat(require(data.Pixels))))
        self.prepared[name]=packed
    end
    self:markReady(name)
    return packed
end

function Env:getTexture(name,data)
    local cached=self.cache[name]
    if cached then cached.touched=self.elapsed();return cached end
    local size=Vector2.new(data.Width.Value,data.Height.Value)
    local image=self.assetService:CreateEditableImage({Size=size})
    if not image then
        self:trim(0)
        image=self.assetService:CreateEditableImage({Size=size})
    end
    if not image then return nil end
    local ok,err=pcall(function()
        local compressed=self:compressed(name,data)
        local pixels=self.encoding:DecompressBuffer(compressed,Enum.CompressionAlgorithm.Zstd)
        image:WritePixelsBuffer(Vector2.zero,size,pixels)
    end)
    if not ok then image:Destroy();error(err) end
    cached={image=image,content=Content.fromObject(image),users=0,touched=self.elapsed(),bytes=size.X*size.Y*4}
    self.cache[name]=cached
    return cached
end

function Env:paint(item,name)
    local data=assert(self.assets:FindFirstChild(name),"Missing Noxus image "..name)
    local uri=assetUri(data)
    if uri then item.Image=uri;return end
    if self.static[name] and not self.cache[name] then
        item.ImageContent=self.static[name]
        return
    end
    local entry=assert(self:getTexture(name,data),"Image memory unavailable for "..name)
    item.ImageContent=entry.content
    entry.users+=1
    item.Destroying:Once(function()
        entry.users-=1
        entry.touched=self.elapsed()
        if not self.closed and entry.users==0 then self:trim(IDLE_BYTES) end
    end)
end

-- Prefetch the next screens after startup. Visible navigation can always use
-- the same cache immediately, independently of the order of pending items.
function Env:preload(names)
    local hosted,hostedNames={},{}
    for _,name in names do
        local data=self.assets:FindFirstChild(name)
        if not data then continue end
        local uri=assetUri(data)
        if uri then
            if not self.requested[uri] then
                self.requested[uri]=true
                hostedNames[uri]=name
                table.insert(hosted,uri)
            end
        elseif not self.static[name] and not self.requested[name] then
            self.requested[name]=true
            table.insert(self.queue,name)
        end
    end
    if #hosted>0 then
        task.spawn(function()
            local ok,err=pcall(self.contentProvider.PreloadAsync,self.contentProvider,hosted,function(uri,status)
                if status==Enum.AssetFetchStatus.Success and hostedNames[uri] then
                    self:markReady(hostedNames[uri])
                else
                    self.requested[uri]=nil
                end
            end)
            if not ok then
                for _,uri in hosted do self.requested[uri]=nil end
                warn("Noxus asset preload: "..tostring(err))
            end
        end)
    end
    if self.workers>0 or #self.queue==0 then return end
    self.workers=WARM_WORKERS
    for _=1,WARM_WORKERS do
        task.defer(function()
            local frameStart=self.elapsed()
            while not self.closed and self.queueHead<=#self.queue do
                local name=self.queue[self.queueHead]
                self.queueHead+=1
                local data=self.assets:FindFirstChild(name)
                if data then
                    local ok,err=pcall(self.warmTexture,self,name,data)
                    if not ok then warn("Noxus texture preload: "..tostring(err)) end
                end
                self.requested[name]=nil
                if self.metrics and not self.closed then
                    self.metrics:SetAttribute("AssetsPreloaded",self.readyCount)
                    self.metrics:SetAttribute("TexturesPrewarmed",self.staticCount)
                end
                self:trim(IDLE_BYTES)
                if not self.closed and self.elapsed()-frameStart>=WARM_FRAME_BUDGET then
                    self.Run.Heartbeat:Wait()
                    frameStart=self.elapsed()
                end
            end
            self.workers-=1
            if self.workers==0 then
                table.clear(self.queue)
                self.queueHead=1
            end
        end)
    end
end

function Env:warmTexture(name,data)
    self:compressed(name,data)
    if self.static[name] or self.opaqueUnsupported then return end
    local entry=self:getTexture(name,data)
    if not entry then return end
    -- Keep the backing object alive across the asynchronous conversion.
    entry.users+=1
    local converted,result,content=pcall(
        self.assetService.CreateDataModelContentAsync,self.assetService,entry.content)
    entry.users-=1
    if self.closed then return end
    if not converted then
        self.opaqueUnsupported=true
        return
    end
    if result~=Enum.CreateContentResult.Success then return end
    self.static[name]=content
    self.staticCount+=1
    if entry.users==0 and self.cache[name]==entry then
        self.cache[name]=nil
        entry.image:Destroy()
    end
end

function Env:destroy()
    self.closed=true
    for _,c in self.connections do c:Disconnect() end
    table.clear(self.connections)
    for _,entry in self.cache do entry.image:Destroy() end
    table.clear(self.cache)
    table.clear(self.static)
    table.clear(self.prepared)
end
return Env
