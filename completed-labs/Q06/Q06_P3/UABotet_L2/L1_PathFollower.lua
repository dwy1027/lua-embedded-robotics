-- L1 Path Follower
-- By:      Lluis Ribas-Xirgo
--          Universitat Autonoma de Barcelona
-- Date:    September 2023
-- License: Creative Commons, BY-SA = attribution, share-alike
--          [https://creativecommons.org/licenses/by-sa/4.0/]

-- L1 UI interface
L1_UI = {}
L1_UI.xml = [[
  <ui title="L1 User Interface" resizable="true"
      style="background-color:lightBlue"
  >
    <group layout="vbox" flat="true">
    
    <group layout="hbox" flat="true">
    <button id="9" text="FOLLOW" style="background-color:lightGreen"
      on-click="L1_UI.followPressed" />
    <label text="Path:" />
    <edit	id="90" value="0 5 90 5 90 5 90 5 90 0"
      on-editing-finished="L1_UI.updatePath"
      style="background-color:white"
    />
    </group>
    
    <group layout="hbox" flat="true">
    
    <group layout="vbox" flat="true">
    <group layout="hbox" flat="true">
    <label text="Angle" />
    <edit	id="110" value="0"
      on-editing-finished="L1_UI.updateAtext"
      style="background-color:white"
    />
    <label text="deg" />
    </group>
    <hslider id="115" minimum="-90" maximum="90" value="0" 
      tick-interval="10" tick-position="below" on-change="L1_UI.updateAslider" />
    <group layout="hbox" flat="true">
    <label text="Distance" />
    <edit	id="120" value="0"
      on-editing-finished="L1_UI.updateDtext"
      style="background-color:white"
    />
    <label text="cm" />
    </group>        
    <hslider id="125" minimum="0" maximum="255" value="0" 
      tick-interval="10" tick-position="below" on-change="L1_UI.updateDslider" />
    <group layout="hbox" flat="true">
    <button id="1" text="GO" style="background-color:lightGreen"
      on-click="L1_UI.GO" />
    <button id="4" text="HALT" style="background-color:red"
      on-click="L1_UI.HALT" />
    </group>
    <group layout="hbox" flat="true">
    <button id="2" text="LIDAR" style="background-color:lightGreen"
      on-click="L1_UI.LIDAR" />
    <button id="3" text="RESUME" style="background-color:lightGreen"
      on-click="L1_UI.RESUME" />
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

    </group>
  </ui>
]]
if sim then
  L1_UI.handle = simUI.create(L1_UI.xml)
  simUI.setPosition(L1_UI.handle, 50, 400)
  L1_UI.path = simUI.getEditValue(L1_UI.handle, 90)
end -- if
L1_UI.follow_req = false
L1_UI.follow_text = "FOLLOW"
L1_UI.angle = 0
L1_UI.radius = 0
L1_UI.C = nil
L1_UI.L0msg = "..."
L1_UI.followPressed = function(ui, id)
  L1_UI.follow_req = true 
end -- L2ui.explorePressed
L1_UI.updatePath = function(uiHandle, id, newValue)
  L1_UI.path = newValue
end
L1_UI.updateAtext = function(uiHandle, id, newValue)
  local angle = tonumber(newValue)
  if angle then
    if angle < -90 then angle = -90 end
    if angle > 90 then angle = 90 end
    L1_UI.angle = angle
    simUI.setSliderValue(uiHandle, 115, angle)
  else
    angle = L1_UI.angle
  end
  simUI.setEditValue(uiHandle, 110, string.format("%d", angle))
end
L1_UI.updateAslider = function(uiHandle, id, newValue)
  L1_UI.angle = newValue
  simUI.setEditValue(uiHandle, 110, string.format("%d", newValue))
end
L1_UI.updateDtext = function(uiHandle, id, newValue)
  local radius = tonumber(newValue)
  if radius then
    if radius < 0 then radius = 0 end
    if radius > 255 then radius = 255 end
    L1_UI.radius = radius
    simUI.setSliderValue(uiHandle, 125, radius)
  else
    radius = L1_UI.radius
  end
  simUI.setEditValue(uiHandle, 120, string.format("%d", radius))
end
L1_UI.updateDslider = function(uiHandle, id, newValue)
  L1_UI.radius = newValue
  simUI.setEditValue(uiHandle, 120, string.format("%d", newValue))
end
L1_UI.GO = function(uiHandle, id)
  L1_UI.C = string.format("1 %d %d", L1_UI.angle, L1_UI.radius)
end
L1_UI.HALT = function(uiHandle, id) L1_UI.C = "4" end
L1_UI.LIDAR = function(uiHandle, id) L1_UI.C = "2" end
L1_UI.RESUME = function(uiHandle, id) L1_UI.C = "3" end
L1_UI.getFollow = function(self)
  local state = false
  if self.follow_text=="FOLLOW" then
    if self.follow_req then
      self.follow_req = false
      self.follow_text = "STOP"
      simUI.setButtonText(self.handle, 9, self.follow_text)
      simUI.setStyleSheet(self.handle, 9, "background-color:red")
      state = true
    end
  end -- if
  return state
end
L1_UI.getStop = function(self)
  local state = false
  if self.follow_text=="STOP" then
    if self.follow_req then
      self.follow_req = false
      self.follow_text = "FOLLOW"
      simUI.setButtonText(self.handle, 9, self.follow_text)
      simUI.setStyleSheet(self.handle, 9, "background-color:lightGreen")
      state = true
    end
  end -- if
  return state
end
L1_UI.setFollow = function(self)
  self.follow_text = "FOLLOW"
  simUI.setButtonText(self.handle, 9, self.follow_text)
  simUI.setStyleSheet(self.handle, 9, "background-color:lightGreen")
end  
L1_UI.getPath = function(self)
  return self.path
end
L1_UI.setA = function(self, angle)
  if angle then
    if angle<-90 then angle = -90
    elseif angle>90 then angle = 90 end
    self.angle = angle
    simUI.setEditValue(self.handle, 110, string.format("%d", angle))
    simUI.setSliderValue(self.handle, 115, angle)
  end
end
L1_UI.setD = function(self, radius)
  if radius then
    if radius<0 then radius = 0 end
    if radius>255 then radius = 255 end
    self.radius = radius
    simUI.setEditValue(self.handle, 120, string.format("%d", radius))
    simUI.setSliderValue(self.handle, 125, radius)
  end
end
L1_UI.getC = function(self)
  local C = self.C
  self.C = nil
  return C
end
L1_UI.appendM = function(self, M)
  self.L0msg = M..'\n'..self.L0msg
  simUI.setText(self.handle, 40, self.L0msg)
end
L1_UI.appendM2 = function(self, M)
  local col = simUI.getColumnCount(self.handle, 40)
  simUI.addTreeItem(self.handle, 40, col, {M})
end

-- uncomment to hide UI ***
if sim then simUI.hide(L1_UI.handle) end


local PathFollower = { forward = function(self) self[11].curr = self[11].next self[8].curr = self[8].next self[1].curr = self[1].next self[3].curr = self[3].next self[5].curr = self[5].next self[9].curr = self[9].next self[6] = (self[11].curr==3) local extout = false if self[1].curr and #self[1].curr>0 then extout = true end return extout end,  init = function(self) self[11] = {} self[12] = 0 self[10] = nil self[7] = nil self[4] = nil self[2] = nil self[1] = {} self[3] = {} self[9] = {} self[5] = {} self[8] = {} self[6] = nil self[11].prev = 2 self[11].next = 3 self[5].next = { "" }; self[9].next = 1 self[1].next = ""; self[3].next = ""; self[8].next = "" self:forward() end, read_inputs = function(self, C) self[12] = sim.getInt32Signal("L0L1robots") or 0 local line = "" local reply = sim.getStringSignal("L0L1") if reply and reply~="" then local i = 0 while(i < #reply) do i = i + 1 if(string.sub(reply, i, i) ~= "\n") then line = line .. string.sub(reply, i, i) else  L1_UI:appendM(line) line = "" end end if line~="" then L1_UI:appendM(line) end else reply = nil end self[2] = reply local userinput = L1_UI:getC() if userinput then self[10] = userinput else self[10] = "" end if C==nil or #C==0 then if L1_UI:getFollow() then C = "F "..L1_UI:getPath() elseif L1_UI:getStop() then C = "Q" end end if C and #C>0 then self[7] = string.sub(C, 1, 1) if self[7]=="F" then local numbers = {} for w in string.gmatch(C, "-?%d+") do table.insert(numbers, tonumber(w)) end local trail = {} local i = 1 while i<#numbers do if -90>numbers[i] then numbers[i]=-90 end if numbers[i]>90 then numbers[i]=90 end if 0>numbers[i+1] then numbers[i+1]=0 end if numbers[i+1]>255 then numbers[i+1]=255 end table.insert(trail, string.format("1 %d %d", math.floor(numbers[i]), math.floor(numbers[i+1]))) i = i + 2 end table.insert(trail, "") self[4] = trail elseif self[7]=="S" then self[4] = nil elseif self[7]=="Q" then self[4] = nil else self[7] = nil self[4] = nil end else self[7] = nil self[4] = nil end end, monitor = function(self) local pj = "nil" if self[5].curr[self[9].curr] then pj = self[5].curr[self[9].curr] end println(string.format("# PathFollower: state = %s P[%d] = %s", self[11].curr, self[9].curr, pj ) ) if self[7] then println(" W = " .. self[7]) end if self[2] then println(" R = " .. self[2]) end if self[8].curr and #self[8].curr>0 then println( " A = " .. self[8].curr ) end if self[1].curr and #self[1].curr>0 then println( " C = " .. self[1].curr ) end end, cmonitor = function(self) if (self[11].prev~=self[11].curr) then self[11].prev = self[11].curr; self.monitor(self) end end, step = function(self) if self[11].curr==3 then self[3].next = "" self[9].next = 1 if self[12]>0 then if self[7] then if self[7]=="F" then self[8].next = "" self[1].next = self[10] self[5].next = self[4] self[11].next = 4 elseif self[7]=="S" then self[8].next = "" self[1].next = "2" self[11].next = 8 elseif self[7]=="Q" then self[1].next = self[10] self[8].next = "WARNING Q?" else self[1].next = self[10] self[8].next = "WARNING "..self[7].."?" end else self[1].next = self[10] self[8].next = "" end else if self[7] then self[8].next = "WARNING ROBOT(S) NOT READY" else self[8].next = "" end end elseif self[11].curr==4 then if self[9].curr < #self[5].curr then  if self[7] then if self[7]=="Q" then self[8].next = "DONE ABORTED @"..self[9].curr.." 0" self[11].next = 3 else self[8].next = "WARNING "..self[7].."?" self[11].next = 5 end else self[8].next = "" self[11].next = 5 end else self[8].next = "OK" self[11].next = 3 end elseif self[11].curr==5 then  if self[7] then if self[7]=="Q" then self[8].next = "DONE ABORTED @"..self[9].curr..": 0" self[11].next = 3 else self[8].next = "WARNING "..self[7].."?" self[1].next = self[5].curr[self[9].curr] self[9].next = self[9].curr + 1 self[11].next = 6 end else self[8].next = "" self[1].next = self[5].curr[self[9].curr] self[9].next = self[9].curr + 1 self[11].next = 6 end elseif self[11].curr==6 then if self[2] then  if string.find(self[2], "D BLOCKED") then self[11].next = 3 self[1].next = self[10] local dp = tonumber(string.match(self[2], "%d+")) local dt = tonumber(string.match(self[5].curr[self[9].curr - 1], "%d+$")) self[8].next = "KO ".. self[9].curr-1 .. " " .. (dt - dp) elseif string.find(self[2], "D GO OK") then self[1].next = self[10] if self[7] then if self[7]=="Q" then self[8].next = "DONE ABORTED @"..self[9].curr..": 0" self[11].next = 3 else self[8].next = "WARNING "..self[7].."?" self[11].next = 4 end else self[8].next = "" self[11].next = 4 end elseif string.find(self[2], "W ") then if self[7] then if self[7]=="Q" then self[8].next = "" self[1].next = "4" self[11].next = 7 else self[8].next = "WARNING "..self[7].."?" self[1].next = self[10] self[11].next = 6 end else self[8].next = "" self[1].next = self[10] self[11].next = 6 end else self[8].next = string.format("ERROR AT STEP %d, %s", self[9].curr, self[2]) self[1].next = self[10] self[11].next = 3 end else if self[7] then if self[7]=="Q" then self[8].next = "" self[1].next = "4" self[11].next = 7 else self[8].next = "WARNING "..self[7].."?" self[1].next = self[10] self[11].next = 6 end else self[8].next = "" self[1].next = self[10] self[11].next = 6 end end elseif self[11].curr==7 then self[1].next = self[10] if self[7] then self[8].next = "WARNING "..self[7].."?" else self[8].next = "" end if self[2] then if string.find(self[2], "D ") then self[8].next = "DONE ABORTED @"..self[9].curr..": "..self[2] self[11].next = 3 end end elseif self[11].curr==8 then if self[2] then if string.find(self[2], "D RAY") then local numbers = {} for w in string.gmatch(self[2], "-?%d+") do table.insert(numbers, tonumber(w)) end if #numbers == 2 and numbers[2]>0 then if #self[3].curr>0 then self[3].next = string.format("%s, %d %d", self[3].curr, numbers[1], numbers[2]) else self[3].next = string.format("%d %d", numbers[1], numbers[2]) end end if self[7] then if self[7]=="Q" then self[8].next = "" self[1].next = "4" self[11].next = 9 else self[8].next = "WARNING "..self[8].."?" self[1].next = "3" self[11].next = 8 end else self[8].next = "" self[1].next = "3" self[11].next = 8 end elseif string.find(self[2], "D LIDAR") then self[8].next = "DONE CLOUD = "..self[3].curr self[3].next = "" self[11].next = 3 elseif string.find(self[2], "W ") then if self[7] then if self[7]=="Q" then self[8].next = "" self[1].next = "4" self[11].next = 9 else self[8].next = "WARNING "..self[8].."?" self[1].next = self[10] self[11].next = 8 end else self[8].next = "WARNING "..string.sub(self[2],3) self[1].next = self[10] self[11].next = 8 end else self[8].next = string.format("ERROR WHILE READING: %s", self[2]) self[1].next = self[10] self[11].next = 3 end else if self[7] then if self[7]=="Q" then self[8].next = "" self[1].next = "4" self[11].next = 9 else self[8].next = "WARNING "..self[7].."?" self[1].next = self[10] self[11].next = 8 end else self[8].next = "" self[1].next = self[10] self[11].next = 8 end end elseif self[11].curr==9 then self[1].next = self[10] if self[7] then self[8].next = "WARNING "..self[7].."?" else self[8].next = "" end if self[2] then if string.find(self[2], "D ") then self[8].next = "DONE SWEEP ABORTED, CLOUD="..self[3].curr self[3].next = "" self[11].next = 3 end end else self[9].next = -1 end return false end, write_outputs = function(self) if self[1].curr and #self[1].curr>0 then sim.setStringSignal("L1L0", self[1].curr) local numbers = {} for w in string.gmatch(self[1].curr, "-?%d+") do table.insert(numbers, tonumber(w)) end if #numbers>0 and numbers[1]==1 then L1_UI:setA(numbers[2]) L1_UI:setD(numbers[3]) end else sim.setStringSignal("L1L0", "") end if self[6] then L1_UI:setFollow() end end, get_Answer = function(self) local A = "" if self[8].curr and #self[8].curr>0 then A = self[8].curr; println("< PathFollower: A = "..A) end return A end,  active = function(self) return (self[11].curr==3 or self[11].curr==5 or self[11].curr==6 or self[11].curr==4 or self[11].curr==7 or self[11].curr==8 or  self[11].curr==9)  end} return PathFollower
