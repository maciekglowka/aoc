local pattern = "abcde"
local pass_start = 60
local pass_len = 8

local pattern_length = #pattern
pass_start = pass_start + 100000000000000

function find_chunk(i)
	local base_index = i - pattern_length

	local idx = 0
	local chunk = 0

	while idx < base_index do
		chunk = chunk + 1
		idx = idx + chunk
	end

	return chunk, idx + pattern_length - chunk + 1
end

function find_char(i)
	if i <= pattern_length then
		return pattern:sub(i, i)
	end

	local chunk, start = find_chunk(i)
	local chunk_offset = i - start

	-- index of the first chunk char
	local first_chunk_char = 2 * chunk - 1
	return find_char(first_chunk_char - chunk_offset)
end

local i = pass_start
local result = {}

while i < pass_start + pass_len do
	-- probably should reuse prev char chunk data ;)
	result[1 + #result] = find_char(i)
	i = i + 1
end

print(table.concat(result))
