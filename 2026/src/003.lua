local W = nil

function coord(x, y)
  return (y - 1) * W + x
end

function coord_rev(c)
  x = 1 + (c - 1) % W
  y = math.ceil(c / W)
  return x, y
end

local map = {}
local trees = {}
local y = 0

for line in io.lines() do
  y = y + 1
  if W == nil then W = #line end

  for x = 1,W do
    if string.sub(line, x, x) == "#" then
      map[coord(x, y)] = true
      table.insert(trees, coord(x, y))
    end
  end
end

local H = y

-- First
 
local squares = 0

for i, c in ipairs(trees) do
  local x, y = coord_rev(c)
  max_c = W * y

  for ii = i+1,#trees do
    cc = trees[ii]
    if cc > max_c then break end

    local d = cc - c
    if map[coord(x, y + d)] and map[coord(x + d, y + d)] then
      squares = squares + 1
    end
  end
end

print(squares)

-- Second

local rotated = 0

for i, c in ipairs(trees) do
  local x, y = coord_rev(c)

  for ii = i+1,#trees do
    cc = trees[ii]
    local xx, yy = coord_rev(cc)
    local dx = xx - x
    if dx > 0 then
      local dy = yy - y
      if x - dy > 0 and xx - dy > 0 and map[coord(x - dy, y + dx)] and map[coord(xx - dy, yy + dx)] then
        rotated = rotated + 1
      end
    end
  end

end

print(rotated)
