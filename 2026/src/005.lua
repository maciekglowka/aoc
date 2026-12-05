local input = io.read()

function op_app(arg)
	local function f(base)
		return tonumber(tostring(base) .. tostring(arg))
	end
	return f
end

function op_mul(arg)
	local function f(base)
		return base * arg
	end
	return f
end

function op_div(arg)
	local function f(base)
		return base // arg
	end
	return f
end

function op_rep(from, to)
	local function f(base)
		local r, _ = tostring(base):gsub(from, to)
		return tonumber(r)
	end
	return f
end

function op_oct()
	local function f(base)
		local a = base
		local digits = {}
		while true do
			local r = a % 8
			digits[1 + #digits] = r
			a = a - r
			a = a // 8
			if a < 8 then
				digits[1 + #digits] = a
				break
			end
		end

		local s = table.concat(digits)
		return tonumber(s:reverse())
	end
	return f
end

function op_bak()
	local function f(base)
		local s = tostring(base)
		if #s > 1 then
			return tonumber(s:sub(1, #s - 1))
		else
			return 0
		end
	end
	return f
end

function parse_op(s)
	for _ in s:gmatch("bksp") do
		return op_bak()
	end
	for _ in s:gmatch("oct") do
		return op_oct()
	end
	for op in s:gmatch("%d%->%d") do
		local args = {}
		for d in op:gmatch("%d") do
			args[1 + #args] = d
		end
		return op_rep(args[1], args[2])
	end
	for d in s:gmatch("/(%d)") do
		return op_div(tonumber(d))
	end
	for d in s:gmatch("%*(%d)") do
		return op_mul(tonumber(d))
	end
	for d in s:gmatch("%d") do
		return op_app(tonumber(d))
	end
end

function parse(input)
	local buttons = {}
	for op in input:gmatch("%[([^%]]+)%]") do
		buttons[1 + #buttons] = parse_op(op)
	end
	return buttons
end

-- First

function find_numbers(buttons, depth)
	if depth >= 3 then
		return { [0] = true }
	end

	local numbers = {}

	for _, button in ipairs(buttons) do
		for base in pairs(find_numbers(buttons, depth + 1)) do
			numbers[base] = true
			local r = button(base)
			numbers[r] = true
		end
	end

	return numbers
end

local buttons = parse(input)
local numbers = find_numbers(buttons, 0)

local sum = 0
for n in pairs(numbers) do
	sum = sum + n
end

print(sum)

-- Second

function find_numbers_two(numbers, buttons, base)
	for _, button in ipairs(buttons) do
		local r = button(base)
		if r <= 9999 and not numbers[r] then
			numbers[r] = true
			find_numbers_two(numbers, buttons, r)
			for n in pairs(numbers) do
				numbers[n] = true
			end
		end
	end
end

local numbers = {}
find_numbers_two(numbers, buttons, 0)

local sum = 0
for n in pairs(numbers) do
	sum = sum + n
end

print(sum)
