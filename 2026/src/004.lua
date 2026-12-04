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

for line in io.lines() do
	local barcode = ""

	for c in line:gmatch(".") do
		if c ~= "?" or #barcode > 0 then
			trim_start = false
			barcode = barcode .. c
		end
	end

	print(barcode)

	-- trim end
	if #barcode > 0 then
		for i = #barcode, 1, -1 do
			if barcode:sub(i, i) ~= "?" then
				break
			end
			barcode = barcode:sub(1, i - 1)
		end
	end

	print(barcode)

	for stride = 1, #barcode do
		local chunk = barcode:sub(1, stride)
		local iter = math.ceil(#barcode / stride)

		print("@@@", chunk, iter)

		for i = 1, iter do
			next_chunk = barcode:sub(stride * i, stride * (i + 1))
			chunk = intersect(chunk, next_chunk)
			print("#", chunk, next_chunk, i)
			if chunk == nil then
				break
			end
		end

		if chunk ~= nil then
			print("$$$", chunk)
			break
		end
	end

	break
end
