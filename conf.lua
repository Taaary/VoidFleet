function love.conf(config)
    config.version = "11.5"
    config.window.title = "VOIDFLEET"
    config.window.width = 1280
    config.window.height = 720
    config.window.resizable = true
    config.window.minwidth = 960
    config.window.minheight = 640
    -- La scena placeholder non usa audio o fisica.
    config.modules.audio = false
    config.modules.physics = false
end
