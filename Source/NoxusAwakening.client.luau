local env = require(script.Environment).new(script)
local ok, err = xpcall(function()
    require(script.Interface)(env,script)
end,debug.traceback)
if not ok then
    env:destroy()
    local gui = env.PlayerGui:FindFirstChild("NoxusAwakening")
    if gui then gui:Destroy() end
    error(err)
end
