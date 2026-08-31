local utils = require("tools/utils")
local neu = utils.get_neutron_server()

local sandbox = neu.sandbox
local text3d = neu.text3d

local M = {}

function M.on_entity_spawn(uid)
    local entity = entities.get(uid)
    time.post_runnable(function()
        local pid = entity:get_player()
        if not pid or pid == -1 or pid == 0 then
            return
        end

        local player_obj = sandbox.players.get_by_pid(pid)
        local name = player.get_name(pid)

        if not player_obj then
            name = "[AFK] " .. name
        end

        local _, text = text3d.show({ 0, 1, 0 }, name, {
            display = "projected",
            xray_opacity = 0.3,
            render_distance = 128,
            perspective = 0.0,
        })

        if player_obj then
            text:add_blind(player_obj)
        end

        text:set_entity(uid)
    end)
end

return M
