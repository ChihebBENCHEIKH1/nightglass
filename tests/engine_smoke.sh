#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

engine="${MINETEST_BIN:-minetest}"
work_dir="$(mktemp -d)"
trap 'rm -rf -- "$work_dir"' EXIT
world="$work_dir/world"
mkdir -p "$world/worldmods/nightglass" "$world/worldmods/nightglass_probe"
cp init.lua route.lua mod.conf "$world/worldmods/nightglass/"
cp -R models textures "$world/worldmods/nightglass/"
cp tests/engine_probe/{init.lua,mod.conf} "$world/worldmods/nightglass_probe/"

cat > "$world/world.mt" <<'EOF'
gameid = minetest
backend = sqlite3
player_backend = sqlite3
auth_backend = sqlite3
EOF
cat > "$work_dir/engine.conf" <<'EOF'
bind_address = 127.0.0.1
mg_name = singlenode
server_announce = false
EOF

timeout 30s "$engine" --server --world "$world" --gameid minetest \
  --config "$work_dir/engine.conf" --logfile "$work_dir/engine.log" \
  --port "${NIGHTGLASS_TEST_PORT:-49321}"
grep -qF 'Nightglass engine checks passed' "$work_dir/engine.log"
