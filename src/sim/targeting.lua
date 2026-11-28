local grid = require("src.sim.grid")
local targeting = {}

-- Precondizione: istanze dello stesso createDeployment, con ID univoci,
-- squadre e coordinate valide; units contiene soltanto tali istanze.
-- Le definizioni restano condivise e di sola lettura. Vivo significa hp > 0.
function targeting.selectTarget(attacker, units)
    if attacker.hp <= 0 or attacker.definition.range <= 0 then
        return nil
    end

    local selected, selectedDistance
    for _, candidate in pairs(units) do
        if candidate ~= attacker and candidate.team ~= attacker.team and candidate.hp > 0 then
            local distance = grid.manhattan(attacker.column, attacker.row,
                candidate.column, candidate.row)
            if distance <= attacker.definition.range
                and (not selected or distance < selectedDistance
                    or (distance == selectedDistance and candidate.id < selected.id)) then
                selected, selectedDistance = candidate, distance
            end
        end
    end
    return selected
end

return targeting
