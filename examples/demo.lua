local P = require('src.protocol')
local C = require('src.controller')
local N = require('src.navigator')
local main = {P.go(-45,30), P.go(-20,20), P.go(40,30)}
local alternative = {P.go(45,30), P.go(-45,30)}
local result = N.navigate(C.new(), main, alternative, function(phase, i, moved)
    if phase == 'main' and i == 3 and moved >= 10 then return 5 end
    return 100
end)
for _, event in ipairs(result.events) do
    print(event.phase .. ': ' .. event.result.message)
end
print('Navigation: ' .. result.status)
