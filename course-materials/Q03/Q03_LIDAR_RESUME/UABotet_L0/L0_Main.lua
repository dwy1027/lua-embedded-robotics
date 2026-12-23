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

L0_UI.handle = simUI.create(L0_UI.xml)
simUI.setPosition(L0_UI.handle, 50, 450)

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
    simUI.setLabelText(self.handle, 110, string.format("%d", angle))
    simUI.setSliderValue(self.handle, 115, angle)
  end
end
L0_UI.setD = function(self, radius)
  if angle then
    if radius < 0 then radius = 0 end
    if radius > 255 then radius = 255 end
    self.radius = radius
    simUI.setLabelText(self.handle, 120, string.format("%d", radius))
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




-- L0 CONTROLLER
L0Main = {
  V,        -- constant, linear velocity
  W,        -- constant, angular velocity
  C,        -- constant, vector of angles
  I,        -- input, instruction
  T,        -- input, current time
  state,    -- variable, state
  B,        -- variable, begin time
  A,        -- variable, absolute angle rotation
  S,        -- variable, space/distance to move ahead
  L,        -- output, value for left DC motor
  R,        -- output, value for right DC motor
  M,        -- output, message to user/upper/level
  P,        -- sonar servo orientation, P in [-90, 90]
  g,        -- get distance to obstacle (request)
  Q,        -- input, distance to obstacle
  u,        -- input, distance to obstacle already updated
  J,        -- variable, index of vector C

  init = function(self)
    self.V =  2.925 -- cm/s  
    self.W = 31.85 -- deg/s
    self.C = {} -- En la parte II de la practica, aqui se ha de inicializar el vector C
    self.I = { 0, 0, 0 } 
    self.T = 0
    self.Q = 0
    self.u = nil
    self.state = {}; self.state.curr = "LISTEN"; self.state.next = "LISTEN"; self.state.prev = "NONE"
    self.B = {}; self.B.curr = 0; 	self.B.next = 0 
    self.A = {}; self.A.curr = 0; 	self.A.next = 0
    self.S = {}; self.S.curr = 0; 	self.S.next = 0 
    self.L = {}; self.L.curr = 0; 	self.L.next = 0 
    self.R = {}; self.R.curr = 0; 	self.R.next = 0
    self.M = {}; self.M.curr = nil; self.M.next = nil
    self.P = {}; self.P.curr = 0; 	self.P.next = 0
    self.g = {}; self.g.curr = false; self.g.next = false
    
    -- En la parte II de la practica, aqui se ha de inicializar la variable de estado J
    
  end, -- init()

  forward = function(self)
    self.state.curr = self.state.next
    self.B.curr = self.B.next
    self.A.curr = self.A.next
    self.S.curr = self.S.next
    self.L.curr = self.L.next 
    self.R.curr = self.R.next
    self.M.curr = self.M.next
    
    -- En la parte I de la práctica, aqui se ha añadir el tratamiento de las salidas P y g
    
    
    -- En la parte II de la práctica, aqui se ha de añadir algo mas
    
    
  end, -- forward()

  read_inputs = function(self, D, u)
    local C = L0_UI:getC()
    self.T = sim.getSimulationTime()
    if C and #C>0 then
        local words = {}
        for w in string.gmatch(C, "-?%d+") do table.insert(words, w) end
        self.I[1] = tonumber(words[1])
        if self.I[1] then
          if self.I[1]==1 then -- GO
            if #words>1 then self.I[2] = tonumber(words[2]) end
            if #words>2 then self.I[3] = tonumber(words[3]) end
          else
            self.I[2] = 0; self.I[3] = 0
          end -- if
        end -- if
    else
        self.I[1] = 0 -- no command received
    end -- if
	  self.Q = D
    self.u = u
  end, -- read_inputs()


  monitor = function(self)
    print(string.format("L0Main: state=%s M=", self.state.curr))
    if self.M.curr then println(self.M.curr) else println("nil") end
    println(string.format("        A=%3i S=%3i L=%4i R=%4i",
            math.floor(self.A.curr), math.floor(self.S.curr), self.L.curr, self.R.curr))
    println(  string.format("        Q=%3i P=%3i u=%s",
                    self.Q, self.P.curr, self.u))
    -- En la parte II de la practica, en el println anterior se ha de sacar por consola tambien la variable de estado J 
                
  end, -- function monitor()
  
  cmonitor = function(self)
    if self.state.prev~=self.state.curr then
      self.state.prev = self.state.curr; self:monitor()
    end -- if
  end, -- function cmonitor()
    
  write_outputs = function(self)
    if self.M.curr then L0_UI:appendM(self.M.curr) end
    if self.L and self.L.curr then
      sim.setInt32Signal("DC_left", self.L.curr)
      sim.setInt32Signal("DC_right", self.R.curr)
    end -- if
  end, -- write_outputs()

  step = function(self)
    if self.state.curr=="LISTEN" then 
      if self.I[1] == 0 then
        self.M.next = nil
      elseif self.I[1] == 1 and (self.I[2] == nil or self.I[3] == nil) then
        self.M.next = "E GO - -"
      elseif self.I[1] == 1 and (self.I[2] == 0 or self.I[3] == 0) then
        self.M.next = "E GO 0 0"
      elseif self.I[1] == 1 and (self.I[2] ~= 0 or self.I[3] ~= 0) then
        self.state.next = "TURN"
        self.M.next = nil
      elseif self.I[1] == 2 then

        -- En la parte I de la práctica, aqui hay que añadir código para tratar este caso


      elseif self.I[1] == 3 then
        self.M.next = "E RESUME LISTEN?"
      elseif self.I[1] == 4 then
        self.M.next = "E HALT LISTEN?"
      else
        self.M.next = "E Invalid opcode"
      end
    elseif self.state.curr=="TURN" then
      
      -- Este estado ya se implemento en la sesión 2. No es necesario copiar su codigo asociado
      
    elseif self.state.curr=="FWD" then
      
      -- Este estado ya se implemento en la sesión 2. No es necesario copiar su codigo  
      
     elseif self.state.curr=="BLOCKED_ROBOT" then
      
      -- Este estado ya se implemento en la sesión 2. No es necesario copiar su codigo 
      
    elseif self.state.curr=="LIDAR" then
      
      -- En la parte I, teneis que implementar los estados de la maquina a partir de aqui
      
      
    
    else -- Error
        self.state.next = "STOP"
    end -- if..ifelse
  end, -- step()
  
  get_target = function(self)
     return self.P.curr
  end, -- function get_target()
  
  get_request = function(self)
     return self.g.curr
  end, -- function get_request()
  
  minangle = function(a)
    while a<-180 do a = a + 360 end
    while a> 180 do a = a - 360 end
    return a
  end -- minangle()
  
} -- end L0Main



