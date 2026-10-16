local LightningBolt = require("src.entities.projectiles.lightningBolt")

---@class class.robot: instance.npc
local Robot = setmetatable({}, Npc)
Robot.__index = Robot

local image = Entity.constructImg("assets/enemies/robot.png", {
    { x = 18*0, y = 0, width = 16, height = 16 },
    { x = 18*1, y = 0, width = 16, height = 16 },
    { x = 18*2, y = 0, width = 16, height = 16 },
    { x = 18*3, y = 0, width = 16, height = 16 }
}, 24, 24, 50)
local electricity = love.graphics.newImage("assets/particles/electricity.png")
local glow = love.graphics.newImage("assets/particles/glow.png")

Robot.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Robot.new(x, y, r, sx, sy, subType)
    ---@class instance.robot: class.robot
    local self = setmetatable(Npc.new(x, y, r, sx, sy, 14, 14, image, subType), Robot)

    self.health = 50
    self.maxHealth = 50
    self.damage = 100

    self.bloodColor = { 0,0,0, 1 }

    self.animations = {
        idle = 1,
        walk = { frames={ 2,3 }, speed = 0.08 }
    }

    self.moveType = "leftRight"

    self.flags.diesToProjectile = true
    self.flags.turnsOthers = true
    self.flags.stompable = true
    self.flags.hurts = true

    self.shoot = 0

    return self
end
---@param self instance.robot
function Robot:onUpdate()
    Npc.onUpdate(self)
    if not self.spawned then return end

    if self.moveType == "leftRight" then
        self.shoot = self.shoot - 1
        if self.shoot < 0 then
            self.moveType = "idle"
            self.shoot = 60
        end
    else
        self.shoot = self.shoot - 1
        self.quad = 4
        if self.shoot < 0 then
            self.moveType = "leftRight"
            self.shoot = 240
            LightningBolt.new(self.x, self.y, math.sign(self.sx), self)
            self.vx = -math.sign(self.sx) * 1.4
        end
    end
end
---@param self instance.robot
function Robot:onDestroy(source)
    Npc.onDestroy(self, source)
    if not source then return end

    for _ = 1, 10, 6 do
        local dx, dy = math.random(-4, 4), math.random(-4, 4)
        local rot = math.randomfloat(0, math.pi*2)
        PARTICLE_SPAWN(self.x+dx, self.y+dy, rot, 0.08, 0.1, glow, { 0.1,0.4,0.8 }, true, 128, 128, {
            alpha = 0.5,
            shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.004
        })
        PARTICLE_SPAWN(self.x+dx, self.y+dy, rot, 1, 1, electricity, { 1,1,1 }, false, 2, 4, {
            shrinkMultX = 0.96, shrinkMultY = 0.96, shrinkDespawnScale = 0.02
        })
    end
end

EDITOR_ADD_TILESET(Robot, 2, 32, 48, 1, 1)

return Robot