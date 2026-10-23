local Cannonball = require("src.entities.projectiles.cannonball")
local Heart = require("src.entities.items.heart")

---@class class.flamewall: instance.boss
local Flamewall = setmetatable({}, Boss)
Flamewall.__index = Flamewall

local image = Entity.constructImg("assets/bosses/flamewall.png", {
    { x=0*50, y=0, width=48, height=48 },
    { x=1*50, y=0, width=48, height=48 },
    { x=2*50, y=0, width=48, height=48 },
    { x=3*50, y=0, width=48, height=48 },
    { x=4*50, y=0, width=48, height=48 },
    { x=5*50, y=0, width=48, height=48 },
    { x=6*50, y=0, width=48, height=48 },
    { x=7*50, y=0, width=48, height=48 },
    { x=8*50, y=0, width=48, height=48 },
    { x=9*50, y=0, width=48, height=48 },
}, 128, 144, 80)

Flamewall.editorImages = { image }

local fire = love.graphics.newImage("assets/particles/fire.png")
local glow = love.graphics.newImage("assets/particles/glow.png")
local song = LOAD_SONG("assets/music/flamewall.ogg")
song.song:setVolume(0.15)
local glowScale = 128/256

local dropHeart = 50
---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Flamewall.new(x, y, r, sx, sy, subType)
    ---@class instance.flamewall: class.flamewall
    local self = setmetatable(Boss.new(x, y, r, sx, sy, 64, 64, image, subType), Flamewall)

    self.attackCooldown = { 10, 30 }
    self.freeState = 120*12

    self.move = 0
    self.turn = 0
    self.dir = (math.random(2) == 1) and -1 or 1

    self.dropHeart = dropHeart

    self.nextFrame = 10
    self.nextPar = 0

    self.firstAttack = { 4, 1 }

    TRAIL_BEGIN(self, 16, 0.2, 0.4, { 1,1,1 })

    return self
end
---@param self instance.flamewall
function Flamewall:onLevelStarted()
    if not self.inContainer then
        SONG_OVERRIDE = song
    end
end
---@param self instance.flamewall
function Flamewall:releaseFromContainer(container)
    Boss.releaseFromContainer(self, container)
    self.x, self.y = CAMERA_POSITION.x+GAME_SIZE.WIDTH, CAMERA_POSITION.y+GAME_SIZE.HEIGHT
    SONG_OVERRIDE = song
end

---@param self instance.flamewall
function Flamewall:onUpdate()
    self.nextFrame = self.nextFrame - 1
    if self.nextFrame < 0 then
        self.quad = self.quad + 1
        if self.quad > 9 then self.quad = 1 end
        self.nextFrame = 10
    end

    local nearest = self.nearestPlayer
    if nearest then
        local speed = 0.005 + math.abs( math.sin(TIME*0.005) ) * 0.01
        self.turn = self.turn - 1
        if self.turn < 0 then
            self.dir = -self.dir
            self.turn = math.random(120*6, 120*12)
        end
        self.move = self.move + speed * self.dir
        self.move = self.move % (math.pi*2)
        self.x = self.x + (nearest.x + math.sin(self.move) * (GAME_SIZE.WIDTH/2-64) - self.x) * 0.06
        self.y = self.y + (nearest.y + -math.abs(math.cos(self.move)) * (GAME_SIZE.HEIGHT/2-32) - self.y) * 0.06
        local dx = math.sign(self.x-nearest.x)
        if dx ~= 0 then self.sx = math.abs(self.sx) * dx end
    end
    Boss.onUpdate(self)
    local bounds = self:getBounds()
    local fireX, fireY = math.random(bounds.left, bounds.right), math.random(bounds.top, bounds.bottom)
    PARTICLE_SPAWN(fireX, fireY, 0, 1, 1, fire, { 1,1,1 }, false, 1.5, 1.5, {
        fade = 0.02
    })
    PARTICLE_SPAWN(fireX, fireY, 0, 0.1, 0.1, glow, { 0.9, 0.1, 0.02 }, true, 128, 128, {
        alpha = 0.4,
        shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
    })
end
---@param self instance.flamewall
function Flamewall:onAttack()
    self.dropHeart = self.dropHeart - 1
    if self.dropHeart < 0 then
        local heart = Heart.new(self.x, self.y, 0, 1, 1, 1)
        heart.vy = -2
        self.dropHeart = dropHeart
    end
end
local draw = love.graphics.draw
local blendMode = love.graphics.setBlendMode
local setColor = love.graphics.setColor
---@param self instance.flamewall
function Flamewall:draw()
    setColor(0.9, 0.2, 0.1)
    blendMode("add")
    local totalScale = glowScale + SMOOTHED_SONGPULSE * 0.2
    draw(glow, self.x, self.y, 0, self.sx*totalScale, self.sy*totalScale, 128, 128)
    blendMode("alpha")
    setColor(1, 1, 1)
    Boss.draw(self)
end
local Blood = require("src.entities.effects.blood")
function Flamewall:onDestroy(source)
    if not source then return end
    ---@diagnostic disable-next-line: undefined-field
    SONG_OVERRIDE.song:stop()
    SONG_OVERRIDE = nil
    ---@diagnostic disable-next-line: missing-parameter
    Item.registered.material.new(self.x, self.y, 0, 1, 1, 3)
    local totalScale = glowScale + SMOOTHED_SONGPULSE * 0.2
    PARTICLE_SPAWN(self.x, self.y, 0, math.abs(self.sx)*totalScale, math.abs(self.sy)*totalScale, glow, { 0.9,0.2,0.1 }, true, 128, 128, {
        scaleStartVx = -0.03, scaleStartVy = -0.03,
        scaleAx = 0.0015, scaleAy = 0.0015,
        fade = 0.005
    })
    for _ = 1, 30 do
        local bounds = self:getBounds()
        local fireX, fireY = math.random(bounds.left, bounds.right), math.random(bounds.top, bounds.bottom)
        PARTICLE_SPAWN(fireX, fireY, 0, 1, 1, fire, { 1,1,1 }, false, 1.5, 1.5, {
            fade = 0.02
        })
        PARTICLE_SPAWN(fireX, fireY, 0, 0.1, 0.1, glow, { 0.9, 0.1, 0.02 }, true, 128, 128, {
            alpha = 0.4,
            shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
        })
    end
    for _ = 1, 50 do
        Blood.new(self.x, self.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5), self.bloodColor)
    end
    self:releaseContents()
end
Flamewall.attacks[1] = {
    chance = 5,
    ---@param self instance.flamewall
    onEnter = function (self, attackData)
        attackData.attackTime = 0
        attackData.attackCount = 4
    end,
    ---@param self instance.flamewall
    func = function (self, attackData)
        attackData.attackTime = attackData.attackTime - 1
        if attackData.attackTime < 0 then
            attackData.attackCount = attackData.attackCount - 1
            if attackData.attackCount < 0 then return true end

            local ball = Cannonball.new(self.x, self.y, 0, self)
            ball.noCollide = true
            ball.parryGravity = 0
            ball.parryFunc = function ()
                ball.moveSpeed = 6
                ball.moveType = "homing"
                ball.homing = self
            end
            local nearest = self.nearestPlayer
            if nearest then
                ball.direction = math.sign(nearest.x-self.x)
                local tarX, tarY = nearest.x + nearest.vx * 80 + math.random(-64, 64), nearest.y
                local ticks = 120
                local gravity = 0.05

                ball.vx = (tarX - ball.x) / ticks
                ball.vy = (tarY - ball.y - gravity * ticks * (ticks - 1) / 2) / ticks
            end
            attackData.attackTime = 5
        end
    end
}
Flamewall.attacks[2] = {
    chance = 3,
    ---@param self instance.flamewall
    onEnter = function (self, attackData)
        attackData.attackTime = 0
        attackData.attackCount = math.random(2, 4)
    end,
    ---@param self instance.flamewall
    func = function (self, attackData)
        attackData.attackTime = attackData.attackTime - 1
        if attackData.attackTime < 0 then
            attackData.attackCount = attackData.attackCount - 1
            if attackData.attackCount < 0 then return true end

            local nearest = self.nearestPlayer
            if nearest then
                local dx, dy = nearest.x-self.x, nearest.y-self.y
                local dLen = math.sqrt(dx*dx+dy*dy)
                dx, dy = dx/dLen, dy/dLen
                SPAWN_LASER(self, self.x-dx*1000, self.y-dy*1000, self.x+dx*1000, self.y+dy*1000, 0.25, 4, 0.96, { 1,0,0 }, false, 50, function ()
                    CameraShake = 20
                    CameraShakeIntensity = 2
                    CameraShakeRate = 1
                end)
            end
            attackData.attackTime = 20
        end
    end
}
local electricity = love.graphics.newImage("assets/particles/electricity.png")
Flamewall.attacks[3] = {
    chance = 10,
    ---@param self instance.flamewall
    onEnter = function (self, attackData)
        attackData.attackTime = 0
        attackData.attackCount = 120*2
        attackData.bigLaserSpawned = false
        attackData.attackTime = 0
        attackData.bigLaserFrom = { x=0, y=0 }
        attackData.bigLaserTo = { x=0, y=0 }
    end,
    ---@param self instance.flamewall
    func = function (self, attackData)
        local effectWidth = 0.6

        attackData.attackCount = attackData.attackCount - 1
        if attackData.attackCount < 0 then
            SPAWN_LASER_END(self, attackData.bigLaserFrom.x, attackData.bigLaserFrom.y, attackData.bigLaserTo.x, attackData.bigLaserTo.y, effectWidth + 0.270, 270, { 1,0,0 }, false, math.huge, true)
            return true
        end

        local nearest = self.nearestPlayer
        if nearest then
            if attackData.attackCount == 120*2-1 then
                attackData.bigLaserFrom, attackData.bigLaserTo = { x=nearest.x, y=self.y-GAME_SIZE.HEIGHT*4 }, { x=nearest.x, y=self.y+GAME_SIZE.HEIGHT*4 }
                SPAWN_LASER(self, attackData.bigLaserFrom.x, attackData.bigLaserFrom.y, attackData.bigLaserTo.x, attackData.bigLaserTo.y, effectWidth, 8, 0.97, { 1,0,0 }, false, math.huge, function ()
                    attackData.bigLaserSpawned = true
                    attackData.attackTime = 0
                end, true)
            end
        end
        if attackData.bigLaserSpawned then
            attackData.attackTime = attackData.attackTime + 1
            local width = 8 + attackData.attackTime*2.5
            SPAWN_LASER_INSTANT(self, attackData.bigLaserFrom.x, attackData.bigLaserFrom.y, attackData.bigLaserTo.x, attackData.bigLaserTo.y, effectWidth + width*0.01, width, { 1,0,0 }, false, math.huge, true)
            for _ = 1, 4 do
                PARTICLE_SPAWN(attackData.bigLaserFrom.x + math.random(-width, width)/2, math.randomfloat(attackData.bigLaserFrom.y, attackData.bigLaserTo.y), math.randomfloat(0, math.pi*2), 1, 1, electricity, { 1,1,1 }, false, 2, 4, {
                    shrinkMultX = 0.96, shrinkMultY = 0.96, shrinkDespawnScale = 0.02
                })
            end
            CameraShake = 10
            CameraShakeIntensity = 4
            CameraShakeRate = 2
        end
    end
}
Flamewall.attacks[4] = {
    chance = 0,
    ---@param self instance.flamewall
    onEnter = function (self, attackData)
        attackData.attackTime = 0
        attackData.attackCount = 120*4
        attackData.bigLaserSpawned = false
        attackData.attackTime = 0
        attackData.bigLaserFrom = { x=0, y=0 }
        attackData.bigLaserTo = { x=0, y=0 }
    end,
    ---@param self instance.flamewall
    func = function (self, attackData)
        local effectWidth = 0.6

        attackData.attackCount = attackData.attackCount - 1
        if attackData.attackCount < 0 then
            SPAWN_LASER_END(self, attackData.bigLaserFrom.x, attackData.bigLaserFrom.y, attackData.bigLaserTo.x, attackData.bigLaserTo.y, effectWidth + 0.353, 353, { 1,0,0 }, false, math.huge, true)
            return true
        end

        local nearest = self.nearestPlayer
        if nearest then
            if attackData.attackCount == 120*4-1 then
                attackData.bigLaserFrom, attackData.bigLaserTo = { x=nearest.x, y=self.y-GAME_SIZE.HEIGHT*4 }, { x=nearest.x, y=self.y+GAME_SIZE.HEIGHT*4 }
                SPAWN_LASER(self, attackData.bigLaserFrom.x, attackData.bigLaserFrom.y, attackData.bigLaserTo.x, attackData.bigLaserTo.y, effectWidth, 8, 0.97, { 1,0,0 }, false, math.huge, function ()
                    attackData.bigLaserSpawned = true
                    attackData.attackTime = 0
                end, true)
            end
        end
        if attackData.bigLaserSpawned then
            attackData.attackTime = attackData.attackTime + 1
            local width = 8 + attackData.attackTime*1
            SPAWN_LASER_INSTANT(self, attackData.bigLaserFrom.x, attackData.bigLaserFrom.y, attackData.bigLaserTo.x, attackData.bigLaserTo.y, effectWidth + width*0.01, width, { 1,0,0 }, false, math.huge, true)
            for _ = 1, 4 do
                PARTICLE_SPAWN(attackData.bigLaserFrom.x + math.random(-width, width)/2, math.randomfloat(attackData.bigLaserFrom.y, attackData.bigLaserTo.y), math.randomfloat(0, math.pi*2), 1, 1, electricity, { 1,1,1 }, false, 2, 4, {
                    shrinkMultX = 0.96, shrinkMultY = 0.96, shrinkDespawnScale = 0.02
                })
            end
            CameraShake = 10
            CameraShakeIntensity = 4
            CameraShakeRate = 2
        end
    end
}

return Flamewall