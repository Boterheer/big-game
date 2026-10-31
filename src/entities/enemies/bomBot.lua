---@class class.bomBot: instance.npc
local BomBot = setmetatable({}, Npc)
BomBot.__index = BomBot

local image = Entity.constructImg("assets/enemies/bomBot.png", {
    { x = 0, y = 0, width = 16, height = 16 },
    { x = 18, y = 0, width = 16, height = 16 },
    { x = 18*2, y = 0, width = 16, height = 16 }
}, 24, 24, 50)

local Blood = require("src.entities.effects.blood")

BomBot.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function BomBot.new(x, y, r, sx, sy, subType)
    ---@class instance.bomBot: class.bomBot
    local self = setmetatable(Npc.new(x, y, r, sx, sy, 14, 14, image, subType), BomBot)

    self.bloodColor = { 0,0,0, 1 }
    self.health = 150
    self.maxHealth = 150
    self.damage = 100

    self.animations = {
        idle = 1,
        walk = { frames={ 1 }, speed = 0 }
    }

    self.moveType = "leftRight"

    self.flags.diesToProjectile = true
    self.flags.turnsOthers = true
    self.flags.stompable = true
    self.flags.hurts = true
    self.roll = true

    self.fuseTime = -1

    return self
end
---@param self instance.bomBot
function BomBot:onUpdate()
    local cols = self:getCollisions()

    Npc.onUpdate(self)
    if not self.spawned then return end

    if self.fuseTime > 0 then
        for col in pairs(cols) do if col.flags.player then
            self.vx = math.sign(col.sx) * 1.4
            self.vy = -1
        end end

        self.fuseTime = self.fuseTime - 1
        self.quad = ((self.fuseTime % 20) < 10) and 2 or 3
        if self.fuseTime == 0 then
            for _ = 1, 30 do
                Blood.new(self.x, self.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5), self:getBloodColor())
            end
            self:explode(96, 50)
        end
    end
end
---@param self instance.bomBot
function BomBot:elementTick(element)
    if self.fuseTime > 0 then return end
    if element == "burning" then self:fuse() end
end
---@param self instance.bomBot
function BomBot:fuse()
    self.fuseTime = 240
    self.moveType = "idle"
    self.flags.hurts = nil
end
---@param self instance.bomBot
function BomBot:onProjectileHit(ent)
    if not ent.flags.burning then return end
    if self.fuseTime > 0 then return end
    self:fuse()
    self.vx = math.sign(ent.vx) * 1.2
    self.vy = -2
end
---@param self instance.bomBot
function BomBot:onStomp(ent)
    self:triggerTriggers()
    self.vx = math.sign(ent.sx) * 1.4
    self.vy = -1
    if self.fuseTime > 0 then return end
    self:fuse()
end
---@param self instance.bomBot
function BomBot:onHurt(source, amount)
    Npc.onHurt(self, source, amount)
    if self.fuseTime > 0 then return amount end
    self:fuse()
    return amount
end

return BomBot