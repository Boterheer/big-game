---@class class.property: instance.trigger
local Property = setmetatable({}, Trigger)
Property.__index = Property

local images = {
    Entity.constructImg("assets/triggers/property.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250),
    Entity.constructImg("assets/triggers/setProperty.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250),
    Entity.constructImg("assets/triggers/flag.png", {
        { x=0, y=0, width=16, height=16 }
    }, 24, 24, 250)
}

Property.editorImages = images

---@param x number
---@param y number
---@param r number
---@param sx number
---@param sy number
---@param subType number
function Property.new(x, y, r, sx, sy, subType)
    ---@class instance.property: class.property
    local self = setmetatable(Trigger.new(x, y, r, sx, sy, 16, 16, images[subType]), Property)
    self:enableVisible(true)
    self.mode = subType
    return self
end
---@param self instance.property
function Property:onTriggered(by)
    local num, txt
    local triggerObj = by
    for i = 1, #self.triggeredBy do
        local t = self.triggeredBy[i]
        if t.flags.numberTrigger then num = t.value
        elseif t.flags.textTrigger then txt = t.textValue
        elseif (t ~= by) and (by.value == "logic") then triggerObj = t end
    end

    if self.mode == 1 then
        if not txt then return end
        self.value = (type(triggerObj.value) == "table") and triggerObj.value[txt] or triggerObj[txt]
        if self.value == true then self.value = 1 elseif self.value == false then self.value = 0 end
        self:triggerTriggers()
    elseif self.mode == 2 then
        Trigger.onTriggered(self, by)
        if not (txt and num) then return end
        local obj = (type(triggerObj.value) == "table") and triggerObj.value or triggerObj
        if type(obj[txt]) == "boolean" then num = num > 0 end
        obj[txt] = num
        self.value = obj
        self:triggerTriggers()
    elseif self.mode == 3 then
        if not txt then return end
        ---@diagnostic disable-next-line: undefined-field
        self.value = (type(triggerObj.value) == "table") and (triggerObj.value.flags[txt] and 1 or 0) or (triggerObj.flags[txt] and 1 or 0)
        self:triggerTriggers()
    end
end

EDITOR_ADD_TILESET(Property, 4, 256+18, 80+18*3, 1, 1)