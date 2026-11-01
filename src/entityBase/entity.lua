---@class class.entity
Entity = {}
Entity.__index = Entity

---@type entityImage[]
Entity.editorImages = {}

local trails = require("src.gameSystems.trail")

---@type {[instance.entity]: true}
Entity.entities = {}
local uid = 0

--#region Constructor

---@alias entityTransform { x: number, y: number, r: number, sx: number, sy: number }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@return entityTransform
function Entity.constructTr(x, y, r, sx, sy)
    return { x = x, y = y, r = r, sx = sx, sy = sy }
end
---@alias entityCollisionBox { width: number, height: number }

---@param width number
---@param height number
---@return entityCollisionBox
function Entity.constructCol(width, height)
    return { width = width, height = height }
end
---@alias entityImage { image: userdata, quads: entityQuadProcessed[], width: number, height: number, zIndex: number, additive: boolean }
---@alias entityQuad { x: number, y: number, width: number, height: number }
---@alias entityQuadProcessed entityQuad|{quad: userdata}

local newImage = love.graphics.newImage
local newQuad = love.graphics.newQuad
---@param source string
---@param quads entityQuad[]
---@param width number
---@param height number
---@param zIndex number
---@param additive true?
---@return entityImage
function Entity.constructImg(source, quads, width, height, zIndex, additive)
    local img = newImage(source)
    local imgW, imgH = img:getDimensions()
    local qs = {}
    for i = 1, #quads do
        local q = quads[i]
        qs[#qs+1] = { x = q.x, y = q.y, width = q.width, height = q.height, quad = newQuad(q.x, q.y, q.width, q.height, imgW, imgH) }
    end
    return { image = img, quads = qs, width = width, height = height, zIndex = zIndex, additive = additive or false }
end

---@type {[instance.entity]: true}[]
local rows = {}

local function addToRow(self, rowIdx)
    local r = rows[rowIdx] or {}
    r[self] = true
    rows[rowIdx] = r
end

---@param transform entityTransform
---@param collisionBox entityCollisionBox
---@param image entityImage
---@param subType number
function Entity.new(transform, collisionBox, image, subType)
    ---@class instance.entity: class.entity
    local self = setmetatable({}, Entity)
    self.parent = nil
    self.subType = subType
    self.health = 100
    self.maxHealth = 100
    self.damage = 10
    ---@type {[string]: true}
    self.flags = {}
    self.x, self.y, self.rotation, self.sx, self.sy = transform.x, transform.y, transform.r, transform.sx, transform.sy
    self.sprOffX, self.sprOffY = 0, 0
    self.vx, self.vy = 0, 0
    self.timeSpawned = TIME
    self.bounceX, self.bounceY = 0, 0
    self.bounceChain = 0
    self.visibleWidth, self.visibleHeight = image.width, image.height
    self.width, self.height = collisionBox.width, collisionBox.height
    ---@type { left: instance.blood?, right: instance.blood?, top: instance.blood?, bottom: instance.blood? }
    self.bloodCovered = { left=nil, right=nil, top=nil, bottom=nil }
    self.imageData = image
    self.image = image.image
    self.quads = image.quads
    self.quad = 1
    self.damageFlash = -1000
    ---@type [number, number, number, number]
    self.color = { 1,1,1,1 }
    self.onGround, self.airTime, self.onWall, self.onCeil = false, math.huge, 0, false
    ---@type {[string]: true}
    self.solidFlags = {all=true}
    ---@type { left: {[string]: true}, right: {[string]: true}, top: {[string]: true}, bottom: {[string]: true} }
    self.isSolid = { left = {}, right = {}, top = {}, bottom = {} }
    ---@type "leftup" | "rightup" | "leftdown" | "rightdown" | "none"
    self.slope = "none"
    self.groundSlope = 0
    self.ledgeClimbHeight = 8
    self.cornerWrapLength = 8
    self.additive = image.additive
    self.zIndex = image.zIndex
    self.updateEnabled = false
    ---@type {x: number, y: number}[]
    self.overlappingQuads = {}
    ---@type {x: number, y: number}[]
    self.overlappingDrawingQuads = {}
    self.hitboxEnabled = false
    self.visible = false
    self.uid = uid
    self.rotateFromChain = nil

    self.oldHealthBarFilled = 1
    self.healthBarVisible = 0
    self.healthBarFilled = 1
    self.healthBarTarget = 1
    self.healthBarAnimation = 0
    self.hideHealthBar = 0

    ---@type instance.entity?
    self.inContainer = nil
    ---@type instance.entity[]
    self.contains = {}
    ---@type instance.entity[]
    self.trigger = {}
    ---@type instance.entity[]
    self.triggeredBy = {}
    self.triggerChain = 0

    self.value = 0
    self.textValue = ""

    self.spawnParFlagBurning = 0
    self.spawnParFlagElectrocuted = 0

    ---@type {[entity.chain]: true}
    self.chains = {}
    self.chainOffX, self.chainOffY = 0, 0

    local rowMin, rowMax = math.floor((self.x-self.width/2)/self.ROW_WIDTH), math.floor((self.x+self.width/2)/self.ROW_WIDTH)
    ---@type [number, number]
    self.myRows = {rowMin, rowMax}
    addToRow(self, rowMin)
    addToRow(self, rowMax)
    uid = uid + 1
    self.entities[self] = true
    return self
end
---@param self instance.entity
function Entity:removeFromRows()
    for i = 1, 2 do
        local row = self.myRows[i]
        rows[row][self] = nil
    end
end
---@param self instance.entity
---@param segments number
---@param linked instance.entity
---@param distance number
---@param chainImage entityImage
---@return entity.chain
function Entity:summonChain(segments, linked, distance, chainImage)
    local chains = {}
    for _ = 1, segments do
        chains[#chains+1] = Chain.new(self.x, self.y, chainImage)
    end
    ---@class entity.chain
    ---@field a instance.entity
    ---@field b instance.entity
    ---@field distance number
    ---@field visual instance.chain[]
    local obj = {
        a = self, b = linked,
        distance = distance,
        visual = chains
    }
    self.chains[obj] = true

    return obj
end
---@param self instance.entity
---@param chain entity.chain
function Entity:destroyChain(chain)
    local visual = chain.visual
    for i = 1, #visual do
        visual[i]:destroy()
    end
    self.chains[chain] = nil
end
local circle = love.graphics.newImage("assets/particles/circle.png")
---@param self instance.entity
function Entity:poof()
    local bounds = self:getBounds()
    for _ = 1, 30 do
        local scale = math.randomfloat(0.02, 0.06)
        local shrink = math.randomfloat(0.9, 0.94)
        PARTICLE_SPAWN(math.random(bounds.left, bounds.right), math.random(bounds.top, bounds.bottom), 0, scale, scale, circle, { 1,1,1 }, false, 128, 128, {
            shrinkMultX = shrink, shrinkMultY = shrink, shrinkDespawnScale = 0.003
        })
    end
end
local elements = {}
local elementTime = {
    burning = { left=120*5, rate=40 },
    electrocuted = { left=0, rate=0 }
}
---@param self instance.entity
---@param element string
function Entity:enableElemental(element)
    local t = elementTime[element]
    self.flags[element] = true
    local el = elements[self] or {}
    el[element] = {
        time = t.left,
        rate = t.rate,
        rateTime = el[element] and el[element].rateTime or t.rate,
        parTime = 0, started = TIME
    }
    elements[self] = el
end
---@param self instance.entity
---@param container instance.entity
function Entity:releaseFromContainer(container)
    self.x, self.y = container.x, container.y
    self.inContainer = nil
    for i = 1, #container.contains do
        if container.contains[i] == self then table.remove(container.contains, i) break end
    end
end
local c707 = math.sqrt(2)/2
---@param self instance.entity
function Entity:releaseContents()
    local len = #self.contains
    if len == 1 then
        local c = self.contains[1]
        c:releaseFromContainer(self)
        c.vy = -1.4
        return
    end
    for cI = #self.contains, 1, -1 do
        local dx = ((cI-1)/(len-1)-0.5) * 2 * c707
        local dy = -c707
        local vLen = math.sqrt(dx*dx+dy*dy)
        local c = self.contains[cI]
        c:releaseFromContainer(self)
        c.vx, c.vy = dx/vLen*0.8, dy/vLen*1.4
    end
end
---@param self instance.entity
---@param by instance.entity
function Entity:onTriggered(by) end
---@param self instance.entity
function Entity:triggerTriggers()
    if self.triggerChain > 500 then self:explode(64, 50) SCREEN_LOG("stack overflow!", { 1,0,0 }) SCREEN_LOG("check your circuits", { 1,0,0 }) return end
    local trigger = self.trigger
    for i = #trigger, 1, -1 do
        local t = trigger[i]
        t.triggerChain = self.triggerChain + 1
        t:onTriggered(self)
    end
end
local healthBars = {}
local explode = love.graphics.newImage("assets/particles/explosion.png")
local explodeQuads = {
    love.graphics.newQuad(0*34, 0, 32, 32, explode),
    love.graphics.newQuad(1*34, 0, 32, 32, explode),
    love.graphics.newQuad(2*34, 0, 32, 32, explode),
    love.graphics.newQuad(3*34, 0, 32, 32, explode),
    love.graphics.newQuad(4*34, 0, 32, 32, explode)
}
local circle = love.graphics.newImage("assets/particles/circle.png")
---@param self instance.entity
---@param by instance.entity
---@param damage number
function Entity:onExploded(by, damage)
    self:hurt(by, damage)
end
---@param self instance.entity
---@param size number
---@param damage number
function Entity:explode(size, damage)
    CameraShake = 30
    CameraShakeIntensity = 2
    CameraShakeRate = 2
    for _ = 1, math.ceil(math.pi*size*size)*0.01 do
        local dx, dy = math.randomfloat(-1, 1), math.randomfloat(-1, 1)
        local len = math.sqrt(dx*dx+dy*dy)
        local ndx, ndy = dx/len*size*math.randomfloat(0, 1), dy/len*size*math.randomfloat(0, 1)
        if (dx == 0) and (dy == 0) then ndx, ndy = 0, 0 end

        local scale = math.randomfloat(0.02, 0.06)
        local shrink = math.randomfloat(0.9, 0.94)
        PARTICLE_SPAWN(self.x+ndx, self.y+ndy, 0, scale, scale, circle, { 1,1,1 }, false, 128, 128, {
            shrinkMultX = shrink, shrinkMultY = shrink, shrinkDespawnScale = 0.003,
            startVx = -ndx*0.02, startVy = -ndy*0.02
        })
    end
    for _ = 1, 8 do
        local vx, vy = math.randomfloat(-1, 1), math.randomfloat(-1, 1)
        local len = math.sqrt(vx*vx+vy*vy)
        vx, vy = vx/len, vy/len
        local spd = math.randomfloat(size/40-0.5, size/40+0.5)
        PARTICLE_SPAWN(self.x, self.y, 0, 1, 1, explode, { 1,1,1 }, false, 16, 16, {
            startVx = vx*spd, startVy = vy*spd,
            quads = explodeQuads, animSpeed = #explodeQuads/40, destroyAnimEnd = true
        })
    end
    self:destroy(self)
    local ents = Entity:getEntitiesInRect(self.x, self.y, size, size)
    for ent in pairs(ents) do
        if ent.flags.explosionResistance then goto continue end
        local dx, dy = ent.x-self.x, ent.y-self.y
        local dist = math.sqrt(dx*dx+dy*dy)
        if dist <= (size/2) then
            local invDist = 1-(dist/size/2)
            local ndx, ndy = dx/dist, dy/dist
            ent.vx, ent.vy = ndx*invDist*6, ndy*invDist*6
            ent:enableElemental("burning")
            ent:onExploded(self, damage)
        end
        ::continue::
    end
end

--#endregion
--#region Lifecycle

---@type instance.entity[]
Entity.updateEntities = {}

---@param self instance.entity
function Entity:getLifetime() return TIME-self.timeSpawned end
---@param self instance.entity
---@param enable boolean
function Entity:enableUpdate(enable)
    if enable == self.updateEnabled then return end

    local upd = self.updateEntities
    if enable then
        upd[#upd+1] = self
        self.updateEnabled = true
        return
    end
    for i = 1, #upd do
        if upd[i] == self then table.remove(upd, i) break end
    end
    self.updateEnabled = false
end
---@param self instance.entity
function Entity:onUpdate() end

local fire = love.graphics.newImage("assets/particles/fire.png")
local electricity = love.graphics.newImage("assets/particles/electricity.png")
local glow = love.graphics.newImage("assets/particles/glow.png")

local function getCatenaryControlPoints(p0, p2, sag)
    local p1 = {
        x = (p0.x + p2.x) / 2,
        y = (p0.y + p2.y) / 2 + (sag * 2)
    }
    return p0, p1, p2
end

local function getQuadraticBezierPoint(p0, p1, p2, t)
    local u = 1 - t
    local tt = t * t
    local uu = u * u
    
    local x = uu * p0.x + 2 * u * t * p1.x + tt * p2.x
    local y = uu * p0.y + 2 * u * t * p1.y + tt * p2.y
    
    return x, y
end
---@param self instance.entity
---@param material particleProcessMaterial
function Entity:spawnParticle(material)
    local q = self.imageData.quads[self.quad]
    PARTICLE_SPAWN(self.x, self.y, self.rotation, self.sx, self.sy, self.image, self.color, self.additive, q.width/2, q.height/2, material)
end
---@param self instance.entity
function Entity:updateChains()
    local chains = self.chains
    for chain in pairs(chains) do
        local a, b = chain.a, chain.b
        local anchorX, anchorY = a.x+a.chainOffX, a.y+a.chainOffY
        local dx, dy = b.x - anchorX, b.y - anchorY
        local dist = math.sqrt(dx*dx + dy*dy)
        local totalLength = chain.distance
        local segments = chain.visual
        local count = #segments

        do

            if b.rotateFromChain then
                b.rotation = math.atan2(dy, dx)+b.rotateFromChain
            end

            if dist > totalLength and dist > 0 then
                local nx, ny = dx / dist, dy / dist
                local excess = dist - totalLength

                local outward = b.vx * nx + b.vy * ny
                if outward > 0 then
                    local bounce = math.sqrt(b.vx*b.vx + b.vy*b.vy) * b.bounceChain

                    b.vx = b.vx - nx * outward
                    b.vy = b.vy - ny * outward

                    b.vx, b.vy = b.vx - nx * bounce, b.vy - ny * bounce
                end

                b.x = b.x - nx * excess
                b.y = b.y - ny * excess
            end
        end

        local p0, p1, p2 = getCatenaryControlPoints({x = anchorX, y = anchorY}, b, math.max(1-dist/totalLength, 0)*totalLength/2)
        for i = 1, count do
            local prev, next = segments[i-1] or a, segments[i+1] or b
            local segment = segments[i]
            local percentage = i/(count+1)
            local targetX, targetY = getQuadraticBezierPoint(p0, p1, p2, percentage)
            segment.x = targetX

            segment.vy = segment.vy + 0.1
            segment:physicsTick()
            local dPrev, dNext = math.abs(prev.y-segment.y), math.abs(next.y-segment.y)
            if (dPrev > 16) and (dNext > 16) then segment.y = (prev.y+next.y)/2
            elseif dPrev > 16 then segment.y = prev.y
            elseif dNext > 16 then segment.y = next.y end
            if segment.y > targetY then
                segment.vy = segment.vy * 0.9
                segment.y = targetY
            end

            segment:updateSprite()
        end
    end
end
---@param self class.entity
function Entity:updateAll()
    ---@type instance.entity[]
    local upd = {}
    for i = 1, #self.updateEntities do upd[#upd+1] = self.updateEntities[i] end
    for entI = 1, #upd do
        local ent = upd[entI]
        ent:onUpdate()
        ent:updateSprite()
        ent:updateChains()
        local cols = ent:getCollisions()
        for col in pairs(cols) do col:onOverlapped(ent) end
    end
end
---@param self class.entity
function Entity:postUpdateAll()
    for ent, elementList in pairs(elements) do
        local count = false
        for elementId, element in pairs(elementList) do
            count = true
            element.rateTime = element.rateTime - 1
            if element.rateTime < 0 then
                ent:elementTick(elementId)
                element.rateTime = element.rate
            end
            element.time = element.time - 1
            if element.time == 0 then
                elementList[elementId] = nil
                ent.flags[elementId] = nil
            end
        end
        if not count then elements[ent] = nil end
    end
    for ent in pairs(healthBars) do
        ent.healthBarVisible = ent.healthBarVisible - 1
        ent.hideHealthBar = ent.hideHealthBar - 1
        if ent.healthBarVisible == 0 then ent.hideHealthBar = 20 end
        if (ent.healthBarVisible <= 0) and (ent.hideHealthBar <= 0) then ent:destroyHealthBar() end
        ent.healthBarAnimation = ent.healthBarAnimation - 1
        local filled = ent.health/ent.maxHealth
        ent.healthBarTarget = filled
        if ent.healthBarVisible > 0 then
            ent.healthBarFilled = ent.healthBarFilled + (filled-ent.healthBarFilled) * 0.05
        end
    end
    self:checkLoadedEntities()
end
---@param self instance.entity
---@param element string
function Entity:elementTick(element) end
---@param self instance.entity
function Entity:showHealthbar()
    healthBars[self] = true
    if self.healthBarVisible <= 0 then self.healthBarAnimation = 20 end
    self.healthBarVisible = 120
    self.hideHealthBar = 0
end
---@param self instance.entity
function Entity:destroyHealthBar()
    healthBars[self] = nil
end
---@param self instance.entity
---@return boolean
function Entity:isDestroyed()
    return (not self.entities[self]) or false
end
---@param self instance.entity
---@param source instance.entity?
---@return true?
function Entity:onDestroy(source) end
---@param self instance.entity
---@param source instance.entity?
---@return true?
function Entity:onPostDestroy(source) end
---@param self instance.entity
---@param source instance.entity?
function Entity:destroy(source)
    if self:isDestroyed() then return end
    if self:onDestroy(source) then return end

    elements[self] = nil
    self.entities[self] = nil
    self:enableHitbox(false)
    self:enableUpdate(false)
    self:enableVisible(false)
    for _, blood in pairs(self.bloodCovered) do
        blood:destroy()
    end
    for chain in pairs(self.chains) do
        self:destroyChain(chain)
    end
    local inContainer = self.inContainer
    if inContainer then
        for i = 1, #inContainer.contains do
            local c = inContainer.contains[i]
            if c == self then table.remove(inContainer.contains, i) break end
        end
    end
    local trigger = self.trigger
    while #trigger > 0 do
        local t = table.remove(trigger)
        local tBy = t.triggeredBy
        for i = 1, #tBy do
            if tBy[i] == self then table.remove(tBy, i) break end
        end
    end
    TRAIL_END(self)
    rows[self.myRows[1]][self], rows[self.myRows[2]][self] = nil, nil
    self.inLoadingZone[self] = nil

    self:onPostDestroy(source)
end
---@param self instance.entity
---@param by instance.entity
function Entity:onOverlapped(by) end
---@param self instance.entity
---@param source instance.entity
---@param amount number
---@return number
function Entity:onHurt(source, amount) return amount end
---@param self instance.entity
---@param source instance.entity
---@param amount number?
function Entity:hurt(source, amount)
    amount = self:onHurt(source, amount or source.damage)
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
end
Entity.cleanup = {}
---@param self class.entity
function Entity:clearAll()
    elements = {}
    healthBars = {}
    self.entities = {}
    self.collidingEntities = {}
    self.updateEntities = {}
    self.visibleEntities = {}
    for i = 1, #self.cleanup do
        self.cleanup[i]()
    end
    rows = {}
    uid = 0
end
---@param self instance.entity
function Entity:onLevelStarted() end
---@param self class.entity
function Entity:levelStarted()
    for ent in pairs(self.entities) do
        ent:onLevelStarted()
    end
end
---@param self instance.entity
function Entity:onStackNpcs() end
---@param self class.entity
function Entity:stackNpcs()
    for ent in pairs(self.entities) do
        ent:onStackNpcs()
    end
end
---@param self instance.entity
function Entity:onApplyContents() end
---@param self class.entity
function Entity:applyContents()
    for ent in pairs(self.entities) do
        ent:onApplyContents()
    end
end

--#endregion
--#region Collision detection

Entity.QUAD_SIZE = 128
---@type {[string]: {[instance.entity]: true}}
Entity.collidingEntities = {}

---@param x number
---@param y number
---@return string
local function toKey(x, y)
    return x..","..y
end

---@param self instance.entity
---@param x number
---@param y number
function Entity:addToQuad(x, y)
    local key = toKey(x, y)
    local col = self.collidingEntities
    local q = col[key] or {}
    q[self] = true
    col[key] = q
end
---@param self instance.entity
---@param x number
---@param y number
function Entity:removeFromQuad(x, y)
    local key = toKey(x, y)
    local col = self.collidingEntities
    local q = col[key] or {}
    q[self] = nil
    col[key] = q
end
---@param self class.entity
---@param x number
---@param y number
---@param width number
---@param height number
---@return { x: number, y: number }[]
function Entity:getQuadsInRect(x, y, width, height)
    local qSize = self.QUAD_SIZE
    local hWidth, hHeight = width/2, height/2
    local minX, maxX, minY, maxY = math.floor((x-hWidth)/qSize), math.floor((x+hWidth)/qSize), math.floor((y-hHeight)/qSize), math.floor((y+hHeight)/qSize)
    local result = {}
    for qY = minY, maxY do
        for qX = minX, maxX do
            result[#result+1] = { x = qX, y = qY }
        end
    end
    return result
end
---@param self instance.entity
function Entity:updateHitbox()
    if not self.hitboxEnabled then return end

    while #self.overlappingQuads > 0 do
        local q = table.remove(self.overlappingQuads)
        self:removeFromQuad(q.x, q.y)
    end
    local overlaps = self:getQuadsInRect(self.x, self.y, self.width, self.height)
    for i = 1, #overlaps do
        local q = overlaps[i]
        self:addToQuad(q.x, q.y)
        self.overlappingQuads[#self.overlappingQuads+1] = q
    end
end
---@param self class.entity
---@param x number
---@param y number
---@param width number
---@param height number
---@return {[instance.entity]: true}
function Entity:getEntitiesInRect(x, y, width, height)
    local result = {}
    local hWidth, hHeight = width/2, height/2
    local left, right, top, bottom = x-hWidth, x+hWidth, y-hHeight, y+hHeight
    local bounds = { left=left, right=right, top=top, bottom=bottom }
    local quads = self:getQuadsInRect(x, y, width, height)
    for i = 1, #quads do
        local qKey = quads[i]
        local q = self.collidingEntities[toKey(qKey.x, qKey.y)]
        if q then
            for ent in pairs(q) do
                if ent:intersectsBounds(bounds) then
                    result[ent] = true
                end
            end
        end
    end
    return result
end
---@param self class.entity
---@param x number
---@param y number
---@return {[instance.entity]: true}
function Entity:getEntitiesAt(x, y)
    local result = {}
    local q = self.collidingEntities[toKey(math.floor(x/self.QUAD_SIZE), math.floor(y/self.QUAD_SIZE))]
    if q then
        for ent in pairs(q) do
            if ent:intersectsPoint(x, y) then
                result[ent] = true
            end
        end
    end
    return result
end

local function entVsLine(ent, fromX, fromY, toX, toY)
    local dx, dy = toX-fromX, toY-fromY

    local tMin, tMax = 0, 1

    local bounds = ent:getBounds()

    local left, right, top, bottom = bounds.left, bounds.right, bounds.top, bounds.bottom

    if dx == 0 then
        if (fromX < left) or (fromX > right) then return false end
    else
        local t1,t2 = (left-fromX)/dx,(right-fromX)/dx
        if t1 > t2 then t1,t2 = t2,t1 end
        tMin, tMax = math.max(tMin,t1), math.min(tMax,t2)
        if tMin > tMax then return false end
    end

    if dy == 0 then
        if (fromY < top) or (fromY > bottom) then return false end
    else
        local t1,t2 = (top-fromY)/dy,(bottom-fromY)/dy
        if t1 > t2 then t1,t2 = t2,t1 end
        tMin,tMax = math.max(tMin,t1),math.min(tMax,t2)
        if tMin > tMax then return false end
    end

    return true
end

---@param self class.entity
---@param fromX number
---@param fromY number
---@param toX number
---@param toY number
---@return {[instance.entity]: true}
function Entity:getEntitiesOnLine(fromX, fromY, toX, toY)
    local result = {}

    local rWidth, rHeight = math.abs(toX-fromX)+2, math.abs(toY-fromY)+2
    local rX, rY = (fromX+toX)/2, (fromY+toY)/2

    local ents = self:getEntitiesInRect(rX, rY, rWidth, rHeight)

    for ent in pairs(ents) do
        if entVsLine(ent, fromX, fromY, toX, toY) then result[ent] = true end
    end

    return result
end
---@param self instance.entity
---@param enable boolean
function Entity:enableHitbox(enable)
    if self.hitboxEnabled == enable then return end

    if enable then
        self.hitboxEnabled = true
        self:updateHitbox()
        return
    end
    while #self.overlappingQuads > 0 do
        local q = table.remove(self.overlappingQuads)
        self:removeFromQuad(q.x, q.y)
    end
    self.hitboxEnabled = false
end
---@param self instance.entity
---@return { left: number, right: number, top: number, bottom: number }
function Entity:getBounds()
    local hWidth, hHeight = self.width/2, self.height/2
    return {
        left = self.x-hWidth, right = self.x+hWidth,
        top = self.y-hHeight, bottom = self.y+hHeight
    }
end
---@param self instance.entity
---@param bounds { left: number, right: number, top: number, bottom: number }
function Entity:intersectsBounds(bounds)
    local myBounds = self:getBounds()
    return (
        (myBounds.left<bounds.right) and (myBounds.right>bounds.left)
        and
        (myBounds.top<bounds.bottom) and (myBounds.bottom>bounds.top)
    )
end
---@param self instance.entity
---@param x number
---@param y number
function Entity:intersectsPoint(x, y)
    local myBounds = self:getBounds()
    return (
        (myBounds.left<x) and (myBounds.right>x)
        and
        (myBounds.top<y) and (myBounds.bottom>y)
    )
end
---@param self instance.entity
---@param ent instance.entity
function Entity:touches(ent)
    return self:intersectsBounds(ent:getBounds())
end
---@param self instance.entity
---@return {[instance.entity]: true}
function Entity:getCollisions()
    local result = {}
    local enabled = self.hitboxEnabled
    self:enableHitbox(true)
    self:updateHitbox()
    for i = 1, #self.overlappingQuads do
        local qKey = self.overlappingQuads[i]
        local q = self.collidingEntities[toKey(qKey.x, qKey.y)]
        if q then
            for ent in pairs(q) do
                if ent ~= self then
                    if self:touches(ent) then result[ent] = true end
                end
            end
        end
    end
    self:enableHitbox(enabled)
    return result
end

--#endregion
--#region Graphics

---@type {[string]: {[instance.entity]: true}}
Entity.visibleEntities = {}

---@param self instance.entity
---@param x number
---@param y number
function Entity:addToDrawingQuad(x, y)
    local key = toKey(x, y)
    local vis = self.visibleEntities
    local q = vis[key] or {}
    q[self] = true
    vis[key] = q
end
---@param self instance.entity
---@param x number
---@param y number
function Entity:removeFromDrawingQuad(x, y)
    local key = toKey(x, y)
    local vis = self.visibleEntities
    local q = vis[key] or {}
    q[self] = nil
    vis[key] = q
end
---@param self instance.entity
function Entity:updateSprite()
    if not self.visible then return end

    while #self.overlappingDrawingQuads > 0 do
        local q = table.remove(self.overlappingDrawingQuads)
        self:removeFromDrawingQuad(q.x, q.y)
    end
    local overlaps = self:getQuadsInRect(self.x, self.y, self.visibleWidth*math.abs(self.sx), self.visibleHeight*math.abs(self.sy))
    for i = 1, #overlaps do
        local q = overlaps[i]
        self:addToDrawingQuad(q.x, q.y)
        self.overlappingDrawingQuads[#self.overlappingDrawingQuads+1] = q
    end

    local blood = self.bloodCovered
    for _, ent in pairs(blood) do
        ent.x, ent.y = self.x, self.y
    end
end
---@param self instance.entity
---@param enable boolean
function Entity:enableVisible(enable)
    if self.visible == enable then return end

    if enable then
        self.visible = true
        self:updateSprite()
        return
    end
    while #self.overlappingDrawingQuads > 0 do
        local q = table.remove(self.overlappingDrawingQuads)
        self:removeFromDrawingQuad(q.x, q.y)
    end
    self.visible = false
end
---@param self instance.entity
---@return { left: number, right: number, top: number, bottom: number }
function Entity:getSpriteBounds()
    local hWidth, hHeight = self.visibleWidth*math.abs(self.sx)/2, self.visibleHeight*math.abs(self.sy)/2
    return {
        left = self.x-hWidth, right = self.x+hWidth,
        top = self.y-hHeight, bottom = self.y+hHeight
    }
end
---@param self instance.entity
---@param bounds { left: number, right: number, top: number, bottom: number }
function Entity:spriteIntersectsBounds(bounds)
    local myBounds = self:getSpriteBounds()
    return (
        (myBounds.left<bounds.right) and (myBounds.right>bounds.left)
        and
        (myBounds.top<bounds.bottom) and (myBounds.bottom>bounds.top)
    )
end
---@param self instance.entity
function Entity:isOnScreen()
    local camX, camY, camW, camH = CAMERA_POSITION.x, CAMERA_POSITION.y, GAME_SIZE.WIDTH+32, GAME_SIZE.HEIGHT+32
    local hWidth, hHeight = camW/2, camH/2
    return self:spriteIntersectsBounds({ left=camX-hWidth, right=camX+hWidth, top=camY-hHeight, bottom=camY+hHeight })
end
---@param self class.entity
---@return {[instance.entity]: true}
function Entity:getOnScreenEntities()
    local result = {}

    local camX, camY, camW, camH = CAMERA_POSITION.x, CAMERA_POSITION.y, GAME_SIZE.WIDTH+32, GAME_SIZE.HEIGHT+32

    local hWidth, hHeight = camW/2, camH/2
    local left, right, top, bottom = camX-hWidth, camX+hWidth, camY-hHeight, camY+hHeight
    local bounds = { left=left, right=right, top=top, bottom=bottom }
    local quads = self:getQuadsInRect(camX, camY, camW, camH)
    for i = 1, #quads do
        local qKey = quads[i]
        local q = self.visibleEntities[toKey(qKey.x, qKey.y)]
        if q then
            for ent in pairs(q) do
                if ent:spriteIntersectsBounds(bounds) then
                    result[ent] = true
                end
            end
        end
    end
    return result
end
local blendMode = love.graphics.setBlendMode
local entCandidates = {}
---@param self class.entity
function Entity:preDrawAll()
    local toDraw = self:getOnScreenEntities()
    entCandidates = {}
    for ent in pairs(toDraw) do entCandidates[#entCandidates+1] = ent end
    table.sort(entCandidates, function (a, b) return ((a.zIndex == b.zIndex) and (a.uid < b.uid)) or (a.zIndex < b.zIndex) end)
    for i = 1, #entCandidates do
        local ent = entCandidates[i]
        if ent.additive then blendMode("add") end
        ent:draw()
        blendMode("alpha")
    end
end
---@param self class.entity
function Entity:drawAll()
    local drawnTrails = false
    for i = 1, #entCandidates do
        local ent = entCandidates[i]
        if (not drawnTrails) and (ent.zIndex >= 50) then
            drawnTrails = true
            trails.draw()
        end
        if ent.additive then blendMode("add") end
        ent:draw()
        blendMode("alpha")
    end
    if not drawnTrails then trails.draw() end
    for ent in pairs(healthBars) do
        ent:drawHealthBar()
    end
end
---@param self instance.entity
function Entity:drawChains()
    for chain in pairs(self.chains) do
        local segments = chain.visual
        for i = 1, #segments do
            segments[i]:draw()
        end
    end
end
local draw = love.graphics.draw
local rect = love.graphics.rectangle
local setColor = love.graphics.setColor
---@param self instance.entity
---@param x number?
---@param y number?
---@param r number?
---@param sx number?
---@param sy number?
---@param ox number?
---@param oy number?
function Entity:draw(x, y, r, sx, sy, ox, oy)
    self:drawChains()
    local q = self.quads[self.quad]
    local diff = TIME-self.damageFlash
    local constt = 30
    if diff < constt then
        setColor(1*self.color[1], diff/constt*self.color[2], diff/constt*self.color[3], self.color[4])
    else
        setColor(unpack(self.color))
    end
    draw(self.image, q.quad, ((x or self.x)+self.sprOffX), ((y or self.y)+self.sprOffY), r or self.rotation, (sx or self.sx), (sy or self.sy), q.width/2 + (ox or 0), q.height/2 + (oy or 0))
    setColor(1, 1, 1, 1)
    local bounds = self:getBounds()
    if self.flags.burning then
        if TIME > self.spawnParFlagBurning then
            local fireX, fireY = math.random(bounds.left, bounds.right), math.random(bounds.top, bounds.bottom)
            PARTICLE_SPAWN(fireX, fireY, 0, 1, 1, fire, { 1,1,1 }, false, 1.5, 1.5, {
                fade = 0.02
            })
            PARTICLE_SPAWN(fireX, fireY, 0, 0.1, 0.1, glow, { 0.9, 0.1, 0.02 }, true, 128, 128, {
                shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.02
            })
            self.spawnParFlagBurning = TIME + math.random(5, 12)
        end
    end
    if self.flags.electrocuted then
        if TIME > self.spawnParFlagElectrocuted then
            local eX, eY = math.random(bounds.left, bounds.right), math.random(bounds.top, bounds.bottom)
            local rot = math.randomfloat(0, math.pi*2)
            PARTICLE_SPAWN(eX, eY, rot, 0.08, 0.1, glow, { 0.1,0.4,0.8 }, true, 128, 128, {
                alpha = 0.5,
                shrinkMultX = 0.97, shrinkMultY = 0.97, shrinkDespawnScale = 0.004
            })
            PARTICLE_SPAWN(eX, eY, rot, 1, 1, electricity, { 1,1,1 }, false, 2, 4, {
                shrinkMultX = 0.96, shrinkMultY = 0.96, shrinkDespawnScale = 0.02
            })
            self.spawnParFlagElectrocuted = TIME + math.random(5, 12)
        end
    end
end
---@param self instance.entity
function Entity:drawHealthBar()
    if (self.healthBarVisible <= 0) and (self.hideHealthBar <= 0) then return end
    local x, y, w, h = self.x, self:getBounds().top-8, self.width, (self.width/4+SMOOTHED_SONGPULSE*4.5)*math.min((20-self.healthBarAnimation)/20, 1)
    if self.hideHealthBar > 0 then h = 4*(math.min(self.hideHealthBar/20, 1)) end
    if self.healthBarFilled == self.oldHealthBarFilled then
        rect("fill", (x-w/2), (y-h/2), w*self.healthBarFilled, h)
    elseif self.healthBarFilled > self.oldHealthBarFilled then
        setColor(0, 1, 0)
        rect("fill", (x-w/2), (y-h/2), w*self.healthBarTarget, h)
        setColor(1, 1, 1)
        rect("fill", (x-w/2), (y-h/2), w*self.healthBarFilled, h)
    else
        setColor(1, 0, 0)
        rect("fill", (x-w/2), (y-h/2), w*self.healthBarFilled, h)
        setColor(1, 1, 1)
        rect("fill", (x-w/2), (y-h/2), w*self.healthBarTarget, h)
    end
end

--#endregion
--#region Physics
---@param self instance.entity
---@param other instance.entity
---@param side "left"|"right"|"top"|"bottom"
---@return boolean
function Entity:canCollideWithSide(other, side)
    local oSide = other.isSolid[side]
    for k in pairs(self.solidFlags) do
        if oSide[k] then return true end
    end
    return false
end
---@param self instance.entity
---@param with instance.entity
---@param dir { x: number, y: number }
---@param impact number
function Entity:onPhysicalCollision(with, dir, impact) end
---@param self instance.entity
function Entity:physicsTick()
    local collisionX, collisionY = {}, {}

    self.onWall = 0

    local startVx = self.vx
    if startVx ~= 0 then

    local startVel = startVx
    local target = self.x + startVel
    self.x = target
    local collisions = self:getCollisions();
    for col in pairs(collisions) do
        if col.slope ~= "none" then goto continue end

        if ((startVel > 0) and (not self:canCollideWithSide(col, "left"))) or ((startVel < 0) and (not self:canCollideWithSide(col, "right"))) then goto continue end

        local bounds = col:getBounds()
        if startVel > 0 then
            local checkBlock = Entity:getEntitiesInRect(col.x - col.width/2, col.y, 2, col.height)
            for s in pairs(checkBlock) do
                if s ~= col then
                    local sBounds = s:getBounds()
                    if math.abs(sBounds.right-bounds.left) <= 1 then
                        if (s.slope == "rightup") or ((s.slope == "none") and self:canCollideWithSide(s, "right")) then
                            if self.y < col.y then
                                if bounds.top > (s:getBounds().top - 1) then goto continue end
                            elseif bounds.bottom < (s:getBounds().bottom + 1) then
                                goto continue
                            end
                        end
                    end
                end
            end
        end
        if startVel < 0 then
            local checkBlock = Entity:getEntitiesInRect(col.x + col.width/2, col.y, 2, col.height)
            for s in pairs(checkBlock) do
                if s ~= col then
                    local sBounds = s:getBounds()
                    if math.abs(sBounds.left-bounds.right) <= 1 then
                        if (s.slope == "leftup") or ((s.slope == "none") and self:canCollideWithSide(s, "left")) then
                            if self.y < col.y then
                                if bounds.top > (s:getBounds().top - 1) then goto continue end
                            elseif bounds.bottom < (s:getBounds().bottom + 1) then
                                goto continue
                            end
                        end
                    end
                end
            end
        end
        local myBounds = self:getBounds()

        local overlap
        if (startVel > 0) then overlap = bounds.left-0.01-myBounds.right
        else overlap = bounds.right+0.01-myBounds.left end

        if math.abs(overlap) > (math.abs(startVel)+4) then goto continue end

        if startVel > 0 then self.x = math.min(self.x, self.x+overlap)
        else self.x = math.max(self.x, self.x+overlap) end

        self.vx = startVel * -self.bounceX
        self.onWall = -math.sign(startVel)
        local diffY = (bounds.top-0.01)-myBounds.bottom
        if diffY >= -self.ledgeClimbHeight then
            local colX = self.x
            self.x = target
            self.y = self.y + diffY

            local myUpdBounds = self:getBounds()
            local cols = self:getCollisions()
            local stop = false
            for movedCol in pairs(cols) do
                if ((startVel > 0) and (not self:canCollideWithSide(movedCol, "left"))) or ((startVel < 0) and(not self:canCollideWithSide(movedCol, "right"))) then goto continue end

                local movedBounds = movedCol:getBounds()
                if startVel > 0 then overlap = movedBounds.left-0.01-myUpdBounds.right
                else overlap = movedBounds.right+0.01-myUpdBounds.left end

                if math.abs(overlap) <= (math.abs(startVel)+4) then stop = true break end
                ::continue::
            end
            if (stop) then self.y = self.y - diffY self.x = colX collisionX[#collisionX+1] = { col, math.sign(startVel) } else
                self.vx = startVel
                self.onWall = 0
                break
            end
        else collisionX[#collisionX+1] = { col, math.sign(startVel) } end

        ::continue::
    end

    end

    self.onGround = false
    self.onCeil = false
    self.airTime = self.airTime + 1

    local startVy = self.vy
    if startVy ~= 0 then

    local startVel = startVy
    local target = self.y + startVel
    self.y = target
    local collisions = self:getCollisions()
    for col in pairs(collisions) do
        if col.slope ~= "none" then goto continue end

        if ((startVel > 0) and (not self:canCollideWithSide(col, "top"))) or ((startVel < 0) and (not self:canCollideWithSide(col, "bottom"))) then goto continue end

        local bounds = col:getBounds()
        if startVel > 0 then
            local checkBlock = Entity:getEntitiesInRect(col.x, col.y-col.height/2, col.width, 2)
            for s in pairs(checkBlock) do
                local sBounds = s:getBounds()
                if s.slope == "none" then
                    if (s ~= col) and self:canCollideWithSide(s, "bottom") then
                        if ((self.x < col.x) and (sBounds.left < (bounds.left+1))) or ((self.x > col.x) and (sBounds.right > (bounds.right-1))) then goto continue end
                    end
                elseif ((s.slope == "leftup") and (self.x > s.x) and (math.abs(sBounds.right-bounds.right) <= 1)) or ((s.slope == "rightup") and (self.x < s.x) and (math.abs(sBounds.left-bounds.left) <= 1)) then goto continue end
            end
            if self.x < bounds.left then
                checkBlock = Entity:getEntitiesInRect(col.x - col.width/2, col.y, 2, col.height)
                for s in pairs(checkBlock) do
                    if s.slope == "none" then
                        local sBounds = s:getBounds()
                        if (s ~= col) and self:canCollideWithSide(s, "right") and (sBounds.top < (bounds.top+1)) then goto continue end
                    elseif s.slope == "rightup" then goto continue end
                end
            end
            if self.x > bounds.right then
                checkBlock = Entity:getEntitiesInRect(col.x + col.width/2, col.y, 2, col.height)
                for s in pairs(checkBlock) do
                    if s.slope == "none" then
                        local sBounds = s:getBounds()
                        if (s ~= col) and self:canCollideWithSide(s, "left") and (sBounds.top < (bounds.top+1)) then goto continue end
                    elseif s.slope == "leftup" then goto continue end
                end
            end
        end
        local myBounds = self:getBounds()

        local overlap
        if (startVel > 0) then overlap = bounds.top-0.01-myBounds.bottom
        else overlap = bounds.bottom+0.01-myBounds.top end

        if math.abs(overlap) > (math.abs(startVel)+4) then goto continue end

        if startVel > 0 then self.y = math.min(self.y, self.y+overlap)
        else self.y = math.max(self.y, self.y+overlap) end

        self.vy = startVel * -self.bounceY

        if startVel < 0 then
            self.onCeil = true
            local diffXL, diffXR = bounds.left-0.01-myBounds.right, bounds.right+0.01-myBounds.left
            if math.abs(diffXL) < self.cornerWrapLength then
                local colY = self.y
                self.x = self.x + diffXL
                self.y = target

                local myUpdBounds = self:getBounds()
                local cols = self:getCollisions()
                local stop = false
                for movedCol in pairs(cols) do
                    if not self:canCollideWithSide(movedCol, "bottom") then goto continue end

                    local movedBounds = movedCol:getBounds()
                    overlap = movedBounds.bottom+0.01-myUpdBounds.top
                    if math.abs(overlap) <= (math.abs(startVel)+4) then stop = true break end
                    ::continue::
                end
                if stop then self.x = self.x - diffXL self.y = colY else
                    self.vy = startVel
                    self.onCeil = false
                    if self.vx >= 0 then
                        self.onWall = -1
                        local addCol = true
                        for i = 1, #collisionX do
                            if collisionX[i][1] == self then addCol = false break end
                        end
                        if addCol then collisionX[#collisionX+1] = { col, -1 } end
                    end
                    break
                end
            end
            if math.abs(diffXR) < self.cornerWrapLength then
                local colY = self.y
                self.x = self.x + diffXR
                self.y = target

                local myUpdBounds = self:getBounds()
                local cols = self:getCollisions()
                local stop = false
                for movedCol in pairs(cols) do
                    if not self:canCollideWithSide(movedCol, "bottom") then goto continue end

                    local movedBounds = movedCol:getBounds()
                    overlap = movedBounds.bottom+0.01-myUpdBounds.top
                    if math.abs(overlap) <= (math.abs(startVel)+4) then stop = true break end
                    ::continue::
                end
                if stop then self.x = self.x - diffXR self.y = colY else
                    self.vy = startVel
                    self.onCeil = false
                    if self.vx <= 0 then
                        self.onWall = 1
                        local addCol = true
                        for i = 1, #collisionX do
                            if collisionX[i][1] == self then addCol = false break end
                        end
                        if addCol then collisionX[#collisionX+1] = { col, 1 } end
                    end
                    break
                end
            end
            if self.onCeil then collisionY[#collisionY+1] = { col, math.sign(startVel) } end
        else
            self.onGround = true
            self.airTime = 0
            collisionY[#collisionY+1] = { col, math.sign(startVel) }
        end

        ::continue::
    end

    end

    self.groundSlope = 0

    if (startVx ~= 0) or (startVy ~= 0) then

    local collisions = self:getCollisions()
    for col in pairs(collisions) do
        if col.slope == "none" then goto continue end

        local bounds = col:getBounds()

        if (self.x < (bounds.left-1)) or (self.x > (bounds.right+1)) then goto continue end

        local slopeY = (self.x-bounds.left)/col.width
        if col.slope == "leftup" then slopeY = 1-slopeY end

        local tar = bounds.bottom - self.height/2 - slopeY*col.height
        if self.y > tar then
            self.y = tar
            self.vy = startVy * -self.bounceY + math.min(self.vy, col.height/col.width * self.vx * ((col.slope == "leftup") and 1 or -1))
            self.airTime = 0
            self.onGround = true
            self.groundSlope = col.height/col.width * ((col.slope == "leftup") and -1 or 1)
            collisionY[#collisionY+1] = { col, 1 }
        end

        ::continue::
    end

    end

    for i = 1, #collisionX do
        local col = collisionX[i]
        if col[1].flags.burning then self:enableElemental("burning") end
        self:onPhysicalCollision(col[1], { x=col[2], y=0 }, math.abs(startVx))
    end
    for i = 1, #collisionY do
        local col = collisionY[i]
        if col[1].flags.burning then self:enableElemental("burning") end
        self:onPhysicalCollision(col[1], { x=0, y=col[2] }, math.abs(startVy))
    end
end
--#endregion
--#region Loading zone
Entity.ROW_WIDTH = 32

---@param self instance.entity
function Entity:onLoadingZoneEntered() end

Entity.LOAD_EXPAND = 64
---@type {[instance.entity]: true}
Entity.inLoadingZone = {}
---@param self class.entity
function Entity:checkLoadedEntities()
    local camLeft, camRight = CAMERA_POSITION.x-GAME_SIZE.WIDTH/2-self.LOAD_EXPAND, CAMERA_POSITION.x+GAME_SIZE.WIDTH/2+self.LOAD_EXPAND
    local rCamLeft, rCamRight = math.floor(camLeft/self.ROW_WIDTH), math.floor(camRight/self.ROW_WIDTH)
    local loadedNow = {}
    for x = rCamLeft, rCamRight do
        local r = rows[x]
        if r then
            for ent in pairs(r) do loadedNow[ent] = true end
        end
    end
    for ent in pairs(loadedNow) do
        if not self.inLoadingZone[ent] then
            self.inLoadingZone[ent] = true
            ent:onLoadingZoneEntered()
        end
    end
    for ent in pairs(self.inLoadingZone) do
        if not loadedNow[ent] then
            self.inLoadingZone[ent] = nil
        end
    end
end
--#endregion
