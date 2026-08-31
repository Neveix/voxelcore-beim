---@type beim.router
local routing = require("tools/router")

local M = {}

local router = routing.create({
    ["base:drop"] = "drop",
    ["base:player"] = "player",
    ["base:falling_block"] = "falling_block",
})

M.on_entity_spawn = router.on_entity_spawn
M.on_entity_despawn = router.on_entity_despawn
M.on_world_open = router.on_world_open

return M
