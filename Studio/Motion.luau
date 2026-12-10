-- Cubic Bezier timing for the curves in the source CSS.
local Motion = {}
Motion.enter = {.22,1,.36,1}
Motion.transition = {.65,0,.35,1}
Motion.flight = {.6,0,.2,1}
Motion.ease = {.25,.1,.25,1}
Motion.inOut = {.42,0,.58,1}
function Motion.sample(curve,t)
    if t<=0 then return 0 end
    if t>=1 then return 1 end
    local low,high=0,1
    for _=1,16 do
        local m=(low+high)*.5
        local n=1-m
        local x=3*n*n*m*curve[1]+3*n*m*m*curve[3]+m*m*m
        if x<t then low=m else high=m end
    end
    local m=(low+high)*.5
    local n=1-m
    return 3*n*n*m*curve[2]+3*n*m*m*curve[4]+m*m*m
end
function Motion.bind(env)
    local pending={}
    env:connect(env.Run.RenderStepped,function()
        local now=env.elapsed()
        for i=#pending,1,-1 do
            local job=pending[i]
            if not job.target.Parent then table.remove(pending,i);continue end
            local t=(now-job.start)/job.seconds
            if t>=0 then
                job.update(Motion.sample(job.curve,t))
                if t>=1 then
                    table.remove(pending,i)
                    if job.done then job.done() end
                end
            end
        end
    end)
    return function(target,seconds,delay,curve,update,done)
        update(0)
        table.insert(pending,{target=target,seconds=seconds/env.Speed,start=env.elapsed()+delay/env.Speed,curve=curve,update=update,done=done})
    end
end
return Motion
