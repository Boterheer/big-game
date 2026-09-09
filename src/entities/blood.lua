---@class class.blood: instance.entity
local Blood = setmetatable({}, Entity)
Blood.__index = Blood

local img = Entity.constructImg("assets/blood.png", {
    { x = 0, y = 0, width = 2, height = 2 },
    { x = 4, y = 0, width = 16, height = 16 }
}, 4, 4, 200)

---@param x number
---@param y number
---@param vx number
---@param vy number
function Blood.new(x, y, vx, vy)
    ---@class instance.blood: class.blood
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, 0, 1, 1), Entity.constructCol(2, 2), img), Blood)

    self.vx, self.vy = vx, vy

    self.ledgeClimbHeight = 0
    self.cornerWrapLength = 0

    self:enableVisible(true)
    self:enableHitbox(true)
    self:enableUpdate(true)
end
---@param self instance.blood
function Blood:onUpdate()
    self.vy = self.vy + 0.05
    self:physicsTick()
end
---@param self instance.blood
function Blood:onPhysicalCollision(with, dir)
    self.x, self.y = with.x, with.y
    self:enableUpdate(false)
    self:enableHitbox(false)
    self.quad = 2
    self.zIndex = 15
    if (dir.x == -1) then self.rotation = with.rotation + math.rad(90) end
    if (dir.x == 1) then self.rotation = with.rotation + math.rad(270) end
    if (dir.y == -1) then self.rotation = with.rotation + math.rad(180) end
    if (dir.y == 1) then self.rotation = with.rotation + math.rad(0) end
end

return Blood