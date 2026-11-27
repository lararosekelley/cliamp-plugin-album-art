-- album-art: the playing track's cover in a pane beside cliamp's visualizer.
-- In kitty and Ghostty it's drawn as an image with the kitty graphics protocol;
-- in other terminals, as colored half blocks.
--
-- Config, all optional, in config.toml:
--
--   [plugins.album-art]
--   mode = "auto"         # "auto", "image" (kitty protocol), or "blocks"
--   position = "before"   # the pane's side of the visualizer: before or after
--   weight = 1            # the pane's share of the band, against the visualizer's

local p = plugin.register({
    name = "album-art",
    type = "visualizer",
    version = "1.0.0",
    description = "Album art in a pane beside the visualizer, as an image in kitty and Ghostty or in colored blocks elsewhere",
    permissions = { "image", "layout" },
})

-- whether to draw a real image: kitty and Ghostty speak the protocol, with the
-- Unicode placeholders cliamp uses
local function use_image()
    local mode = p:config("mode") or "auto"
    if mode == "image" then
        return true
    elseif mode == "blocks" then
        return false
    end
    local term = os.getenv("TERM") or ""
    return os.getenv("KITTY_WINDOW_ID") ~= nil or term == "xterm-kitty" or term == "xterm-ghostty"
end

-- what's drawn now, and for which cover and pane size
local shown = { url = nil, rows = 0, cols = 0, id = nil, text = "", width = 0, height = 0 }

-- the largest square that fits the pane: a cell is about twice as tall as it is
-- wide, so a square cover is two columns per row
local function square(rows, cols)
    local width = math.min(cols, rows * 2)
    width = width - width % 2
    return width / 2, width
end

local function draw(url, rows, cols)
    if shown.id then
        cliamp.image.clear(shown.id)
    end
    shown = { url = url, rows = rows, cols = cols, id = nil, text = "", width = 0, height = 0 }
    if url == "" then
        return
    end
    local height, width = square(rows, cols)
    if height < 1 then
        return
    end
    shown.width, shown.height = width, height
    if use_image() then
        local id, err = cliamp.image.show(url, { cols = width, rows = height })
        if id then
            shown.id = id
        else
            cliamp.log.warn("album-art: " .. tostring(err))
        end
    else
        local text, err = cliamp.image.blocks(url, { cols = width, rows = height })
        if text then
            shown.text = text
        else
            cliamp.log.warn("album-art: " .. tostring(err))
        end
    end
end

-- center the drawing in the pane
local function center(block, rows, cols)
    local left = string.rep(" ", math.floor((cols - shown.width) / 2))
    local lines = {}
    for _ = 1, math.floor((rows - shown.height) / 2) do
        table.insert(lines, "")
    end
    for line in (block .. "\n"):gmatch("(.-)\n") do
        table.insert(lines, left .. line)
    end
    return table.concat(lines, "\n")
end

p:on("app.start", function()
    local ok, err = cliamp.layout.add({
        region = "visualizer",
        weight = tonumber(p:config("weight")) or 1,
        position = p:config("position") or "before",
    })
    if not ok then
        cliamp.log.warn("album-art: " .. tostring(err))
        return
    end
    cliamp.layout.set_vis({ region = "visualizer", vis = "album-art" })
end)

function p:render(_, _, rows, cols)
    local url = cliamp.track.album_art_url() or ""
    if url ~= shown.url or rows ~= shown.rows or cols ~= shown.cols then
        draw(url, rows, cols)
    end
    if shown.id then
        local block = cliamp.image.block(shown.id)
        return block and center(block, rows, cols) or ""
    end
    if shown.text ~= "" then
        return center(shown.text, rows, cols)
    end
    return ""
end
