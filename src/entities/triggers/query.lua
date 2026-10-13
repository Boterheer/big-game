---@class class.query: instance.trigger
local Query = setmetatable({}, Trigger)
Query.__index = Query

local image = Entity.constructImg("assets/triggers/query.png", {
    { x=0, y=0, width=16, height=16 }
}, 24, 24, 250)

Query.editorImages = { image }

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Query.new(x, y, r, sx, sy, subType)
    ---@class instance.query: class.query
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, image), Query)
    self.width, self.height = self.width * sx, self.height * sy
    self.ent = nil
    self:enableVisible(true)
    self:updateHitbox()
    return self
end
function Query:onLevelStarted() end
---@param self instance.query
function Query:onTriggered(by)
    local filter = nil
    if #self.triggeredBy > 0 then
        for i = 1, #self.triggeredBy do
            local t = self.triggeredBy[i]
            if t.flags.textTrigger then filter = t.textValue break end
        end
    end
    local cols = self:getCollisions()
    for col in pairs(cols) do
        if (not filter) or col.flags[filter] then
            self.ent = col
            self:triggerTriggers()
        end
    end
end

EDITOR_ADD_TILESET(Query, 4, 256+18*2, 80+18*2, 1, 1)