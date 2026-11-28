local combatState = require("src.states.combat")
local combatRenderer = require("src.render.combat")
local scene

function love.load()
    scene = combatState.new()
    combatRenderer.load()
    love.graphics.setBackgroundColor(0.025, 0.04, 0.09)
end

function love.update(dt)
    combatState.update(scene, dt)
end

function love.draw()
    combatRenderer.draw(scene)
end

function love.keypressed(key, scancode, isrepeat)
    if isrepeat then return end
    if combatState.keypressed(scene, key) == "quit" then
        love.event.quit()
    end
end
