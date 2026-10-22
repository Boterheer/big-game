---@class class.chain: instance.entity
Chain = setmetatable({}, Entity)
Chain.__index = Chain

---@param x number
---@param y number
---@param image entityImage
function Chain.new(x, y, image)
    ---@class instance.chain: class.chain
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, 0, 1, 1), Entity.constructCol(4, 4), image, 1), Chain)

    self.flags.chain = true
    self.ledgeClimbHeight = 0
    self.cornerWrapLength = 0
    self:enableVisible(true)

    return self
end