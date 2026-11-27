#!/bin/bash

FONDO="/home/gian/Imágenes/Wallpapers/Morados/1394991.png"

i3lock \
  -i "$FONDO" \
  -F \
  --insidever-color=241b35cc \
  --ringver-color=cba6f7ff \
  --insidewrong-color=241b35cc \
  --ringwrong-color=f38ba8ff \
  --inside-color=241b35cc \
  --ring-color=3b2d54ff \
  --line-color=00000000 \
  --separator-color=00000000 \
  --verif-color=ffffffff \
  --wrong-color=f38ba8ff \
  --time-color=ffffffff \
  --date-color=cba6f7ff \
  --keyhl-color=cba6f7ff \
  --bshl-color=f38ba8ff \
  --clock \
  --indicator \
  --time-str="%H:%M" \
  --date-str="%d / %m / %Y" \
  --verif-text="Verificando..." \
  --wrong-text="Incorrecto" \
  --noinput-text="" \
  --radius=110 \
  --ring-width=7 \
  --time-size=36 \
  --date-size=14
