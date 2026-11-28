-- Punto d'ingresso del solo runner: nessuna finestra o funzionalità di gioco.
function love.conf(config)
    config.version = "11.5"
    config.window = false
    for name in pairs(config.modules) do
        config.modules[name] = false
    end
end

function love.run()
    return function()
        local ok, result = xpcall(function()
            return require("runner").run()
        end, debug.traceback)

        if not ok then
            print(result)
            return 1
        end
        return result
    end
end
