local utils = require("tools/utils")
local neu = utils.get_neutron_server()
local msgs = utils.get_messages_server()
local base_util = require("base:util")

local M = {}

---@param client neutron.class.client
---@param data table
local function drop_from_slot_attempt(client, data)
    local pid = client.player.pid
    local slot = data.slot
    local invid
    if slot == -1 then
        invid = -1
        slot = 0
        msgs.drop_spawn_fail:tell(client,
            { client_drop_uid = data.client_drop_uid })
        return
    else
        invid = player.get_inventory(pid)
    end
    ---@type voxelcore.class.entity?
    local entity = base_util.drop_from_slot(pid, invid, data.slot, data.mode)
    if entity == nil then
        msgs.drop_spawn_fail:tell(client,
            { client_drop_uid = data.client_drop_uid })
        return
    end
    local beim_drop = entity:require_component("beim:drop")

    beim_drop.SAVED_DATA.timer = 0.8
    entity.transform:set_pos(data.pos)
    entity.skeleton:set_matrix(0, data.rot)
    entity.rigidbody:set_vel(data.vel)

    beim_drop.wrap_body_set_vel()

    msgs.drop_spawn_success:tell(client, {
        client_drop_uid = data.client_drop_uid,
        server_drop_uid = entity:get_uid(),
    })
    msgs.drop_from_slot:selective_echo({
        server_drop_uid = entity:get_uid(),
        dropitem = neu.bson.serialize(beim_drop.SAVED_DATA.dropitem),
        pos = data.pos,
        rot = data.rot,
        vel = data.vel,
    }, function(cl)
        return cl ~= client
    end)
end

---@param cl neutron.class.client
---@param data table
local function drop_attacked(cl, data)
    local suid = data.server_drop_uid
    local entity = entities.get(suid)
    if not entity then
        return
    end
    local beim_drop = entity:require_component("beim:drop")
    beim_drop.react_to_attack(cl)
end

function M.on_world_open()
    require("entities/player")
    require("entities/drop")
    require("entities/falling_block")
    msgs.drop_from_slot_attempt:on(drop_from_slot_attempt)
    msgs.drop_attacked:on(drop_attacked)
end

return M
