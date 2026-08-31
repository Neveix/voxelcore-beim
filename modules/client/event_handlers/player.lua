local utils = require("tools/utils")
local neu = utils.get_neutron_client()
local msgs = utils.get_messages_client()
---@type beim.sync_mapping
local sync_mapping = require("tools/sync_mapping")

local M = {}

function M.on_entity_despawn(uid)
    sync_mapping.unmap_by_client("base:player", uid)
end

function M.on_world_open()
    neu.entities.set_handler(
        { "base:player" },
        function(uid, def, dirty)
            local def_name = entities.def_name(def)
            if dirty.pid then
                sync_mapping.map(def_name, dirty.pid, uid)
            end
        end)
end

return M
