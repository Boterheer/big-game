---@class class.katana
local Katana = {}
Katana.__index = Katana

local katana = love.graphics.newImage("assets/katana.png")
local Blood = require("src.entities.effects.blood")
local glint = love.graphics.newImage("assets/particles/glint.png")
local glow = love.graphics.newImage("assets/particles/glow.png")

---@param player instance.player
function Katana.new(player)
    ---@class instance.katana: class.katana
    local self = setmetatable({}, Katana)

    self.charge = false
    self.parry = 0
    self.parried = 0
    self.player = player

    self.damage = 10

    return self
end
---@param self instance.katana
function Katana:onUpdate()
    self.parry = self.parry - 1
    self.parried = self.parried - 1
end
---@param self instance.katana
function Katana:attack()
    if not self.charge then return end
    self.parry = 30
    self.charge = false
    local ply = self.player
    ply.vx = ply.vx + ply.xInput * 0.2
end
---@param self instance.katana
---@param source instance.entity
---@param amount number
---@param unParryable boolean?
function Katana:onHit(source, amount, unParryable)
    if unParryable then return amount end
    local ply = self.player
    if source.flags.projectile then
        if self.parry >= 0 then
            self.parried = 15
            self.parry = 15
            ply.enableTrail = true
            ply.vy = ply.vy - 0.4
            ---@diagnostic disable-next-line: undefined-field
            source.vy = source.parryVy or source.vy
            ---@diagnostic disable-next-line: undefined-field
            source.vx = -source.direction * (source.parryVx or math.abs(source.vx))
            ---@diagnostic disable-next-line: inject-field, undefined-field
            source.gravity = source.parryGravity or source.gravity
            ---@diagnostic disable-next-line: inject-field
            source.fromPlayer = true
            ---@diagnostic disable-next-line: undefined-field
            if source.parryFunc then source.parryFunc() end
            ---@diagnostic disable-next-line: inject-field
            source.direction = -source.direction
            FreezeFrames = 4
            PARTICLE_SPAWN(ply.x + 6*math.sign(ply.sx) + math.random(-2, 2), ply.y - 2 + math.random(-2, 2), math.randomfloat(0, math.pi*2), 0.2, 0.6, glint, { 1,1,1 }, false, 128, 128, {
                rotationSpeed = math.randomfloat(-0.04, 0.04),
                shrinkMultX=1.02, shrinkMultY=0.88, shrinkDespawnScale=0.01
            })
            PARTICLE_SPAWN(0, 0, 0, 0.2, 0.2, glow, { 1,1,1 }, true, 128, 128, {
                shrinkMultX=0.94, shrinkMultY=0.94, shrinkDespawnScale=0.01,
                alpha = 0.2, bound = self.player
            })
            self.charge = true
            return 0
        else
            source:destroy(ply)
            return amount
        end
    end
    if source.flags.npc and (self.parry >= 0) then
        self.parried = 15
        self.parry = 15
        ply.enableTrail = true
        ply.vy = ply.vy - 0.4
        source.vy = -2
        source.vx = ply.xInput * 2
        ---@diagnostic disable-next-line: inject-field
        source.dontHit = 30
        FreezeFrames = 4
        PARTICLE_SPAWN(ply.x + 6*math.sign(ply.sx) + math.random(-2, 2), ply.y - 2 + math.random(-2, 2), math.randomfloat(0, math.pi*2), 0.2, 0.6, glint, { 1,1,1 }, false, 128, 128, {
            rotationSpeed = math.randomfloat(-0.04, 0.04),
            shrinkMultX=1.02, shrinkMultY=0.88, shrinkDespawnScale=0.01
        })
        PARTICLE_SPAWN(0, 0, 0, 0.2, 0.2, glow, { 1,1,1 }, true, 128, 128, {
            shrinkMultX=0.94, shrinkMultY=0.94, shrinkDespawnScale=0.01,
            alpha = 0.2, bound = self.player
        })
        self.charge = true
        source:hurt(ply, self.damage)
        return 0
    end
    ---@diagnostic disable-next-line: undefined-field
    if source.flags.boss and (self.parry >= 0) then
        self.parried = 15
        self.parry = 15
        ply.enableTrail = true
        ply.vx = -ply.xInput * 2
        ply.vy = -1.2
        ply.falling = false
        ply.airTime = math.huge

        FreezeFrames = 8
        PARTICLE_SPAWN(ply.x + 6*math.sign(ply.sx) + math.random(-2, 2), ply.y - 2 + math.random(-2, 2), math.randomfloat(0, math.pi*2), 0.2, 0.6, glint, { 1,1,1 }, false, 128, 128, {
            rotationSpeed = math.randomfloat(-0.04, 0.04),
            shrinkMultX=1.02, shrinkMultY=0.88, shrinkDespawnScale=0.01
        })
        PARTICLE_SPAWN(0, 0, 0, 0.2, 0.2, glow, { 1,1,1 }, true, 128, 128, {
            shrinkMultX=0.94, shrinkMultY=0.94, shrinkDespawnScale=0.01,
            alpha = 0.2, bound = self.player
        })
        self.charge = true
        source:hurt(ply, self.damage)
        return 0
    end
    return amount
end
local draw = love.graphics.draw
---@param self instance.katana
function Katana:draw()
    local ply = self.player
    if self.parried > 0 then
        local parryRad = self.parried/15 * math.pi*2
        local facing = math.sign(ply.sx)
        local sin, cos = math.sin(parryRad*facing), math.cos(parryRad*facing)
        draw(katana, (ply.x+sin*8)*GAME_SCALE, (ply.y-cos*8)*GAME_SCALE, parryRad*facing, GAME_SCALE, GAME_SCALE, 2, 32)
    elseif self.parry > 0 then
        local parryRad = self.parry/30 * math.pi*2
        local facing = math.sign(ply.sx)
        local sin, cos = math.sin(parryRad/2*facing), math.cos(parryRad/2*facing)
        draw(katana, (ply.x+sin*8)*GAME_SCALE, (ply.y+cos*8)*GAME_SCALE, -parryRad*facing, GAME_SCALE, GAME_SCALE, 2, 32)
    end
end
---@param self instance.katana
---@param source "ground" | "wall" | "wallJump" | "enemy"
function Katana:recharge(source)
    if (not self.charge) and (self.parry <= 0) then
        PARTICLE_SPAWN(0, 0, 0, 0.2, 0.2, glow, { 1,1,1 }, true, 128, 128, {
            shrinkMultX=0.94, shrinkMultY=0.94, shrinkDespawnScale=0.01,
            alpha = 0.2, bound = self.player
        })
        self.charge = true
    end
end

return Katana