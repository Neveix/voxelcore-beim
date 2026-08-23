---@type neutron.struct.MultiplayerData
local m = _G["$Multiplayer"]
---@type neutron.server
local neu = require(string.format("%s:api/%s/api", m.pack_id, m.api_references.Neutron.latest)).server
local entities_api = neu.entities

entities_api.register("base:drop", {
    on_client_spawn = function(_, uid)
        local entity = entities.get(uid)
        return { beim__drop = entity.components["beim:drop"].ARGS }
    end,
    custom_fields = {
        on_ghost_spawn = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.NotEquals,
            provider = function(uid)
                local entity = entities.get(uid)
                return {
                    uid = uid,
                    pos = entity.transform:get_pos(),
                    vel = entity.rigidbody:get_vel(),
                }
            end,
        },
        dropitem = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.NotEquals,
            provider = function(uid)
                local entity = entities.get(uid)
                local saved = entity:require_component("beim:drop").SAVED_DATA
                local res = saved.dropitem
                if res == nil then
                    error("dropitem == nil")
                    return {}
                end
                return saved.dropitem
            end
        },
        tsf_pos = {
            maximum_deviation = 0.15,
            evaluate_deviation = function(_, cur_val, client_val)
                if client_val == nil then
                    return math.huge
                end
                return vec3.length(vec3.sub(cur_val, client_val))
            end,
            provider = function(uid)
                local entity = entities.get(uid)
                local pos = entity.transform:get_pos()
                return {
                    pos[1],
                    pos[2],
                    pos[3],
                    utc = time.precise_utc_time(),
                }
            end
        },
        -- utc_time = {
        --     maximum_deviation = 0.01,
        --     evaluate_deviation = function(_, cur_val, client_val)
        --         if client_val == nil then
        --             return math.huge
        --         end
        --         return math.abs(cur_val - client_val)
        --     end,
        --     provider = function(uid)
        --         return time.precise_utc_time()
        --     end
        -- },
    },
    standard_fields = {
        -- tsf_pos = {
        --     maximum_deviation = 0.15,
        --     evaluate_deviation = function(_, cur_val, client_val)
        --         if client_val == nil then
        --             return 0
        --         end
        --         return vec3.length(vec3.sub(cur_val, client_val))
        --     end,
        -- },
        -- tsf_rot = {
        --     maximum_deviation = 1,
        --     evaluate_deviation = entities_api.eval.Never,
        -- },
        -- tsf_size = {
        --     maximum_deviation = 1,
        --     evaluate_deviation = entities_api.eval.Never,
        -- },
        -- body_material = {
        --     maximum_deviation = 1,
        --     evaluate_deviation = entities_api.eval.Never,
        -- },
        -- body_mass = {
        --     maximum_deviation = 1,
        --     evaluate_deviation = entities_api.eval.Never,
        -- },
        -- body_elastic = {
        --     maximum_deviation = 1,
        --     evaluate_deviation = entities_api.eval.Never,
        -- },
    },
    components = {
        ["base:drop"] = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.NotEquals,
            provider = function()
                return false
            end,
        },
    },
}, function(name, args, client)
    if type(args) == "nil" then
        error("sent args == nil")
    end
    local tbl = table.merge({ name }, args)

    local dropped_id = args[2].base__drop.id
    local dropped_count = args[2].base__drop.count

    local invid, slot = player.get_inventory(client.player.pid)
    local item_id, item_count = inventory.get(invid, slot)

    if item_id ~= dropped_id then
        inventory.set(invid, slot, item_id, item_count)
        return
    end
    local remains = item_count - dropped_count

    if remains == 0 then
        item_id = 0
    elseif remains < 0 then
        inventory.set(invid, slot, item_id, item_count)
        return
    end

    inventory.set(invid, slot, item_id, remains)
    local ent = entities.spawn(unpack(tbl))
    if ent == nil then
        error("cannot spawn " .. name)
    end
end)
