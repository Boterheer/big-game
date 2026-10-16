local images = {
    Entity.constructImg("assets/blocks/breakable.png", {
        { x = 0, y = 0, width = 16, height = 16 }
    }, 24, 24, 0)
}

local brick = love.graphics.newImage("assets/particles/brick.png")

---@class class.breakableBlock: instance.block
local BreakableBlock = setmetatable({}, Block)
BreakableBlock.__index = BreakableBlock

BreakableBlock.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function BreakableBlock.new(x, y, r, sx, sy, subType)
    ---@class instance.breakableBlock: class.breakableBlock
    local self = setmetatable(Block.new(x, y, r, sx, sy, 16, 16, images[subType], subType), BreakableBlock)
    return self
end
---@param self instance.breakableBlock
function BreakableBlock:onTriggered(by)
    self:destroy(by)
end
---@param self instance.breakableBlock
function BreakableBlock:onExploded(by, damage)
    self:destroy(by)
end
---@param self instance.breakableBlock
function BreakableBlock:elementTick(element)
    if element ~= "burning" then return end
    self:hurt(self, 5)
end
---@param self instance.breakableBlock
function BreakableBlock:onDestroy(source)
    Block.onDestroy(self, source)
    if not source then return end
    PARTICLE_SPAWN(self.x, self.y, 0, -1, 1, brick, { 1,1,1 }, false, 3, 3, {
        startVx = -1, startVy = -1.5,
        rotationSpeed = -0.1,
        gravity = 0.05
    })
    PARTICLE_SPAWN(self.x, self.y, 0, 1, 1, brick, { 1,1,1 }, false, 3, 3, {
        startVx = 1, startVy = -1.5,
        rotationSpeed = 0.1,
        gravity = 0.05
    })
    PARTICLE_SPAWN(self.x, self.y, 0, -1, 1, brick, { 1,1,1 }, false, 3, 3, {
        startVx = -0.6, startVy = -2,
        rotationSpeed = -0.1,
        gravity = 0.05
    })
    PARTICLE_SPAWN(self.x, self.y, 0, 1, 1, brick, { 1,1,1 }, false, 3, 3, {
        startVx = 0.6, startVy = -2,
        rotationSpeed = 0.1,
        gravity = 0.05
    })
end
---@param self instance.breakableBlock
function BreakableBlock:onHit(by, dir)
    self:destroy(by)
end

EDITOR_ADD_TILESET(BreakableBlock, 1, 98, 24, 1, 1)

return BreakableBlock