local image = Entity.constructImg("assets/blocks/grass.png", {
    { x = 0, y = 0, width = 16, height = 16 },
}, 24, 24, 0)

---@class class.grass: instance.block
local Grass = setmetatable({}, Block)
Grass.__index = Grass

Grass.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Grass.new(x, y, r, sx, sy, subType)
    ---@class instance.grass: class.grass
    local self = setmetatable(Block.new(x, y, r, sx, sy, 16, 16, image), Grass)
    return self
end

return Grass