---@class class.npc: instance.entity
Npc = setmetatable({}, Entity)
Npc.__index = Npc

local Blood = require("src.entities.effects.blood")
local dust = love.graphics.newImage("assets/particles/dust.png")

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param width number
---@param height number
---@param image entityImage
---@param subType number
function Npc.new(x, y, r, sx, sy, width, height, image, subType)
    sx = -sx
    ---@class instance.npc: class.npc
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image, subType), Npc)

    self.flags.npc = true

    self.dontHit = 0

    ---@type { idle: number, walk: { frames: number[], speed: number } }?
    self.animations = nil
    self.walkFrame = 1

    ---@type instance.player?
    self.closestPlayer = nil

    ---@type "idle"|"leftRight"|"chase"|"custom"
    self.moveType = "idle"
    self.moveSpeed = 0.6
    self.friction = 0.03
    self.acceleration = 0.04
    self.gravity = 0.05
    self.roll = false

    self.spawnDust = 0

    self.startX, self.startY = x, y
    self.startR = r
    self.startSx, self.startSy = sx, sy

    self.canStack = true
    self.canBeStackedOn = true
    ---@type instance.npc
    self.stackDown = nil
    ---@type instance.npc
    self.stackUp = nil

    self.spawned = false

    self.bloodColor = { 1,0,0, 1 }
    self.rainbowBlood = false

    self:enableHitbox(true)

    return self
end
---@param self instance.npc
function Npc:onApplyContents()
    if self.inContainer then
        self:enableVisible(false)
        self:enableUpdate(false)
    end
end
---@param self instance.npc
---@param ent instance.projectile
function Npc:onProjectileHit(ent) self:hurt(ent) end
---@param self instance.npc
---@param ent instance.player
function Npc:onStomp(ent) self:hurt(ent) end
---@param self instance.npc
function Npc:onStackNpcs()
    if self.parent then return end
    if not self.canStack then return end
    if self.inContainer then return end

    local bottom = self:getBounds().bottom
    self.y = self.y + 8
    local cols = self:getCollisions()
    for ent in pairs(cols) do
        ---@diagnostic disable-next-line: undefined-field
        if ent.flags.npc and ent.canBeStackedOn and (not ent.inContainer) and (not ent.parent) then
            if bottom < ent:getBounds().top then
                ---@diagnostic disable-next-line: assign-type-mismatch
                self.stackDown = ent
                ---@diagnostic disable-next-line: inject-field
                ent.stackUp = self
                self:enableVisible(true)
                break
            end
        end
    end
    self.y = self.y - 8
end
---@param self instance.npc
function Npc:onLevelStarted()
    self:enableHitbox(false)
end
---@param self instance.npc
function Npc:onTriggered(by)
    self.vy = -1
end
---@param self instance.npc
function Npc:animateWalk()
    if not self.animations then return end
    self.walkFrame = self.walkFrame + math.abs(self.vx) * self.animations.walk.speed
    self.walkFrame = ((self.walkFrame-1)%#self.animations.walk.frames)+1
end
---@param self instance.npc
function Npc:processNearestPlayer()
    self.closestPlayer = nil
    local near = math.huge
    for ply in pairs(Player.players) do
        local dx, dy = self.x-ply.x, self.y-ply.y
        local dist = dx*dx+dy*dy
        if dist < near then
            self.closestPlayer = ply
            near = dist
        end
    end
end
---@param self instance.npc
function Npc:processMovement()
    self.dontHit = self.dontHit - 1

    if self.roll then
        local radius = (self.width+self.height)/4
        self.rotation = self.rotation + self.vx/radius
    end

    self.sprOffX = 0

    self.vy = self.vy + self.gravity
    if self.moveType == "idle" then
        if self.onGround then
            if math.abs(self.vx) > 0.4 then
                self.spawnDust = self.spawnDust - 1
                if self.spawnDust < 0 then
                    PARTICLE_SPAWN(self.x + math.random(-2, 2), self:getBounds().bottom + math.random(-2, 2), 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                        fade = 0.03
                    })
                    self.spawnDust = 5
                end
            end
            local svx = math.sign(self.vx)
            self.vx = self.vx - svx * self.friction
            if self.vx * svx < 0 then self.vx = 0 end
        end
    end
    if self.moveType == "chase" then
        local ply = self.closestPlayer
        if ply then
            local dx, dy = ply.x-self.x, ply.y-self.y
            local dist = math.sqrt(dx*dx + dy*dy)
            if dist > 0 then
                dx, dy = dx/dist, dy/dist
                self.vx, self.vy = self.vx + dx*self.acceleration, self.vy + dy*self.acceleration
            end
            local sp = self.vx*self.vx + self.vy*self.vy
            if sp > self.moveSpeed*self.moveSpeed then
                sp = math.sqrt(sp)
                local nvx, nvy = self.vx/sp, self.vy/sp
                self.vx, self.vy = self.vx - nvx*self.friction, self.vy - nvy*self.friction
            end
        end
    end
    if self.moveType == "leftRight" then
        self.vx = self.vx + self.sx * self.acceleration
        if self.vx * self.sx > self.moveSpeed * math.abs(self.sx) then self.vx = self.moveSpeed * self.sx end

        if self.onWall ~= 0 then self.sx = self.onWall * math.abs(self.sx) self.vx = self.moveSpeed * self.sx end
        local cols = self:getCollisions()
        for ent in pairs(cols) do
            if (ent ~= self.stackUp) and (ent ~= self.stackDown) and ent.flags.turnsOthers then
                if ent.x ~= self.x then
                    self.sx = math.sign(self.x-ent.x)*math.abs(self.sx)
                    self.vx = self.moveSpeed * self.sx
                    ---@diagnostic disable-next-line: undefined-field
                    if ent.flags.npc and (ent.moveType == "leftRight") then
                        ent.sx = -math.sign(self.sx) * math.abs(ent.sx)
                        ---@diagnostic disable-next-line: undefined-field
                        ent.vx = ent.sx * ent.moveSpeed
                    end
                end
            end
        end
    end

    local vxBef = self.vx
    local onWallBef = self.onWall
    self:physicsTick()
    if (self.moveType == "idle") and (onWallBef == 0) and (self.onWall ~= 0) then
        self.vx = self.onWall * math.abs(vxBef) * 0.5
        self.sx = self.onWall * math.abs(self.sx)
        for _ = 1, 6 do
            PARTICLE_SPAWN(self.x-self.onWall*self.width/2, self.y, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
                startVy = math.randomfloat(-1.0, 1.0), startVx = self.onWall * math.randomfloat(-0.5, -0.1)
            })
        end
    end
end
function Npc:onSpawned() end
---@param self instance.npc
function Npc:processAnimations()
    if self.animations then
        if self.vx == 0 then
            self.quad = self.animations.idle
        else
            self:animateWalk()
            self.quad = self.animations.walk.frames[math.floor(self.walkFrame)]
        end
    end
end
---@param self instance.npc
function Npc:processStack()
    local i = 1
    local stack = self.stackUp
    while stack do
        stack.x = stack.stackDown.x
        stack.vy = stack.vy + 0.1
        stack.sx = math.sign(stack.stackDown.sx) * math.abs(stack.sx)
        stack.y = stack.y + stack.vy
        local top = stack.stackDown:getBounds().top
        local bottom = stack:getBounds().bottom
        if top < bottom then
            stack.y = stack.y + top-bottom
            stack.vy = stack.stackDown.vy
        end
        stack.sprOffX = math.sin(stack:getLifetime()*0.04+i*math.pi/2)*2

        stack.vx = stack.stackDown.vx
        if stack.animations then
            stack:animateWalk()
            stack.quad = stack.animations.walk.frames[math.floor(stack.walkFrame)]
        end
        stack.vx = 0

        stack:onUpdate()
        stack:updateHitbox()
        stack:updateSprite()

        stack = stack.stackUp
        i = i + 1
    end
end
---@param self instance.npc
function Npc:onUpdate()
    self:processNearestPlayer()

    if self.stackDown then return end

    self:processMovement()
    self:processAnimations()
    self:processStack()

    if math.abs(self.x-CAMERA_POSITION.x)-GAME_SIZE.WIDTH/2 > 256 then self:despawn() end
    local despawnAbyss = true
    local stackup = self
    while stackup do
        if stackup.y < 0 then despawnAbyss = false break end
        stackup = stackup.stackUp
    end
    if despawnAbyss then self:despawn() end
end
---@param self instance.npc
function Npc:releaseFromContainer(container)
    Entity.releaseFromContainer(self, container)
    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)
    self.spawned = true
end
---@param self instance.npc
function Npc:onLoadingZoneEntered()
    if self.spawned then return end
    if self.inContainer then return end
    if self.stackDown then return end

    self.spawned = true
    self:enableUpdate(true)
    self:enableHitbox(true)
    self:enableVisible(true)
    self:onSpawned()

    local stack = self.stackUp
    while stack do
        stack:enableHitbox(true)
        stack:enableVisible(true)
        stack.spawned = true
        stack:onSpawned()
        stack = stack.stackUp
    end
end
function Npc:onDespawned() end
---@param self instance.npc
function Npc:despawn()
    self.x, self.y = self.startX, self.startY
    self.rotation = self.startR
    self.sx, self.sy = self.startSx, self.startSy
    self.vx, self.vy = 0, 0
    self:enableUpdate(false)
    self:enableHitbox(false)
    self:enableVisible(false)
    self:destroyHealthBar()
    self.spawned = false
    self:onDespawned()

    local stack = self.stackUp
    while stack do
        stack:enableHitbox(false)
        stack:enableVisible(false)
        stack.x, stack.y = stack.startX, stack.startY
        stack.rotation = stack.startR
        stack.sx, stack.sy = stack.startSx, stack.startSy
        stack.vx, stack.vy = 0, 0
        stack.spawned = false
        stack:onDespawned()
        stack = stack.stackUp
    end
end
---@param self instance.npc
---@param ply instance.player
function Npc:onHurtPlayer(ply) end
---@param self instance.npc
function Npc:onPhysicalCollision(with, dir, impact)
    if self.flags.burning then with:enableElemental("burning") end
end
---@param self instance.npc
function Npc:onOverlapped(by)
    if by.flags.npc or by.flags.player or by.flags.boss then
        if self.flags.burning then by:enableElemental("burning") end
        if self.flags.electrocuted then by:enableElemental("electrocuted") end
    end
end
---@param self instance.npc
function Npc:onDestroy(source)
    if not source then return end
    if not self.spawned then return end

    local stUp = self.stackUp
    local stDwn = self.stackDown
    if stUp and stDwn then
        stUp.stackDown = stDwn
        stDwn.stackUp = stUp
        stUp.vy = -1.2
    elseif stUp then
        stUp.stackDown = nil
        stUp:enableUpdate(true)
        stUp.vy = -1.2
    elseif stDwn then
        stDwn.stackUp = nil
    end
    self.stackUp = nil
    self.stackDown = nil

    for _ = 1, 15 do
        Blood.new(self.x, self.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5), self:getBloodColor())
    end
    self:releaseContents()
end
---@param self instance.npc
function Npc:onHurt(source, amount)
    for _ = 1, 5 do
        Blood.new(self.x, self.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5), self:getBloodColor())
    end
    local txt = tostring(amount)
    PARTICLE_SPAWN(self.x + math.random(-6, 6), self.y, 0, 1, 1, FONT, { 0,1,0 }, false, FONT:getWidth(txt)/2, FONT:getHeight()/2, {
        text = txt,
        startVy = -0.2, shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
    })
    self:triggerTriggers()
    return amount
end
---@param self instance.npc
---@return [number, number, number, number]
function Npc:getBloodColor()
    local r, g, b = HSV(math.random(), 1, 1)
    return self.rainbowBlood and { r,g,b, 1 } or self.bloodColor
end