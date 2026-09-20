---@class class.cannonball: instance.projectile
local Cannonball = setmetatable({}, Projectile)
Cannonball.__index = Cannonball

local dust = love.graphics.newImage("assets/particles/dust.png")

local img = Entity.constructImg("assets/projectiles/cannonball.png", {
    { x = 0, y = 0, width = 16, height = 16 }
}, 24, 24, 150)

---@param x number
---@param y number
---@param dir number
---@param fromPlayer boolean
function Cannonball.new(x, y, dir, fromPlayer)
    ---@class instance.cannonball: class.cannonball
    local self = setmetatable(Projectile.new(x, y, 0, 0, 0, 12, 12, img), Cannonball)

    self.damage = 50

    self.direction = dir

    self.moveType = "destroyOnContact"

    self.moveSpeed = 1.8
    self.vx = dir * self.moveSpeed
    self.vy = -2.2
    self.parryVy = -2.2

    self.fromPlayer = fromPlayer

    TRAIL_BEGIN(self, 8, 0.2, 0.2, { 1,1,1 })

    return self
end
---@param self instance.fireball
function Cannonball:onDestroy(source)
    if not source then return end
    
    for _ = 1, 6 do
        PARTICLE_SPAWN(self.x, self.y, 0, 1, 1, dust, { 1, 1, 1 }, false, 2, 2, {
            fade = 0.03,
            startVx = math.randomfloat(-1.0, 1.0), startVy = math.randomfloat(-2.5, -1.0), gravity = 0.1
        })
    end
end

return Cannonball