local MAP = {
	["r"] = 1,
	["o"] = 2,
	["y"] = 3,
	["g"] = 4,
	["b"] = 5,
	["v"] = 6,
}

local input = io.read()

-- First

local cur = 1
local sum = 0

for c in input:gmatch(".") do
	next = MAP[c]
	d = next - cur
	if d <= 0 then
		d = d + 6
	end
	sum = sum + d
	cur = next
end

print(sum)

-- Second

function group_input(input)
	local groups = {
		["r"] = 0,
		["o"] = 0,
		["y"] = 0,
		["g"] = 0,
		["b"] = 0,
		["v"] = 0,
	}
	for c in input:gmatch(".") do
		groups[c] = groups[c] + 1
	end
	return groups
end

local groups = group_input(input)
local path = { "v", "b", "g", "y", "o" }

local cur = 1
local sum = 6 * groups["r"]

for i = 1, #path do
	c = path[i]
	d = MAP[c] - cur

	if d < 0 then
		d = d + 6
	end

	if groups[c] > 0 then
		sum = sum + d
		cur = MAP[c]
	end

	if groups[c] > 1 then
		sum = sum + 6 * (groups[c] - 1)
	end
end

print(sum)
