---@type neutron.struct.MultiplayerData
local m = _G["$Multiplayer"]
---@type neutron.client
local neu = require(string.format("%s:api/%s/api", m.pack_id, m.api_references.Neutron.latest)).client
---@type beim.client.messages
local msgs = require("beim:messages")
local base_util = require("base:util")
---@type sync_mapping
local sync_mapping = require("sync_mapping")
---@type predict_repo
local predict_repo = require("predict_repo")

local drop_def_name = "base:drop"
local drop_eid = entities.def_index(drop_def_name)

local og_drop_from_slot = base_util.drop_from_slot

local M = {}

---@param data table
local function drop_spawn_success(data)
    local puid = data.client_drop_uid
    local suid = data.server_drop_uid
    sync_mapping.map(drop_def_name, suid, puid)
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
local function drop_stop(data)
    local server_uid = data.server_drop_uid
    local client_uid = sync_mapping.get_client_uid(drop_def_name, server_uid)
    if not client_uid then
        return
    end
    local entity = entities.get(client_uid)
    if not entity then
        return
    end
    entity.transform:set_pos(data.pos)
    entity.rigidbody:set_vel(data.vel)
end

---@param data table
local function custom_chat_message(data)
    console.chat(data.text)
end

function M.on_world_open()
    neu.entities.desync("base:drop")
    neu.entities.desync("base:falling_block")
    base_util.drop_from_slot = drop_from_slot
    msgs.drop_spawn_success:on(drop_spawn_success)
    msgs.drop_spawn_fail:on(drop_spawn_fail)
    msgs.drop_pick_up:on(drop_pick_up)
    msgs.drop_stop:on(drop_stop)
    msgs.custom_chat_message:on(custom_chat_message)
    neu.entities.set_handler(
        { "base:player" },
        function(uid, def, dirty)
            local def_name = entities.def_name(def)
            sync_mapping.map(def_name, dirty.pid, uid)
        end)
end

---@param entity voxelcore.class.entity
function M.on_drop_spawned(entity)
    entity:set_enabled("base:drop", false)
    local base_drop = entity:require_component("base:drop")
    local beim_drop = entity:require_component("beim:drop")
    beim_drop.ARGS = table.merge(base_drop.ARGS, beim_drop.ARGS)
    beim_drop.on_spawn()
end

function M.on_entity_spawn(uid)
    local entity = entities.get(uid)
    if entity and entity:def_index() == drop_eid then
        M.on_drop_spawned(entity)
    end
end

function M.on_entity_despawn(uid)
    local entity = entities.get(uid)
    local def_name = entity:def_name()
    local def_index = entity:def_index()
    if def_index == drop_eid then
        sync_mapping.unmap_by_client(def_name, uid)
    end
end

return M
