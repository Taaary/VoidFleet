-- Valori, classi e fazioni provvisori per i test; non bilanciamento definitivo.
-- Medic non possiede cure o abilità in questo step.
return {
    bastion = { id = "bastion", name = "Bastion", class = "VANGUARD", faction = "TITAN",
        maxHp = 120, damage = 10, attacksPerSecond = 1, range = 1 },
    ripper = { id = "ripper", name = "Ripper", class = "STRIKER", faction = "SWARM",
        maxHp = 70, damage = 8, attacksPerSecond = 2, range = 1 },
    longshot = { id = "longshot", name = "Longshot", class = "ARTILLERY", faction = "LEGION",
        maxHp = 60, damage = 15, attacksPerSecond = 1, range = 5 },
    medic = { id = "medic", name = "Medic", class = "SUPPORT", faction = "NEXUS",
        maxHp = 65, damage = 5, attacksPerSecond = 1, range = 3 },
}
