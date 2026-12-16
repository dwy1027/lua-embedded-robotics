-- Standalone demonstration protocol; not a CoppeliaSim hardware adapter.
local M = {}
function M.go(angle, distance)
    assert(type(angle) == 'number' and angle >= -180 and angle <= 180, 'invalid angle')
    assert(type(distance) == 'number' and distance >= 0 and distance < math.huge, 'invalid distance')
    return {angle = angle, distance = distance}
end
function M.parse_go(command)
    local a, d = command:match('^%s*1%s+([+-]?%d+%.?%d*)%s+(%d+%.?%d*)%s*$')
    assert(a and d, 'expected: 1 angle distance')
    return M.go(tonumber(a), tonumber(d))
end
function M.encode_go(go)
    return ('1 %g %g'):format(go.angle, go.distance)
end
function M.blocked(remaining)
    return ('D BLOCKED, %gcm to go'):format(remaining)
end
function M.parse_blocked(message)
    return tonumber(message:match('^D BLOCKED, (%d+%.?%d*)cm to go$'))
end
return M
