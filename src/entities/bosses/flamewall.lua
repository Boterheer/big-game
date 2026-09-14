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
    local self = setmetatable(Boss.new(x, y, r, sx, sy, 64, 64, image), Flamewall)

    self.freeStateTime = 120
    self.attackTime = 0
    self.attackCount = 0
    self.bigLaserSpawned = false
    self.bigLaserFrom = { x=0, y=0 }
    self.bigLaserTo = { x=0, y=0 }

    return self
end

local attackAmt = {
    [2] = function () return 3 end,
    [3] = function () return math.random(3, 6) end,
    [4] = function () return 120*3 end
}
---@param self instance.flamewall
function Flamewall:onUpdate()
    self.x, self.y = CAMERA_POSITION.x+GAME_SIZE.WIDTH/2-96, CAMERA_POSITION.y
    Boss.onUpdate(self)
end
---@param self instance.flamewall
Flamewall.attacks[1] = function (self)
    self.freeStateTime = self.freeStateTime - 1

    if self.freeStateTime < 0 then
        self.attack = math.random(2, #self.attacks)
        self.attackCount = attackAmt[self.attack]()
    end
end
---@param self instance.flamewall
Flamewall.attacks[2] = function (self)
    self.attackTime = self.attackTime - 1
    if self.attackTime < 0 then
        self.attackCount = self.attackCount - 1
        if self.attackCount < 0 then self.attack = 1 self.freeStateTime = 0 return end

        local ball = Cannonball.new(self.x+38, self.y-50, -1, false)
        ball.moveType = "noCollide"
        local nearest = self.nearestPlayer
        if nearest then
            local tarX, tarY = nearest.x + nearest.vx * 100 + math.random(-16, 16), nearest.y
            local dx, dy = tarX-ball.x, tarY-ball.y

            local ticks = math.abs(dx) / ball.moveSpeed
            ball.vy = dy / ticks - 0.5 * ball.gravity * ticks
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
            SPAWN_LASER(self, self.x-dx*10, self.y-dy*10, self.x+dx*10, self.y+dy*10, 0.25, 4, 0.94, { 1,0,0 }, false)
        end
        self.attackTime = 120
    end
end
---@param self instance.flamewall
Flamewall.attacks[4] = function (self)
    local width = 8
    local effectWidth = 0.4

    self.attackCount = self.attackCount - 1
    if self.attackCount < 0 then self.attack = 1 self.freeStateTime = 120 self.bigLaserSpawned = false SPAWN_LASER_END(self, self.bigLaserFrom.x, self.bigLaserFrom.y, self.bigLaserTo.x, self.bigLaserTo.y, effectWidth+math.sin(TIME*0.05)*1, width, { 1,0,0 }, false) return end

    local nearest = self.nearestPlayer
    if nearest then
        local dx, dy = nearest.x-self.x, nearest.y-self.y
        if self.attackCount == 120*3-1 then
            self.bigLaserFrom, self.bigLaserTo = { x=nearest.x, y=self.y-GAME_SIZE.HEIGHT }, { x=nearest.x, y=self.y+GAME_SIZE.HEIGHT }
            SPAWN_LASER(self, self.bigLaserFrom.x, self.bigLaserFrom.y, self.bigLaserTo.x, self.bigLaserTo.y, effectWidth, width, 0.97, { 1,0,0 }, false, function ()
                self.bigLaserSpawned = true
            end)
        end
        if self.bigLaserSpawned then
            SPAWN_LASER_INSTANT(self, self.bigLaserFrom.x, self.bigLaserFrom.y, self.bigLaserTo.x, self.bigLaserTo.y, effectWidth+math.sin(TIME*0.05)*0.1, width, { 1,0,0 }, false)
        end
    end
end

return Flamewall