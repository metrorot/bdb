local json = require("lib.json")

local conf_file = "bdb.json"
local version = "1"

local drag_x, drag_y
local drag_height = 24

local font_path = "resource/ttf/kiwisoda.ttf"
local font

local bdb = {}
local canvas
local game_w, game_h
local scale, offset_x, offset_y = 1, 0, 0
local bar_color = { 0, 0, 0 }
local integer_scale = false
local background_color

local function rgb(r, g, b, a)
    if type(r) == "table" then
        r, g, b, a = r[1], r[2], r[3], r[4]
    end
    return love.math.colorFromBytes(r, g, b, a or 255)
end

local function load_config()
    if not love.filesystem.getInfo(conf_file) then
        error("config file `".. conf_file .. "` not found")
    end

    local contents, err = love.filesystem.read(conf_file)
    if not contents then
        error("failed to read config `".. tostring(err).. "`")
    end

    local ok, data = pcall(json.decode, contents)
    if not ok then
        error("invalid json in `" .. conf_file .. "` " .. tostring(data))
    end

    return data
end

local function update_scaling()
    local window_w, window_h = love.graphics.getDimensions()
    scale = math.min(window_w / game_w, window_h / game_h)
 
    if integer_scale and scale >= 1 then
        scale = math.floor(scale)
    end
 
    offset_x = math.floor((window_w - game_w * scale) / 2)
    offset_y = math.floor((window_h - game_h * scale) / 2)
end

function love.mousepressed(x, y, button)
    if button == 1 and y <= drag_height then
        drag_x, drag_y = x, y
    end
end

function love.mousereleased(x, y, button)
    if button == 1 then
        drag_x, drag_y = nil, nil
    end
end

function love.update()
    if not drag_x then return end

    local mx, my = love.mouse.getPosition()
    if mx ~= drag_x or my ~= drag_y then
        local wx, wy, display = love.window.getPosition()
        love.window.setPosition(wx + mx - drag_x, wy + my - drag_y, display)
    end
end

function love.load()
    local config = load_config()

    if version ~= config.version then
        error("engine versions do not match!")
    end
    
    game_w = config.width or 640
    game_h = config.height or 360
    integer_scale = config.integer_scale or false

    bar_color = { rgb(config.bar_color or { 0, 0, 0 }) }
    background_color = { rgb(config.background_color or { 26, 26, 26 }) }

    love.window.setTitle(config.title or "bdb project")
    love.window.setMode(config.window_width or 1280, config.window_height or 720, {
        fullscreen = false,
        vsync = 1,
        borderless = true
    })

    font = love.graphics.newFont(font_path, config.font_size or 16, "mono")
    font:setFilter("nearest", "nearest")
    love.graphics.setFont(font)

    canvas = love.graphics.newCanvas(game_w, game_h, { dpiscale = 1 })
    canvas:setFilter("nearest", "nearest")

    update_scaling()
end

function love.resize()
    update_scaling()
end

function bdb.draw()
    love.graphics.print("hello from bdb!", 10, 10)
end

function love.draw()
    love.graphics.setCanvas(canvas)
    love.graphics.clear(background_color)
    love.graphics.setColor(rgb(255, 255, 255))
    bdb.draw()
    love.graphics.setCanvas()

    love.graphics.clear(bar_color)
    love.graphics.setColor(1, 1, 1)
    love.graphics.setBlendMode("alpha", "premultiplied")
    love.graphics.draw(canvas, offset_x, offset_y, 0, scale, scale)
    love.graphics.setBlendMode("alpha")
end
