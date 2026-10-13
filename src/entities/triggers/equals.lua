---@class class.equals: instance.trigger
local Equals = setmetatable({}, Trigger)
Equals.__index = Equals

local images = {
    Entity.constructImg("assets/triggers/equals.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250),
    Entity.constructImg("assets/triggers/greaterThan.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250),
    Entity.constructImg("assets/triggers/lessThan.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250)
}

Equals.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Equals.new(x, y, r, sx, sy, subType)
    ---@class instance.equals: class.equals
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 48, 48, images[subType]), Equals)
    self:enableVisible(true)
    self.comp = subType
    return self
end
---@param self instance.equals
function Equals:onTriggered(by)
    local comp = {
        function (a, b)
            return a == b
        end,
        function (a, b)
            return a > b
        end,
        function (a, b)
            return a < b
        end
    }

    self.value = "logic"
    local triggeredBy = self.triggeredBy
    for i = 1, #triggeredBy do
        local t = triggeredBy[i]
        if t ~= by then
            if comp[self.comp](by.value, t.value) then self:triggerTriggers() end
        end
    end
end

EDITOR_ADD_TILESET(Equals, 4, 256, 80+18, 1, 1)