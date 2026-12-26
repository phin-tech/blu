local n, c = 3000000, 0
local p = {}
for i = 1, n do p[i] = true end
for i = 2, n do
  if p[i] then c = c + 1; for j = i * i, n, i do p[j] = false end end
end
print(string.format("%d", c))
