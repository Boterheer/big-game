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
---@param color [number, number, number, number]
function Blood.new(x, y, vx, vy, color)
    ---@class instance.blood: class.blood
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, 0, 1, 1), Entity.constructCol(2, 2), img, 1), Blood)

    self.vx, self.vy = vx, vy

    self.spawnDust = math.random(0, 20)

    self.ledgeClimbHeight = 0
    self.cornerWrapLength = 0

    self.stained = false

    self.color = color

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
        PARTICLE_SPAWN(self.x+math.random(-2, 2), self.y+math.random(-2, 2), math.randomfloat(0, math.pi*2), 1, 1, bloodDust, self.color, false, 2, 2, {
            alpha = self.color[4],
            rotationSpeed = math.randomfloat(-0.06, 0.06),
            shrinkMultX = 0.98, shrinkMultY = 0.98, shrinkDespawnScale = 0.06
        })
        self.spawnDust = 20
    end

    -- Destroy if fallen out of the world
    if self.y > 0 then self:destroy() end
end
local function replaceBlood(self, with, side)
    local blood = with.bloodCovered[side]
    if blood and (blood ~= self) then blood:destroy() end
    with.bloodCovered[side] = self
end
-- Add stains to solid objects
---@param self instance.blood
function Blood:onPhysicalCollision(with, dir)
    if self.stained then return end

    self:enableUpdate(false)
    self:enableHitbox(false)
    self.sprOffX = 0
    self.sprOffY = 0
    self.quad = 2
    self.zIndex = 15

    local shrink = 0.97

    if (dir.x == -1) then
        self.rotation = math.rad(90)
        replaceBlood(self, with, "right")
        self.stained = true
        for _ = 1, 3 do
            PARTICLE_SPAWN(with:getBounds().right, self.y, math.randomfloat(0, math.pi*2), 1, 1, bloodDust, self.color, false, 2, 2, {
                alpha = self.color[4],
                rotationSpeed = math.randomfloat(-0.06, 0.06),
                startVx = math.randomfloat(0.2, 0.6), startVy = math.randomfloat(-0.6, -1.2), gravity = 0.05,
                shrinkMultX = shrink, shrinkMultY = shrink, shrinkDespawnScale = 0.06
            })
        end
    end
    if (dir.x == 1) then
        self.rotation = math.rad(270)
        replaceBlood(self, with, "left")
        self.stained = true
        for _ = 1, 3 do
            PARTICLE_SPAWN(with:getBounds().left, self.y, math.randomfloat(0, math.pi*2), 1, 1, bloodDust, self.color, false, 2, 2, {
                alpha = self.color[4],
                rotationSpeed = math.randomfloat(-0.06, 0.06),
                startVx = math.randomfloat(-0.2, -0.6), startVy = math.randomfloat(-0.6, -1.2), gravity = 0.05,
                shrinkMultX = shrink, shrinkMultY = shrink, shrinkDespawnScale = 0.06
            })
        end
    end
    if (dir.y == -1) then
        self.rotation = math.rad(180)
        replaceBlood(self, with, "bottom")
        self.stained = true
        for _ = 1, 3 do
            PARTICLE_SPAWN(self.x, with:getBounds().bottom, math.randomfloat(0, math.pi*2), 1, 1, bloodDust, self.color, false, 2, 2, {
                alpha = self.color[4],
                rotationSpeed = math.randomfloat(-0.06, 0.06),
                startVx = math.randomfloat(-0.2, 0.2), startVy = math.randomfloat(0.2, -0.2), gravity = 0.05,
                shrinkMultX = shrink, shrinkMultY = shrink, shrinkDespawnScale = 0.06
            })
        end
    end
    if (dir.y == 1) then
        if with.slope ~= "none" then
            local bounds = with:getBounds()
            local p1x, p1y, p2x, p2y = bounds.left, bounds.bottom, bounds.right, bounds.top
            if with.slope == "leftup" then p2x, p1x = p1x, p2x end
            local dx, dy = p2x-p1x, p2y-p1y
            local dist = math.sqrt(dx*dx+dy*dy)
            local ndx, ndy = dx/dist, dy/dist
            local pdx, pdy = ndy, -ndx

            self.rotation = math.atan2(pdy, pdx)
            self.rotation = self.rotation - math.sign(self.rotation) * math.pi/2

            self.sprOffX, self.sprOffY = pdx * -7, pdy * -7
            if with.slope == "leftup" then self.sprOffX = -self.sprOffX self.sprOffY = -self.sprOffY end

            self.sx = dist/16
        else
            self.rotation = math.rad(0)
        end
        replaceBlood(self, with, "top")
        self.stained = true
        for _ = 1, 3 do
            PARTICLE_SPAWN(self.x, with:getBounds().top, math.randomfloat(0, math.pi*2), 1, 1, bloodDust, self.color, false, 2, 2, {
                alpha = self.color[4],
                rotationSpeed = math.randomfloat(-0.06, 0.06),
                startVx = math.randomfloat(-0.2, 0.2), startVy = math.randomfloat(-0.8, -1.6), gravity = 0.05,
                shrinkMultX = shrink, shrinkMultY = shrink, shrinkDespawnScale = 0.06
            })
        end
    end

    with:updateSprite()
end

return Blood