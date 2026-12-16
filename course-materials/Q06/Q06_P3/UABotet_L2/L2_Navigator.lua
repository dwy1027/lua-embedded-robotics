-- L2 Navigator
-- By:      Lluis Ribas-Xirgo
--          Universitat Autonoma de Barcelona
-- Date:    September 2023
-- License: Creative Commons, BY-SA = attribution, share-alike
--          [https://creativecommons.org/licenses/by-sa/4.0/]

-- L2 UI interface
L2ui = {}
L2ui.xml = [[
<ui title="L2 User Interface" resizable="true"
  style="background-color:lightBlue"
>
  <button id="5" text="NAVIGATE" style="background-color:lightGreen"
	on-click="L2ui.navigatePressed"
  />
  <label text="Main path: "/>
  <edit	id="1" value=""
	on-editing-finished="L2ui.pathChanged"
    style="background-color:white"
  />
  <label text="Alternative path: "/>
  <edit	id="11" value=""
	on-editing-finished="L2ui.path2Changed"
    style="background-color:white"
  />
  <button id="2" text="START" style="background-color:lightGreen"
	on-click="L2ui.switchPressed"
  />
  <button id="4" text="SWEEP" style="background-color:lightGreen"
	on-click="L2ui.sweepPressed"
  />
  <label text="From L1: "/>
  <table id="3" editable="false" show-horizontal-header="false"
   show-vertical-header="false" autosize-horizontal-header="true"
   style="align:center" show-grid="false"
  >
	<row> <item> ... </item> </row>
	<row> <item> ... </item> </row>
	<row> <item> ... </item> </row>
	<row> <item> ... </item> </row>
	<row> <item> ... </item> </row>
	<row> <item> ... </item> </row>
	<row> <item> ... </item> </row>
	<row> <item> ... </item> </row>
  </table>
</ui>
]]
L2ui.handle = simUI.create(L2ui.xml)
simUI.setPosition(L2ui.handle, 50, 50)
L2ui.path = simUI.getEditValue(L2ui.handle, 1)
L2ui.path2 = simUI.getEditValue(L2ui.handle, 11)
L2ui.rows = simUI.getRowCount(L2ui.handle, 3)
L2ui.table = {}
L2ui.row = 1
while L2ui.row<=L2ui.rows do L2ui.table[L2ui.row] = "..."; L2ui.row = L2ui.row + 1 end
L2ui.row = 0
L2ui.bpath_req = false
L2ui.bsweep_req = false
L2ui.pathChanged = function(ui, id, newpath)
  L2ui.path = newpath
end -- L2ui.pathChanged
L2ui.path2Changed = function(ui, id, newpath)
  L2ui.path2 = newpath
end -- L2ui.path2Changed
L2ui.switchPressed = function(ui, id)
  L2ui.bpath_req = true
end -- L2ui.switchPressed
L2ui.sweepPressed = function(ui, id)
  L2ui.bsweep_req = true 
end -- L2ui.sweepPressed
L2ui.navigatePressed = function(ui, id)
  L2ui.bnavigate_req = true
end -- L2ui.explorePressed
L2ui.write = function(ui, id, s, t)
  if s.row == s.rows then -- shift
    local i = 1
    while i < s.rows do
      s.table[i] = s.table[i+1]
      i = i + 1
    end -- while
  else
    s.row = s.row + 1
  end -- if
  s.table[s.row] = t
  local i = 1
  while i<=s.rows do
    simUI.setItem(ui, id, i-2, 1, s.table[i])
    i = i + 1
  end -- while
end -- L2ui.write

-- uncomment to hide UI ***
-- simUI.hide(L2ui.handle)
  
-- Navigator controller
local Navigator = {
  active = function(self)
    local i = 1
    local f = false
    while self.names[i]~=nil and not f do
      if self.state.curr==self.names[i] then f = true else i = i + 1 end
    end -- while
    return f
  end, -- active
  state = {},
  names = {"IDLE", "SWEEP", "TRAVEL", "NAVIGATE",  "NAVIGATEbis",
            "NAV_S0", "NAV_S1", "NAV_S2", "NAV_S3", "NAV_S4", "NAV_S5", "NAV_S6", "NAV_S7", "NAV_S8", "NAV_S9",
            "ABORT", "SWEEPING", "SWEPT", "MOVING", "ABORTING"},
  A = nil,  -- input answer
  A2 = nil, -- pseudoinput derived from A: index in message "KO index movement"
  A3 = nil, -- pseudoinput derived from A: movement in message "KO index movement"
  P = nil,  -- input path
  P2 = nil, -- input alternative path
  Q = nil,  -- input explorer requested command
  L = {},   -- list of points from a sweep
  R = {},   -- route, internal path
  Sp = nil, -- switch-pressed input (path)
  Bp = {},  -- switch-button text (path)
  Sp2 = nil,-- switch-pressed input (path2)
  Bp2 = {}, -- switch-button text (path2)
  Ss = nil, -- switch-pressed input (sensor sweep)
  Bs = {},  -- switch-button text (sensor sweep)
  Sn = nil, -- switch-pressed input (navigate)
  Bn = {},  -- switch-button text (navigate)
  C = {},   -- output command
  M = {},   -- output explorer request with polar point map
  W = {},   -- output message to L2 console
  CP = {},  -- variable, list with current path
  K = {},   -- vairable, index for reverse traversal of CP
  X = {},   -- variable, auxiliary variable to build reverse path
  I = {},   -- variable, 1 -> Main path;  2 -> Alternative path; 3 -> No more paths 
  
  init = function(self)
    self.state.prev = "NONE"
    self.state.next = "IDLE"
    self.R.next = ""
    self.L.next = ""
    self.Bp.next = "START"
    self.Bs.next = "SWEEP"
    self.Bn.next = "NAVIGATE"
    self.C.next = nil
    self.M.next = ""
    self.W.next = nil
    self.CP.next = {}
    self.K.next = 0
    self.X.next = nil
    self.I.next = 0
    self:forward()
  end,      
  read_inputs = function(self, A, Q)
    if L2ui.bnavigate_req then -- navigate/quit button clicked
      L2ui.bnavigate_req = false
      self.Sn = true
    else
      self.Sn = false
    end -- if
    if Q and #Q>3 and string.sub(Q, 1, 1)=="1" then
      local route = string.sub(Q, 3)
      simUI.setEditValue(L2ui.handle, 1, route)
      L2ui.path = route
      self.P = route
      self.Q = route
    else
      L2ui.path = simUI.getEditValue(L2ui.handle, 1)
      self.P = "F " .. L2ui.path
      L2ui.path2 = simUI.getEditValue(L2ui.handle, 11)
      self.P2 = "F " .. L2ui.path2
      self.Q = ""
    end -- if
    if L2ui.bpath_req then -- start/stop button clicked
      L2ui.bpath_req = false
      self.Sp = true
    else
      self.Sp = false
    end -- if
    if L2ui.bsweep_req then -- sweep/abort button clicked
      L2ui.bsweep_req = false
      self.Ss = true
    else
      self.Ss = false
    end -- if
    -- if L2ui.bnavigate_req then -- sweep/abort button clicked
    --  L2ui.bnavigate_req = false
    --  self.Sn = true
    -- else
    --  self.Sn = false
    -- end -- if
    self.A = A
    if self.A and self.A~="" then
      local line = ""
      local i = 0
      while i<#self.A do
        i = i +1
        if(string.sub(self.A, i, i) ~= "\n") then
          line = line .. string.sub(self.A, i, i)
        else 
          L2ui.write(L2ui.handle, 3, L2ui, line)
          line = ""
       end -- if
      end -- while
      if line~="" then L2ui.write(L2ui.handle, 3, L2ui, line) end
      
      -- Aqui se debe añadir las asignaciones correspondientes a las pseudoentradas A2 y A3
      
    else
      self.A = nil
    end -- if
  end,
  monitor = function(self)
    println(string.format("# Navigator: state = %s Bp = %s Bs = %s Bn = %s",
      self.state.curr, self.Bp.curr, self.Bs.curr, self.Bn.curr))
    if self.C.curr and #self.C.curr>0 then
      println(            "  Command to L1, C = " .. self.C.curr)
    else
      println(            "  Command to L1, C =nil")
    end -- if
    if self.A and #self.A > 0 then
      println(            "  Answer from L1, A = " .. self.A)
    end
    if self.CP.curr then
      println(            "  Current path, CP = " .. table.concat(self.CP.curr, ";"))
    end
    println(            "  Index for path reverse traversal, K = " .. math.tointeger(self.K.curr))
    if self.X.curr and #self.X.curr > 0 then
      println(            "  Reverse path, X = " .. self.X.curr)
    end
    
    -- En la parte IV, añadir un println para poder ver el valor de la variable I por la consola
    
  end,
  cmonitor = function(self)
    if self.state.prev~=self.state.curr then
      self.state.prev = self.state.curr; self:monitor()
    end -- if
  end,
  step = function(self)
    local decision = 0
    
    if self.state.curr=="IDLE" then
      self.Bp.next = "START"
      self.Bs.next = "SWEEP"
      self.Bn.next = "NAVIGATE"
      
      -- Completar el estado IDLE con las asignaciones que aparecen en la ASM de la parte III
      
    elseif self.state.curr=="NAVIGATE" then
    
     -- Añadir el estado NAVIGATE y el resto de estados del planificador de caminos
     
     else
        self.state.next = "STOP"; decision = 0
    end -- de la secuencia de if elseif...
    
    
    
    while decision>0 do
      if decision==1 then
  
       -- Añadir el contenido del nodo de decisión 1 y del resto de nodos de decisión mediante sucesivos elseif
  
      else
        self.state.next = "STOP"; decision = 0
      end -- if..elseif
    end -- while
    
    return false
  end,
  
  write_outputs = function(self)
    simUI.setButtonText(L2ui.handle, 5, self.Bn.curr)
    if self.Bn.curr=="NAVIGATE" then
      simUI.setStyleSheet(L2ui.handle, 5, "background-color:lightGreen")
    else
      simUI.setStyleSheet(L2ui.handle, 5, "background-color:red")
    end -- if
    simUI.setButtonText(L2ui.handle, 2, self.Bp.curr)
    if self.Bp.curr=="START" then
      simUI.setStyleSheet(L2ui.handle, 2, "background-color:lightGreen")
    else
      simUI.setStyleSheet(L2ui.handle, 2, "background-color:red")
    end -- if
    simUI.setButtonText(L2ui.handle, 4, self.Bs.curr)
    if self.Bs.curr=="SWEEP" then
      simUI.setStyleSheet(L2ui.handle, 4, "background-color:lightGreen")
    else
      simUI.setStyleSheet(L2ui.handle, 4, "background-color:red")
    end -- if
    
    -- Añadir el codigo para sacar el contenido de la salida W por la consola
    
    
  end,
  get_Command = function(self)
    local C = ""
    if self.C.curr and #self.C.curr>0 then
      C = self.C.curr; println("< Navigator: C = " .. C)
    end -- if
    return C
  end,
  get_Cloud = function(self)
    return self.M.curr
  end,
  forward = function(self)
    self.state.curr = self.state.next
    self.Bp.curr = self.Bp.next
    self.Bs.curr = self.Bs.next
    self.Bn.curr = self.Bn.next
    self.C.curr = self.C.next
    self.L.curr = self.L.next
    self.M.curr = self.M.next
    self.R.curr = self.R.next
    
    -- Añadir tratamiento de la salida W y de las variables CP, K y X
    -- En la parte IV, hay que añadir también el tratamiento de la variable I
    
    return false
  end
    
} -- Navigator

return Navigator