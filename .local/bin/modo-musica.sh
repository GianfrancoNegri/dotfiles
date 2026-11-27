#!/bin/bash
i3-msg "workspace number 5" >/dev/null
kitty --title "Spotatui" -e spotatui &
sleep 0.4
i3-msg "split vertical" >/dev/null
kitty --title "Cava" -e cava &
sleep 0.4
i3-msg "resize shrink height 25 px or 25 ppt" >/dev/null
