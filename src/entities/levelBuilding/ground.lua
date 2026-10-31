local images = {
    Entity.constructImg("assets/blocks/grass.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 0),
    Entity.constructImg("assets/blocks/dirt.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 0),
    Entity.constructImg("assets/blocks/grass.png", {
        { x = 0, y = 18, width = 16, height = 16 }
    }, 24, 24, 0),
    Entity.constructImg("assets/blocks/grass.png", {
        { x = 18, y = 18, width = 16, height = 16 }
    }, 24, 24, 0),
    Entity.constructImg("assets/blocks/squarity.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 0)
}

---@class class.ground: instance.block
local Ground = setmetatable({}, Block)
Ground.__index = Ground

Ground.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Ground.new(x, y, r, sx, sy, subType)
    ---@class instance.ground: class.ground
    local self = setmetatable(Block.new(x, y, r, sx, sy, 16, 16, images[subType], subType), Ground)
    return self
end

return Ground