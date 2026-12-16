-- L2: reverse the traversed segments and optionally attempt a predefined route.
local protocol = require('src.protocol')
local follower = require('src.path_follower')
local M = {}
function M.reverse_path(path, index, movement)
    assert(index >= 1 and index <= #path and index % 1 == 0)
    assert(movement >= 0 and movement <= path[index].distance)
    local rev = {protocol.go(90, 0), protocol.go(90, movement)}
    for j = index, 2, -1 do
        rev[#rev+1] = protocol.go(-path[j].angle, path[j-1].distance)
    end
    -- Restore original heading; zero-distance final turns are valid.
    rev[#rev+1] = protocol.go(-path[1].angle, 0)
    rev[#rev+1] = protocol.go(90, 0)
    rev[#rev+1] = protocol.go(90, 0)
    return rev
end
function M.navigate(controller, main, alternative, sensor, dt)
    local events = {}
    local function run(label, path)
        local result = follower.follow(controller, path, function(i, moved, tick)
            return sensor(label, i, moved, tick)
        end, dt)
        events[#events+1] = {phase=label, result=result}
        return result
    end
    local primary = run('main', main)
    if primary.status == 'OK' then return {status='OK', events=events} end
    if primary.status ~= 'KO' then return {status='ERROR', events=events} end
    local back = run('reverse', M.reverse_path(main, primary.index, primary.movement))
    if back.status ~= 'OK' then return {status='RECOVERY_FAILED', events=events} end
    if not alternative then return {status='RETURNED', events=events} end
    local alt = run('alternative', alternative)
    return {status=alt.status == 'OK' and 'OK' or 'ALTERNATIVE_FAILED', events=events}
end
return M
