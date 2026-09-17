---@class class.heart: instance.npc
local Heart = setmetatable({}, Item)
Heart.__index = Heart

local image = Entity.constructImg("assets/items/heart.png", {
    { x = 0, y = 0, width = 16, height = 16 }
}, 24, 24, 50)

Heart.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Heart.new(x, y, r, sx, sy, subType)
    ---@class instance.heart: class.heart
    local self = setmetatable(Item.new(x, y, r, sx, sy, 14, 14, image), Heart)

    return self
end

return Heart