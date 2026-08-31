---@type beim.sync_mapping
---@diagnostic disable-next-line
local M = {}

M.storage = {}

function M.map(def_name, server_uid, client_uid)
    M.unmap_by_server(def_name, server_uid)
    if not M.storage[def_name] then
        M.storage[def_name] = {
            count = 0,
            sr2cl = {},
            cl2sr = {},
        }
    end
    local storing = M.storage[def_name]
    storing.sr2cl[server_uid] = client_uid
    storing.cl2sr[client_uid] = server_uid
    storing.count = storing.count + 1
end

function M.unmap_by_server(def_name, server_uid)
    local client_uid = M.get_client_uid(def_name, server_uid)
    if not client_uid then
        return
    end
    local stored = M.storage[def_name]
    stored.cl2sr[stored.sr2cl[server_uid]] = nil
    stored.sr2cl[server_uid] = nil
    stored.count = stored.count - 1
    if stored.count == 0 then
        M.storage[def_name] = nil
    end
end

function M.unmap_by_client(def_name, client_uid)
    local stored = M.storage[def_name]
    if not stored then
        return
    end
    local suid = stored.cl2sr[client_uid]
    if not suid then
        return
    end
    stored.sr2cl[suid] = nil
    stored.cl2sr[client_uid] = nil
    stored.count = stored.count - 1
    if stored.count == 0 then
        M.storage[def_name] = nil
    end
end

function M.get_client_uid(def_name, server_uid)
    local stored = M.storage[def_name]
    if not stored then
        return
    end
    return stored.sr2cl[server_uid]
end

function M.get_server_uid(def_name, client_uid)
    local stored = M.storage[def_name]
    if not stored then
        return
    end
    return stored.cl2sr[client_uid]
end

return M
