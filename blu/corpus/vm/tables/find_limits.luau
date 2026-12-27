-- From upstream's `tables.luau`, which can't run as a whole. `table.find` counts in 32 bits.
local last = 2^31 - 1
print(table.find({[last] = false}, true, last))
print(table.find({[last] = false, [last + 1] = true}, true, last))
print(table.find({[last] = false, [-2^31] = true}, true, last))
print(table.find({[last] = true}, true, last) == last)

local same = {__eq = function(a, b) return a.x == b.x end}
local function make(x) return setmetatable({x = x}, same) end
print(table.find({[last] = make(1)}, make(1), last) == last)
print(table.find({[last] = make(2)}, make(1), last))
print(table.find({[last] = make(2), [last + 1] = make(1)}, make(1), last))
print(table.find({[last] = make(2), [-2^31] = make(1)}, make(1), last))

print(pcall(table.find, {}, true, 0))
print(table.concat({[-2^31] = "a"}, ",", -2^31, -2^31))
