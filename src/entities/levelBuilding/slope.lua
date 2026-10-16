local images = {
    Entity.constructImg("assets/blocks/slope.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 0),
    Entity.constructImg("assets/blocks/slope.png", {
        { x = 18, y = 0, width = 16, height = 16 }
    }, 24, 24, 0),
    Entity.constructImg("assets/blocks/slope.png", {
        { x = 0, y = 18, width = 32, height = 16 }
    }, 36, 24, 0),
    Entity.constructImg("assets/blocks/slope.png", {
        { x = 16+18, y = 18, width = 32, height = 16 }
    }, 36, 24, 0)
}

---@class class.slope: instance.block
local Slope = setmetatable({}, Block)
Slope.__index = Slope

Slope.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Slope.new(x, y, r, sx, sy, subType)
    ---@class instance.slope: class.slope
    local self = setmetatable(Block.new(x, y, r, sx, sy, 16, 16, images[subType], subType), Slope)
    self.slope = ((subType == 1) or (subType == 3)) and "rightup" or "leftup"
    if subType > 2 then self.width = 32 end
    return self
end

EDITOR_ADD_TILESET(Slope, 1, 80, 24+18, 1, 1)

return Slope