---@type neutron.struct.MultiplayerData
local m = _G["$Multiplayer"]
---@type neutron.server
local neu = require(string.format("%s:api/%s/api", m.pack_id, m.api_references.Neutron.latest)).server
local entities_api = neu.entities

entities_api.register("base:player", {
    custom_fields = {
        pid = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.NotEquals,
            provider = function(uid)
                local entity = entities.get(uid)
                return entity:get_player()
            end,
        }
    },
    standard_fields = {
        tsf_pos = {
            maximum_deviation = 0.1,
            evaluate_deviation = entities_api.eval.VectorNotEquals,
        },
    },
    components = {
        ["base:player_animator"] = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.NotEquals,
            provider = function()
                return false
            end,
        },
    },
    -- Рука
    models = {
        [3] = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.NotEquals,
            provider = function(uid, _)
                local entity = entities.get(uid)
                local pid = entity:get_player()
                if not pid or pid == -1 then
                    return
                end

                local id, _ = inventory.get(player.get_inventory(entity:get_player()))
                if id == 0 then
                    return ""
                end

                return item.model_name(id)
            end,
        },
    },
    matrix = {
        -- Туловище
        [1] = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.VectorNotEquals,
            provider = function(uid, key)
                local entity = entities.get(uid)
                local pid = entity:get_player()
                if not pid or pid == -1 then
                    return
                end

                local rx, ry, rz = player.get_rot(pid)
                return mat4.rotate({ 0, 1, 0 }, rx)
            end,
        },
        -- Голова
        [2] = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.VectorNotEquals,
            provider = function(uid, key)
                local entity = entities.get(uid)
                local pid = entity:get_player()
                if not pid or pid == -1 then
                    return
                end

                local rx, ry, rz = player.get_rot(pid)
                return mat4.rotate({ 1, 0, 0 }, ry)
            end,
        },
    },
})
