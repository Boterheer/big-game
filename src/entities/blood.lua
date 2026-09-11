---@class class.blood: instance.entity
local Blood = setmetatable({}, Entity)
Blood.__index = Blood

local bloodDust = love.graphics.newImage("assets/particles/bloodDust.png")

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

    self.spawnDust = math.random(0, 20)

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

    self.spawnDust = self.spawnDust - 1
    if self.spawnDust < 0 then
        PARTICLE_SPAWN(self.x+math.random(-2, 2), self.y+math.random(-2, 2), math.randomfloat(0, math.pi*2), 1, 1, bloodDust, { 1,1,1 }, false, 2, 2, {
            rotationSpeed = math.randomfloat(-0.02, 0.02),
            shrinkMultX = 0.98, shrinkMultY = 0.98, shrinkDespawnScale = 0.06
        })
        self.spawnDust = 20
    end

    if self.y > 0 then self:destroy() end
end
---@param self instance.blood
function Blood:onPhysicalCollision(with, dir)
    self.x, self.y = with.x, with.y
    self:enableUpdate(false)
    self:enableHitbox(false)
    self.quad = 2
    self.zIndex = 15
    if (dir.x == -1) then self.rotation = math.rad(90) end
    if (dir.x == 1) then self.rotation = math.rad(270) end
    if (dir.y == -1) then self.rotation = math.rad(180) end
    if (dir.y == 1) then self.rotation = math.rad(0) end
end

return Blood