#!/bin/bash
playerctl -p spotatui metadata --format '{{status}}|{{artist}} - {{title}}' --follow 2>/dev/null | while IFS='|' read -r status info; do
    if [ "$status" = "Playing" ]; then
        echo "${info:0:42}"
    elif [ "$status" = "Paused" ]; then
        echo " ${info:0:40}"
    else
        echo "Sin música"
    fi
done
