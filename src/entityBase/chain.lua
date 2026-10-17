---@class class.chain: instance.entity
Chain = setmetatable({}, Entity)
Chain.__index = Chain

local image = Entity.constructImg("assets/font.png", {
    { x=0, y=0, width=2, height=2 }
}, 4, 4, 10000)

---@param x number
---@param y number
---@param length number
---@param link instance.entity?
function Chain.new(x, y, length, link)
    ---@class instance.chain: class.chain
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, 0, 1, 1), Entity.constructCol(2, 2), image, 1), Chain)

    self.length = length
    self.flags.chain = true
    self.link = link
    self.ledgeClimbHeight = 1
    self.cornerWrapLength = 1
    self:enableHitbox(true)
    self:enableUpdate(true)
    self:enableVisible(true)

    return self
end
---@param self instance.chain
function Chain:onUpdate()
    self.vy = self.vy + 0.1

    self.vx = self.vx * 0.97
    self.vy = self.vy * 0.97

    self:physicsTick()

    local dx = self.link.x - self.x
    local dy = self.link.y - self.y
    local dist = math.sqrt(dx*dx + dy*dy)

    local excess = self.length - dist

    local nx = dx / dist
    local ny = dy / dist

    if excess < 0 then
        self.x = self.x - nx * excess
        self.y = self.y - ny * excess
    end

    local outward = -(self.vx * nx + self.vy * ny)

    if outward > 0 then
        self.vx = self.vx + nx * outward
        self.vy = self.vy + ny * outward
    end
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