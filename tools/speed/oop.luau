local P = {}; P.__index = P
function P.new(v) return setmetatable({ v = v }, P) end
function P:add(o) return P.new(self.v + o.v) end
local acc, one = P.new(0), P.new(1)
for i = 1, 2000000 do acc = acc:add(one) end
print(string.format("%d", acc.v))
