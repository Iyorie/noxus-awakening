-- Embedded textures are uploaded once and kept in a bounded cache between screens.
local Env = {}
Env.__index = Env

-- Artwork packs are immutable base64 data. They contain no Luau.
local ART_ROOT="https://raw.githubusercontent.com/Iyorie/noxus-awakening/main/Source/Artwork/"
local assetInfo={
    Art_abr={width=930,height=524,file="games-2-90bf5660974b.txt",start=1,length=169564},
    Art_cam={width=930,height=524,file="games-2-90bf5660974b.txt",start=169565,length=155596},
    Art_doors={width=930,height=524,file="games-7-17c56885b310.txt",start=1,length=163840},
    Art_egg={width=930,height=524,file="games-1-76957ede4db2.txt",start=1,length=165212},
    Art_gaku={width=930,height=524,file="games-7-17c56885b310.txt",start=163841,length=154220},
    Art_jjs={width=930,height=524,file="games-5-a2039273a084.txt",start=1,length=160468},
    Art_kom={width=930,height=524,file="games-4-bbe16045b3b4.txt",start=1,length=159768},
    Art_kuran={width=930,height=524,file="games-6-b701cff77791.txt",start=1,length=154248},
    Art_nights={width=930,height=524,file="games-0-eb54405897bc.txt",start=1,length=169472},
    Art_null={width=930,height=524,file="games-5-a2039273a084.txt",start=160469,length=169472},
    Art_psy={width=930,height=524,file="home-f652096a4a5f.txt",start=1,length=166384},
    Art_rhythm={width=930,height=524,file="games-6-b701cff77791.txt",start=154249,length=172092},
    Art_rivals={width=930,height=524,file="games-1-76957ede4db2.txt",start=165213,length=163744},
    Art_shima={width=930,height=524,file="games-0-eb54405897bc.txt",start=169473,length=161256},
    Art_shin={width=930,height=524,file="games-3-fff3530d2aa7.txt",start=1,length=158820},
    Art_town={width=930,height=524,file="games-3-fff3530d2aa7.txt",start=158821,length=163216},
    Bg_abr={width=975,height=587,file="games-2-90bf5660974b.txt",start=325161,length=465464},
    Bg_cam={width=975,height=587,file="games-2-90bf5660974b.txt",start=790625,length=443436},
    Bg_doors={width=975,height=587,file="games-7-17c56885b310.txt",start=318061,length=459044},
    Bg_egg={width=975,height=587,file="games-1-76957ede4db2.txt",start=328957,length=457088},
    Bg_gaku={width=975,height=587,file="games-7-17c56885b310.txt",start=777105,length=447940},
    Bg_jjs={width=975,height=587,file="games-5-a2039273a084.txt",start=329941,length=456632},
    Bg_kom={width=975,height=587,file="games-4-bbe16045b3b4.txt",start=159769,length=455548},
    Bg_kuran={width=975,height=587,file="games-6-b701cff77791.txt",start=326341,length=442952},
    Bg_nights={width=975,height=587,file="games-0-eb54405897bc.txt",start=330729,length=470872},
    Bg_null={width=975,height=587,file="games-5-a2039273a084.txt",start=786573,length=470872},
    Bg_psy={width=975,height=587,file="home-f652096a4a5f.txt",start=166385,length=465384},
    Bg_rhythm={width=975,height=587,file="games-6-b701cff77791.txt",start=769293,length=459444},
    Bg_rivals={width=975,height=587,file="games-1-76957ede4db2.txt",start=786045,length=455332},
    Bg_shima={width=975,height=587,file="games-0-eb54405897bc.txt",start=801601,length=456348},
    Bg_shin={width=975,height=587,file="games-3-fff3530d2aa7.txt",start=322037,length=453184},
    Bg_town={width=975,height=587,file="games-3-fff3530d2aa7.txt",start=775221,length=459532},
    BootBar={width=192,height=256,file="intro-eac9337b2fc5.txt",start=1,length=5800},
    BootBeam={width=1024,height=41,file="intro-eac9337b2fc5.txt",start=5801,length=5152},
    BootBrow0={width=495,height=408,file="intro-eac9337b2fc5.txt",start=10953,length=37844},
    BootBrow1={width=495,height=408,file="intro-eac9337b2fc5.txt",start=48797,length=22816},
    BootLogo0={width=902,height=996,file="intro-eac9337b2fc5.txt",start=71613,length=721516},
    BootLogo1={width=902,height=996,file="intro-eac9337b2fc5.txt",start=793129,length=788828},
    BootNeb={width=1024,height=625,file="intro-eac9337b2fc5.txt",start=1581957,length=263408},
    BootOrbit0={width=1024,height=622,file="intro-eac9337b2fc5.txt",start=1845365,length=69688},
    BootOrbit1={width=901,height=552,file="intro-eac9337b2fc5.txt",start=1915053,length=60316},
    BootOrbit2={width=743,height=462,file="intro-eac9337b2fc5.txt",start=1975369,length=55292},
    BootReady0={width=495,height=408,file="intro-eac9337b2fc5.txt",start=2030661,length=36280},
    BootReady1={width=495,height=408,file="intro-eac9337b2fc5.txt",start=2066941,length=22388},
    BootSkip={width=236,height=78,file="intro-eac9337b2fc5.txt",start=2089329,length=2092},
    BootState0={width=495,height=408,file="intro-eac9337b2fc5.txt",start=2091421,length=45864},
    BootState1={width=495,height=408,file="intro-eac9337b2fc5.txt",start=2137285,length=25788},
    Glare={width=192,height=192,file="home-f652096a4a5f.txt",start=631769,length=3820},
    HeaderLeft={width=1018,height=104,file="home-f652096a4a5f.txt",start=635589,length=6940},
    HeaderRight={width=1018,height=104,file="home-f652096a4a5f.txt",start=642529,length=36476},
    HomeButton={width=135,height=65,file="universe-6695519f621c.txt",start=1,length=2888},
    MapPanel_abr={width=600,height=314,file="games-2-90bf5660974b.txt",start=1234061,length=28984},
    MapPanel_cam={width=600,height=314,file="games-2-90bf5660974b.txt",start=1263045,length=46980},
    MapPanel_doors={width=600,height=314,file="games-7-17c56885b310.txt",start=1225045,length=43344},
    MapPanel_egg={width=600,height=314,file="games-1-76957ede4db2.txt",start=1241377,length=35224},
    MapPanel_gaku={width=600,height=314,file="games-7-17c56885b310.txt",start=1268389,length=50400},
    MapPanel_jjs={width=600,height=314,file="games-5-a2039273a084.txt",start=1257445,length=33776},
    MapPanel_kom={width=600,height=314,file="games-4-bbe16045b3b4.txt",start=615317,length=53900},
    MapPanel_kuran={width=600,height=314,file="games-6-b701cff77791.txt",start=1228737,length=64580},
    MapPanel_nights={width=600,height=314,file="games-0-eb54405897bc.txt",start=1257949,length=32800},
    MapPanel_null={width=600,height=314,file="games-5-a2039273a084.txt",start=1291221,length=56448},
    MapPanel_psy={width=600,height=314,file="universe-6695519f621c.txt",start=2889,length=54688},
    MapPanel_rhythm={width=600,height=314,file="games-6-b701cff77791.txt",start=1293317,length=46688},
    MapPanel_rivals={width=600,height=314,file="games-1-76957ede4db2.txt",start=1276601,length=30408},
    MapPanel_shima={width=600,height=314,file="games-0-eb54405897bc.txt",start=1290749,length=38404},
    MapPanel_shin={width=600,height=314,file="games-3-fff3530d2aa7.txt",start=1234753,length=33860},
    MapPanel_town={width=600,height=314,file="games-3-fff3530d2aa7.txt",start=1268613,length=33396},
    Next={width=72,height=74,file="universe-6695519f621c.txt",start=57577,length=1740},
    Orbit1={width=800,height=460,file="home-f652096a4a5f.txt",start=679005,length=2360},
    Orbit2={width=800,height=460,file="home-f652096a4a5f.txt",start=681365,length=2764},
    Outer={width=1024,height=625,file="home-f652096a4a5f.txt",start=684129,length=3360},
    Panel_abr={width=747,height=950,file="games-2-90bf5660974b.txt",start=1310025,length=147680},
    Panel_cam={width=747,height=950,file="games-2-90bf5660974b.txt",start=1457705,length=163844},
    Panel_doors={width=747,height=950,file="games-7-17c56885b310.txt",start=1318789,length=151436},
    Panel_egg={width=747,height=950,file="games-1-76957ede4db2.txt",start=1307009,length=158084},
    Panel_gaku={width=747,height=950,file="games-7-17c56885b310.txt",start=1470225,length=156456},
    Panel_jjs={width=747,height=950,file="games-5-a2039273a084.txt",start=1347669,length=154344},
    Panel_kom={width=747,height=950,file="games-4-bbe16045b3b4.txt",start=669217,length=155428},
    Panel_kuran={width=747,height=950,file="games-6-b701cff77791.txt",start=1340005,length=161940},
    Panel_nights={width=747,height=950,file="games-0-eb54405897bc.txt",start=1329153,length=157772},
    Panel_null={width=747,height=950,file="games-5-a2039273a084.txt",start=1502013,length=157736},
    Panel_psy={width=747,height=950,file="home-f652096a4a5f.txt",start=687489,length=201668},
    Panel_rhythm={width=747,height=950,file="games-6-b701cff77791.txt",start=1501945,length=161956},
    Panel_rivals={width=747,height=950,file="games-1-76957ede4db2.txt",start=1465093,length=157612},
    Panel_shima={width=747,height=950,file="games-0-eb54405897bc.txt",start=1486925,length=164820},
    Panel_shin={width=747,height=950,file="games-3-fff3530d2aa7.txt",start=1302009,length=173584},
    Panel_town={width=747,height=950,file="games-3-fff3530d2aa7.txt",start=1475593,length=156668},
    Prev={width=72,height=74,file="universe-6695519f621c.txt",start=59317,length=5828},
    SettingsPanel={width=645,height=930,file="universe-6695519f621c.txt",start=65145,length=53496},
    Thumb_abr={width=200,height=114,file="universe-6695519f621c.txt",start=118641,length=29312},
    Thumb_cam={width=320,height=182,file="universe-6695519f621c.txt",start=147953,length=50296},
    Thumb_doors={width=250,height=142,file="universe-6695519f621c.txt",start=198249,length=40160},
    Thumb_egg={width=260,height=148,file="universe-6695519f621c.txt",start=238409,length=42880},
    Thumb_gaku={width=286,height=162,file="universe-6695519f621c.txt",start=281289,length=42584},
    Thumb_jjs={width=224,height=126,file="universe-6695519f621c.txt",start=323873,length=30376},
    Thumb_kom={width=220,height=126,file="universe-6695519f621c.txt",start=354249,length=29972},
    Thumb_kuran={width=304,height=172,file="universe-6695519f621c.txt",start=384221,length=46680},
    Thumb_nights={width=240,height=136,file="universe-6695519f621c.txt",start=430901,length=35160},
    Thumb_null={width=292,height=166,file="universe-6695519f621c.txt",start=466061,length=51540},
    Thumb_psy={width=456,height=258,file="universe-6695519f621c.txt",start=517601,length=96684},
    Thumb_rhythm={width=350,height=198,file="universe-6695519f621c.txt",start=614285,length=67740},
    Thumb_rivals={width=240,height=136,file="universe-6695519f621c.txt",start=682025,length=34160},
    Thumb_shima={width=344,height=194,file="universe-6695519f621c.txt",start=716185,length=56256},
    Thumb_shin={width=336,height=192,file="universe-6695519f621c.txt",start=772441,length=59928},
    Thumb_town={width=250,height=144,file="universe-6695519f621c.txt",start=832369,length=39416},
    UniverseButton={width=161,height=65,file="home-f652096a4a5f.txt",start=889157,length=3552},
    Wordmark={width=137,height=34,file="home-f652096a4a5f.txt",start=892709,length=2172},
    WordmarkGlow={width=137,height=34,file="home-f652096a4a5f.txt",start=894881,length=5804},
    WordmarkMask={width=137,height=34,file="home-f652096a4a5f.txt",start=900685,length=1760},
}
local packLengths={
    ["games-0-eb54405897bc.txt"]=1651744,
    ["games-1-76957ede4db2.txt"]=1622704,
    ["games-2-90bf5660974b.txt"]=1621548,
    ["games-3-fff3530d2aa7.txt"]=1632260,
    ["games-4-bbe16045b3b4.txt"]=824644,
    ["games-5-a2039273a084.txt"]=1659748,
    ["games-6-b701cff77791.txt"]=1663900,
    ["games-7-17c56885b310.txt"]=1626680,
    ["home-f652096a4a5f.txt"]=902444,
    ["intro-eac9337b2fc5.txt"]=2163072,
    ["universe-6695519f621c.txt"]=871784,
}
local IDLE_BYTES = 14 * 1024 * 1024
local WARM_FRAME_BUDGET = 0.002
local WARM_WORKERS = 3

function Env.new(owner,readArtwork)
    if typeof(owner)~="Instance" then owner=nil end
    local self = setmetatable({}, Env)
    self.Speed = math.clamp((owner and owner:GetAttribute("PlaybackSpeed")) or 1, 0.25, 3)
    self.Input = game:GetService("UserInputService")
    self.Run = game:GetService("RunService")
    self.Tween = game:GetService("TweenService")
    self.PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    self.assets = owner and owner:FindFirstChild("Images")
    self.readArtwork = readArtwork or function(file) return game:HttpGet(ART_ROOT..file) end
    self.packs = {}
    self.inflight = {}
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
    task.defer(function()
        if self.closed then return end
        for _,name in {"BootNeb","Outer"} do
            if not (self.assets and self.assets:FindFirstChild(name)) then
                task.spawn(function() pcall(self.readPack,self,assetInfo[name].file) end)
            end
        end
    end)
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

function Env:describe(name)
    local data=self.assets and self.assets:FindFirstChild(name)
    local reference=assetInfo[name]
    if not data then return reference end
    local id=data:GetAttribute("AssetId")
    if id and tostring(id)~="" then
        local value=tostring(id)
        return {width=data.Width.Value,height=data.Height.Value,
            uri=value:match("^rbxassetid://%d+$") and value or "rbxassetid://"..value}
    end
    if reference then return reference end
    return {width=data.Width.Value,height=data.Height.Value,pixels=data.Pixels}
end

function Env:imageNames()
    local names={}
    for name in assetInfo do table.insert(names,name) end
    return names
end

function Env:imageSize(name)
    local data=assert(self:describe(name),"Missing Noxus image "..name)
    return Vector2.new(data.width,data.height)
end

function Env:readPack(file)
    local contents=self.packs[file]
    if contents then return contents end
    local current=self.inflight[file]
    if current then
        current.done.Event:Wait()
        assert(current.body,current.problem)
        return current.body
    end
    current={done=Instance.new("BindableEvent")}
    self.inflight[file]=current
    local ok,result=pcall(self.readArtwork,file)
    if ok and type(result)=="string" and #result==packLengths[file] and not result:find("[^A-Za-z0-9+/=]") then
        current.body=result
        if not self.closed then self.packs[file]=result end
    else
        current.problem="Unable to read Noxus artwork pack "..file
    end
    self.inflight[file]=nil
    current.done:Fire()
    task.defer(current.done.Destroy,current.done)
    assert(current.body,current.problem)
    return current.body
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
        local encoded
        if data.pixels then
            encoded=table.concat(require(data.pixels))
        else
            local body=self:readPack(data.file)
            encoded=body:sub(data.start,data.start+data.length-1)
        end
        packed=self.encoding:Base64Decode(buffer.fromstring(encoded))
        self.prepared[name]=packed
    end
    self:markReady(name)
    return packed
end

function Env:getTexture(name,data)
    local cached=self.cache[name]
    if cached then cached.touched=self.elapsed();return cached end
    local compressed=self:compressed(name,data)
    if self.closed then return nil end
    cached=self.cache[name]
    if cached then cached.touched=self.elapsed();return cached end
    local size=Vector2.new(data.width,data.height)
    local image=self.assetService:CreateEditableImage({Size=size})
    if not image then
        self:trim(0)
        image=self.assetService:CreateEditableImage({Size=size})
    end
    if not image then return nil end
    local ok,err=pcall(function()
        local pixels=self.encoding:DecompressBuffer(compressed,Enum.CompressionAlgorithm.Zstd)
        image:WritePixelsBuffer(Vector2.zero,size,pixels)
    end)
    if not ok then image:Destroy();error(err) end
    cached={image=image,content=Content.fromObject(image),users=0,touched=self.elapsed(),bytes=size.X*size.Y*4}
    self.cache[name]=cached
    return cached
end

function Env:paint(item,name)
    local data=assert(self:describe(name),"Missing Noxus image "..name)
    local uri=data.uri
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
        local data=self:describe(name)
        if not data then continue end
        local uri=data.uri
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
                local data=self:describe(name)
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
    table.clear(self.packs)
end
return Env
