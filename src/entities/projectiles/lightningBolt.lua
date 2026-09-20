---@class class.lightningBolt: instance.projectile
local LightningBolt = setmetatable({}, Projectile)
LightningBolt.__index = LightningBolt

local electricity = love.graphics.newImage("assets/particles/electricity.png")
local glow = love.graphics.newImage("assets/particles/glow.png")
local dust = love.graphics.newImage("assets/particles/dust.png")
local glowScale = 48/256

local img = Entity.constructImg("assets/projectiles/lightningBolt.png", {
    { x = 0, y = 0, width = 8, height = 8 }
}, 64, 64, 150)

---@param x number
---@param y number
---@param dir number
---@param fromPlayer boolean
function LightningBolt.new(x, y, dir, fromPlayer)
    ---@class instance.lightningBolt: class.lightningBolt
    local self = setmetatable(Projectile.new(x, y, 0, 0, 0, 6, 6, img), LightningBolt)

    self.damage = 50

    self.direction = dir
    self.spawnPar = 0

    self.vx = dir * self.moveSpeed

    self.moveType = "line"

    self.fromPlayer = fromPlayer

    TRAIL_BEGIN(self, 4, 0.2, 0.1, { 1,1,1 })

    return self
end
---@param self instance.fireball
function LightningBolt:onUpdate()
    Projectile.onUpdate(self)
    self.spawnPar = self.spawnPar - 1
    if self.spawnPar < 0 then
        local dx, dy = math.random(-8, 8), math.random(-8, 8)
        local rot = math.randomfloat(0, math.pi*2)
        PARTICLE_SPAWN(self.x+dx, self.y+dy, rot, 0.08, 0.1, glow, { 0.1,0.4,0.8 }, true, 128, 128, {
            alpha = 0.5,
            shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.004
        })
        PARTICLE_SPAWN(self.x+dx, self.y+dy, rot, 1, 1, electricity, { 1,1,1 }, false, 2, 4, {
            shrinkMultX = 0.96, shrinkMultY = 0.96, shrinkDespawnScale = 0.02
        })
        self.spawnPar = math.random(5, 12)
    end
end
---@param self instance.fireball
function LightningBolt:onDestroy(source)
    if not source then return end

    PARTICLE_SPAWN(self.x, self.y, 0, self.sx*glowScale, self.sy*glowScale, glow, { 0.1,0.4,0.8 }, true, 128, 128, {
        shrinkMultX = 0.9, shrinkMultY = 0.9, shrinkDespawnScale = 0.04
    })
    for _ = 1, 6 do
        local dx, dy = math.random(-8, 8), math.random(-8, 8)
        local rot = math.randomfloat(0, math.pi*2)
        PARTICLE_SPAWN(self.x+dx, self.y+dy, rot, 0.08, 0.1, glow, { 0.1,0.4,0.8 }, true, 128, 128, {
            alpha = 0.5,
            shrinkMultX = 0.95, shrinkMultY = 0.95, shrinkDespawnScale = 0.004
        })
        PARTICLE_SPAWN(self.x+dx, self.y+dy, rot, 1, 1, electricity, { 1,1,1 }, false, 2, 4, {
            shrinkMultX = 0.94, shrinkMultY = 0.94, shrinkDespawnScale = 0.02
        })
    end
end
local draw = love.graphics.draw
local blendMode = love.graphics.setBlendMode
local setColor = love.graphics.setColor
function LightningBolt:draw()
    setColor(0.1, 0.4, 0.8, 0.5)
    blendMode("add")
    local totalScale = glowScale + math.sin(TIME*0.07) * 0.02
    draw(glow, self.x*GAME_SCALE, self.y*GAME_SCALE, 0, self.sx*totalScale*GAME_SCALE, self.sy*totalScale*GAME_SCALE, 128, 128)
    blendMode("alpha")
    setColor(1, 1, 1)
    Projectile.draw(self)
    setColor(1, 1, 1, 0.5)
    blendMode("add")
    draw(glow, self.x*GAME_SCALE, self.y*GAME_SCALE, 0, self.sx*8/256*GAME_SCALE, self.sy*8/256*GAME_SCALE, 128, 128)
    blendMode("alpha")
    setColor(1, 1, 1, 1)
end

return LightningBolt