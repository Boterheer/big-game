---@class class.recycle: instance.trigger
local Extract = setmetatable({}, Trigger)
Extract.__index = Extract

local images = {
    Entity.constructImg("assets/triggers/recycle.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250)
}

Extract.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Extract.new(x, y, r, sx, sy, subType)
    ---@class instance.recycle: class.recycle
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, images[subType], subType), Extract)
    return self
end
---@param self instance.recycle
function Extract:onTriggered(by)
    for i = 1, #self.triggeredBy do
        local t = self.triggeredBy[i]
        if t.flags.boxTrigger then
            self.value = t.value
            self:triggerTriggers()
        end
    end
end

return Extract