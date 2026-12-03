-- Elden Ring rice - Scarlet Rot theme (scarlet rot leads, tarnished gold accents).
-- Keep palette.lua, palette.css and kitty-colors.conf of this theme in sync.
-- Programs read ~/.config/elden-theme/current/ ; switch with: elden-theme <name>

local p = {
    name = "scarlet-rot",
    bg           = "#0d0b0b",
    surface      = "#191514",
    surface_hi   = "#251f1c",
    border       = "#3b302a",
    fg           = "#e6dac4",
    fg_dim       = "#a89b84",
    primary      = "#b3302e",
    primary_hi   = "#d04a3a",
    primary_dark = "#7a1f2b",
    accent       = "#c9a227",
    accent2      = "#8a6d1f",
    red          = "#b3302e",
    red_hi       = "#e05a48",
    green        = "#7d8f4e",
    green_hi     = "#9aad62",
    blue         = "#5e7fa6",
    blue_hi      = "#7f9fc4",
    magenta      = "#8a3a5c",
    magenta_hi   = "#b05a7e",
    cyan         = "#5f9890",
    cyan_hi      = "#82b8ae",
    gold         = "#c9a227",
    gold_hi      = "#e8c766",
    black_hi     = "#5c4d40",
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
