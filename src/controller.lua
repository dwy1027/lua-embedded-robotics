-- L0: deterministic model with virtual time and a simulated distance sensor.
local M = {}
local Controller = {}; Controller.__index = Controller
function M.new(opts)
    opts = opts or {}
    local c = setmetatable({state='IDLE', safety=opts.safety or 10,
        timeout=opts.timeout or 7, speed=opts.speed or 10, moved=0,
        blocked_time=0, angle=0, scan_index=0,
        scan_angles={15,30,45,60,75,90,-15,-30,-45,-60,-75,-90}}, Controller)
    assert(c.safety > 0 and c.timeout > 0 and c.speed > 0)
    return c
end
function Controller:start(go)
    assert(self.state == 'IDLE', 'controller busy')
    self.go, self.moved, self.blocked_time = go, 0, 0
    self.angle = (self.angle + go.angle) % 360
    self.state = 'MOVING'
end
function Controller:halt()
    self.state, self.scan_index = 'IDLE', 0
    return 'D HALTED'
end
function Controller:tick(dt, clearance)
    assert(dt > 0 and clearance >= 0)
    if self.state ~= 'MOVING' and self.state ~= 'BLOCKED' then return nil end
    local remaining = self.go.distance - self.moved
    if remaining <= 1e-9 then self.state='IDLE'; return 'D GO OK' end
    if clearance < self.safety then
        self.state = 'BLOCKED'; self.blocked_time = self.blocked_time + dt
        if self.blocked_time >= self.timeout then
            self.state = 'IDLE'
            return require('src.protocol').blocked(remaining)
        end
        return nil
    end
    self.state, self.blocked_time = 'MOVING', 0
    self.moved = math.min(self.go.distance, self.moved + self.speed * dt)
    if self.moved >= self.go.distance then self.state='IDLE'; return 'D GO OK' end
end
function Controller:lidar(read_distance)
    assert(self.state == 'IDLE', 'controller busy')
    self.state, self.scan_index = 'SCANNING', 0
    return self:resume(read_distance)
end
function Controller:resume(read_distance)
    assert(self.state == 'SCANNING', 'no scan in progress')
    self.scan_index = self.scan_index + 1
    local a = self.scan_angles[self.scan_index]
    if not a then self.state, self.scan_index = 'IDLE', 0; return {angle=0, done=true} end
    return {angle=a, distance=read_distance(a), done=false}
end
return M
