local M = {}

function M.get_entity(uid)
    if not uid then
        return
    end
    return entities.get(uid)
end

return M
