---@class class.player: instance.entity
Player = setmetatable({}, Entity)
Player.__index = Player

local Blood = require("src.entities.blood")

local katana = love.graphics.newImage("assets/katana.png")
local dust = love.graphics.newImage("assets/particles/dust.png")
local glint = love.graphics.newImage("assets/particles/glint.png")

---@class player.controls
---@field left keyboardKey
---@field right keyboardKey
---@field up keyboardKey
---@field down keyboardKey
---@field jump keyboardKey
---@field run keyboardKey

---@class player.stats
---@
---@field baseAcceleration number
---@field airAcceleration number
---@field turnAccelerationAdd number
---@field airTurnAccelerationAdd number
---@field jumpPeakAccelerationAdd number
---@field friction number
---@field walkSpeed number
---@field runSpeed number
---@field deceleration number
---@
---@field slideSpeed number
---@field slideFriction number
---@
---@field baseGravity number
---@field fallGravityAdd number
---@field stopJumpGravityAdd number
---@field jumpPeakGravityDecrease number
---@field maxFallSpeed number
---@
---@field jumpForce number
---@field stompForce number
---@field stompBoost number
---@field jumpPeakWindow number
---@field coyoteTime number
---@field jumpBuffer number
---@
---@field wallSlideGravity number
---@field downwardsWallSlideGravity number
---@field fallingWallSlideGravityAdd number
---@field wallSlideSpeed number
---@field wallSlideDeceleration number
---@field wallRunForce number
---@
---@field wallJumpForce number
---@field wallJumpAwayForce number
---@field wallClimbForce number
---@field wallClimbForceAddFall number
---@field wallClimbLedgeBoost number
---@
---@field wallStick number
---@field wallLeave number
---@
---@field slideWallLoss number
---@field slideWallBoostUp number
---@
---@field wallJumpMargin number

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param image entityImage
---@param controls player.controls
---@param stats player.stats
function Player.new(x, y, r, sx, sy, width, height, image, controls, stats)
    ---@class instance.player: class.player
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image), Player)

    self.shoot = nil

    self.katana = false
    self.parry = 0
    self.parried = 0
    self.parryCd = 0

    self.flags.player = true

    self.xInput = 0
    self.yInput = 0
    self.jumpPressed = false
    self.jumpHeld = false
    self.runPressed = false
    self.runHeld = false

    self.sliding = false

    self.spawnDust = 0

    self.controls = controls
    self.stats = stats
    ---@type string
    self.state = "free"

    self.walkFrame = 0

    self.jumpBuffer = 0
    self.falling = false
    ---@type false | number
    self.lastWalljump = false
    self.wallClimbing = false
    self.rotationVel = 0
    self.groundLevel = self.y

    self:enableVisible(true)
    self:enableHitbox(true)
    self:enableUpdate(true)

    return self
end
---@param self instance.player
function Player:onUpdate()
    self.xInput = INPUT_KEYAXIS(self.controls.left, self.controls.right)
    self.yInput = INPUT_KEYAXIS(self.controls.up, self.controls.down)

    self.jumpPressed = INPUT_KEYPRESSED(self.controls.jump)
    self.jumpHeld = INPUT_KEYDOWN(self.controls.jump)
    self.runPressed = INPUT_KEYPRESSED(self.controls.run)
    self.runHeld = INPUT_KEYDOWN(self.controls.run)

    local stats = self.stats

    self.jumpBuffer = self.jumpBuffer - 1
    if self.jumpPressed then self.jumpBuffer = stats.jumpBuffer end

    self.states[self.state](self)
    if self.shoot and self.runPressed then
        self.shoot.new(self.x, self.y, math.sign(self.sx), true)
    end
    self.parry = self.parry - 1
    self.parryCd = self.parryCd - 1
    self.parried = self.parried - 1
    if (self.parry == 0) and (self.parried < 0) then
        self.parryCd = 120
    end
    if self.katana and self.runPressed and (self.parryCd <= 0) then
        self.parry = 20
        self.parryCd = 20
    end

    local bounds = self:getBounds()
    local cols = self:getCollisions()
    for ent in pairs(cols) do
        if ent.flags.stompable then
            local oBounds = ent:getBounds()
            local overlap = oBounds.top-bounds.bottom
            ---@diagnostic disable-next-line: undefined-field
            if math.abs(overlap) > (math.abs(self.vy)+4) then if ent.flags.hurts and (ent.dontHit < 0) then self:destroy(ent) return end goto continue end
            self.vx = (math.abs(self.vx)+stats.stompBoost)*self.xInput
            self.vy = -stats.stompForce
            self.jumpBuffer = 0
            self.falling = false
            self.groundLevel = self.y
            ent:destroy(self)
        ---@diagnostic disable-next-line: undefined-field
        elseif ent.flags.hurts and (ent.dontHit < 0) then
            EDITOR_SWITCH()
            return
        end
        ::continue::
    end

    if self.y > 0 then
        for _ = 1, 15 do
            Blood.new(self.x, self.y-32, math.randomfloat(-1.5, 1.5), math.randomfloat(-3.4, -5))
        end
        self:destroy()
    end
end
local draw = love.graphics.draw
---@param self instance.player
function Player:draw()
    Entity.draw(self)
    if self.katana then
        if self.parry > 0 then
            local parryRad = self.parry/20 * math.pi*2
            local facing = math.sign(self.sx)
            local sin, cos = math.sin(parryRad/2*facing), math.cos(parryRad/2*facing)
            draw(katana, (self.x+sin*8)*GAME_SCALE, (self.y+cos*8)*GAME_SCALE, -parryRad*facing, GAME_SCALE, GAME_SCALE, 2, 32)
        elseif self.parried > 0 then
            local parryRad = self.parried/15 * math.pi*2
            local facing = math.sign(self.sx)
            local sin, cos = math.sin(parryRad*facing), math.cos(parryRad*facing)
            draw(katana, (self.x+sin*8)*GAME_SCALE, (self.y-cos*8)*GAME_SCALE, parryRad*facing, GAME_SCALE, GAME_SCALE, 2, 32)
        end
    end
end
---@param self instance.player
function Player:onDestroy(source)
    if source.flags.projectile and self.katana and (self.parry >= 0) then
        self.parried = 15
        self.parry = 5
        self.parryCd = 0
        ---@diagnostic disable-next-line: inject-field
        source.direction = -source.direction
        ---@diagnostic disable-next-line: inject-field
        source.fromPlayer = true
        FreezeFrames = 4
        PARTICLE_SPAWN(self.x + 6*math.sign(self.sx) + math.random(-2, 2), self.y - 2 + math.random(-2, 2), math.randomfloat(0, math.pi*2), 0.2, 0.6, glint, { 1,1,1 }, false, 128, 128, {
            rotationSpeed = math.randomfloat(-0.04, 0.04),
            shrinkMultX=1.02, shrinkMultY=0.88, shrinkDespawnScale=0.01
        })
        return true
    end
    if source.flags.npc and self.katana and (self.parry >= 0) then
        self.parried = 15
        self.parry = 5
        self.parryCd = 0
        source.vy = -4
        ---@diagnostic disable-next-line: inject-field
        source.dontHit = 30
        FreezeFrames = 4
        PARTICLE_SPAWN(self.x + 6*math.sign(self.sx) + math.random(-2, 2), self.y - 2 + math.random(-2, 2), math.randomfloat(0, math.pi*2), 0.2, 0.6, glint, { 1,1,1 }, false, 128, 128, {
            rotationSpeed = math.randomfloat(-0.04, 0.04),
            shrinkMultX=1.02, shrinkMultY=0.88, shrinkDespawnScale=0.01
        })
        for _ = 1, 5 do
            Blood.new(source.x, source.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5))
        end
        return true
    end

    for _ = 1, 15 do
        Blood.new(self.x, self.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5))
    end
end
---@param self instance.player
function Player:isOnGround()
    return self.airTime < self.stats.coyoteTime
end
Player.states = {}
---@param self instance.player
function Player.states:free()
    local stats = self.stats

    if self.yInput == 1 then
        if not self.sliding then
            self.sliding = true
            self.vx = math.sign(self.sx) * math.max(stats.slideSpeed, self.vx*self.xInput)
            for _ = 1, 6 do
                PARTICLE_SPAWN(self.x - math.sign(self.sx)*self.width/2, self.y, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03,
                    startVx = math.randomfloat(0.5, 1.5)*-math.sign(self.sx), startVy = math.randomfloat(-1.0, 1.0)
                })
            end
        end
    else
        self.sliding = false
    end

    if self.sliding then
        if self:isOnGround() then
            local sign = math.sign(self.vx)
            self.vx = self.vx - sign * stats.slideFriction
            if math.sign(self.vx) ~= sign then self.vx = 0 end
        end
    else
        if self.xInput ~= 0 then self.sx = self.xInput * math.abs(self.sx) end
        if (self.xInput == 0) and self:isOnGround() then
            local sign = math.sign(self.vx)
            self.vx = self.vx - sign * stats.friction
            if math.sign(self.vx) ~= sign then self.vx = 0 end
        else
            local speed = self.runHeld and stats.runSpeed or stats.walkSpeed
            if (self.vx * self.xInput) < speed then
                self.vx = self.vx + self.xInput * (self:isOnGround() and stats.baseAcceleration or stats.airAcceleration)
                if math.sign(self.vx) == -self.xInput then self.vx = self.vx + self.xInput * (self:isOnGround() and stats.turnAccelerationAdd or stats.airTurnAccelerationAdd) end
            end
            if self:isOnGround() then
                if self.vx > speed then self.vx = self.vx - stats.deceleration if self.vx < speed then self.vx = speed end end
                if self.vx < -speed then self.vx = self.vx + stats.deceleration if self.vx > -speed then self.vx = -speed end end
                self.walkFrame = self.walkFrame + math.abs(self.vx)*0.08
                self.walkFrame = (self.walkFrame - 1) % 2 + 1
            end
        end
    end

    self.vy = self.vy + stats.baseGravity
    if self.vy > 0 then self.vy = self.vy + stats.fallGravityAdd end
    if (not self.jumpHeld) or (self.vy > 0) then self.falling = true end
    if self.falling and (self.vy < 0) then self.vy = self.vy + stats.stopJumpGravityAdd end

    if self.vy > stats.maxFallSpeed then self.vy = stats.maxFallSpeed end

    if self:isOnGround() then
        self.lastWalljump = false
        self.wallClimbing = false
        self.groundLevel = self.y
        if self.jumpHeld and (self.jumpBuffer > 0) then
            self.airTime = math.huge
            self.vy = -stats.jumpForce
            self.falling = false
            self.jumpBuffer = 0

            for _ = 1, 6 do
                PARTICLE_SPAWN(self.x, self:getBounds().bottom, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03,
                    startVx = math.randomfloat(-1.0, 1.0), startVy = math.randomfloat(0.5, 1.0)
                })
            end
        end
    elseif math.abs(self.vy) < stats.jumpPeakWindow then
        self.vx = self.vx + self.xInput * stats.jumpPeakAccelerationAdd
        self.vy = self.vy - stats.jumpPeakGravityDecrease
    end

    if self.sliding and (self.vx ~= 0) then
        self.quad = 7

        if self:isOnGround() then
            self.rotation = 0
            self.spawnDust = self.spawnDust-1
            if self.spawnDust < 0 then
                PARTICLE_SPAWN(self.x + math.random(-2, 2), self:getBounds().bottom + math.random(-2, 2), 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03
                })
                self.spawnDust = 5
            end
        else
            if math.abs(self.vy) > 0.4 then self.rotation = self.rotation + (0.4*math.sign(self.vy)*self.sx - self.rotation) * 0.06 else self.rotation = self.rotation * 0.96 end
        end
    else
        self.rotationVel = self.rotationVel - self.rotation * 0.01
        self.rotationVel = self.rotationVel * 0.9
        self.rotation = self.rotation + self.rotationVel
        if self:isOnGround() then
            if self.vx == 0 then self.quad = 1 else
                self.quad = math.floor(self.walkFrame)+1
            end
            if math.abs(self.vx) > (stats.walkSpeed+stats.runSpeed)/2 then
                self.spawnDust = self.spawnDust-1
                if self.spawnDust < 0 then
                    PARTICLE_SPAWN(self.x + math.random(-2, 2), self:getBounds().bottom + math.random(-2, 2), 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                        fade = 0.03
                    })
                    self.spawnDust = 5
                end
            end
        else self.quad = 4 end
    end

    local impact = math.abs(self.vx)
    local onGround = self:isOnGround()
    self:physicsTick()
    if (not onGround) and self:isOnGround() then
        for _ = 1, 6 do
            PARTICLE_SPAWN(self.x, self:getBounds().bottom, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
                startVx = math.randomfloat(-1.0, 1.0), startVy = -0.1
            })
        end
    end

    if self.sliding and (self.onWall ~= 0) then
        self.vx = self.onWall * (impact - stats.slideWallLoss)
        if self.vx * self.onWall < 0 then self.vx = 0 end
        if not self:isOnGround() then self.vy = self.vy - stats.slideWallBoostUp end
        self.sx = self.onWall * math.abs(self.sx)
        for _ = 1, 6 do
            PARTICLE_SPAWN(self.x-self.onWall*8, self.y, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
                startVy = math.randomfloat(-1.0, 1.0), startVx = self.onWall * math.randomfloat(-0.5, -0.1)
            })
        end
        self.onWall = 0
    end
    if (not self:isOnGround()) and (self.onWall ~= 0) then
        local onSameWall = (self.lastWalljump ~= false) and (math.abs(self.lastWalljump-self.x)<stats.wallJumpMargin)
        self.state = "wallrun"
        if not onSameWall then self.vy = self.vy - stats.wallRunForce end
        for _ = 1, 6 do
            PARTICLE_SPAWN(self.x-self.onWall*8, self.y, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
                startVy = math.randomfloat(-1.0, 1.0), startVx = self.onWall * math.randomfloat(-0.5, -0.1)
            })
        end
        self.states.wallrun(self)
    end
end
---@param self instance.player
function Player.states:wallrun()
    local stats = self.stats
    local onSameWall = (self.lastWalljump ~= false) and (math.abs(self.lastWalljump-self.x)<stats.wallJumpMargin)
    if not self.jumpHeld then self.falling = true end
    if self.vy < 0 then
        self.walkFrame = self.walkFrame - math.abs(self.vy)*0.08
        self.walkFrame = (self.walkFrame - 1) % 2 + 1
        self.vy = self.vy + stats.wallSlideGravity
        if self.falling then self.vy = self.vy + stats.fallingWallSlideGravityAdd end
    else
        self.vy = self.vy + stats.downwardsWallSlideGravity
        if self.vy > stats.wallSlideSpeed then
            self.vy = self.vy - stats.wallSlideDeceleration
            if self.vy < stats.wallSlideSpeed then self.vy = stats.wallSlideSpeed end
        end
    end
    self.vx = -self.onWall * stats.wallStick

    self.sx = -self.onWall * math.abs(self.sx)
    if ((not onSameWall) or self.wallClimbing) and self.jumpHeld and (self.jumpBuffer > 0) then
        if (self.xInput == -self.onWall) and (not (self.wallClimbing and onSameWall)) then
            self.jumpBuffer = 0
            self.vy = -stats.wallClimbForce - ((self.vy > 0) and (self.vy * stats.wallClimbForceAddFall) or 0)
            self.falling = false
            self.lastWalljump = self.x
            self.wallClimbing = true
            self.rotation = 0

            for _ = 1, 6 do
                PARTICLE_SPAWN(self.x-self.onWall*8, self.y, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03,
                    startVy = math.randomfloat(0.5, 1.5), startVx = self.onWall * math.randomfloat(0.0, 1.0)
                })
            end
        else
            for _ = 1, 6 do
                PARTICLE_SPAWN(self.x, self:getBounds().bottom, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03,
                    startVx = math.randomfloat(-1.0, 1.0), startVy = math.randomfloat(0.5, 1.0)
                })
            end

            self.vy = -stats.wallJumpForce
            self.vx = self.onWall * stats.wallJumpAwayForce
            self.jumpBuffer = 0
            self.falling = false
            self.rotation = -self.onWall * math.rad(-60)
            self.onWall = 0
            self.sx = self.sx * -1
            self.lastWalljump = self.x
            self.wallClimbing = false
            self.state = "free"
            self.groundLevel = self.y
            self.states.free(self)
            return
        end
    end
    if (self.yInput == 1) and (self.xInput == self.onWall) then
        self.state = "free"
        self.vx = self.onWall * stats.wallLeave
        self.lastWalljump = self.x
        self.wallClimbing = false
        self.onWall = 0
        self.states.free(self)
    end

    self:physicsTick()

    if self.onGround or (self.onWall == 0) then
        if self.wallClimbing and (self.vy < 0) then self.vx = self.vx + self.vx * math.abs(self.vy) * stats.wallClimbLedgeBoost self.vy = 0 end
        self.groundLevel = self.y
        self.state = "free"
        self.states.free(self)
        return
    end

    if self.vy < 0 then
        if self.wallClimbing then
            self.quad = 6
        else
            self.rotation = self.rotation + ((math.rad(90)*-self.sx) - self.rotation) * 0.1
            self.quad = math.floor(self.walkFrame)+1

            self.spawnDust = self.spawnDust - 1
            if self.spawnDust < 0 then
                PARTICLE_SPAWN(self.x-self.onWall*8 + math.random(-2, 2), self.y + math.random(-2, 2), 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03,
                })
                self.spawnDust = 10
            end
        end
    else
        self.rotation = self.rotation - self.rotation * 0.1
        self.quad = 5

        self.spawnDust = self.spawnDust - 1
        if self.spawnDust < 0 then
            PARTICLE_SPAWN(self.x-self.onWall*8 + math.random(-2, 2), self.y + math.random(-2, 2), 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
            })
            self.spawnDust = 5
        end
    end
end