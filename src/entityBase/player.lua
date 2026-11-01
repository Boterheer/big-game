local inventoryUi = require("assets.inventories.playerInventory")

---@class class.player: instance.entity
Player = setmetatable({}, Entity)
Player.__index = Player

---@type {[instance.player]: true}
Player.players = {}

Entity.cleanup[#Entity.cleanup+1] = function ()
    Player.players = {}
end

local Grappl = require("src.entities.grappler")
local Blood = require("src.entities.effects.blood")

local dust = love.graphics.newImage("assets/particles/dust.png")

---@class player.controls
---@field left inputId
---@field right inputId
---@field up inputId
---@field down inputId
---@field jump inputId
---@field run inputId
---@field sword inputId
---@field item inputId
---@field nextItem inputId
---@field prevItem inputId
---@field dropItem inputId
---@field craft inputId
---@field grapple inputId
---@field cycleSword inputId

---@class player.stats
---@
---@field baseAcceleration number
---@field airAcceleration number
---@field turnAccelerationAdd number
---@field airTurnAccelerationAdd number
---@field jumpPeakAccelerationAdd number
---@field friction number
---@field airFriction number
---@field walkSpeed number
---@field runSpeed number
---@field deceleration number
---@
---@field slideSpeed number
---@field slideFriction number
---@field slideJumpBoost number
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
---@field wallJumpCoyoteTime number
---@field preWallJumpGravity number
---@field wallSlideAwayForce number
---@
---@field crawlFriction number
---@field crawlAcceleration number
---@field crawlTurnAccelerationAdd number
---@field crawlSpeed number

local showHp = 80

---@class player.animations
---@field idle number
---@field jump number
---@field fall number
---@field walk { frames: number[], speed: number }
---@field wallslide number
---@field wallrun { frames: number[], speed: number }
---@field slide number
---@field wallclimb number
---@field crawlidle number
---@field crawl { frames: number[], speed: number }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param image entityImage
---@param controls player.controls
---@param stats player.stats
---@param animations player.animations
---@param subType number
function Player.new(x, y, r, sx, sy, width, height, image, controls, stats, animations, subType)
    ---@class instance.player: class.player
    local self = setmetatable(Entity.new(Entity.constructTr(x, y, r, sx, sy), Entity.constructCol(width, height), image, subType), Player)

    self.baseHeight = height

    self.inventory = UI_CREATE(inventoryUi)
    self.inventory.closeKey = "r"

    self.crafting = {}
    self.craftingVisual = self.crafting
    self.craftIndex = 1
    self.craftAnim = 0

    self.shoot = nil
    ---@type instance.grappler?
    self.grappler = nil

    self.health = 250
    self.maxHealth = 250
    self.damage = 150

    self.dashTime = 0
    self.swords = {}
    self.sword = 0
    self.invincible = 0

    self.grappling = false

    self.flags.player = true

    self.showHealth = showHp

    self.hotbar = {}
    self.equipped = 0

    self.xInput = 0
    self.yInput = 0
    self.jumpPressed = false
    self.jumpHeld = false
    self.runPressed = false
    self.runHeld = false
    self.swordPressed = false
    self.swordHeld = false
    self.itemPressed = false
    self.itemHeld = false
    self.dropItemPressed = false
    self.dropItemHeld = false
    self.craftPressed = false
    self.craftHeld = false
    self.grapplePressed = false
    self.grappleHeld = false
    self.cycleSwordPressed = false
    self.cycleSwordHeld = false

    self.sliding = false
    self.crawling = false

    self.enableTrail = false

    self.gonnaWalljump = -1
    self.canWalljump = false
    self.gonnaWalljumpX = 0

    self.spawnDust = 0

    self.controls = controls
    self.stats = stats
    ---@type string
    self.state = "free"

    self.walkFrame = 1

    self.animations = animations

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

    self.players[self] = true

    return self
end
---@param self instance.player
function Player:onTriggered(by)
    self.falling = false
    self.vy = -self.stats.jumpForce
    self.airTime = math.huge
    self.jumpBuffer = 0
    self.lastWalljump = false
    self.wallClimbing = false
    self.groundLevel = self.y
    self.enableTrail = true
end
---@param self instance.player
function Player:unequipHeld()
    local equipped = self.hotbar[self.equipped]
    if not equipped then return end
    local item = table.remove(equipped, 1)
    local txt = "-"..item.name.." ("..#equipped..")"
    SCREEN_LOG(txt, { 1,0,0 })
    if #equipped == 0 then table.remove(self.hotbar, self.equipped) self.equipped = -1 end
end
---@param self instance.player
function Player:elementTick(element)
    if element ~= "burning" then return end

    self.health = self.health - 5
    PARTICLE_SPAWN(self.x, self.y, 0, 1, 1, FONT, { 1,0,0 }, false, FONT:getWidth("5")/2, FONT:getHeight()/2, {
        text = "5",
        startVy = -0.2, shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
    })
    self:showHealthbar()
    if self.health <= 0 then
        self.health = 0
        self:destroy(self)
        return
    end
end
---@param self instance.player
function Player:onUpdate()
    Cursor = "grapple"
    local controls = self.controls

    self.xInput = INPUT_AXIS(controls.left, controls.right)
    self.yInput = INPUT_AXIS(controls.up, controls.down)
    self.cycleItem = INPUT_AXIS(controls.prevItem, controls.nextItem)

    self.jumpPressed = INPUT_CHECK_PRESSED(controls.jump)
    self.jumpHeld = INPUT_CHECK(controls.jump)
    self.runPressed = INPUT_CHECK_PRESSED(controls.run)
    self.runHeld = INPUT_CHECK(controls.run)
    self.swordPressed = INPUT_CHECK_PRESSED(controls.sword)
    self.swordHeld = INPUT_CHECK(controls.sword)
    self.itemPressed = INPUT_CHECK_PRESSED(controls.item)
    self.itemHeld = INPUT_CHECK(controls.item)
    self.dropItemPressed = INPUT_CHECK_PRESSED(controls.dropItem)
    self.dropItemHeld = INPUT_CHECK(controls.dropItem)
    self.craftPressed = INPUT_CHECK_PRESSED(controls.craft)
    self.craftHeld = INPUT_CHECK(controls.craft)
    self.grapplePressed = INPUT_CHECK_PRESSED(controls.grapple)
    self.grappleHeld = INPUT_CHECK(controls.grapple)
    self.cycleSwordPressed = INPUT_CHECK_PRESSED(controls.cycleSword)
    self.cycleSwordHeld = INPUT_CHECK(controls.cycleSword)

    self.value = self
    self:triggerTriggers()

    local stats = self.stats

    self.craftAnim = self.craftAnim - 0.1
    if self.craftAnim < 0 then self.craftAnim = 0 end
    self.crafting = {}
    self.jumpBuffer = self.jumpBuffer - 1
    if self.jumpPressed then self.jumpBuffer = stats.jumpBuffer end
    self.flags.chainMoveable = nil
    self.states[self.state](self)
    if self.grapplePressed and (not self.grappler) then
        local dx, dy = WORLD_MOUSE_POSITION.X-self.x, WORLD_MOUSE_POSITION.Y-self.y
        local dist = math.sqrt(dx*dx + dy*dy)
        dx, dy = dx/dist, dy/dist
        self.grappler = Grappl.new(self.x, self.y, dx*5, dy*5, self)
    end
    if self.shoot and self.runPressed then
        self.shoot.new(self.x, self.y, math.sign(self.sx), self)
    end
    if #self.crafting > 0 then
        self.craftAnim = self.craftAnim + 0.2
        if self.craftAnim > 1 then self.craftAnim = 1 end
        self.craftIndex = (self.craftIndex + self.cycleItem-1)%#self.crafting + 1
        if self.craftPressed then
            local craft = self.crafting[self.craftIndex]
            local ingredients = craft.ingredients
            local result = craft.result
            for iI = 1, #ingredients do
                local ingredientData = ingredients[iI]
                for i = #self.hotbar, 1, -1 do
                    local items = self.hotbar[i]
                    local item = items[#items]
                    if (ingredientData[1] == getmetatable(item).name) and (ingredientData[2] == item.subType) then
                        table.remove(items)
                        item:destroy()
                        if #items == 0 then
                            table.remove(self.hotbar, i)
                            if self.equipped == i then self.equipped = -1
                            elseif self.equipped > i then self.equipped = self.equipped - 1
                            end
                        end
                    end
                end
            end
            for i = 1, #result do
                local resultData = result[i]
                ---@diagnostic disable-next-line: missing-parameter
                local item = Item.registered[resultData[1]].new(self.x, self.y, 0, 1, 1, resultData[2])
                if item.destroyCollect then
                    item:destroy(self)
                else
                    item:enableHitbox(false)
                    item:enableUpdate(false)
                    item:enableVisible(false)
                    self:collect(item, true)
                end
                item:onCollected(self)
            end
            self:poof()
        end
    end
    if self.cycleSwordHeld then
        if (self.cycleItem ~= 0) and (#self.swords > 0) then self.sword = (self.sword + self.cycleItem - 1) % #self.swords + 1 end
    else
        if (self.cycleItem ~= 0) and (#self.hotbar > 0) then self.equipped = (self.equipped + self.cycleItem - 1) % #self.hotbar + 1 end
    end
    local equipped = self.hotbar[self.equipped]
    if equipped then
        local item = equipped[1]
        Cursor = item.changeCursor or Cursor
        if self.itemPressed and (not item:onUsed(self)) then
            item.uses = item.uses - 1
            if item.uses == 0 then
                item:destroy(self)
                self:unequipHeld()
            elseif item.logUses then
                SCREEN_LOG("used "..item.name.." ("..((item.uses >= 0) and item.uses or "í")..")", { 1,0,0 })
            end
        end
        if self.dropItemPressed then
            item:dropped(self)
            self:unequipHeld()
        end
        equipped = self.hotbar[self.equipped]
        if equipped then
            item = equipped[1]
            if item.pointToMouse then
                local mx, my = WORLD_MOUSE_POSITION.X, WORLD_MOUSE_POSITION.Y
                local dx, dy = mx-self.x, my-self.y
                local len = math.sqrt(dx*dx + dy*dy)
                local ndx, ndy = dx/len, dy/len
                item.sx = math.abs(item.sx)
                item.x, item.y = self.x+ndx*self.width/2, self.y+ndy*self.height/2
                if dx ~= 0 then item.sy = math.sign(dx)*math.abs(item.sy) end
                item.rotation = math.atan2(dy, dx)
            else
                item.x, item.y = self.x + self.sx*self.width/2, self.y
            end
            item:playerHold(self)
        end
    end
    local sword = self.swords[self.sword]
    if sword then
        sword:onUpdate()
        if self.swordPressed then sword:attack() end
    end

    self.invincible = self.invincible - 1
    local bounds = self:getBounds()
    local cols = self:getCollisions()
    for ent in pairs(cols) do
        if ent.flags.resource then
            if self.swordPressed then
                ent:hurt(self, 10)
            end
        end
        if (not ent.flags.projectile) and ent.flags.burning then self:enableElemental("burning") end
        if ent.flags.stompable then
            local oBounds = ent:getBounds()
            local overlap = oBounds.top-bounds.bottom
            ---@diagnostic disable-next-line: undefined-field
            if math.abs(overlap) > (math.abs(self.vy)+4) then if ent.flags.hurts and (ent.dontHit < 0) and (self.invincible < 0) then self:hurt(ent) return end goto continue end
            self.vx = (math.abs(self.vx)+stats.stompBoost)*self.xInput
            self.vy = -stats.stompForce
            self.jumpBuffer = 0
            self.falling = false
            self.lastWalljump = false
            self.wallClimbing = false
            self.enableTrail = true
            self.y = self.y + overlap - 1
            self.groundLevel = self.y
            if sword then sword:recharge("enemy") end
            ---@diagnostic disable-next-line: undefined-field
            ent:onStomp(self)
            for _ = 1, 6 do
                PARTICLE_SPAWN(self.x, self:getBounds().bottom, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03,
                    startVx = math.randomfloat(-1.0, 1.0), startVy = -0.1
                })
            end
        ---@diagnostic disable-next-line: undefined-field
        elseif ent.flags.hurts and (ent.dontHit < 0) and (self.invincible < 0) then
            self:hurt(ent)
            return
        end
        ::continue::
    end

    if self.enableTrail then TRAIL_BEGIN(self, 10, 0.2, 0.3, { 1,1,1 }) else TRAIL_END(self) end

    if self.y > 0 then
        for _ = 1, 15 do
            Blood.new(self.x, self.y-32, math.randomfloat(-1.5, 1.5), math.randomfloat(-3.4, -5), { 1,0,0, 1 })
        end
        self:destroy()
    end

    local heightBef = self.height
    self.height = self.baseHeight
    if self.crawling or self.sliding then self.height = self.height / 2 end
    local heightDiff = heightBef-self.height
    self.y = self.y + heightDiff/2

    if INPUT_CHECK_PRESSED("r") then
        UI_OPEN(self.inventory)
    end
end
---@param self instance.player
function Player:onExploded(by, damage)
    Entity.onExploded(self, by, damage)
    self.enableTrail = true
    self.falling = false
end
local swordTypes = {
    require("src.swords.katana"),
    require("src.swords.rapier")
}
---@param self instance.player
---@param sword instance.sword
function Player:collectSword(sword)
    local swords = self.swords
    local swordType = swordTypes[sword.subType]
    for i = 1, #swords do if swordType == getmetatable(swords[i]) then return end end
    local new = swordType.new(self)
    local id = #self.swords+1
    self.swords[id] = new
    self.sword = id
end
local arrow = love.graphics.newImage("assets/arrow.png")
local lgDraw = love.graphics.draw
local lgPrint = love.graphics.print
---@param self instance.player
function Player:draw()
    local selfY = self.y - ((self.crawling or self.sliding) and self.height/2 or 0)
    if self.craftAnim > 0 then
        for i = 1, #self.craftingVisual do
            local recipe = self.craftingVisual[i]
            local ingredients = recipe.ingredients
            local ingredientAmt = {}
            local ingredientUnique = {}
            for iI = 1, #ingredients do
                local ingredientData = ingredients[iI]
                local ingredient = Item.registered[ingredientData[1]].editorImages[ingredientData[2]]
                if not ingredientAmt[ingredient] then ingredientUnique[#ingredientUnique+1] = ingredient end
                ingredientAmt[ingredient] = ingredientAmt[ingredient] and ingredientAmt[ingredient] + 1 or 1
            end
            for iI = 1, #ingredientUnique do
                local img = ingredientUnique[iI]
                local q = img.quads[1]
                local x, y = (self.x-8*self.craftAnim-iI*12*self.craftAnim), (selfY-24*self.craftAnim-i*16*self.craftAnim)
                lgDraw(img.image, q.quad, x, y, 0, 0.5, 0.5, q.width/2, q.height/2)
                lgPrint(ingredientAmt[img], x + 2*self.craftAnim, y + 2*self.craftAnim, 0, 0.5, 0.5)
            end
            if i == self.craftIndex then lgDraw(arrow, (self.x-24*self.craftAnim-#ingredientUnique*12*self.craftAnim), (selfY-24*self.craftAnim-i*16*self.craftAnim), 0, 1, 1, 4, 4) end
            local result = recipe.result
            local resultAmt = {}
            local resultUnique = {}
            for iI = 1, #result do
                local resultData = result[iI]
                local resultItem = Item.registered[resultData[1]].editorImages[resultData[2]]
                if not resultAmt[resultItem] then resultUnique[#resultUnique+1] = resultItem end
                resultAmt[resultItem] = resultAmt[resultItem] and resultAmt[resultItem] + 1 or 1
            end
            for iI = 1, #resultUnique do
                local img = resultUnique[iI]
                local q = img.quads[1]
                local x, y = (self.x+8*self.craftAnim+iI*12*self.craftAnim), (selfY-24*self.craftAnim-i*16*self.craftAnim)
                lgDraw(img.image, q.quad, x, y, 0, 0.5, 0.5, q.width/2, q.height/2)
                lgPrint(resultAmt[img], x + 2*self.craftAnim, y + 2*self.craftAnim, 0, 0.5, 0.5)
            end
            lgDraw(arrow, self.x, (selfY-24*self.craftAnim-i*16*self.craftAnim), 0, 1, 1, 4, 4)
        end
    end
    if self.invincible > 0 then
        if self.invincible%30 > 15 then return end
    end
    Entity.draw(self, nil, selfY, nil, self.sx, self.sy)
    local equipped = self.hotbar[self.equipped]
    if equipped then equipped[1]:playerDraw(self) end
    local sword = self.swords[self.sword]
    if sword then sword:draw(self.cycleSwordHeld) end
end
---@param self instance.player
function Player:onDestroy(source)
    if not source then self.players[self] = nil return end
    for _ = 1, 15 do
        Blood.new(self.x, self.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5), { 1,0,0, 1 })
    end
    self.players[self] = nil
end
---@param self instance.player
---@param noNotify true?
---@param item instance.item
function Player:collect(item, noNotify)
    local notify = not (noNotify or false)
    local hotbar = self.hotbar
    local name = item.name
    for i = 1, #hotbar do
        local equip = hotbar[i]
        if equip[1].name == name then
            equip[#equip+1] = item
            if notify then
                local txt = "+"..name.." ("..#equip..")"
                SCREEN_LOG(txt, { 0,1,0 })
            end
            return
        end
    end
    local equip = {}
    equip[#equip+1] = item
    hotbar[#hotbar + 1] = equip
    if notify then
        local txt = "+"..name.." (1)"
        SCREEN_LOG(txt, { 0,1,0 })
    end
end
---@param self instance.player
---@param unParryable boolean?
function Player:onHurt(source, amount, unParryable)
    local sword = self.swords[self.sword]
    amount = sword and sword:onHit(source, amount, unParryable) or amount
    if (not self.sword) and source.flags.projectile then source:destroy(self) end
    if amount > 0 then
        self.invincible = 120
        FreezeFrames = 10
        CameraShake = 30
        CameraShakeIntensity = 2
        CameraShakeRate = 2
        for _ = 1, 5 do
            Blood.new(self.x, self.y, math.randomfloat(-1.5, 1.5), math.randomfloat(-3, 0.5), { 1,0,0, 1 })
        end
        local txt = tostring(amount)
        PARTICLE_SPAWN(self.x, self.y, 0, 1, 1, FONT, { 1,0,0 }, false, FONT:getWidth(txt)/2, FONT:getHeight()/2, {
            text = txt,
            startVy = -0.2, shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
        })
    end
    return amount
end
---@param self instance.player
---@param unParryable boolean?
function Player:hurt(source, amount, unParryable)
    amount = self:onHurt(source, amount or source.damage, unParryable)
    if amount <= 0 then return end
    self.damageFlash = TIME
    if source.flags.projectile then
        ---@diagnostic disable-next-line: undefined-field
        for i = 1, #source.applyElementals do
            ---@diagnostic disable-next-line: undefined-field
            self:enableElemental(source.applyElementals[i])
        end
    end
    self.oldHealthBarFilled = self.health/self.maxHealth
    self.health = self.health - amount
    self:showHealthbar()
    if self.health <= 0 then
        self.health = 0
        self:destroy(source)
        return
    end
    ---@diagnostic disable-next-line: undefined-field
    if source.flags.npc then source:onHurtPlayer(self) end
end
local recipes = {
    require("assets.recipes.silverHeart"),
    require("assets.recipes.makeFireCannon"),
    require("assets.recipes.makePickaxe"),
    require("assets.recipes.makeKatana"),
    require("assets.recipes.makeRapier")
}
---@param self instance.player
function Player:onPhysicalCollision(with, dir)
    if with.flags.block and (dir.y == -1) then
        ---@diagnostic disable-next-line: undefined-field
        with:onHit(self, dir)
    end
    if with.flags.craftingBench and self.crawling then
        local canCraft = {}
        for rI = 1, #recipes do
            local recipe = recipes[rI]
            local ingredients = recipe.ingredients
            local success = true
            for iI = 1, #ingredients do
                local hasIngredient = false
                for hI = 1, #self.hotbar do
                    local item = self.hotbar[hI][1]
                    local ingredientData = ingredients[iI]
                    if (getmetatable(item).name == ingredientData[1]) and (item.subType == ingredientData[2]) then hasIngredient = true break end
                end
                if not hasIngredient then success = false break end
            end
            if success then canCraft[#canCraft+1] = recipe end
        end
        self.crafting = canCraft
        self.craftingVisual = self.crafting
    end
end
---@param self instance.player
function Player:isOnGround()
    return self.airTime < self.stats.coyoteTime
end
Player.states = {}
---@param self instance.player
function Player.states:free()
    local sword = self.swords[self.sword]
    local stats = self.stats
    local anims = self.animations

    if self.yInput == 1 then
        if self.xInput == 0 then
            self.crawling = true
        elseif not (self.sliding or self.crawling) then
            self.sliding = true
            if self.xInput ~= 0 then self.sx = self.xInput * math.abs(self.sx) end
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
        self.crawling = false
    end

    if self.sliding then
        self.vx = self.vx - self.groundSlope * 0.04
        if self:isOnGround() then
            local sign = math.sign(self.vx)
            self.vx = self.vx - sign * stats.slideFriction
            if (math.abs(self.vx) < stats.crawlSpeed) or (math.sign(self.vx) ~= sign) then self.vx = 0 self.sliding = false self.crawling = true end
        end
    else
        if self.xInput ~= 0 then self.sx = self.xInput * math.abs(self.sx) end
        if self.xInput == 0 then
            local friction = self.crawling and stats.crawlFriction or self:isOnGround() and stats.friction or stats.airFriction
            local sign = math.sign(self.vx)
            self.vx = self.vx - sign * friction
            if math.sign(self.vx) ~= sign then self.vx = 0 end
        else
            local speed = self.crawling and stats.crawlSpeed or self.runHeld and stats.runSpeed or stats.walkSpeed
            if (self.vx * self.xInput) < speed then
                self.vx = self.vx + self.xInput * (self.crawling and stats.crawlAcceleration or self:isOnGround() and stats.baseAcceleration or stats.airAcceleration)
                if math.sign(self.vx) == -self.xInput then self.vx = self.vx + self.xInput * (self.crawling and stats.crawlTurnAccelerationAdd or self:isOnGround() and stats.turnAccelerationAdd or stats.airTurnAccelerationAdd) end
                if (self.vx * self.xInput) > speed then self.vx = speed * self.xInput end
            end
            if self:isOnGround() then
                if self.vx > speed then self.vx = self.vx - stats.deceleration if self.vx < speed then self.vx = speed end end
                if self.vx < -speed then self.vx = self.vx + stats.deceleration if self.vx > -speed then self.vx = -speed end end
                self.walkFrame = self.walkFrame + math.abs(self.vx)*(self.crawling and anims.crawl.speed or anims.walk.speed)
                self.walkFrame = (self.walkFrame - 1) % #(self.crawling and anims.crawl.frames or anims.walk.frames) + 1
            end
        end
    end

    self.vy = self.vy + stats.baseGravity
    if self.vy > 0 then self.vy = self.vy + stats.fallGravityAdd end
    if (not self.jumpHeld) or (self.vy > 0) then self.falling = true end
    if self.falling and (self.vy < 0) then self.vy = self.vy + stats.stopJumpGravityAdd end

    if self:isOnGround() then
        self.falling = false
        self.lastWalljump = false
        self.wallClimbing = false
        self.groundLevel = self.y
        self.enableTrail = false
        if sword then sword:recharge("ground") end
        if self.jumpHeld and (self.jumpBuffer > 0) then
            self.airTime = math.huge
            self.falling = false
            self.vy = -stats.jumpForce
            self.jumpBuffer = 0
            if self.sliding then
                self.vx = self.vx + self.xInput * stats.slideJumpBoost
            end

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

    if self.vy > stats.maxFallSpeed then self.vy = stats.maxFallSpeed end

    if self.sliding and (self.vx ~= 0) then
        self.quad = anims.slide

        if self.onGround then self.rotation = self.groundSlope * -math.pi/4 end
        if self:isOnGround() then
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
    elseif self.crawling then
        self.rotationVel = self.rotationVel - self.rotation * 0.01
        self.rotationVel = self.rotationVel * 0.9
        self.rotation = self.rotation + self.rotationVel
        if self.vx == 0 then self.quad = anims.crawlidle else self.quad = anims.crawl.frames[math.floor(self.walkFrame)] end
    else
        self.rotationVel = self.rotationVel - self.rotation * 0.01
        self.rotationVel = self.rotationVel * 0.9
        self.rotation = self.rotation + self.rotationVel
        if self:isOnGround() then
            if self.vx == 0 then self.quad = anims.idle else self.quad = anims.walk.frames[math.floor(self.walkFrame)] end
            if math.abs(self.vx) > (stats.walkSpeed+stats.runSpeed)/2 then
                self.spawnDust = self.spawnDust-1
                if self.spawnDust < 0 then
                    PARTICLE_SPAWN(self.x + math.random(-2, 2), self:getBounds().bottom + math.random(-2, 2), 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                        fade = 0.03
                    })
                    self.spawnDust = 5
                end
            end
        elseif self.falling then self.quad = anims.fall else self.quad = anims.jump end
    end
    if self.quad == anims.idle then
        self.showHealth = self.showHealth - 1
        if self.showHealth < 0 then self:showHealthbar() end
    else
        self.showHealth = showHp
    end
    if self.sliding or (not self:isOnGround()) then
        if self.vy >= (stats.maxFallSpeed-2) then self.enableTrail = true end
        if math.abs(self.vx) > 3 then self.enableTrail = true end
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
        if sword then sword:recharge("wall") end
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
        if sword then sword:recharge("wall") end
        local onSameWall = (self.lastWalljump ~= false) and (math.abs(self.lastWalljump-self.x)<stats.wallJumpMargin)
        self.state = "wallrun"
        self.crawling = false
        if not onSameWall then self.vy = self.vy - stats.wallRunForce end
        for _ = 1, 6 do
            PARTICLE_SPAWN(self.x-self.onWall*self.width/2, self.y, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
                startVy = math.randomfloat(-1.0, 1.0), startVx = self.onWall * math.randomfloat(-0.5, -0.1)
            })
        end
        self.states.wallrun(self)
    end
end
---@param self instance.player
function Player.states:wallrun()
    local sword = self.swords[self.sword]
    self.enableTrail = false

    local stats = self.stats
    local anims = self.animations

    local onSameWall = (self.lastWalljump ~= false) and (math.abs(self.lastWalljump-self.x)<stats.wallJumpMargin)
    if not self.jumpHeld then self.falling = true end
    if self.vy < 0 then
        self.walkFrame = self.walkFrame - math.abs(self.vy)*anims.wallrun.speed
        self.walkFrame = (self.walkFrame - 1) % #anims.wallrun.frames + 1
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

    if self.onWall ~= 0 then self.sx = -self.onWall * math.abs(self.sx) end
    if ((self.xInput == self.onWall) and (self.gonnaWalljump < 0)) or ((self.xInput == 0) and self.jumpHeld and (self.jumpBuffer > 0) and ((not onSameWall) or self.wallClimbing)) then
        self.canWalljump = (not onSameWall) or self.wallClimbing
        self.gonnaWalljump = stats.wallJumpCoyoteTime
        self.gonnaWalljumpX = self.x
        if self.xInput ~= 0 then self.jumpBuffer = -1 end
        self.state = "gonnaWalljump"
        self.rotation = 0
        self.quad = anims.wallslide
        self.onWall = 0
        self.states.gonnaWalljump(self)
        self.enableTrail = true
        return
    end
    if (not onSameWall) and (not self.wallClimbing) and self.jumpHeld and (self.jumpBuffer > 0) and (self.xInput == -self.onWall) then
        self.jumpBuffer = 0
        self.vy = -stats.wallClimbForce - ((self.vy > 0) and (self.vy * stats.wallClimbForceAddFall) or 0)
        self.falling = false
        self.lastWalljump = self.x
        self.wallClimbing = true
        self.rotation = 0

        if sword then sword:recharge("wallJump") end

        for _ = 1, 6 do
            PARTICLE_SPAWN(self.x-self.onWall*8, self.y, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
                startVy = math.randomfloat(0.5, 1.5), startVx = self.onWall * math.randomfloat(0.0, 1.0)
            })
        end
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
            self.quad = anims.wallclimb
            self.enableTrail = true
        else
            self.rotation = self.rotation + ((math.rad(90)*-self.sx) - self.rotation) * 0.1
            self.quad = anims.wallrun.frames[math.floor(self.walkFrame)]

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
        self.quad = anims.wallslide

        self.spawnDust = self.spawnDust - 1
        if self.spawnDust < 0 then
            PARTICLE_SPAWN(self.x-self.onWall*8 + math.random(-2, 2), self.y + math.random(-2, 2), 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
            })
            self.spawnDust = 5
        end
    end
end
---@param self instance.player
function Player.states:gonnaWalljump()
    local sword = self.swords[self.sword]
    local stats = self.stats

    self.gonnaWalljump = self.gonnaWalljump - 1
    self.vx = self.xInput * stats.wallJumpAwayForce
    self.vy = self.vy + stats.preWallJumpGravity

    if (self.gonnaWalljump < 0) or self.onGround then
        self.gonnaWalljump = -1
        self.state = "free"
        self.states.free(self)
    end

    if self.yInput == 1 then
        if self.vy > 0 then
            self.vy = -self.vy
            for _ = 1, 6 do
                PARTICLE_SPAWN(self.x, self:getBounds().bottom, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                    fade = 0.03,
                    startVx = math.randomfloat(-1.0, 1.0), startVy = math.randomfloat(0.5, 1.0)
                })
            end
        end
        self.gonnaWalljump = -1
        self.sx = -self.sx
        self.falling = false
        self.lastWalljump = self.gonnaWalljumpX
        self.wallClimbing = false
        self.state = "free"
        self.groundLevel = self.y
        self.vx = -self.sx * stats.wallSlideAwayForce
        self.states.free(self)
        return
    end

    if self.canWalljump and self.jumpHeld and (self.jumpBuffer > 0) then
        for _ = 1, 6 do
            PARTICLE_SPAWN(self.x, self:getBounds().bottom, 0, 1, 1, dust, { 1,1,1 }, false, 2, 2, {
                fade = 0.03,
                startVx = math.randomfloat(-1.0, 1.0), startVy = math.randomfloat(0.5, 1.0)
            })
        end

        if sword then sword:recharge("wallJump") end

        self.gonnaWalljump = -1
        self.vy = -stats.wallJumpForce
        self.vx = -self.sx * stats.wallJumpAwayForce
        self.jumpBuffer = 0
        self.falling = false
        self.rotation = -self.onWall * math.rad(-60)
        self.sx = -self.sx
        self.lastWalljump = self.gonnaWalljumpX
        self.wallClimbing = false
        self.state = "free"
        self.groundLevel = self.y
        self.states.free(self)
        return
    end

    self:physicsTick()
end
---@param self instance.player
function Player.states:grapple()
    self.grappling = true
    self.enableTrail = true
    self.flags.chainConstrainable = true
    self.flags.chainMoveable = true
    if self.xInput ~= 0 then
        self.vx = self.vx + self.xInput * 0.05
        self.sx = self.xInput * math.abs(self.sx)
    end
    self.vx = self.vx * 0.99
    self.vy = self.vy + 0.05

    if self.jumpPressed then
        self.grappling = false
        self.airTime = math.huge
        self.grappler:unGrapple()
        self.grappler = nil
        self.state = "free"
        self.vx, self.vy = self.vx * 1.4, self.vy - 1.2
        self.falling = false
        self.jumpBuffer = 0
    end
    
    self:physicsTick()
end
---@param self instance.player
function Player:exitDash()
    if self.grappling then
        self.state = "grapple" self.states.grapple(self)
    else
        self.state = "free" self.states.free(self)
    end
end
---@param self instance.player
function Player.states:dash()
    self:physicsTick()

    self.airTime = math.huge

    self.rotation = 0
    self.quad = 4

    self.dashTime = self.dashTime - 1
    if self.dashTime < 0 then
        self:exitDash()
    end
end
function Player.states.custom() end
function Player.states:sword() end