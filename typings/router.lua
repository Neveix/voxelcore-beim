---@meta

---@alias beim.class.router_bindings table<str, str>

---@class beim.class.router
---@field bindings beim.class.router_bindings
---@field on_entity_spawn fun(uid: int)
---@field on_entity_despawn fun(uid: int)
---@field on_world_open fun()

---@class beim.router
---@field create fun(bindings: beim.class.router_bindings): beim.class.router
