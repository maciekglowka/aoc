-- First

local raw_ops = {}
local coords = {}

-- Relations arg is optional
function fetch_coord(raw_ops, coords, key, relations)
	if coords[key] ~= nil then
		return coords[key]
	end

	if raw_ops[key] ~= nil then
		for _, op in ipairs(raw_ops[key]) do
			local c = parse_op_raw(op)(raw_ops, coords, relations)
			if c ~= nil then
				coords[key] = { c[1], c[2] }
				return coords[key]
			end
		end
	end
	-- -- First op always is sufficient for the first part it seems.
	-- local c = parse_op_raw(raw_ops[key][1])(raw_ops, coords)

	coords[key] = { c[1], c[2] }
	return coords[key]
end

function parse_op_raw(s)
	for x, y in s:gmatch("is at (%d+),(%d+)") do
		local function f(raw_ops, coords, relations)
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
		local function f(raw_ops, coords, relations)
			local source = fetch_coord(raw_ops, coords, source, relations)
			if source == nil then
				return nil
			end
			return { source[1] + x, source[2] + y }
		end
		return f
	end
	for a, b in s:gmatch("is between (%w+) and (%w+)") do
		local function f(raw_ops, coords, relations)
			local a = fetch_coord(raw_ops, coords, a, relations)
			local b = fetch_coord(raw_ops, coords, b, relations)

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

-- Second

function find_deps(relations, deps, key)
	-- print("@@@", key)
	if deps[key] ~= nil then
		return
	end

	deps[key] = true

	if relations[key] == nil then
		return
	end

	for k in pairs(relations[key]) do
		find_deps(relations, deps, k)
	end
end

-- function try_fetch_coord(raw_ops, coords, key)
-- 	if coords[key] ~= nil then
-- 		return coords[key]
-- 	end

-- 	if raw_ops[key] ~= nil then
-- 	end
-- 	local c = parse_op_raw(raw_ops[key][1])(raw_ops, coords)

-- 	coords[key] = { c[1], c[2] }
-- 	return coords[key]
-- end

local relations = {}

for k, v in pairs(raw_ops) do
	for _, op in ipairs(v) do
		local sources
		for a, b in op:gmatch("is between (%w+) and (%w+)") do
			sources = { a, b }
		end
		for a in op:gmatch("from (%w+)") do
			sources = { a }
		end

		if sources ~= nil then
			if relations[k] == nil then
				relations[k] = {}
			end

			for _, s in ipairs(sources) do
				relations[k][s] = true

				if relations[s] == nil then
					relations[s] = {}
				end
				relations[s][k] = true
			end
		end
	end
end

-- -- for k, v in pairs(reverse) do
-- -- 	print(k)
-- -- 	for _, s in ipairs(v) do
-- -- 		print("-", s)
-- -- 	end
-- -- end

-- for k in pairs(relations["WBJ"]) do
-- 	print("-", k)
-- end

local deps = {}
find_deps(relations, deps, "X")

-- for k in pairs(deps) do
-- 	print(k)
-- end
