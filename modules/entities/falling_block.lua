---@type neutron.struct.MultiplayerData
local m = _G["$Multiplayer"]
---@type neutron.server
local neu = require(string.format("%s:api/%s/api", m.pack_id, m.api_references.Neutron.latest)).server
local entities_api = neu.entities

entities_api.register("base:falling_block", {
    on_client_spawn = function(_, uid)
        local entity = entities.get(uid)
        return { base__falling_block = entity.components["base:falling_block"].ARGS }
    end,
    custom_fields = {},
    standard_fields = {
        tsf_pos = {
            maximum_deviation = 0.1,
            evaluate_deviation = entities_api.eval.VectorNotEquals,
        },
        tsf_rot = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.VectorNotEquals,
        },
        tsf_size = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.Never,
        },
        body_size = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.Never,
        },
        body_material = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.Never,
        },
        body_mass = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.Never,
        },
        body_elastic = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.Never,
        },
    },
    components = {
        ["base:falling_block"] = {
            maximum_deviation = 1,
            evaluate_deviation = entities_api.eval.NotEquals,
            provider = function()
                return false
            end,
        },
    },
})
