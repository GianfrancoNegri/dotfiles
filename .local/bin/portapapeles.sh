#!/bin/bash
rofi -no-config \
  -modi "clipboard:greenclip print" \
  -show clipboard \
  -run-command '{cmd}' \
  -p "  Portapapeles" \
  -theme ~/.config/rofi/launcher.rasi \
  -theme-str 'listview { columns: 1; lines: 8; } element { orientation: horizontal; } element-text { horizontal-align: 0.0; }'
