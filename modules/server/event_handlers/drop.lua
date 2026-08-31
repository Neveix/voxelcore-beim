local M = {}

function M.on_entity_spawn(uid)
    local entity = entities.get(uid)
    entity:set_enabled("base:drop", false)
    local base_drop = entity:require_component("base:drop")
    local beim_drop = entity:require_component("beim:drop")
    beim_drop.ARGS = base_drop.ARGS
    beim_drop.on_spawn()
end

return M
