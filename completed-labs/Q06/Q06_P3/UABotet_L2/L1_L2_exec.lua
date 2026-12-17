-- SYSTEM EXECUTION SIMULATOR
-- (C) 2023 Lluís Ribas-Xirgo, Univ. Autònoma de Barcelona

local me = sim.getObject("..")
local myname = sim.getObjectAlias(me, -1)

Navigator = require(myname.."\\L2_Navigator")
PathFollower = require(myname.."\\L1_PathFollower")

local exec = {
  dT    = 0.05, -- 50 ms
  sT    = {},   -- simulated time
  C     = {},   -- Cycle
  X     = {},   -- eXternal operation or changes
  state = {}
}

exec.start = function(self)
  self.dT = sim.getSimulationTimeStep()
  self.sT.next = 0; self.C.next = 0; self.X.next = true; self.state.next = "BEGIN"
end -- start

exec.act = function(self)
  self.sT.curr = self.sT.next; self.C.curr = self.C.next; self.X.curr = self.X.next; self.state.curr = self.state.next
  --println(string.format("# exec %.4fs [%04i] %s", self.sT.curr, self.C.curr, self.state.curr))
  if self.state.curr=="BEGIN" then
    PathFollower:init(); Navigator:init()
	-- println("ACT:BEGIN")
  elseif self.state.curr=="ACT" then
    PathFollower:cmonitor(); Navigator:cmonitor()
	-- println("ACT:ACT")
  elseif self.state.curr=="WAIT" then
    PathFollower:write_outputs(); Navigator:write_outputs()
	-- println("ACT:WAIT")
  elseif self.state.curr=="SENSE" then
    PathFollower:read_inputs(Navigator:get_Command())
    Navigator:read_inputs(PathFollower:get_Answer())
	-- println("ACT:SENSE")
  end -- else-if
end -- act

exec.plan = function(self)
  if self.state.curr=="BEGIN" then
    self.sT.next = 0; self.C.next = 0; self.X.next = true; self.state.next = "UPDATE"
	-- println("PLAN:BEGIN")
  elseif self.state.curr=="UPDATE" then
    self.X.next = PathFollower:forward()
    self.X.next = Navigator:forward() or self.X.next
    if self.X.curr then -- not steady (any change)
      self.state.next="ACT"
    else -- steady
      self.state.next="WAIT"
    end -- if
	-- println("PLAN:UPDATE")
  elseif self.state.curr=="ACT" then
    if self.X.curr then -- external output (some)
      self.state.next="WAIT"
    else -- no external output
      self.state.next="SENSE"
    end -- if
	-- println("PLAN:ACT")
  elseif self.state.curr=="WAIT" then
    self.sT.next = self.sT.curr + self.dT
    self.C.next = 0
    self.state.next="SENSE"
	-- println("PLAN:WAIT")
  elseif self.state.curr=="SENSE" then
    self.state.next="PLAN"
	-- println("PLAN:SENSE")
  elseif self.state.curr=="PLAN" then
    self.C.next = self.C.curr + 1
    self.X.next = PathFollower:step()
    self.X.next = Navigator:step() or self.X.next
    self.state.next="UPDATE"
	-- println("PLAN:PLAN")
  else -- error
  end -- if-else
end -- plan

exec.active = function(self)
  return PathFollower:active() and Navigator:active() or not self.state.curr
end

exec.wait = function(self)
  return self.state.curr=="WAIT"
end

exec.sys_init = function(self)
  self:start(); self:act()
end
exec.sys_actuation = function(self)
  Navigator:cmonitor()
  if self:active() and self:wait() then
    self:plan(); self:act()
  end -- if
end
exec.sys_sensing = function(self)
  while self:active() and not self:wait() do
    self:plan(); self:act()
  end -- while    
end

return exec