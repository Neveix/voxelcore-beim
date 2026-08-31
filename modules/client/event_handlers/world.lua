local utils = require("tools/utils")
local neu = utils.get_neutron_client()
local msgs = utils.get_messages_client()

local M = {}

---@param data table
local function custom_chat_message(data)
    console.chat(data.text)
end

function M.on_world_open()
    msgs.custom_chat_message:on(custom_chat_message)
end

return M
