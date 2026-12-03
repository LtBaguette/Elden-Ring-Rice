-- Elden Ring rice - Golden theme (warm gold leads, Erdtree amber and ember accents).
-- Keep palette.lua, palette.css and kitty-colors.conf of this theme in sync.
-- Programs read ~/.config/elden-theme/current/ ; switch with: elden-theme <name>

local p = {
    name = "golden",
    bg           = "#0f0b08",
    surface      = "#1c140e",
    surface_hi   = "#2a1f15",
    border       = "#43301c",
    fg           = "#ecdcbc",
    fg_dim       = "#ab9a7c",
    primary      = "#c9a227",
    primary_hi   = "#f0c75e",
    primary_dark = "#8a6d1f",
    accent       = "#d9822b",
    accent2      = "#b5541f",
    red          = "#9e2b25",
    red_hi       = "#c94a3c",
    green        = "#8a9a4f",
    green_hi     = "#a6b865",
    blue         = "#6a87a8",
    blue_hi      = "#8aa6c6",
    magenta      = "#9a4a5e",
    magenta_hi   = "#bf6a80",
    cyan         = "#6a9e92",
    cyan_hi      = "#8cbfb2",
    gold         = "#c9a227",
    gold_hi      = "#f0c75e",
    black_hi     = "#5e4a35",
    -- Scarlet rot: fixed (same in every theme), for things that are always rot-coloured
    rot          = "#b3302e",
    rot_hi       = "#d04a3a",
    rot_dark     = "#7a1f2b",
}

-- Hyprland colour string, e.g. p.hypr("primary", "ee") -> "rgba(c9a227ee)"
function p.hypr(key, alpha)
    return "rgba(" .. p[key]:sub(2) .. (alpha or "ff") .. ")"
end

return p
