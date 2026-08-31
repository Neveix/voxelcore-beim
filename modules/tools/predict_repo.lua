---@type beim.predict_repo
---@diagnostic disable-next-line
local M = {}

---@type table<int, int> server -> ghost map
local s2g = {}
---@type table<int, int> server -> predicted map
local s2p = {}
---@type table<int, fun(suid: int, guid: int, puid: int)>
local s2cb = {}
---@type table<int, table<str, fun(suid: int?, guid: int?, puid: int?)>>
local listeners = {}

local function call_event_callback(event, uid)
    local ldata = listeners[uid]
    if not ldata then
        return
    end
    local cb = ldata[event]
    if cb then
        cb(uid)
    end
end

local function call_events_callback(events, uids)
    for _, event in pairs(events) do
        for _, uid in pairs(uids) do
            call_event_callback(event, uid)
        end
    end
end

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
    call_events_callback({ "suid_added", "guid_added" }, { suid, guid })
    if s2p[suid] then
        local puid = s2p[suid]
        cb_on_both_registered(suid, guid, puid)
    else
        cb_only_ghost_registered(suid, guid)
    end
end

function M.register_as_predicted(suid, puid)
    if s2p[suid] then
        return
    end
    s2p[suid] = puid
    call_events_callback({ "suid_added", "puid_added" }, { suid, puid })
    if s2g[suid] and s2cb[suid] then
        local guid = s2g[suid]
        local cb_on_both_registered = s2cb[suid]
        cb_on_both_registered(suid, guid, puid)
    end
end

function M.get_by_suid(suid)
    local puid = s2p[suid]
    local guid = s2g[suid]
    return {
        suid = suid,
        guid = guid,
        puid = puid,
    }
end

function M.get_by_guid(guid)
    for suid, cur_guid in pairs(s2g) do
        if cur_guid == guid then
            return M.get_by_suid(suid)
        end
    end
    return {
        suid = nil,
        guid = guid,
        puid = nil,
    }
end

function M.get_by_puid(puid)
    for suid, cur_puid in pairs(s2p) do
        if cur_puid == puid then
            return M.get_by_suid(suid)
        end
    end
    return {
        suid = nil,
        guid = nil,
        puid = puid,
    }
end

function M.unregister(suid)
    s2g[suid] = nil
    s2p[suid] = nil
    s2cb[suid] = nil
end

local function ensure_listeners_data(uid)
    local res = listeners[uid]
    if res then
        return res
    end
    listeners[uid] = {}
    return listeners[uid]
end

function M.add_listener_by_uid(uid, event, callback)
    local data = ensure_listeners_data(uid)
    data[event] = callback
end

function M.remove_listeners_of_uid(uid)
    listeners[uid] = nil
end

function M.remove_listener_of_uid(uid, event)
    if listeners[uid] then
        listeners[uid][event] = nil
    end
end

return M
