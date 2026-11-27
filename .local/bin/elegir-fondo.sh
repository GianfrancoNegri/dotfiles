#!/bin/bash

BASE_DIR="/home/gian/Imágenes/Wallpapers"
TEMA="$HOME/.config/rofi/wallpaper-grid.rasi"
OPCIONES="    Oscuros\n    Morados\n    Azules\n    Rojos\n    Claros\n    Otros"

while true; do
    # 1. Menú de categorías
    CATEGORIA_RAW=$(printf "%b" "$OPCIONES" | rofi -no-config -dmenu -i -p "    Categoría" -theme "$TEMA" -theme-str '
        window { width: 340px; }
        listview { columns: 1; lines: 6; spacing: 8px; }
        element { orientation: horizontal; padding: 10px 14px; }
        element-icon { size: 0px; }
        element-text { horizontal-align: 0.0; }
    ')

    [ -z "$CATEGORIA_RAW" ] && exit 0

    CATEGORIA="${CATEGORIA_RAW##* }"
    BUSCAR_EN="$BASE_DIR/$CATEGORIA"

    # 2. Cuadrícula limpia + botón minúsculo arriba a la derecha (Alt+Left o clic)
    SELECCION=$(find "$BUSCAR_EN" -maxdepth 1 -type f | grep -iE '\.(jpg|jpeg|png|webp|bmp)$' | sort | while IFS= read -r img; do
        nombre=$(basename "$img")
        printf "%s\0icon\x1f%s\n" "$nombre" "$img"
    done | rofi -no-config -dmenu -i -show-icons -p "    $CATEGORIA" \
        -kb-custom-1 "Alt+Left" \
        -theme "$TEMA" \
        -theme-str '
            mainbox { children: [ topbar, listview ]; spacing: 15px; }
            topbar { orientation: horizontal; children: [ inputbar, btn-volver ]; spacing: 10px; expand: false; }
            inputbar { expand: true; }
            btn-volver {
                expand: false;
                background-color: #1e1e2e;
                text-color: #cba6f7;
                border: 1px solid;
                border-color: #cba6f7;
                border-radius: 10px;
                padding: 10px 14px;
                content: " Volver";
                vertical-align: 0.5;
                horizontal-align: 0.5;
            }
        ')

    CODIGO_SALIDA=$?

    # Código 10 = presionaste Alt+Left -> Volver atrás
    if [ $CODIGO_SALIDA -eq 10 ]; then
        continue
    fi

    # Si presionaste Escape (código 1) o quedó vacío -> Salir
    [ -z "$SELECCION" ] && exit 0

    # 3. Aplicar fondo y colores
    feh --bg-fill "$BUSCAR_EN/$SELECCION"
    wal -n -i "$BUSCAR_EN/$SELECCION"
    break
done
