local rig = entity.skeleton

local itemIndex = rig:index("item")


function on_render()
    rig:set_matrix(itemIndex, mat4.rotate({ 0, 1, 0 }, -80))
end
