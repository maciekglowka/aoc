function intersect(a, b)
	local len = math.max(#a, #b)

	local result = ""

	for i = 1, len do
		local ca = a:sub(i, i)
		local cb = b:sub(i, i)

		if ca == "?" or ca == "" then
			ca = nil
		end
		if cb == "?" or cb == "" then
			cb = nil
		end

		if ca ~= cb and ca ~= nil and cb ~= nil then
			return nil
		end

		local c = (ca or cb) or "?"
		result = result .. c
	end

	return result
end

function solve_barcode(barcode)
	-- trim end
	if #barcode == 0 then
		return 1
	else
		for i = #barcode, 1, -1 do
			if barcode:sub(i, i) ~= "?" then
				break
			end
			barcode = barcode:sub(1, i - 1)
		end
	end

	for stride = 1, #barcode do
		local chunk = barcode:sub(1, stride)
		local iter = math.ceil(#barcode / stride)

		for i = 1, iter do
			next_chunk = barcode:sub(1 + stride * i, stride * (i + 1))
			chunk = intersect(chunk, next_chunk)

			if chunk == nil then
				break
			end
		end

		if chunk ~= nil then
			return #chunk
		end
	end
end

local sum = 0

local combined = ""

-- First
for line in io.lines() do
	-- For the second part
	combined = combined .. line

	local barcode = ""

	for c in line:gmatch(".") do
		if c ~= "?" or #barcode > 0 then
			trim_start = false
			barcode = barcode .. c
		end
	end

	sum = sum + solve_barcode(barcode)
end

print(sum)

-- Second

local start = 1
for c in combined:gmatch(".") do
	if c ~= "?" then
		break
	end
	start = start + 1
end

combined = combined:sub(start)

print(solve_barcode(combined))
