---@type neutron.struct.MultiplayerData
local m = _G["$Multiplayer"]
---@type beim.router
---@diagnostic disable-next-line
local M = {}

local function safe_require(path)
    local success, res = pcall(require, path)
    if not success then
        return nil
    end
    return res
end

local function safe_call(f, ...)
    if f then
        f(...)
    end
end

local function safe_require_and_call(path, event_name, ...)
    local mod = safe_require(path)
    if not mod then
        return
    end
    safe_call(mod[event_name], ...)
end


---@param event_name str
local function build_world_event(event_name)
    ---@param router beim.class.router
    return function(router)
        safe_require_and_call("beim:" .. m.side .. "/event_handlers/world", event_name)
        for _, module_name in pairs(router.bindings) do
            safe_require_and_call("beim:" .. m.side .. "/event_handlers/" .. module_name, event_name)
        end
    end
end

---@param event_name str
local function build_entity_event(event_name)
    ---@param router beim.class.router
    ---@param uid int
    return function(router, uid)
        local entity = entities.get(uid)
        if not entity then
            return
        end
        for entity_name, module_name in pairs(router.bindings) do
            if entity_name == entity:def_name() then
                safe_require_and_call("beim:" .. m.side .. "/event_handlers/" .. module_name, event_name, uid)
                return
            end
        end
    end
end

---@param obj table
---@param func function
local function bind(obj, func)
    return function(...)
        func(obj, ...)
    end
end

function M.create(bindings)
    local res = {}
    res.bindings = bindings
    res.on_entity_spawn = bind(res, build_entity_event("on_entity_spawn"))
    res.on_entity_despawn = bind(res, build_entity_event("on_entity_despawn"))
    res.on_world_open = bind(res, build_world_event("on_world_open"))

    return res
end

return M
