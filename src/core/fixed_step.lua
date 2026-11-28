local combat = require("src.sim.combat")
local fixedStep = { step = 1 / 60, maxRealDt = 0.25 }
local tolerance = 1e-12

function fixedStep.new(battle)
    return { battle = battle, accumulator = 0, speed = 1, paused = false }
end

function fixedStep.setSpeed(controller, speed)
    assert(speed == 0.5 or speed == 1 or speed == 2, "Velocità non valida")
    controller.speed = speed
end

function fixedStep.setPaused(controller, paused)
    assert(type(paused) == "boolean", "La pausa richiede un booleano")
    controller.paused = paused
end

function fixedStep.update(controller, dt)
    assert(type(dt) == "number" and dt == dt and dt >= 0 and dt < math.huge,
        "dt deve essere finito e non negativo")
    local events = {}
    if controller.paused or controller.battle.outcome then return events end
    controller.accumulator = controller.accumulator
        + math.min(dt, fixedStep.maxRealDt) * controller.speed
    while controller.accumulator + tolerance >= fixedStep.step
        and not controller.battle.outcome do
        controller.accumulator = math.max(0, controller.accumulator - fixedStep.step)
        for _, event in ipairs(combat.tick(controller.battle)) do
            events[#events + 1] = event
        end
    end
    return events
end

return fixedStep
