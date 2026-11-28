local unit = require("src.sim.unit")
local targeting = require("src.sim.targeting")
local combat = { ticksPerSecond = 60, maxTicks = 10800 }
local thresholdTolerance = 1e-12

local function orderedUnits(battle)
    local ordered = {}
    for _, instance in pairs(battle.units) do ordered[#ordered + 1] = instance end
    table.sort(ordered, function(a, b) return a.id < b.id end)
    return ordered
end

local function emit(battle, events, kind, values)
    values.tick, values.type = battle.tickCount, kind
    events[#events + 1] = values
end

local function evaluate(battle, ordered, events)
    local player, enemy = false, false
    for _, instance in ipairs(ordered) do
        if instance.hp > 0 then
            if instance.team == "player" then player = true else enemy = true end
        end
    end
    local outcome
    if not player and not enemy then outcome = "DRAW"
    elseif not enemy then outcome = "WIN"
    elseif not player then outcome = "LOSS"
    else
        local reachable = false
        for _, instance in ipairs(ordered) do
            if instance.hp > 0 and targeting.selectTarget(instance, ordered) then
                reachable = true
                break
            end
        end
        if not reachable then outcome = "STALEMATE"
        elseif battle.tickCount >= combat.maxTicks then outcome = "TIMEOUT" end
    end
    if outcome then
        battle.outcome = outcome
        emit(battle, events, "BATTLE_END", { outcome = outcome })
    end
end

-- Crea nuove istanze validate; definizioni condivise da trattare in sola lettura.
-- Il chiamante può consultare units, tickCount, outcome ed events senza mutarli.
function combat.new(definitions, deployment)
    local instances = unit.createDeployment(definitions, deployment)
    for _, instance in ipairs(instances) do
        assert(instance.definition.attacksPerSecond <= combat.ticksPerSecond,
            "Il prototipo supporta al massimo 60 attacchi al secondo")
    end
    local battle = { units = instances, tickCount = 0, outcome = nil, events = {} }
    evaluate(battle, instances, battle.events)
    return battle
end

-- Unico punto che modifica HP e registra la transizione vivo -> morto.
local function applyDamage(battle, target, amount, events)
    local before = target.hp
    target.hp = math.max(0, before - amount)
    emit(battle, events, "DAMAGE", {
        targetId = target.id, amount = amount, applied = before - target.hp,
        hpBefore = before, hpAfter = target.hp,
    })
    if before > 0 and target.hp == 0 then
        emit(battle, events, "DEATH", { unitId = target.id })
    end
end

function combat.tick(battle)
    -- Nessuna mutazione dopo la conclusione, nemmeno degli ultimi eventi.
    if battle.outcome then return {} end
    battle.tickCount = battle.tickCount + 1
    local events, damage = {}, {}
    local ordered = orderedUnits(battle)
    -- Nessun HP viene modificato fino al completamento di tutti i targeting.
    for _, attacker in ipairs(ordered) do
        if attacker.hp > 0 then
            attacker.attackElapsed = attacker.attackElapsed
                + attacker.definition.attacksPerSecond / combat.ticksPerSecond
            if attacker.attackElapsed + thresholdTolerance >= 1 then
                local target = targeting.selectTarget(attacker, ordered)
                if target then
                    attacker.attackElapsed = math.max(0, attacker.attackElapsed - 1)
                    emit(battle, events, "ATTACK", {
                        attackerId = attacker.id, targetId = target.id,
                        damage = attacker.definition.damage,
                    })
                    damage[target.id] = (damage[target.id] or 0) + attacker.definition.damage
                else
                    attacker.attackElapsed = 1
                end
            end
        end
    end
    for _, target in ipairs(ordered) do
        if damage[target.id] ~= nil then
            applyDamage(battle, target, damage[target.id], events)
        end
    end
    evaluate(battle, ordered, events)
    battle.events = events
    return events
end

return combat
