local seed, t, counts = 42, {}, {}
for i = 1, 300000 do seed = (seed * 1103 + 12345) % 65536; t[i] = "k" .. (seed % 5000) end
for w in string.gmatch(table.concat(t, " "), "%a%d+") do counts[w] = (counts[w] or 0) + 1 end
local ks = {}
for k in pairs(counts) do ks[#ks + 1] = k end
table.sort(ks)
print(string.format("%d %s %d", #ks, ks[1], counts[ks[1]]))
