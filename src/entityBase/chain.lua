---@class class.chain: instance.entity
Chain = setmetatable({}, Entity)
Chain.__index = Chain

local image = Entity.constructImg("assets/font.png", {
    { x=0, y=0, width=2, height=2 }
}, 4, 4, 10000)

---@param x number
---@param y number
---@param length number
function Chain.new(x, y, length)
    ---@class instance.chain: class.chain
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, 0, 1, 1), Entity.constructCol(2, 2), image, 1), Chain)

    self.chainLength = length
    self.flags.chain = true
    self.flags.chainMoveable = true
    self.ledgeClimbHeight = 0
    self.cornerWrapLength = 0
    self:enableVisible(true)

    return self
end
---@param self instance.chain
function Chain:onPhysicalCollision()
    self.vx, self.vy = self.vx * 0.9, self.vy * 0.9
end
local lgRect = love.graphics.rectangle
---@param self instance.chain
function Chain:draw()
    lgRect("fill", (self.x-1)*GAME_SCALE, (self.y-1)*GAME_SCALE, 2*GAME_SCALE, 2*GAME_SCALE)
end