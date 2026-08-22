---@meta

---@class uid_mapping
---@field count int
---@field sr2cl table<int,int>
---@field cl2sr table<int,int>

---@class sync_mapping
---@field storage table<str, uid_mapping>
---@field map fun(def_name: string, server_uid: int, client_uid: int)
---@field unmap_by_server fun(def_name: str, server_uid: int)
---@field unmap_by_client fun(def_name: str, client_uid: int)
---@field get_client_uid fun(def_name: str, server_uid: int): int?
---@field get_server_uid fun(def_name: str, client_uid: int): int?
