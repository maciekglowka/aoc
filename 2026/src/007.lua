-- First

local raw_ops = {}
local coords = {}

function fetch_coord(raw_ops, coords, key)
	if coords[key] ~= nil then
		return coords[key]
	end

	-- First op always is sufficient for the first part it seems.
	if raw_ops[key] ~= nil then
		for _, op in ipairs(raw_ops[key]) do
			local c = parse_op_raw(op)(raw_ops, coords)
			if c ~= nil then
				coords[key] = { c[1], c[2] }
				return coords[key]
			end
		end
	end

	coords[key] = { c[1], c[2] }
	return coords[key]
end

function parse_op_raw(s)
	for x, y in s:gmatch("is at (%d+),(%d+)") do
		local function f(raw_ops, coords)
			return { tonumber(x), tonumber(y) }
		end
		return f
	end
	for sx, x, sy, y, source in s:gmatch("is ([+-])(%d+),([+-])(%d+) from (%w+)") do
		x = tonumber(x)
		y = tonumber(y)
		if sx == "-" then
			x = -x
		end
		if sy == "-" then
			y = -y
		end
		local function f(raw_ops, coords)
			local source = fetch_coord(raw_ops, coords, source)
			if source == nil then
				return nil
			end
			return { source[1] + x, source[2] + y }
		end
		return f
	end
	for a, b in s:gmatch("is between (%w+) and (%w+)") do
		local function f(raw_ops, coords)
			local a = fetch_coord(raw_ops, coords, a)
			local b = fetch_coord(raw_ops, coords, b)

			if a == nil or b == nil then
				return nil
			end

			local dx = b[1] - a[1]
			local dy = b[2] - a[2]

			return { a[1] + dx // 2, a[2] + dy // 2 }
		end
		return f
	end
end

for line in io.lines() do
	for k, v in line:gmatch("(%w+) (.+)") do
		if raw_ops[k] == nil then
			raw_ops[k] = {}
		end
		raw_ops[k][1 + #raw_ops[k]] = v
	end
end

local c = fetch_coord(raw_ops, coords, "SHOVEL")
print(c[1], c[2])
