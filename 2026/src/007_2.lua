function calc_or_deps(raw_ops, coords, relations, key)
	if coords[key] ~= nil then
		return coords[key]
	end

	local deps = {}

	-- Direct parse
	if raw_ops[key] ~= nil then
		for _, v in ipairs(raw_ops[key]) do
			for sx, x, sy, y, source in v:gmatch("is ([+-])(%d+),([+-])(%d+) from (%w+)") do
				if coords[source] ~= nil then
					local c = coords[source]
					x = tonumber(x)
					y = tonumber(y)
					if sx == "-" then
						x = -x
					end
					if sy == "-" then
						y = -y
					end
					return { ["x"] = c["x"] + x, ["y"] = c["y"] + y }
				end

				deps[1 + #deps] = source
			end
			for a, b in v:gmatch("is between (%w+) and (%w+)") do
				if coords[a] ~= nil and coords[b] ~= nil then
					local a = coords[a]
					local b = coords[b]

					local dx = b["x"] - a["x"]
					local dy = b["y"] - a["y"]

					return { a["x"] + dx // 2, a["y"] + dy // 2 }
				end

				deps[1 + #deps] = a
				deps[1 + #deps] = b
			end
		end
	end

	-- Reverse parse
	if relations[key] ~= nil then
		for _, rel in ipairs(relations[key]) do
			if raw_ops[rel] ~= nil then
				for _, v in ipairs(raw_ops[rel]) do
					for sx, x, sy, y, source in v:gmatch("is ([+-])(%d+),([+-])(%d+) from (%w+)") do
						if key == source then
							if coords[rel] ~= nil then
								local c = coords[rel]
								x = tonumber(x)
								y = tonumber(y)
								if sx == "-" then
									x = -x
								end
								if sy == "-" then
									y = -y
								end
								return { ["x"] = c["x"] - x, ["y"] = c["y"] - y }
							end

							deps[1 + #deps] = rel
						end
					end
					for a, b in v:gmatch("is between (%w+) and (%w+)") do
						if a == key then
							if coords[rel] ~= nil and coords[b] ~= nil then
								local c = coords[rel]
								local b = coords[b]

								local dx = b["x"] - c["x"]
								local dy = b["y"] - c["y"]

								return { ["x"] = c["x"] - dx, ["y"] = c["y"] - dy }
							end

							deps[1 + #deps] = rel
							deps[1 + #deps] = b
						end
						if b == key then
							if coords[rel] ~= nil and coords[a] ~= nil then
								local c = coords[rel]
								local a = coords[a]

								local dx = a["x"] - c["x"]
								local dy = a["y"] - c["y"]

								return { ["x"] = c["x"] - dx, ["y"] = c["y"] - dy }
							end

							deps[1 + #deps] = rel
							deps[1 + #deps] = a
						end
					end
				end
			end
		end
	end

	return deps
end

local coords = {}
local raw_ops = {}
local relations = {}

for line in io.lines() do
	for k, v in line:gmatch("(%w+) (.+)") do
		for x, y in v:gmatch("is at (%d+),(%d+)") do
			coords[k] = { ["x"] = tonumber(x), ["y"] = tonumber(y) }
		end

		if coords[k] == nil then
			if raw_ops[k] == nil then
				raw_ops[k] = {}
			end
			raw_ops[k][1 + #raw_ops[k]] = v

			-- Check relations
			local rel = {}
			for _, _, _, _, source in v:gmatch("is ([+-])(%d+),([+-])(%d+) from (%w+)") do
				rel[1 + #rel] = source
			end
			for a, b in v:gmatch("is between (%w+) and (%w+)") do
				rel[1 + #rel] = a
				rel[1 + #rel] = b

				-- dirty

				-- if relations[a] == nil then
				-- 	relations[a] = {}
				-- end
				-- relations[a][1 + #relations[a]] = b

				-- if relations[b] == nil then
				-- 	relations[b] = {}
				-- end
				-- relations[b][1 + #relations[b]] = a
			end
			for _, r in ipairs(rel) do
				if relations[k] == nil then
					relations[k] = {}
				end
				relations[k][1 + #relations[k]] = r

				if relations[r] == nil then
					relations[r] = {}
				end
				relations[r][1 + #relations[r]] = k
			end
		end
	end
end

function find_start(coords, relations, exclude, key, visited)
	if coords[key] ~= nil and exclude[key] == nil then
		-- print("@@@", key)
		-- print(coords[key]["x"], coords[key]["y"])
		return key
	end

	if visited == nil then
		visited = {}
	end

	if visited[key] == true then
		return
	end

	visited[key] = true

	for _, k in ipairs(relations[key]) do
		local result = find_start(coords, relations, exclude, k, visited)
		if result ~= nil then
			return result
		end
	end
end

local roots = {}

while true do
	local start = find_start(coords, relations, roots, "X")
	if start == nil then
		break
	end
	roots[start] = true
end

function solve_op(coords, op, key)
	local c = coords[key]
	if c == nil then
		return
	end

	for sx, x, sy, y, source in op:gmatch("is ([+-])(%d+),([+-])(%d+) from (%w+)") do
		x = tonumber(x)
		y = tonumber(y)
		if sx == "-" then
			x = -x
		end
		if sy == "-" then
			y = -y
		end
		return {
			["key"] = source,
			["x"] = c["x"] - x,
			["y"] = c["y"] - y,
		}
	end
	for a, b in op:gmatch("is between (%w+) and (%w+)") do
		local va = coords[a]
		local vb = coords[b]

		if va ~= nil then
			local dx = va["x"] - c["x"]
			local dy = va["y"] - c["y"]

			return {
				["key"] = b,
				["x"] = c["x"] - dx,
				["y"] = c["y"] - dy,
			}
		end
		if vb ~= nil then
			local dx = vb["x"] - c["x"]
			local dy = vb["y"] - c["y"]

			return {
				["key"] = a,
				["x"] = c["x"] - dx,
				["y"] = c["y"] - dy,
			}
		end
	end
end

function solve_rel(coords, op, key)
	local c = coords[key]
	if c == nil then
		return
	end

	for sx, x, sy, y, source in op:gmatch("is ([+-])(%d+),([+-])(%d+) from (%w+)") do
		x = tonumber(x)
		y = tonumber(y)
		if sx == "-" then
			x = -x
		end
		if sy == "-" then
			y = -y
		end
		return {
			["x"] = c["x"] + x,
			["y"] = c["y"] + y,
		}
	end

	for a, b in op:gmatch("is between (%w+) and (%w+)") do
		if a == key and coords[b] ~= nil then
			local vb = coords[b]

			local dx = vb["x"] - c["x"]
			local dy = vb["y"] - c["y"]

			return {
				["x"] = c["x"] + dx // 2,
				["y"] = c["y"] + dy // 2,
			}
		end
		if b == key and coords[a] ~= nil then
			local va = coords[a]

			local dx = va["x"] - c["x"]
			local dy = va["y"] - c["y"]

			return {
				["x"] = c["x"] + dx // 2,
				["y"] = c["y"] + dy // 2,
			}
		end
	end
end

local queue = {}
local used = {}

for k in pairs(roots) do
	queue[1 + #queue] = k
	used[k] = true
	print("***", k)
end

local a = nil - 1

while #queue > 0 do
	-- ineffective pop
	local cur = table.remove(queue, 1)
	used[cur] = nil

	-- print(#queue)

	if raw_ops[cur] ~= nil then
		for i, s in ipairs(raw_ops[cur]) do
			-- for i = #raw_ops[cur], 1, -1 do
			-- s = raw_ops[cur][i]
			-- print(s)
			local result = solve_op(coords, s, cur)
			if result ~= nil then
				-- print("#", result["key"], result["x"], result["y"])
				local key = result["key"]
				result["key"] = nil
				coords[key] = result
				-- print("@", key)
				if used[key] == nil then
					queue[1 + #queue] = key
					used[key] = true
				end

				print("#", key)
				-- print("!", cur, s, key, coords[key]["x"], coords[key]["y"])
				-- table.remove(raw_ops[cur], i)
			else
				-- print("*", cur, s)
				if used[cur] == nil then
					queue[1 + #queue] = cur
					used[cur] = true
				end
			end
		end

		-- if #raw_ops[cur] == 0 then
		-- 	raw_ops[cur] = nil
		-- end
	end

	if relations[cur] ~= nil then
		for _, rel in ipairs(relations[cur]) do
			if raw_ops[rel] ~= nil then
				for i, s in ipairs(raw_ops[rel]) do
					-- for i = #raw_ops[rel], 1, -1 do
					-- s = raw_ops[rel][i]
					-- print("**", s)
					local result = solve_rel(coords, s, cur)
					if result ~= nil then
						-- print("!", result["x"], result["y"])
						coords[rel] = result
						print("@", rel)
						if used[rel] == nil then
							queue[1 + #queue] = rel
							used[rel] = true
						end
						-- table.remove(raw_ops[rel], i)
					else
						if used[rel] == nil then
							queue[1 + #queue] = rel
							used[rel] = true
						end
						-- print("#", s, cur, rel)
					end
				end

				-- if #raw_ops[rel] == 0 then
				-- 	raw_ops[rel] = nil
				-- end
			end
		end
	end

	if coords["X"] ~= nil then
		break
	end
end

-- local queue = { start }
-- local visited = { [start] = 0 }
-- local came_from = {}

-- while #queue > 0 do
-- 	-- ineffective pop
-- 	local cur = table.remove(queue, 1)
-- 	if cur == "X" then
-- 		break
-- 	end

-- 	local dist = visited[cur]

-- 	for _, n in ipairs(relations[cur]) do
-- 		if visited[n] == nil or visited[n] > dist + 1 then
-- 			visited[n] = dist + 1
-- 			queue[1 + #queue] = n
-- 			came_from[n] = cur
-- 		end
-- 	end
-- end

-- local path = {}
-- local cur = "X"

-- while true do
-- 	path[1 + #path] = cur
-- 	if cur == start then
-- 		break
-- 	end
-- 	local n = came_from[cur]
-- 	cur = n
-- end

-- for i = #path, 1, -1 do
-- 	print(path[i])
-- end
