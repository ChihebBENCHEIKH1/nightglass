local name = minetest.get_current_modname()
local plan_route = dofile(minetest.get_modpath(name) .. "/route.lua")

local link_range = 6
local route_limit = 40
local hop_interval = 0.18
local max_active_routes = 4
local active_routes = {}
local active_count = 0

local palettes = {
	{key = "amber", name = "Amber", dye = "orange"},
	{key = "teal", name = "Teal", dye = "cyan"},
	{key = "violet", name = "Violet", dye = "violet"},
}

local function emit_pulse(pos, palette)
	minetest.add_particle({
		pos = {x = pos.x, y = pos.y + 0.18, z = pos.z},
		velocity = {x = 0, y = 0.65, z = 0},
		expirationtime = 0.55,
		size = 9,
		texture = "nightglass_halo_" .. palette .. ".png",
		glow = 14,
	})
	minetest.add_particlespawner({
		amount = 14,
		time = 0.18,
		minpos = vector.add(pos, {x = -0.15, y = 0.10, z = -0.15}),
		maxpos = vector.add(pos, {x = 0.15, y = 0.34, z = 0.15}),
		minvel = {x = -0.7, y = 0.45, z = -0.7},
		maxvel = {x = 0.7, y = 1.1, z = 0.7},
		minexptime = 0.35,
		maxexptime = 0.9,
		minsize = 0.5,
		maxsize = 1.2,
		texture = "nightglass_spark_" .. palette .. ".png",
		glow = 14,
	})
end

local function pulse(origin, node_name, player_name, palette)
	if active_routes[player_name] or active_count >= max_active_routes then
		return
	end

	local bounds = {x = link_range, y = link_range, z = link_range}
	local route = plan_route(origin, function(pos)
		return minetest.find_nodes_in_area(
			vector.subtract(pos, bounds), vector.add(pos, bounds), node_name
		)
	end, link_range, route_limit)

	active_routes[player_name] = true
	active_count = active_count + 1
	for _, entry in ipairs(route) do
		local pos = entry.pos
		minetest.after(entry.hop * hop_interval, function()
			local node = minetest.get_node_or_nil(pos)
			if node and node.name == node_name then emit_pulse(pos, palette) end
		end)
	end
	minetest.after(route[#route].hop * hop_interval + 0.75, function()
		active_routes[player_name] = nil
		active_count = active_count - 1
	end)
end

for _, palette in ipairs(palettes) do
	local node_name = name .. ":lantern_" .. palette.key
	local color = palette.key
	minetest.register_node(node_name, {
		description = palette.name .. " Signal Lantern\nRight-click to signal nearby lanterns of the same color",
		drawtype = "mesh",
		mesh = "nightglass_lantern.obj",
		tiles = {"nightglass_lantern_" .. color .. ".png"},
		inventory_image = "nightglass_icon_" .. color .. ".png",
		wield_image = "nightglass_icon_" .. color .. ".png",
		paramtype = "light",
		light_source = 12,
		sunlight_propagates = true,
		is_ground_content = false,
		groups = {cracky = 3, oddly_breakable_by_hand = 2, nightglass_lantern = 1},
		sounds = default.node_sound_glass_defaults(),
		selection_box = {type = "fixed", fixed = {-0.32, -0.5, -0.32, 0.32, 0.46, 0.32}},
		collision_box = {type = "fixed", fixed = {-0.30, -0.5, -0.30, 0.30, 0.35, 0.30}},
		on_rightclick = function(pos, node, player, itemstack)
			if player and player:is_player() then
				pulse(pos, node.name, player:get_player_name(), color)
			end
			return itemstack
		end,
	})

	minetest.register_craft({
		type = "shapeless",
		output = node_name,
		recipe = {"group:nightglass_lantern", "dye:" .. palette.dye},
	})
end

minetest.register_craft({
	output = name .. ":lantern_amber 2",
	recipe = {
		{"", "default:copper_ingot", ""},
		{"default:glass", "default:torch", "default:glass"},
		{"", "default:copper_ingot", ""},
	},
})
