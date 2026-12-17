-- L0 Open-loop control of UABotet
-- By:      Lluis Ribas-Xirgo
--          Universitat Autonoma de Barcelona
-- Date:    September 2023
-- License: Creative Commons, BY-SA = attribution, share-alike
--          [https://creativecommons.org/licenses/by-sa/4.0/]

-- L0 Main
-- By:      Lluis Ribas-Xirgo
--          Universitat Autonoma de Barcelona
-- Date:    September 2023
-- License: Creative Commons, BY-SA = attribution, share-alike
--          [https://creativecommons.org/licenses/by-sa/4.0/]

-- L0 UI interface
L0_UI = {}
L0_UI.xml = [[
  <ui title="L0 User Interface" resizable="true"
      style="background-color:lightBlue"
  >
    <group layout="hbox" flat="true">
    <group layout="vbox" flat="true">
    <group layout="hbox" flat="true">
    <label text="Angle" />
    <edit	id="110" value="0"
      on-editing-finished="L0_UI.updateAtext"
      style="background-color:white"
    />
    <label text="deg" />
    </group>
    <hslider id="115" minimum="-90" maximum="90" value="0" 
      tick-interval="10" tick-position="below" on-change="L0_UI.updateAslider" />
    <group layout="hbox" flat="true">
    <label text="Distance" />
    <edit	id="120" value="0"
      on-editing-finished="L0_UI.updateDtext"
      style="background-color:white"
    />
    <label text="cm" />
    </group>        
    <hslider id="125" minimum="0" maximum="255" value="0" 
      tick-interval="10" tick-position="below" on-change="L0_UI.updateDslider" />
    <group layout="hbox" flat="true">
    <button id="1" text="GO" style="background-color:lightGreen"
      on-click="L0_UI.GO" />
    <button id="4" text="HALT" style="background-color:red"
      on-click="L0_UI.HALT" />
    </group>
    <group layout="hbox" flat="true">
    <button id="2" text="LIDAR" style="background-color:lightGreen"
      on-click="L0_UI.LIDAR" />
    <button id="3" text="RESUME" style="background-color:lightGreen"
      on-click="L0_UI.RESUME" />
    </group>
    </group>

    <group layout="vbox" flat="true">
    <label text="From L0: "/>
    <text-browser id="40" text="..."
       html="false" read-only="true" style="align:left"
    />
    <!--tree id="40" show-header="false" style="align:left">
      <row> <item> ... </item> </row>
    </tree-->
    </group>

    </group>
  </ui>
]]
if sim then
  L0_UI.handle = simUI.create(L0_UI.xml)
  simUI.setPosition(L0_UI.handle, 50, 450)
end -- if
L0_UI.angle = 0
L0_UI.radius = 0
L0_UI.C = nil
L0_UI.L0msg = "..."
L0_UI.updateAtext = function(uiHandle, id, newValue)
  local angle = tonumber(newValue)
  if angle then
    if angle < -90 then angle = -90 end
    if angle > 90 then angle = 90 end
    L0_UI.angle = angle
    simUI.setSliderValue(uiHandle, 115, angle)
  else
    angle = L0_UI.angle
  end
  simUI.setEditValue(uiHandle, 110, string.format("%d", angle))
end
L0_UI.updateAslider = function(uiHandle, id, newValue)
  L0_UI.angle = newValue
  simUI.setEditValue(uiHandle, 110, string.format("%d", newValue))
end
L0_UI.updateDtext = function(uiHandle, id, newValue)
  local radius = tonumber(newValue)
  if radius then
    if radius < 0 then radius = 0 end
    if radius > 255 then radius = 255 end
    L0_UI.radius = radius
    simUI.setSliderValue(uiHandle, 125, radius)
  else
    radius = L0_UI.radius
  end
  simUI.setEditValue(uiHandle, 120, string.format("%d", radius))
end
L0_UI.updateDslider = function(uiHandle, id, newValue)
  L0_UI.radius = newValue
  simUI.setEditValue(uiHandle, 120, string.format("%d", newValue))
end
L0_UI.GO = function(uiHandle, id)
  L0_UI.C = string.format("1 %d %d", L0_UI.angle, L0_UI.radius)
end
L0_UI.HALT = function(uiHandle, id) L0_UI.C = "4" end
L0_UI.LIDAR = function(uiHandle, id) L0_UI.C = "2" end
L0_UI.RESUME = function(uiHandle, id) L0_UI.C = "3" end
L0_UI.setA = function(self, angle)
  if angle then
    if angle < -90 then angle = -90 end
    if angle > 90 then angle = 90 end
    self.angle = angle
    simUI.setEditValue(self.handle, 110, string.format("%d", angle))
    simUI.setSliderValue(self.handle, 115, angle)
  end
end
L0_UI.setD = function(self, radius)
  if radius then
    if radius < 0 then radius = 0 end
    if radius > 255 then radius = 255 end
    self.radius = radius
    simUI.setEditValue(self.handle, 120, string.format("%d", radius))
    simUI.setSliderValue(self.handle, 125, radius)
  end
end
L0_UI.getC = function(self)
  local C = self.C
  self.C = nil
  return C
end
L0_UI.appendM = function(self, M)
  self.L0msg = M..'\n'..self.L0msg
  simUI.setText(self.handle, 40, self.L0msg)
end


-- Reconstructed controller, December 2026; simulation only.
-- Original course UI by Lluis Ribas-Xirgo, UAB, CC BY-SA 4.0.
local hasLidar = false
local hasScan = false
L0Main = {}
function L0Main:init()
  self.V, self.W = 2.925, 31.85
  self.safetyDist, self.timeout = 10, 7
  self.C = {15,30,45,60,75,90,40,0,-15,-30,-45,-60,-75,-90,-40,360}
  self.I, self.T, self.Q, self.u = {0,0,0}, 0, 0, false
  for _,k in ipairs({'state','B','A','S','L','R','M','P','g','J'}) do self[k]={curr=0,next=0} end
  self.state.curr,self.state.next,self.state.prev = 'LISTEN','LISTEN','NONE'
  self.M.curr,self.M.next = nil,nil
  self.g.curr,self.g.next = false,false
  self.lastTime = nil
end
function L0Main:forward()
  for _,k in ipairs({'state','B','A','S','L','R','M','P','g','J'}) do self[k].curr=self[k].next end
end
function L0Main:read_inputs(D,u)
  local c=L0_UI:getC()
  if sim then self.T=sim.getSimulationTime() else
    io.write('Time [s] (empty = +0.2): '); self.T=tonumber(io.read()) or self.T+0.2
    io.write('Command: '); c=io.read()
  end
  self.I={0,0,0}
  if c==nil and not sim then self.I={-1} elseif c and #c>0 then
    self.I={}; for v in c:gmatch('-?%d+') do self.I[#self.I+1]=tonumber(v) end
    self.I[1]=self.I[1] or -2
  end
  self.Q,self.u=tonumber(D) or 0,u==true
end
function L0Main:monitor()
  local out=println or print
  out(string.format('L0Main: state=%s M=%s',self.state.curr,tostring(self.M.curr)))
  out(string.format(' A=%d S=%d L=%d R=%d Q=%d P=%d u=%s',math.floor(self.A.curr),math.floor(self.S.curr),self.L.curr,self.R.curr,math.floor(self.Q),self.P.curr,tostring(self.u)))
end
function L0Main:cmonitor()
  if self.state.prev~=self.state.curr then self.state.prev=self.state.curr; self:monitor() end
end
function L0Main:write_outputs()
  if sim then
    if self.M.curr then L0_UI:appendM(self.M.curr) end
    sim.setInt32Signal('DC_left',self.L.curr); sim.setInt32Signal('DC_right',self.R.curr)
  else self:monitor() end
end
function L0Main:get_target() return self.P.curr end
function L0Main:get_request() return self.g.curr end
function L0Main:active() return self.state.curr~='STOP' end
function L0Main:step()
  local st,op=self.state.curr,self.I[1]
  local dt=self.lastTime and math.max(0,self.T-self.lastTime) or 0
  self.lastTime=self.T
  self.M.next=nil; self.g.next=false; self.state.next=st
  local function motors(l,r) self.L.next=l; self.R.next=r end
  local function finish(msg) motors(0,0); self.M.next=msg; self.state.next='LISTEN' end
  local function blocked() return hasLidar and self.Q>0 and self.Q<self.safetyDist end
  local function moveForward()
    if self.S.next<=0 then finish('D GO OK')
    elseif blocked() then motors(0,0); self.B.next=self.T; self.state.next='BLOCKED_ROBOT'; self.M.next=string.format('W BLOCKED, %d cm to go',math.ceil(self.S.next))
    else motors(100,100); self.state.next='FWD' end
  end
  local function request(angle,state) self.P.next=angle; self.g.next=true; self.state.next=state; motors(0,0); self.B.next=self.T end
  if op==-1 and not sim then self.state.next='STOP'; motors(0,0); return end
  if st=='LISTEN' then
    motors(0,0)
    if op==1 then
      local a,s=self.I[2],self.I[3]
      if not a or not s or math.abs(a)>90 or s<0 or s>255 then self.M.next='E GO - -'
      elseif a==0 and s==0 then self.M.next='E GO 0 0'
      else
        self.A.next,self.S.next,self.B.next=math.abs(a),s,self.T
        if a~=0 then local sign=a>0 and 1 or -1; motors(100*sign,-100*sign); self.state.next='TURN' else moveForward() end
      end
    elseif op==2 and hasScan then self.J.next=1; request(self.C[1],'LIDAR')
    elseif op==3 then self.M.next='E RESUME LISTEN?'
    elseif op==4 then self.M.next='E HALT LISTEN?'
    elseif op~=0 then self.M.next='E Invalid opcode' end
  elseif st=='TURN' then
    self.A.next=math.max(0,self.A.curr-dt*self.W)
    if op==4 then finish(string.format('D TURN HALTed, %d deg to go',math.ceil(self.A.next)))
    elseif self.A.next<=0 then moveForward()
    elseif op~=0 then self.M.next='W Ignored command ('..op..')' end
  elseif st=='FWD' then
    self.S.next=math.max(0,self.S.curr-dt*self.V)
    if op==4 then finish(string.format('D FWD HALTed, %d cm to go',math.ceil(self.S.next)))
    elseif self.S.next<=0 then finish('D GO OK')
    elseif blocked() then moveForward()
    elseif op~=0 then self.M.next='W Ignored command ('..op..')' end
  elseif st=='BLOCKED_ROBOT' then
    motors(0,0)
    if op==4 then finish(string.format('D BLOCKED HALTed, %d cm to go',math.ceil(self.S.curr)))
    elseif not blocked() then moveForward()
    elseif self.T-self.B.curr>=self.timeout then finish(string.format('D BLOCKED, %d cm to go',math.ceil(self.S.curr)))
    elseif op~=0 then self.M.next='W Ignored command ('..op..')' end
  elseif st=='LIDAR' then
    if op==4 then request(0,'LIDAR_RESET'); self.resetMessage='D LIDAR HALTed'
    elseif self.u and self.T>self.B.curr then self.M.next=string.format('D RAY %d %d',self.P.curr,self.Q); self.state.next='LIDAR_WAIT'
    elseif self.T-self.B.curr>5 then request(0,'LIDAR_RESET'); self.resetMessage='E LIDAR timeout' end
  elseif st=='LIDAR_WAIT' then
    if op==4 then request(0,'LIDAR_RESET'); self.resetMessage='D LIDAR HALTed'
    elseif op==3 then
      self.J.next=self.J.curr+1; local a=self.C[self.J.next]
      if not a or a==360 then request(0,'LIDAR_RESET'); self.resetMessage='D LIDAR OK' else request(a,'LIDAR') end
    elseif op~=0 then self.M.next='W Ignored command ('..op..')' end
  elseif st=='LIDAR_RESET' then
    if (self.u and self.T>self.B.curr) or self.T-self.B.curr>5 then finish(self.resetMessage or 'D LIDAR OK') end
  else motors(0,0); self.state.next='STOP' end
end

if not sim then
  L0Main:init()
  while L0Main:active() do L0Main:write_outputs(); L0Main:read_inputs(); L0Main:step(); L0Main:forward() end
end
