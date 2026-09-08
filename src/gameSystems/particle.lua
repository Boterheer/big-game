local particles = {}

function PARTICLE_SPAWN(x, y, r, sx, sy, img, rgb, additive, ox, oy, processType)
    particles[#particles+1] = {
        x = x, y = y, r = r, sx = sx, sy = sy,
        img = img, rgb = rgb, additive = additive, ox = ox, oy = oy,
        processType = processType
    }
end

local setColor = love.graphics.setColor
local blendMode = love.graphics.setBlendMode
local draw = love.graphics.draw
return {
    update = function ()
        for i = #particles, 1, -1 do
            local par = particles[i]
            if par.processType.type == "shrink" then
                par.sx, par.sy = par.sx * par.processType.multX, par.sy * par.processType.multY
                if (math.abs(par.sx) < par.processType.minScale) and (math.abs(par.sy) < par.processType.minScale) then
                    table.remove(particles, i)
                end
            end
        end
    end,
    draw = function ()
        for i = 1, #particles do
            local par = particles[i]
            if par.additive then blendMode("add") end
            setColor(par.rgb[1], par.rgb[2], par.rgb[3])
            draw(par.img, par.x*GAME_SCALE, par.y*GAME_SCALE, par.r, par.sx*GAME_SCALE, par.sy*GAME_SCALE, par.ox, par.oy)
            setColor(1, 1, 1)
            blendMode("alpha")
        end
    end
}