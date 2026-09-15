---@class class.boss: instance.entity
Boss = setmetatable({}, Entity)
Boss.__index = Boss

Boss.updateEntities = {}

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param width number
---@param height number
---@param image entityImage
function Boss.new(x, y, r, sx, sy, width, height, image)
    ---@class instance.boss: class.boss
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image), Boss)

    self.health = 500

    ---@type {[number]: true}
    self.unParryable = {}

    self.flags.boss = true

    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)

    ---@type instance.player?
    self.nearestPlayer = nil
    ---@type number
    self.attack = 1

    return self
end
---@type fun(self: instance.boss)[]
Boss.attacks = {}
---@param self instance.boss
function Boss:onUpdate()
    local nearestDist = math.huge
    local nearest
    for ply in pairs(Player.players) do
        local dx, dy = ply.x-self.x, ply.y-self.y
        local dist = dx*dx+dy*dy
        if dist < nearestDist then
            nearestDist = dist
            nearest = ply
        end
    end
    self.nearestPlayer = nearest
    self.attacks[self.attack](self)
end