local env = assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/Iyorie/noxus-awakening/refs/heads/main/Source/Environment.luau")))().new(script)
local ok, err = xpcall(function()
    assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/Iyorie/noxus-awakening/refs/heads/main/Source/Interface.luau")))()(env,script)
end,debug.traceback)
if not ok then
    env:destroy()
    local gui = env.PlayerGui:FindFirstChild("NoxusAwakening")
    if gui then gui:Destroy() end
    error(err)
end
