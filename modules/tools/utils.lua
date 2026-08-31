---@type neutron.struct.MultiplayerData
local m = _G["$Multiplayer"]
local neutron_chooser = require(string.format("%s:api/%s/api", m.pack_id, m.api_references.Neutron.latest))
local msgs = require("beim:declarations/messages")

---@type beim.utils
---@diagnostic disable-next-line
local M = {}

function M.get_entity(uid)
    if not uid then
        return
    end
    return entities.get(uid)
end

function M.get_messages_server() return msgs end

function M.get_messages_client() return msgs end

function M.get_neutron_server()
    return neutron_chooser.server
end

function M.get_neutron_client()
    return neutron_chooser.client
end

return M
