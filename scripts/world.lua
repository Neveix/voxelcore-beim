local function register_splitted_function(name)
    return function(...)
        local f = require("shared")[name]
        if f then
            f(...)
        end
    end
end

on_world_open = register_splitted_function("on_world_open")
on_entity_spawn = register_splitted_function("on_entity_spawn")
on_entity_despawn = register_splitted_function("on_entity_despawn")
