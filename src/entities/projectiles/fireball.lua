---@class class.fireball: instance.projectile
local Fireball = setmetatable({}, Projectile)
Fireball.__index = Fireball

local fire = love.graphics.newImage("assets/particles/fire.png")
local glow = love.graphics.newImage("assets/particles/glow.png")
local dust = love.graphics.newImage("assets/particles/dust.png")
local glowScale = 48/256

local img = Entity.constructImg("assets/projectiles/fireball.png", {
    { x = 0, y = 0, width = 8, height = 8 }
}, 64, 64, 150)

---@param x number
---@param y number
---@param dir number
---@param fromPlayer boolean
function Fireball.new(x, y, dir, fromPlayer)
    ---@class instance.fireball: class.fireball
    local self = setmetatable(Projectile.new(x, y, 0, 0, 0, 6, 6, img), Fireball)

    self.damage = 50

    self.direction = dir
    self.spawnPar = 0

    self.vx = dir * self.moveSpeed

    self.fromPlayer = fromPlayer

    TRAIL_BEGIN(self, 4, 0.2, 0.1, { 1,1,1 })

    return self
end
---@param self instance.fireball
function Fireball:onUpdate()
    Projectile.onUpdate(self)
    self.spawnPar = self.spawnPar - 1
    if self.spawnPar < 0 then
        local fireX, fireY = self.x+math.random(-8, 8), self.y+math.random(-8, 8)
        PARTICLE_SPAWN(fireX, fireY, 0, 1, 1, fire, { 1,1,1 }, false, 1.5, 1.5, {
            fade = 0.02
        })
        PARTICLE_SPAWN(fireX, fireY, 0, 0.1, 0.1, glow, { 0.9, 0.1, 0.02 }, true, 128, 128, {
            shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
        })
        self.spawnPar = math.random(5, 12)
    end
end
---@param self instance.fireball
function Fireball:onDestroy(source)
    if not source then return end

    PARTICLE_SPAWN(self.x, self.y, 0, self.sx*glowScale, self.sy*glowScale, glow, { 0.9, 0.2, 0.1 }, true, 128, 128, {
        shrinkMultX = 0.9, shrinkMultY = 0.9, shrinkDespawnScale = 0.04
    })
    for _ = 1, 6 do
        PARTICLE_SPAWN(self.x, self.y, 0, 1, 1, dust, { 1, 1, 1 }, false, 2, 2, {
            fade = 0.03,
            startVx = math.randomfloat(-1.0, 1.0), startVy = math.randomfloat(-2.5, -1.0), gravity = 0.1
        })
    end
end
local draw = love.graphics.draw
local blendMode = love.graphics.setBlendMode
local setColor = love.graphics.setColor
function Fireball:draw()
    setColor(0.9, 0.2, 0.1)
    blendMode("add")
    local totalScale = glowScale + math.sin(TIME*0.07) * 0.02
    draw(glow, self.x*GAME_SCALE, self.y*GAME_SCALE, 0, self.sx*totalScale*GAME_SCALE, self.sy*totalScale*GAME_SCALE, 128, 128)
    blendMode("alpha")
    setColor(1, 1, 1)
    Projectile.draw(self)
    setColor(0.6, 0.2, 0.1)
    blendMode("add")
    draw(glow, self.x*GAME_SCALE, self.y*GAME_SCALE, 0, self.sx*8/256*GAME_SCALE, self.sy*8/256*GAME_SCALE, 128, 128)
    blendMode("alpha")
    setColor(1, 1, 1)
end

return Fireball