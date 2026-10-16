local Fireball = require("src.entities.projectiles.fireball")

---@class class.shootingEnemy: instance.npc
local ShootingEnemy = setmetatable({}, Npc)
ShootingEnemy.__index = ShootingEnemy

local image = Entity.constructImg("assets/enemy.png", {
    { x = 0, y = 0, width = 16, height = 16 }
}, 24, 24, 50)

ShootingEnemy.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function ShootingEnemy.new(x, y, r, sx, sy, subType)
    ---@class instance.shootingEnemy: class.shootingEnemy
    local self = setmetatable(Npc.new(x, y, r, sx, sy, 14, 14, image, subType), ShootingEnemy)

    self.bloodColor = { 0,0,0, 1 }
    self.health = 50
    self.maxHealth = 50
    self.damage = 100

    self.moveType = "leftRight"

    self.flags.diesToProjectile = true
    self.flags.turnsOthers = true
    self.flags.stompable = true
    self.flags.hurts = true

    self.shoot = 0

    return self
end
---@param self instance.shootingEnemy
function ShootingEnemy:onUpdate()
    Npc.onUpdate(self)
    if not self.spawned then return end

    self.shoot = self.shoot - 1
    if self.shoot < 0 then
        Fireball.new(self.x, self.y, math.sign(self.sx), self)
        self.shoot = 120
    end
end

return ShootingEnemy