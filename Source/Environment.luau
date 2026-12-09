-- Runtime dependencies and author-configurable playback speed.
local Env = {}
Env.__index = Env

function Env.new(owner)
    local self = setmetatable({}, Env)
    self.Speed = math.clamp((owner and owner:GetAttribute("PlaybackSpeed")) or 1.12, 0.25, 3)
    self.Input = game:GetService("UserInputService")
    self.Run = game:GetService("RunService")
    self.Tween = game:GetService("TweenService")
    self.PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    self.assets = owner and owner:FindFirstChild("Images")
    self.encoding = game:GetService("EncodingService")
    self.assetService = game:GetService("AssetService")
    self.cache = {}
    self.connections = {}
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

-- The image provider accepts published Roblox IDs or the bundled lossless pixel data.
function Env:paint(item,name)
    local data = self.assets and self.assets:FindFirstChild(name)
    local id = data and data:GetAttribute("AssetId")
    if id and tostring(id) ~= "" then
        item.Image = "rbxassetid://"..tostring(id)
        return
    end
    local cached = self.cache[name]
    if not cached then
        local url = "https://raw.githubusercontent.com/Iyorie/noxus-awakening/refs/heads/main/Source/Pixels/" .. name .. ".luau"
        local chunks, width, height = assert(loadstring(game:HttpGet(url)))()
        local image = self.assetService:CreateEditableImage({Size=Vector2.new(width,height)})
        assert(image,"Image memory unavailable for "..name..". Set its AssetId to the imported PNG ID.")
        local compressed = self.encoding:Base64Decode(buffer.fromstring(table.concat(chunks)))
        local pixels = self.encoding:DecompressBuffer(compressed,Enum.CompressionAlgorithm.Zstd)
        image:WritePixelsBuffer(Vector2.zero,image.Size,pixels)
        cached = {image=image,users=0}
        self.cache[name] = cached
    end
    item.ImageContent = Content.fromObject(cached.image)
    cached.users += 1
    item.Destroying:Once(function()
        cached.users -= 1
        if cached.users == 0 and self.cache[name] == cached then
            self.cache[name] = nil
            cached.image:Destroy()
        end
    end)
end

function Env:destroy()
    for _,c in self.connections do c:Disconnect() end
    table.clear(self.connections)
end
return Env
