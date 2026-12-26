local x, y, vx, vy = 1.0, 0.0, 0.0, 1.0
for i = 1, 3000000 do
  local r2 = x*x + y*y
  local r3 = r2 * math.sqrt(r2)
  vx = vx - x / r3 * 0.001; vy = vy - y / r3 * 0.001
  x = x + vx * 0.001; y = y + vy * 0.001
end
print(string.format("%.6f %.6f", x, y))
