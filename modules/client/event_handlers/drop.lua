local utils = require("tools/utils")
local neu = utils.get_neutron_client()
local msgs = utils.get_messages_client()
local base_util = require("base:util")
---@type beim.predict_repo
local predict_repo = require("tools/predict_repo")

local og_drop_from_slot = base_util.drop_from_slot

local M = {}

---@param data table
local function drop_spawn_success(data)
    local puid = data.client_drop_uid
    local suid = data.server_drop_uid
    predict_repo.register_as_predicted(suid, puid)
end

---@param data table
local function drop_spawn_fail(data)
    local entity = entities.get(data.client_drop_uid)
    if not entity then
        return
    end
    entity:despawn()
end

---@param data table
local function drop_pick_up(data)
    local suid = data.server_drop_uid
    local pentity = utils.get_entity(predict_repo.get_by_suid(suid).puid)
    if pentity then
        pentity:despawn()
    end
    local dropitem = neu.bson.deserialize(data.dropitem)
    local entity = entities.spawn("base:drop", data.pos, {
        base__drop = dropitem
    })
    entity.transform:set_rot(data.rot)
    entity.rigidbody:set_vel(data.vel)
    local beim_drop = entity:require_component("beim:drop")
    beim_drop.mark_picking_up(data.pid)
end

local function drop_from_slot(pid, invid, slot, mode, dir_shift)
    print("drop from slot called")
    ---@type voxelcore.class.entity?
    local entity, err = og_drop_from_slot(pid, invid, slot, mode, dir_shift)
    if entity == nil then
        return nil, err
    end
    local puid = entity:get_uid()
    msgs.drop_from_slot_attempt:send({
        pos = entity.transform:get_pos(),
        rot = entity.skeleton:get_matrix(0),
        vel = entity.rigidbody:get_vel(),
        slot = slot,
        mode = mode,
        client_drop_uid = puid,
    })
    return entity, nil
end

---@param data table
local function drop_stop_xz(data)
    local suid = data.server_drop_uid
    local gentity = utils.get_entity(predict_repo.get_by_suid(suid).guid)
    if not gentity then
        return
    end
    local pos = gentity.transform:get_pos()
    if vec2.distance({ pos[1], pos[3] }, data.pos) > 0.5 then
        pos[1] = data.pos[1]
        pos[3] = data.pos[2]
        gentity.transform:set_pos(pos)
    end
end

---@param data table
local function drop_update_velocity(data)
    local suid = data.server_drop_uid
    local gentity = utils.get_entity(predict_repo.get_by_suid(suid).guid)
    if not gentity then
        return
    end
    local body = gentity.rigidbody
    body:set_vel(vec3.add(body:get_vel(), data.vel_diff))
end

function M.on_world_open()
    neu.entities.desync("base:drop")
    base_util.drop_from_slot = drop_from_slot
    msgs.drop_spawn_success:on(drop_spawn_success)
    msgs.drop_spawn_fail:on(drop_spawn_fail)
    msgs.drop_pick_up:on(drop_pick_up)
    msgs.drop_stop_xz:on(drop_stop_xz)
    msgs.drop_update_velocity:on(drop_update_velocity)
end

function M.on_entity_spawn(uid)
    local entity = entities.get(uid)
    entity:set_enabled("base:drop", false)
    local base_drop = entity:require_component("base:drop")
    local beim_drop = entity:require_component("beim:drop")
    beim_drop.ARGS = table.merge(base_drop.ARGS, beim_drop.ARGS)
    beim_drop.on_spawn()
end

function M.on_entity_despawn(uid)
    local pentity = utils.get_entity(predict_repo.get_by_guid(uid).puid)
    if pentity then
        pentity:despawn()
    end
end

return M
