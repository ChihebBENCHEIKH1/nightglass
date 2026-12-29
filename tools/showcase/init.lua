local storage = minetest.get_mod_storage()
assert(minetest.get_mapgen_setting("mg_name") == "singlenode",
	"Nightglass showcase needs a disposable singlenode world")
local terrain_min = {x = -48, y = -9, z = -24}
local terrain_max = {x = 48, y = 38, z = 84}
local amber = "nightglass:lantern_amber"
local teal = "nightglass:lantern_teal"
local violet = "nightglass:lantern_violet"

local function build_scene()
	local vm = VoxelManip()
	local actual_min, actual_max = vm:read_from_map(terrain_min, terrain_max)
	local area = VoxelArea:new({MinEdge = actual_min, MaxEdge = actual_max})
	local data = vm:get_data()
	local ids = {}

	local function voxel(x, y, z, name)
		if not ids[name] then ids[name] = minetest.get_content_id(name) end
		data[area:index(x, y, z)] = ids[name]
	end

	local function path(x1, x2, z1, z2, y)
		for z = z1, z2 do
			for x = x1, x2 do
				local edge = x == x1 or x == x2 or z == z1 or z == z2
				local material = edge and "default:desert_stonebrick" or "default:stonebrick"
				if not edge and (x * 3 + z) % 7 == 0 then material = "default:stone_block" end
				voxel(x, y, z, material)
			end
		end
	end

	for z = terrain_min.z, terrain_max.z do
		for x = terrain_min.x, terrain_max.x do
			local ridge = math.max(0, 1 - math.abs(z - 67) / 25)
			local peaks = 20 + 9 * math.cos(x * 0.11) + 5 * math.sin(x * 0.27)
			local bank = math.max(0, math.abs(x) - 13) / 8
			local height = math.floor(-3 + bank + ridge * peaks + math.sin(x * 0.25 + z * 0.23))
			for y = terrain_min.y, math.max(height, 0) do
				local material = "default:stone"
				if y > height then
					material = "default:water_source"
				elseif y == height then
					material = height > 20 and "default:snowblock" or "default:dirt_with_grass"
				elseif y >= height - 3 and height < 9 then
					material = "default:dirt"
				end
				voxel(x, y, z, material)
			end
		end
	end

	path(-3, 3, -20, 41, 1)
	path(-22, 24, 8, 12, 1)
	path(-9, 9, 24, 40, 2)
	path(-6, 6, 26, 38, 3)

	local function post(x, z, deck, lantern)
		voxel(x, deck + 1, z, "default:desert_stonebrick")
		voxel(x, deck + 2, z, lantern)
	end

	for z = -8, 22, 5 do
		post(-3, z, 1, amber)
		post(3, z, 1, amber)
	end
	for x = 5, 20, 5 do post(x, 10, 1, teal) end
	for x = -20, -5, 5 do post(x, 10, 1, violet) end

	for z = 29, 31 do
		for x = -8, 8 do
			for y = 4, 16 do
				local radius = math.sqrt(x * x + (y - 8)^2)
				local foot = y < 8 and math.abs(x) >= 5 and math.abs(x) <= 7
				if foot or (y >= 8 and radius >= 5.3 and radius <= 7.2) then
					local material = (y + x) % 5 == 0 and "default:sandstonebrick" or "default:desert_stonebrick"
					voxel(x, y, z, material)
				end
			end
		end
	end
	for _, x in ipairs({-7, -4, 4, 7}) do
		post(x, 26, 3, teal)
		post(x, 35, 3, violet)
	end
	voxel(0, 15, 28, teal)

	local function pine(x, z, base, height)
		for y = 0, height do voxel(x, base + y, z, "default:pine_tree") end
		for layer = 2, height + 1 do
			local width = math.floor((height + 2 - layer) / 2)
			for dx = -width, width do
				for dz = -width, width do
					if math.abs(dx) + math.abs(dz) <= width + 1 then
						voxel(x + dx, base + layer, z + dz, "default:pine_needles")
					end
				end
			end
		end
	end

	for _, sign in ipairs({-1, 1}) do
		for i = 1, 12 do
			local x = sign * (16 + (i * 13) % 22)
			local z = 16 + (i * 11) % 34
			local ridge = math.max(0, 1 - math.abs(z - 67) / 25)
			local peaks = 20 + 9 * math.cos(x * 0.11) + 5 * math.sin(x * 0.27)
			local base = math.floor(-3 + math.max(0, math.abs(x) - 13) / 8
				+ ridge * peaks + math.sin(x * 0.25 + z * 0.23)) + 1
			if base > 0 then pine(x, z, base, 5 + i % 4) end
		end
	end

	vm:set_data(data)
	vm:write_to_map()
	storage:set_int("built", 1)
end

local views = {
	trail = {pos = {x = 0, y = 3.2, z = -12.1}, yaw = 0, pitch = -0.014},
	glass = {pos = {x = -1.4, y = 2.15, z = -10.7}, yaw = 0.45, pitch = 0.11},
	gate = {pos = {x = 0, y = 5.6, z = 17}, yaw = 0, pitch = -0.16},
}

local function prepare(player, view)
	player:set_physics_override({gravity = 0})
	player:set_pos(view.pos)
	player:set_look_horizontal(view.yaw)
	player:set_look_vertical(view.pitch)
	player:set_sky({
		type = "regular", clouds = false,
		sky_color = {night_sky = "#11142d", night_horizon = "#533d70"},
	})
	player:set_stars({visible = true, count = 850, star_color = "#dcecffaf", scale = 0.85})
	player:set_moon({visible = true, scale = 0.82})
	player:override_day_night_ratio(0.23)
	player:hud_set_flags({hotbar = false, healthbar = false, crosshair = false, wielditem = false})
	local privileges = minetest.get_player_privs(player:get_player_name())
	privileges.fly = true
	minetest.set_player_privs(player:get_player_name(), privileges)
end

minetest.register_on_joinplayer(function(player)
	local player_name = player:get_player_name()
	minetest.set_timeofday(0.9)
	local initialized = storage:get_int("built") == 1
	if not initialized then build_scene() end
	minetest.after(0.4, function()
		local live_player = minetest.get_player_by_name(player_name)
		if live_player then prepare(live_player, views.trail) end
	end)
end)

minetest.register_chatcommand("glassview", {
	params = "trail | glass | gate",
	description = "Move to a Nightglass showcase camera",
	func = function(name, parameter)
		local view = views[parameter]
		if not view then return false, "Choose trail, glass or gate." end
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Join the world first." end
		prepare(player, view)
		return true
	end,
})

minetest.register_chatcommand("glasspulse", {
	description = "Activate the first lantern in the showcase trail",
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Join the world first." end
		local pos = {x = -3, y = 3, z = -8}
		local node = minetest.get_node(pos)
		if node.name ~= amber then return false, "The first amber lantern is missing." end
		minetest.registered_nodes[node.name].on_rightclick(pos, node, player, ItemStack())
		return true
	end,
})
