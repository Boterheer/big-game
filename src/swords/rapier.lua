---@class class.rapier
local Rapier = {}
Rapier.__index = Rapier

local rapier = love.graphics.newImage("assets/rapier.png")
local Blood = require("src.entities.effects.blood")
local glow = love.graphics.newImage("assets/particles/glow.png")
local dust = love.graphics.newImage("assets/particles/dust.png")
local glint = love.graphics.newImage("assets/particles/glint.png")
local rapierAttack = love.graphics.newImage("assets/particles/rapierAttack.png")

---@param player instance.player
function Rapier.new(player)
    ---@class instance.rapier: class.rapier
    local self = setmetatable({}, Rapier)

    self.player = player
    ---@type instance.npc
    self.attacking = nil
    self.attackCombo = 0
    self.rapierAttack = 0
    self.rapierAttackMax = 0
    self.rapierY = 0

    self.cooldown = 0
    self.charge = false
    self.queueDestroyed = false

    self.addX, self.addY = 0, 0

    return self
end
---@param self instance.rapier
---@param source "ground" | "wall" | "wallJump" | "enemy"
function Rapier:recharge(source)
    if source == "wall" then return end
    local ply = self.player
    if not self.charge then
        PARTICLE_SPAWN(0, 0, 0, 0.2, 0.2, glow, { 1,1,1 }, true, 128, 128, {
            shrinkMultX=0.94, shrinkMultY=0.94, shrinkDespawnScale=0.01,
            alpha = 0.2, bound = ply
        })
    end
    self.charge = true
end
---@param self instance.rapier
function Rapier:onUpdate()
    local ply = self.player
    if ply.state == "dash" then
        if not ply.swordHeld then ply.state = "free" ply.states.free(ply) end

        local cols = Entity:getEntitiesInRect(ply.x + math.sign(ply.sx)*24, ply.y, 32, 12)
        for ent in pairs(cols) do
            if ent.flags.projectile then
                ent:destroy(ply)
            end
            if ent.flags.npc then
                self.rapierAttackMax = 120
                self.rapierAttack = self.rapierAttackMax
                ---@diagnostic disable-next-line: assign-type-mismatch
                self.attacking = ent
                self.attackCombo = 0
                self.addX, self.addY = ply.x - (ent.x-math.sign(ply.sx)*(ent.width/2 + 32)), ply.y - ent.y
                ply.state = "sword"
                for _ = 1, 10 do
                    ---@diagnostic disable-next-line: undefined-field
                    Blood.new(ent.x - ent.width/2 * math.sign(ply.sx), ent.y, math.randomfloat(0.8, 1.5) * -math.sign(ply.sx), math.randomfloat(-1.5, 0.5), ent:getBloodColor())
                end
            end
        end
    end
    if ply.state ~= "sword" then return end

    ply.quad = ply.animations.idle
    ply.groundLevel = ply.y

    local attacking = self.attacking

    if self.queueDestroyed then
        ply.invincible = 30
        ply.state = "free"
        ply.falling = false
        ply.lastWalljump = false
        ply.wallClimbing = false
        ply.x, ply.y = attacking.x, attacking.y
        ply.vx = math.sign(ply.sx) * math.max(self.attackCombo * 0.1 + 1.5, math.abs(ply.vx))
        ply.vy = -self.attackCombo * 0.05
        attacking:hurt(ply, self.attackCombo*2)
        self.queueDestroyed = false
        return
    end

    local tarX, tarY = attacking.x-math.sign(ply.sx)*(attacking.width/2 + 32), attacking.y
    ply.x, ply.y = tarX + self.addX, tarY + self.addY
    self.addX, self.addY = self.addX * 0.9, self.addY * 0.9

    self.rapierAttack = self.rapierAttack - 1
    if ply.swordPressed then
        for _ = 1, 10 do
            Blood.new(attacking.x - attacking.width/2 * math.sign(ply.sx), attacking.y, math.randomfloat(0.8, 1.5) * -math.sign(ply.sx), math.randomfloat(-1.5, 0.5), attacking:getBloodColor())
        end
        self.attackCombo = self.attackCombo + 1
        self.rapierAttackMax = 30 - self.attackCombo*0.5
        self.rapierAttack = self.rapierAttackMax
        self.rapierY = math.random(2, -2)
        local rapierR = math.pi/2*math.sign(ply.sx) + math.atan(self.rapierY/8*math.sign(ply.sx))
        local addX, addY = math.sin(rapierR), math.cos(rapierR)
        PARTICLE_SPAWN(ply.x + addX * 32, ply.y - addY * 32, rapierR, 1, 1, rapierAttack, { 1,1,1 }, false, 4, 12, {
            fade = 0.025,
        })
    end
    if self.rapierAttack < 0 then
        if self.attackCombo > math.min(5, attacking.health) then
            FreezeFrames = 5
            self.queueDestroyed = true

            for _ = 1, 10 do
                Blood.new(attacking.x - attacking.width/2 * math.sign(ply.sx), attacking.y, math.randomfloat(0.8, 1.5) * -math.sign(ply.sx), math.randomfloat(-1.5, 0.5), attacking:getBloodColor())
            end
            self.attackCombo = self.attackCombo + 1
            self.rapierAttackMax = 30 - self.attackCombo*0.5
            self.rapierAttack = self.rapierAttackMax
            self.rapierY = math.random(2, -2)
            local rapierR = math.pi/2*math.sign(ply.sx) + math.atan(self.rapierY/8*math.sign(ply.sx))
            local addX, addY = math.sin(rapierR), math.cos(rapierR)
            PARTICLE_SPAWN(ply.x + addX * 32, ply.y - addY * 32, rapierR, 1, 1, rapierAttack, { 1,1,1 }, false, 4, 12, {
                fade = 0.025,
            })
            PARTICLE_SPAWN(attacking.x, attacking.y, math.randomfloat(0, math.pi*2), 0.2, 0.6, glint, { 1,1,1 }, false, 128, 128, {
                rotationSpeed = math.randomfloat(-0.04, 0.04),
                shrinkMultX=1.02, shrinkMultY=0.88, shrinkDespawnScale=0.01
            })
        else
            ply.invincible = 30
            ply.state = "free"
            ply.falling = false
            ply.lastWalljump = false
            ply.wallClimbing = false
            ply.x, ply.y = attacking.x, attacking.y
            ply.vx = math.sign(ply.sx) * math.max(self.attackCombo * 0.1 + 1.5, math.abs(ply.vx))
            ply.vy = -self.attackCombo * 0.05
        end
    end
end
---@param self instance.rapier
function Rapier:attack()
    if not self.charge then return end
    local ply = self.player
    if ply.state == "sword" then return end
    if ply.xInput ~= 0 then ply.sx = ply.xInput * math.abs(ply.sx) end
    ply.vx, ply.vy = math.sign(ply.sx) * 2, ply.yInput * 0.5
    ply.dashTime = 30
    self.rapierY = 0
    ply.state = "dash"
    ply.falling = false
    self.charge = false
    for _ = 1, 6 do
        PARTICLE_SPAWN(ply.x - math.sign(ply.sx)*ply.width/2, ply.y, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
            fade = 0.03,
            startVx = math.randomfloat(0.5, 1.5)*-math.sign(ply.sx), startVy = math.randomfloat(-1.0, 1.0)
        })
    end
end
---@param self instance.rapier
---@param source instance.entity
---@param amount number
---@param unParryable boolean?
function Rapier:onHit(source, amount, unParryable)
    local ply = self.player
    if ply.state == "sword" then return 0 end
    if ply.state ~= "dash" then if source.flags.projectile then source:destroy(ply) end return amount end
    if source.flags.projectile then
        source:destroy(ply)
        return 0
    end
    if source.flags.npc then
        self.rapierAttackMax = 120
        self.rapierAttack = self.rapierAttackMax
        ---@diagnostic disable-next-line: assign-type-mismatch
        self.attacking = source
        self.attackCombo = 0
        local tarX, tarY = (source.x-math.sign(ply.sx)*(source.width/2 + 32)), source.y
        self.addX, self.addY = ply.x - tarX, ply.y - tarY
        ply.state = "sword"
        for _ = 1, 10 do
            ---@diagnostic disable-next-line: undefined-field
            Blood.new(source.x - source.width/2 * math.sign(ply.sx), source.y, math.randomfloat(0.8, 1.5) * -math.sign(ply.sx), math.randomfloat(-1.5, 0.5), source:getBloodColor())
        end
        return 0
    end
    return amount
end
local draw = love.graphics.draw
---@param self instance.rapier
function Rapier:draw()
    local ply = self.player
    if ply.state == "sword" then
        local atk01 = self.rapierAttack/self.rapierAttackMax
        draw(rapier, (ply.x + math.sign(ply.sx) * atk01*8)*GAME_SCALE, (ply.y+self.rapierY*atk01)*GAME_SCALE, math.pi/2*math.sign(ply.sx) + math.atan(self.rapierY/8*math.sign(ply.sx)), ply.sx*GAME_SCALE, ply.sy*GAME_SCALE, 5, 32)
    end
    if ply.state ~= "dash" then return end
    draw(rapier, ply.x*GAME_SCALE, ply.y*GAME_SCALE, math.pi/2*math.sign(ply.sx), ply.sx*GAME_SCALE, ply.sy*GAME_SCALE, 5, 32)
end

return Rapier