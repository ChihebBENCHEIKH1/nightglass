local function position_key(pos)
	return pos.x .. "," .. pos.y .. "," .. pos.z
end

local function distance_squared(a, b)
	return (a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2
end

local function position_less(a, b)
	if a.x ~= b.x then return a.x < b.x end
	if a.y ~= b.y then return a.y < b.y end
	return a.z < b.z
end

-- Breadth-first traversal gives every lantern its shortest hop count.
return function(origin, neighbors, range, limit)
	local route = {{pos = origin, hop = 0}}
	local visited = {[position_key(origin)] = true}
	local range_squared = range * range
	local index = 1

	while index <= #route and #route < limit do
		local current = route[index]
		local candidates = neighbors(current.pos)
		table.sort(candidates, function(a, b)
			local a_distance = distance_squared(current.pos, a)
			local b_distance = distance_squared(current.pos, b)
			if a_distance ~= b_distance then return a_distance < b_distance end
			return position_less(a, b)
		end)

		for _, candidate in ipairs(candidates) do
			local key = position_key(candidate)
			if not visited[key] and distance_squared(current.pos, candidate) <= range_squared then
				visited[key] = true
				route[#route + 1] = {pos = candidate, hop = current.hop + 1}
				if #route == limit then break end
			end
		end
		index = index + 1
	end

	return route
end
