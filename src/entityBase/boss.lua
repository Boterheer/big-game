---@class class.boss: instance.entity
Boss = setmetatable({}, Entity)
Boss.__index = Boss

local Blood = require("src.entities.effects.blood")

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

    self.health = 1000
    self.maxHealth = 1000

    self.attackCooldown = { 0, 0 }
    self.freeState = 0
    self.attackDatas = {}
    self.attacking = {}

    self.bloodColor = { 1,0,0, 1 }

    ---@type instance.entity?
    self.inBlock = nil

    ---@type number[]?
    self.firstAttack = nil

    self.flags.boss = true

    self:enableHitbox(true)
    self:enableVisible(true)
    self:enableUpdate(true)

    ---@type instance.player?
    self.nearestPlayer = nil

    return self
end
local font = love.graphics.newImageFont("assets/numbers.png", "1234567890+-.")
---@param self instance.boss
function Boss:onHurt(source, amount)
    for _ = 1, 5 do
        Blood.new(self.x, self.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5), self.bloodColor)
    end
    local txt = tostring(amount)
    PARTICLE_SPAWN(self.x + math.random(-6, 6), self.y, 0, 1, 1, font, { 0,1,0 }, false, font:getWidth(txt)/2, font:getHeight()/2, {
        text = txt,
        startVy = -0.2, shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
    })
    return amount
end
---@type {func: (fun(self: instance.boss, attackData: table): true?), onEnter: fun(self: instance.boss, attackData: table), data: table, chance: number}[]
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
    if #self.attacking == 0 then self.freeState = self.freeState - 1 end
    if self.freeState < 0 then
        self.freeState = math.random(self.attackCooldown[1], self.attackCooldown[2])
        if self.firstAttack then
            for i = 1, #self.firstAttack do
                local attackI = self.firstAttack[i]
                if not self.attackDatas[attackI] then self.attackDatas[attackI] = {} end
                local attack = self.attacks[attackI]
                ---@diagnostic disable-next-line: inject-field
                attack.idx = attackI
                self.attacking[#self.attacking+1] = attack
                attack.onEnter(self, self.attackDatas[attackI])
            end
            self.firstAttack = nil
        else
            for i = 1, #self.attacks do
                local attack = self.attacks[i]
                local overlap = false
                for j = 1, #self.attacking do if self.attacking[j] == attack then overlap = true break end end
                if (not overlap) and (attack.chance > 0) and (math.random(attack.chance) == 1) then
                    if not self.attackDatas[i] then self.attackDatas[i] = {} end
                    self.attacking[#self.attacking+1] = attack
                    ---@diagnostic disable-next-line: inject-field
                    attack.idx = i
                    attack.onEnter(self, self.attackDatas[i])
                end
            end
        end
        self:onAttack()
    end
    for i = #self.attacking, 1, -1 do
        local attack = self.attacking[i]
        if attack.func(self, self.attackDatas[attack.idx]) then table.remove(self.attacking, i) end
    end
end
---@param self instance.boss
function Boss:onApplyContents()
    local cols = Entity:getEntitiesAt(self.x, self.y)
    for col in pairs(cols) do
        if col == self then goto continue end
        if col.flags.block then
            self:enableVisible(false)
            self:enableUpdate(false)
            self:enableHitbox(false)
            self.inBlock = col
            ---@diagnostic disable-next-line: undefined-field
            col.contents[#col.contents+1] = self
            return
        end
        ::continue::
    end
end
---@param self instance.boss
---@param from instance.entity
function Boss:release(from) end
---@param self instance.boss
function Boss:onAttack() end