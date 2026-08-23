---@type neutron.struct.MultiplayerData
local m = _G["$Multiplayer"]
---@type neutron.server
local neu = require(string.format("%s:api/%s/api", m.pack_id, m.api_references.Neutron.latest)).server
---@type beim.server.messages
local msgs = require("beim:messages")
local base_util = require("base:util")

local sandbox = neu.sandbox
local text3d = neu.text3d

local drop_eid = entities.def_index("base:drop")
local player_entity_id = entities.def_index("base:player")

local M = {}

function M.on_content_loaded()

end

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
    -- msgs.custom_chat_message:echo({
    --     text = "reacted to attack " .. tostring(entity.transform:get_pos()[2]),
    -- })
end

function M.on_world_open()
    require("entities/player")
    require("entities/drop")
    require("entities/falling_block")
    msgs.drop_from_slot_attempt:on(drop_from_slot_attempt)
    msgs.drop_attacked:on(drop_attacked)
    neu.console.set_command("moveitems: -> Move items", {}, function()
        for _, entity in pairs(entities.get_all()) do
            if entity and entity:def_index() == drop_eid then
                entity.rigidbody:set_vel({ 10, 0, 0 })
            end
        end
    end)
end

---@param entity voxelcore.class.entity
function M.on_drop_spawned(entity)
    entity:set_enabled("base:drop", false)
    local base_drop = entity:require_component("base:drop")
    local beim_drop = entity:require_component("beim:drop")
    beim_drop.ARGS = base_drop.ARGS
    beim_drop.on_spawn()
end

function M.on_entity_spawn(uid)
    local entity = entities.get(uid)
    if entity:def_index() == drop_eid then
        M.on_drop_spawned(entity)
    end

    if entity:def_index() ~= player_entity_id then
        return
    end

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

function M.on_entity_despawn(_)
    --     if entities.def_name(entities.get_def(uid)) == "base:drop" then
    --
    --     end
end

return M
