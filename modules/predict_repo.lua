---@type predict_repo
---@diagnostic disable-next-line
local M = {}

---@type table<int, int> server -> ghost map
local s2g = {}
---@type table<int, int> server -> predicted map
local s2p = {}
---@type table<int, fun(suid: int, guid: int, puid: int)>
local s2cb = {}

function M.register_as_ghost(
    suid, guid,
    cb_on_both_registered,
    cb_only_ghost_registered
)
    if s2g[suid] then
        return
    end
    s2g[suid] = guid
    s2cb[suid] = cb_on_both_registered
    if s2p[suid] then
        local puid = s2p[suid]
        cb_on_both_registered(suid, guid, puid)
        M.unregister(suid)
    else
        cb_only_ghost_registered(suid, guid)
    end
end

function M.register_as_predicted(suid, puid)
    if s2p[suid] then
        return
    end
    s2p[suid] = puid
    if s2g[suid] and s2cb[suid] then
        local guid = s2g[suid]
        local callback = s2cb[suid]
        callback(suid, guid, puid)
        M.unregister(suid)
    end
end

function M.unregister(suid)
    s2g[suid] = nil
    s2p[suid] = nil
    s2cb[suid] = nil
end

return M
