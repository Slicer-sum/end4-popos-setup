hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

-- Replace browser bind on SUPER+W and old end4 wallpaper bind with ML4W wallpaper carousel
hl.unbind("SUPER + W")
hl.unbind("CTRL + SUPER + T")
hl.bind("SUPER + W", hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/ml4w-wallpaper-carousel.sh"), { description = "Shell: Change wallpaper (ML4W)" })
