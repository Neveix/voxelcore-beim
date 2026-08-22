---@type neutron.struct.MultiplayerData
local m = _G["$Multiplayer"]
local PACK_ID = "beim"

function on_content_loaded()
    if m.side == "server" then
        local server_actions = require(PACK_ID .. ":server")
        server_actions.on_content_loaded()
    end
end
