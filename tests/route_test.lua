local plan = dofile("route.lua")

local function point(x, y, z)
	return {x = x, y = y or 0, z = z or 0}
end

local function neighbors(positions)
	return function()
		local found = {}
		for i, pos in ipairs(positions) do found[i] = pos end
		return found
	end
end

local origin = point(0)

local lone = plan(origin, neighbors({origin}), 6, 40)
assert(#lone == 1 and lone[1].hop == 0, "single lantern lights once")

local chain = plan(origin, neighbors({point(12), point(5), point(18), point(6), origin}), 6, 40)
assert(#chain == 5, "cycles must visit each lantern once")
assert(chain[2].pos.x == 5 and chain[2].hop == 1, "nearest hop first")
assert(chain[3].pos.x == 6 and chain[3].hop == 1, "a six-node link is allowed")
assert(chain[4].pos.x == 12 and chain[4].hop == 2, "shortest route through the branch")
assert(chain[5].pos.x == 18 and chain[5].hop == 3, "pulse must extend beyond origin radius")

local distance = plan(origin, neighbors({point(5, 0, 5), point(0, 7), point(8)}), 6, 40)
assert(#distance == 1, "outside the 3D radius even when inside the search box")

local branch = plan(origin, neighbors({point(3), point(-3), point(0, 0, 3)}), 6, 2)
assert(#branch == 2, "limit includes the starting lantern")
assert(branch[2].pos.x == -3, "equidistant links have deterministic coordinate order")

local no_neighbors = plan(origin, function()
	error("a full route must skip neighbor lookup")
end, 6, 1)
assert(#no_neighbors == 1)

print("Nightglass route checks passed")
