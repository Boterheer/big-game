local Cannonball = require("src.entities.projectiles.cannonball")

---@class class.flamewall: instance.boss
local Flamewall = setmetatable({}, Boss)
Flamewall.__index = Flamewall

local image = Entity.constructImg("assets/bosses/flamewall.png", {
    { x=0, y=0, width=96, height=128 }
}, 128, 144, 80)

Flamewall.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Flamewall.new(x, y, r, sx, sy, subType)
    ---@class instance.flamewall: class.flamewall
    local self = setmetatable(Boss.new(x, y, r, sx, sy, 128, 128, image), Flamewall)

    self.move = 0
    self.turn = 0
    self.dir = 1
    self.freeStateTime = 120
    self.attackTime = 0
    self.attackCount = 0
    self.bigLaserSpawned = false
    self.bigLaserFrom = { x=0, y=0 }
    self.bigLaserTo = { x=0, y=0 }

    self.unParryable = {
        [4] = true
    }

    return self
end

local attackAmt = {
    [2] = function () return 3 end,
    [3] = function () return math.random(3, 6) end,
    [4] = function () return 120*3 end
}
---@param self instance.flamewall
function Flamewall:onUpdate()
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
        self.y = self.y + (nearest.y + math.cos(self.move) * (GAME_SIZE.HEIGHT/2-64) - self.y) * 0.06
    end
    Boss.onUpdate(self)
end
---@param self instance.flamewall
Flamewall.attacks[1] = function (self)
    self.freeStateTime = self.freeStateTime - 1

    if self.freeStateTime < 0 then
        self.attack = math.random(2, 2)
        self.attackCount = attackAmt[self.attack]()
    end
end
---@param self instance.flamewall
Flamewall.attacks[2] = function (self)
    self.attackTime = self.attackTime - 1
    if self.attackTime < 0 then
        self.attackCount = self.attackCount - 1
        if self.attackCount < 0 then self.attack = 1 self.freeStateTime = 0 return end

        local ball = Cannonball.new(self.x+38, self.y-50, 0, false)
        ball.moveType = "noCollide"
        ball.parryVx = 8
        ball.parryVy = 0
        ball.parryGravity = 0
        local nearest = self.nearestPlayer
        if nearest then
            ball.direction = math.sign(nearest.x-self.x)
            local tarX, tarY = nearest.x + nearest.vx * 120 + math.random(-8, 8), nearest.y
            local ticks = 120
            local gravity = 0.05

            ball.vx = (tarX - ball.x) / ticks
            ball.vy = (tarY - ball.y - gravity * ticks * (ticks - 1) / 2) / ticks
        end
        self.attackTime = 60
    end
end
---@param self instance.flamewall
Flamewall.attacks[3] = function (self)
    self.attackTime = self.attackTime - 1
    if self.attackTime < 0 then
        self.attackCount = self.attackCount - 1
        if self.attackCount < 0 then self.attack = 1 self.freeStateTime = 0 return end

        local nearest = self.nearestPlayer
        if nearest then
            local dx, dy = nearest.x-self.x, nearest.y-self.y
            local dLen = math.sqrt(dx*dx+dy*dy)
            dx, dy = dx/dLen, dy/dLen
            SPAWN_LASER(self, self.x-dx*1000, self.y-dy*1000, self.x+dx*1000, self.y+dy*1000, 0.25, 4, 0.94, { 1,0,0 }, false, 50)
        end
        self.attackTime = 120
    end
end
---@param self instance.flamewall
Flamewall.attacks[4] = function (self)
    local effectWidth = 0.6

    self.attackCount = self.attackCount - 1
    if self.attackCount < 0 then self.attack = 1 self.freeStateTime = 120 self.bigLaserSpawned = false SPAWN_LASER_END(self, self.bigLaserFrom.x, self.bigLaserFrom.y, self.bigLaserTo.x, self.bigLaserTo.y, effectWidth+math.sin(TIME*0.05)*1 + 0.458, 458, { 1,0,0 }, false, 50) return end

    local nearest = self.nearestPlayer
    if nearest then
        if self.attackCount == 120*3-1 then
            self.bigLaserFrom, self.bigLaserTo = { x=nearest.x, y=self.y-GAME_SIZE.HEIGHT }, { x=nearest.x, y=self.y+GAME_SIZE.HEIGHT }
            SPAWN_LASER(self, self.bigLaserFrom.x, self.bigLaserFrom.y, self.bigLaserTo.x, self.bigLaserTo.y, effectWidth, 8, 0.97, { 1,0,0 }, false, 50, function ()
                self.bigLaserSpawned = true
                self.attackTime = 0
            end)
        end
        if self.bigLaserSpawned then
            self.attackTime = self.attackTime + 1
            local width = 8 + self.attackTime*2
            SPAWN_LASER_INSTANT(self, self.bigLaserFrom.x, self.bigLaserFrom.y, self.bigLaserTo.x, self.bigLaserTo.y, effectWidth+math.sin(TIME*0.05)*0.1 + width*0.01, width, { 1,0,0 }, false, 50)
            print(width)
        end
    end
end

return Flamewall