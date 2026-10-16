local image = Entity.constructImg("assets/craftingBench.png", {
    { x = 0, y = 0, width = 16, height = 12 }
}, 24, 16, 1)

---@class class.craftingBench: instance.block
local Ground = setmetatable({}, Block)
Ground.__index = Ground

Ground.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Ground.new(x, y, r, sx, sy, subType)
    ---@class instance.craftingBench: class.craftingBench
    local self = setmetatable(Block.new(x, y, r, sx, sy, 16, 8, image, subType), Ground)
    self.sprOffY = 2
    self.y = self.y + 4
    self.flags.craftingBench = true
    return self
end

EDITOR_ADD_TILESET(Ground, 1, 80, 24+18*6, 1, 1)

return Ground