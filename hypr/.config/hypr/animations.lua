-- Motion for the Elden Ring rice: heavy, like stone and iron.
--   slam     : things arrive fast and land with a small thud (overshoot, then settle)
--   trapdoor : things leave by dropping away, accelerating like they fell through the floor
--   drag     : moving things starts slow (heavy) and stops firmly
--
-- How it works (wiki: https://wiki.hypr.land/configuring/core/animations/):
--   hl.curve(name, ...)   defines a timing curve. A bezier's two points shape it; a y above 1
--                         means "go past the target, then come back" (the thud).
--   hl.animation({...})   applies a curve to one "leaf" (windowsIn, workspaces, ...).
--                         speed = duration in tenths of a second (3 = 0.3 s).
--   style                 what moves: "popin 80%" (grow from 80%), "slide bottom", "slidevert" ...
-- Undo: delete the require("animations") line in hyprland.lua (Hyprland's defaults return).

-- Curves ----------------------------------------------------------------------
hl.curve("slam",     { type = "bezier", points = { {0.25, 1.0},  {0.3, 1.12} } }) -- fast in, 12% overshoot
hl.curve("trapdoor", { type = "bezier", points = { {0.6, 0.0},   {0.9, 0.4}  } }) -- slow start, accelerating fall
hl.curve("drag",     { type = "bezier", points = { {0.7, 0.0},   {0.2, 1.0}  } }) -- heavy start, firm stop
hl.curve("settle",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}   } }) -- smooth stop, no overshoot
hl.curve("linear",   { type = "bezier", points = { {0, 0},       {1, 1}      } })

-- Everything not listed below
hl.animation({ leaf = "global",        enabled = true, speed = 6,   bezier = "settle" })

-- Windows: slam in, fall through the floor when closed, dragged when moved/resized
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 3.5, bezier = "slam",     style = "popin 80%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 3.5, bezier = "trapdoor", style = "slide bottom" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 4.5, bezier = "drag" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 2.5, bezier = "settle" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 3.5, bezier = "trapdoor" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3,   bezier = "settle" })   -- focus opacity change

-- Workspaces: the old one sinks, the new one is dragged in (vertical, like a trapdoor)
hl.animation({ leaf = "workspaces",    enabled = true, speed = 5,   bezier = "drag",     style = "slidevert" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "slam",    style = "slidevert" })

-- Layers (waybar, rofi, the Quickshell panel, toasts): slide in from their nearest screen
-- edge and slam, slide back out when closed
hl.animation({ leaf = "layersIn",      enabled = true, speed = 3,   bezier = "slam",     style = "slide" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 2.5, bezier = "trapdoor", style = "slide" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 2,   bezier = "settle" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2.5, bezier = "trapdoor" })

-- Border: colour changes ease; "borderangle" + "loop" turns the gradient round and round
-- forever = the gleam (one turn every 8 s). It keeps redrawing the border, so it uses a bit
-- of GPU/battery; to stop it, set enabled = false on the borderangle line.
hl.animation({ leaf = "border",        enabled = true, speed = 4,   bezier = "settle" })
hl.animation({ leaf = "borderangle",   enabled = true, speed = 80,  bezier = "linear",   style = "loop" })

hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 5,   bezier = "settle" })

-- The "YOU DIED" overlay does its own slow fade in QML; don't slide it
hl.layer_rule({
    name    = "no-anim-youdied",
    match   = { namespace = "^elden-youdied$" },
    no_anim = true,
})

-- The Quickshell panel draws its own "grow out of the pill" motion (Panel.qml); don't slide it
hl.layer_rule({
    name    = "no-anim-elden-panel",
    match   = { namespace = "^elden-panel$" },
    no_anim = true,
})

-- The wallpaper transition (WallpaperFx.qml) fades itself in and out over awww
hl.layer_rule({
    name    = "no-anim-elden-wallfx",
    match   = { namespace = "^elden-wallfx$" },
    no_anim = true,
})
-- ...and so does the wallpaper picker (WallpaperPicker.qml)
hl.layer_rule({
    name    = "no-anim-elden-wallpaper",
    match   = { namespace = "^elden-wallpaper$" },
    no_anim = true,
})
