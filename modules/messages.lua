---@type neutron.struct.MultiplayerData
local m = _G["$Multiplayer"]
---@type neutron.server
local neu = require(string.format("%s:api/%s/api", m.pack_id, m.api_references.Neutron.latest))[m.side]

---@class beim.server.messages
local M = {
    drop_from_slot_attempt = neu.messages.new("beim", "drop_from_slot_attempt", {
        pos = "Vec3<float64>",
        rot = "Array<float64>",
        vel = "Vec3<float64>",
        slot = "int64",
        mode = "int64",
        client_drop_uid = "int64",
    }),

    drop_spawn_success = neu.messages.new("beim", "drop_spawn_success", {
        client_drop_uid = "int64",
        server_drop_uid = "int64",
    }),

    drop_spawn_fail = neu.messages.new("beim", "drop_spawn_fail", {
        client_drop_uid = "int64",
    }),

    drop_from_slot = neu.messages.new("beim", "drop_from_slot", {
        server_drop_uid = "int64",
        dropitem = "bytearray",
        pos = "Vec3<float64>",
        rot = "Array<float64>",
        vel = "Vec3<float64>",
    }),

    drop_pick_up = neu.messages.new("beim", "drop_pick_up", {
        server_drop_uid = "int64",
        pid = "int64",
        pos = "Vec3<float64>",
        rot = "Array<float64>",
        vel = "Vec3<float64>",
        dropitem = "bytearray",
    }),

    drop_stop_xz = neu.messages.new("beim", "drop_stop_xz", {
        server_drop_uid = "int64",
        pos = "Vec2<float64>",
    }),

    custom_chat_message = neu.messages.new("beim", "custom_chat_message", {
        text = "string",
    }),

    drop_attacked = neu.messages.new("beim", "drop_attacked", {
        server_drop_uid = "int64",
    }),

    drop_update_velocity = neu.messages.new("beim", "drop_update_velocity", {
        server_drop_uid = "int64",
        vel_diff = "Vec3<float64>",
    })
}

return M
