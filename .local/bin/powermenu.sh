#!/bin/bash

# Iconos (Nerd Font)
lock=""
logout=""
sleep=""
reboot=""
shutdown=""

# Abrir menú en Rofi
selected_option=$(printf "%s\n%s\n%s\n%s\n%s" "$lock" "$logout" "$sleep" "$reboot" "$shutdown" | rofi -no-config -dmenu -i -p "Power" -theme "$HOME/.config/rofi/powermenu.rasi")

# Ejecutar acción según lo elegido
case "$selected_option" in
    "$lock")
        ~/.local/bin/bloquear.sh
        ;;
    "$logout")
        i3-msg exit
        ;;
    "$sleep")
        systemctl suspend
        ;;
    "$reboot")
        systemctl reboot
        ;;
    "$shutdown")
        systemctl poweroff
        ;;
esac
