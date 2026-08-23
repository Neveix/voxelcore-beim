---@type sync_mapping
local sync_mapping = require("sync_mapping")
---@type predict_repo
local predict_repo = require("predict_repo")
---@type beim.utils
local beim_utils = require("beim:utils")

local tsf = entity.transform
local body = entity.rigidbody
local rig = entity.skeleton

local def_index = entity:def_index()
local def_name = entity:def_name()

body_og_set_vel = body.set_vel

last_tsf_pos_update = time.precise_utc_time()
local inair = true
local SCALE = 0.3
local scale = { 1, 1, 1 }
local rotation = mat4.rotate({
    math.random(), math.random(), math.random()
}, 360)
local server = not vc.is_client()
local pick_up_target = nil
local inside_pick_up_sensor = {}
is_ghost = false

---@type beim.server.messages|beim.client.messages
local msgs

if server then
    msgs = require("messages")
else
    msgs = require("messages")
end

local function update_model()
    local matrix = mat4.idt()
    rig:set_model(0, item.model_name(SAVED_DATA.dropitem.id))
    local bodysize = math.min(scale[1], scale[2], scale[3])
    body:set_size(vec3.mul({ scale[1], bodysize, scale[3] }, SCALE))
    mat4.mul(matrix, rotation, matrix)
    mat4.scale(matrix, scale, matrix)
    rig:set_matrix(0, matrix)
end

local function apply_args()
    local args_dropitem = ARGS and {
        id = ARGS.id,
        count = ARGS.count,
        data = ARGS.data,
    }
    SAVED_DATA.dropitem = SAVED_DATA.dropitem or args_dropitem or {
        id = item.index("base:stone.item"),
        count = 1,
    }
    SAVED_DATA.timer = ARGS.pickup_delay or SAVED_DATA.timer or 0
end

function wrap_body_set_vel()
    body.set_vel = function(body_, vel)
        local old_vel = body:get_vel()
        msgs.drop_update_velocity:echo({
            server_drop_uid = entity:get_uid(),
            vel_diff = vec3.sub(vel, old_vel),
        })
        body_og_set_vel(body_, vel)
    end
end

function on_spawn()
    apply_args()

    if not server then
        update_model()
    end
end

local function on_stopped_xz()
    local pos = tsf:get_pos()
    msgs.drop_stop_xz:echo({
        server_drop_uid = entity:get_uid(),
        pos = { pos[1], pos[3] },
    })
end

local stopped_last_pos = nil
local stopped_already_sent = false
local function check_stopping()
    local pos = tsf:get_pos()
    if not stopped_last_pos then
        stopped_last_pos = pos
        return
    end
    if vec3.length(vec3.sub(pos, stopped_last_pos)) < 0.001 then
        if not stopped_already_sent then
            local vel = body:get_vel()
            local speed = vec2.length({ vel[1], vel[3] })
            if speed < 0.1 then
                on_stopped_xz()
                stopped_already_sent = true
            end
        end
        return
    end
    stopped_already_sent = false
    stopped_last_pos = pos
end

function on_grounded()
    if not server then
        local matrix = mat4.idt()
        mat4.rotate(matrix, { 0, 1, 0 }, math.random() * 360, matrix)
        mat4.rotate(matrix, { 1, 0, 0 }, 90, matrix)
        mat4.scale(matrix, scale, matrix)
        rig:set_matrix(0, matrix)
        inair = false
    end
end

function on_fall()
    if not server then
        inair = true
    end
end

function on_render()
    if not server then
        if inair then
            local dt = time.delta();

            mat4.rotate(rotation, { 0, 1, 0 }, 240 * dt, rotation)
            mat4.rotate(rotation, { 0, 0, 1 }, 240 * dt, rotation)

            local matrix = mat4.idt()
            mat4.mul(matrix, rotation, matrix)
            mat4.scale(matrix, scale, matrix)
            rig:set_matrix(0, matrix)
        end
    end
end

local function perform_item_unification(other)
    local beim_drop = other:require_component("beim:drop")
    local odropitem = beim_drop.SAVED_DATA.dropitem
    local dropitem = SAVED_DATA.dropitem
    if odropitem.id == dropitem.id and not odropitem.data then
        local stack = item.stack_size(dropitem.id)
        local sum = (dropitem.count or 0) + (odropitem.count or 0)
        if sum == 0 then
            entity:despawn();
            odropitem:despawn();
        elseif sum <= stack then
            dropitem.count = 0
            odropitem.count = sum
            entity:despawn()
        end
    end
end

function mark_picking_up(pid)
    pick_up_target = pid
    body:set_body_type("kinematic")
end

local function perform_pick_up(pid)
    ---@type neutron.struct.MultiplayerData
    local m = _G["$Multiplayer"]
    ---@type neutron.server
    local neu = require(string.format("%s:api/%s/api", m.pack_id, m.api_references.Neutron.latest)).server
    msgs.drop_pick_up:echo({
        server_drop_uid = entity:get_uid(),
        pid = pid,
        pos = tsf:get_pos(),
        rot = tsf:get_rot(),
        vel = body:get_vel(),
        dropitem = neu.bson.serialize(SAVED_DATA.dropitem),
    })
    entity:despawn()
    local dropitem = SAVED_DATA.dropitem
    inventory.add(player.get_inventory(pid), dropitem.id, dropitem.count, dropitem.data)
end

function on_sensor_enter(index, oid)
    local other = entities.get(oid)
    if not other then
        return
    end
    local pid = other:get_player()
    if index == 1 and pid ~= -1 then
        inside_pick_up_sensor[pid] = true
    end
    if server then
        if pid == -1 or pid == nil then
            -- other is base:drop too
            if index == 0 and other:def_index() == def_index then
                perform_item_unification(other)
            end
            return
        end
        return
    end
end

function on_sensor_exit(index, oid)
    local other = entities.get(oid)
    if not other then
        return
    end
    if index == 1 then
        local pid = other:get_player()
        if pid == -1 or pid == nil then
            return
        end
        inside_pick_up_sensor[pid] = nil
    end
end

local function animate_picking_up()
    if not pick_up_target then
        return
    end
    local pl_uid = sync_mapping.get_client_uid("base:player", pick_up_target)
    if not pl_uid then
        entity:despawn()
        return
    end
    local pl_ent = entities.get(pl_uid)
    if not pl_ent then
        entity:despawn()
        return
    end
    local ppos = pl_ent.transform:get_pos()
    local pvel = pl_ent.rigidbody:get_vel()
    local diff_vec = vec3.sub(ppos, tsf:get_pos())
    body:set_vel(vec3.add(pvel, vec3.mul(diff_vec, 10)))
    if vec3.length(vec3.sub(ppos, tsf:get_pos())) < 0.25
    then
        local pick_up_target_player = pl_ent:get_player()
        local volume = 1
        local pitch = 0.8 + math.random() * 0.4
        local channel = "regular"
        if pick_up_target_player == player.get_all()[1] then
            audio.play_sound_2d("events/pickup", volume, pitch, channel)
        else
            audio.play_sound("events/pickup", ppos[1], ppos[2], ppos[3], volume, pitch, channel)
        end
        entity:despawn()
    end
end

local function ghost_check_difference_with_predicted()
    if not is_ghost or server then
        return
    end
    local guid = entity:get_uid()
    local pentity = beim_utils.get_entity(predict_repo.get_by_guid(guid).puid)
    if not pentity then
        return
    end
    local pos = tsf:get_pos()
    local ppos = pentity.transform:get_pos()
    local vel = body:get_vel()
    -- local pvel = pentity.rigidbody:get_vel()
    local pos_diff = vec2.distance({ pos[1], pos[3] }, { ppos[1], ppos[3] })

    local time_diff = time.precise_utc_time() - last_tsf_pos_update
    local norm_td = 1 + time_diff / 0.01

    local vel_diff = vec2.distance({ vel[1], vel[3] }, { 0, 0 })
    local norm_vd = 1 + vel_diff / 1
    if pos_diff > 2 * norm_td * norm_vd then
        pentity.transform:set_pos(pos)
        pentity.rigidbody:set_vel(vel)
        console.chat(string.format("update predicted pos, pos_diff=%s, norm_td=%s, norm_vd=%s", pos_diff,
            norm_td,
            norm_vd))
    end
end

function on_update(tps)
    if server then
        SAVED_DATA.timer = SAVED_DATA.timer - 1.0 / tps
        if SAVED_DATA.timer <= 0 then
            for pid, _ in pairs(inside_pick_up_sensor) do
                perform_pick_up(pid)
                return
            end
        end
        check_stopping()
        return
    end
    ghost_check_difference_with_predicted()
    animate_picking_up()
end

function react_to_attack()
    local vel = body:get_vel()
    vel[2] = vel[2] + 10
    body:set_vel(vel)
end

local function send_drop_attacked(puid)
    local suid = predict_repo.get_by_puid(puid).suid
    ---@type beim.client.messages
    ---@diagnostic disable-next-line
    local msgs = msgs
    if suid then
        console.chat("drop attacked sent")
        msgs.drop_attacked:send({ server_drop_uid = suid })
    end
end

function on_attacked()
    if server or is_ghost then
        return
    end
    react_to_attack()
    local puid = entity:get_uid()
    local predict_bindings = predict_repo.get_by_puid(puid)
    local gentity = beim_utils.get_entity(predict_bindings.guid)
    if gentity then
        local beim_drop = gentity:require_component("beim:drop")
        beim_drop.react_to_attack()
    end
    if predict_bindings.suid then
        send_drop_attacked(puid)
    else
        predict_repo.add_listener_by_uid(puid, "suid_added", function()
            send_drop_attacked(puid)
            predict_repo.remove_listener_of_uid(puid, "suid_added")
        end)
    end
end

local already_handled_on_ghost_spawn = false
function on_custom_field_update(field, value)
    if not already_handled_on_ghost_spawn and field == "on_ghost_spawn" then
        is_ghost = true
        already_handled_on_ghost_spawn = true
        local suid = value.uid
        local guid = entity:get_uid()
        sync_mapping.map(def_name, suid, guid)
        predict_repo.register_as_ghost(suid, guid, function(_, _, puid)
            local pentity = entities.get(puid)
            if not pentity then
                return
            end
            tsf:set_pos(pentity.transform:get_pos())
            body:set_vel(pentity.rigidbody:get_vel())
            body:set_gravity_scale(pentity.rigidbody:get_gravity_scale())
            rig:set_visible(nil, false)
        end, function()
            tsf:set_pos(value.pos)
            body:set_vel(value.vel)
        end)
        body:set_gravity_scale(1)
        body:set_body_type("dynamic")
    elseif field == "dropitem" then
        SAVED_DATA.dropitem = value
        update_model()
    elseif field == "tsf_pos" then
        tsf:set_pos(value)
        last_tsf_pos_update = time.precise_utc_time()
    end
end
