local m = _G["$Multiplayer"]
local PACK_ID = "beim"

local function register_splitted_function(name)
    return function(...)
        local side = "client"
        if m.side == "server" then
            side = "server"
        end
        local f = require(PACK_ID .. ":" .. side)[name]
        if f then
            f(...)
        end
    end
end

on_world_open = register_splitted_function("on_world_open")
on_entity_spawn = register_splitted_function("on_entity_spawn")
on_entity_despawn = register_splitted_function("on_entity_despawn")
