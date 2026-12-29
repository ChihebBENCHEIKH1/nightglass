# Nightglass

[![Tests](https://github.com/ChihebBENCHEIKH1/nightglass/actions/workflows/tests.yml/badge.svg)](https://github.com/ChihebBENCHEIKH1/nightglass/actions/workflows/tests.yml)

Nightglass adds craftable signal lanterns to Minetest Game on Luanti.

![Amber lanterns light up a stone bridge toward a mountain arch, with violet and teal trails on either side](docs/trail.png)

## Play

Craft a lantern, place a few along a trail, and right-click one. The pulse travels through nearby lanterns of the same color. Use amber, teal and violet to mark separate routes through a base, cave or village.

1. Install [Luanti](https://www.luanti.org/downloads/) and [Minetest Game](https://content.luanti.org/packages/Minetest/minetest_game/).
2. Clone this repository into the `mods/nightglass` directory inside your Luanti user-data folder.
3. Open a Minetest Game world with Nightglass enabled. In creative mode, search for **Signal Lantern**.

```sh
mkdir -p mods
git clone https://github.com/ChihebBENCHEIKH1/nightglass.git mods/nightglass
```

In survival, this recipe makes two amber lanterns. Combine a lantern with orange, cyan or violet dye to change its color.

| Left | Center | Right |
| --- | --- | --- |
| | Copper ingot | |
| Glass | Torch | Glass |
| | Copper ingot | |

![A light pulse moving along the amber trail](docs/pulse.gif)

## How the signal works

Each hop can reach a matching lantern up to six nodes away in any direction. The pulse follows branching paths through loaded terrain, with a cap of 40 lanterns per activation. The server checks the color again before a lantern flashes.

The lantern mesh, textures and pulse sprites are original. [Recreate the demo scene](docs/showcase.md) to see all three colors in-game.

## Verify and build

Tested in Minetest 5.4.1 with Minetest Game. The engine test checks crafting, route propagation, color separation, repeat input and recoloring while a pulse is in flight.

```sh
lua5.1 tests/route_test.lua
bash tests/engine_smoke.sh
```

Run `python tools/build_assets.py` with Pillow installed to regenerate the model and textures.

## License

The mod, its source and its original assets are [MIT licensed](LICENSE). The [demo captures](docs/showcase.md#media-credits) include Minetest Game scenery under CC BY-SA 3.0.
