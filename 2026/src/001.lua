lookup = {}
list = {}

function swap_up(idx)
	local above = list[idx - 1]
	list[idx - 1] = list[idx]
	list[idx] = above

	lookup[list[idx][1]] = idx
	lookup[list[idx - 1][1]] = idx - 1
end

for line in io.lines() do
	key = tonumber(line)
	if lookup[key] == nil then
		lookup[key] = #list + 1
		table.insert(list, { key, 1 })
	else
		idx = lookup[key]
		list[idx][2] = list[idx][2] + 1

		while idx > 1 and list[idx - 1][2] < list[idx][2] do
			swap_up(idx)
			idx = idx - 1
		end
	end
end

print(list[1][1] * list[2][1] * list[3][1])

last = #list
print(list[last][1] * list[last - 1][1] * list[last - 2][1])
