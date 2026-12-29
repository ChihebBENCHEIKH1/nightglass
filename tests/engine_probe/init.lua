local amber = "nightglass:lantern_amber"
local teal = "nightglass:lantern_teal"
local nearby = {x = 0, y = 0, z = 0}
local middle = {x = 4, y = 0, z = 0}
local end_point = {x = 9, y = 0, z = 0}
local player = {
	is_player = function() return true end,
	get_player_name = function() return "nightglass_probe" end,
}

minetest.register_on_mods_loaded(function()
	minetest.after(0, function()
		local lamp = assert(minetest.registered_nodes[amber])
		assert(lamp.light_source == 12 and lamp.drawtype == "mesh")
		local craft = minetest.get_craft_result({
			method = "normal", width = 1,
			items = {ItemStack(amber), ItemStack("dye:cyan")},
		})
		assert(craft.item:get_name() == teal, "shapeless teal recipe must register")

		local vm = VoxelManip()
		vm:read_from_map({x = -10, y = -10, z = -10}, {x = 30, y = 10, z = 10})
		for _, pos in ipairs({nearby, middle, end_point, {x = 19, y = 0, z = 0}}) do
			minetest.set_node(pos, {name = amber})
		end
		minetest.set_node({x = 1, y = 0, z = 0}, {name = teal})

		local flashes = {}
		local real_particle = minetest.add_particle
		minetest.add_particle = function(particle)
			assert(particle.texture == "nightglass_halo_amber.png")
			flashes[#flashes + 1] = particle.pos.x
			return real_particle(particle)
		end

		local function signal()
			lamp.on_rightclick(nearby, {name = amber}, player, ItemStack())
		end

		signal()
		signal()
		minetest.after(1.3, function()
			assert(table.concat(flashes, ",") == "0,4,9",
				"pulse must reach the connected amber trail once in hop order")
			flashes = {}
			signal()
			minetest.set_node(end_point, {name = teal})
		end)
		minetest.after(2.1, function()
			assert(table.concat(flashes, ",") == "0,4", "skip a recolored lantern in flight")
			minetest.add_particle = real_particle
			minetest.log("action", "Nightglass engine checks passed")
			minetest.request_shutdown()
		end)
	end)
end)
