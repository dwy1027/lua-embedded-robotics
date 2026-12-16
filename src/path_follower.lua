-- L1: sequential command execution and structured status reporting.
local protocol = require('src.protocol')
local M = {}
function M.follow(controller, path, clearance, dt)
    dt = dt or 1
    assert(dt > 0)
    for i, go in ipairs(path) do
        controller:start(go)
        local ticks = 0
        local max_ticks = math.ceil(go.distance / (controller.speed * dt)) + math.ceil(controller.timeout / dt) + 2
        -- Repeated transient blocks can take longer than one timeout; bound this demo.
        local guard = max_ticks * 20
        while ticks < guard do
            ticks = ticks + 1
            local msg = controller:tick(dt, clearance(i, controller.moved, ticks))
            if msg == 'D GO OK' then break end
            if msg then
                local remaining = assert(protocol.parse_blocked(msg), 'unexpected L0 reply')
                return {status='KO', index=i, movement=controller.moved, message=('KO %d %g'):format(i, controller.moved), remaining=remaining}
            end
        end
        if controller.state ~= 'IDLE' then controller:halt(); return {status='ERROR', message='simulation guard reached'} end
    end
    return {status='OK', message='OK'}
end
return M
