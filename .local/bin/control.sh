#!/bin/bash

# Iconos FontAwesome estándar
ICO_AUDIO=$'\uf028'
ICO_BRIGHT=$'\uf185'
ICO_BT=$'\uf294'
ICO_WIFI=$'\uf1eb'
ICO_ETH=$'\uf0e8'
ICO_BACK=$'\uf060'
ICO_OK=$'\uf00c'
ICO_MUTE=$'\uf026'
ICO_LOCK=$'\uf023'
ICO_MOON=$'\uf186'
ICO_PLUS=$'\uf067'
ICO_MINUS=$'\uf068'

# Función para dibujar barra visual tipo slider: barra_slider <porcentaje>
barra_slider() {
    local pct=$1
    [ "$pct" -gt 100 ] && pct=100
    [ "$pct" -lt 0 ] && pct=0
    local llenos=$((pct / 5))
    local vacios=$((20 - llenos))
    local barra=""
    for ((i=0; i<llenos; i++)); do barra+="━"; done
    barra+="●"
    for ((i=0; i<vacios; i++)); do barra+="─"; done
    printf "%s %3d%%" "$barra" "$pct"
}

# --- ESTILO 1: CÁPSULA DE 5 BOTONES MORADOS CENTRADOS ---
rofi_iconos() {
    printf "%s\n%s\n%s\n%s\n%s" "$ICO_AUDIO" "$ICO_BRIGHT" "$ICO_BT" "$ICO_WIFI" "$ICO_ETH" | rofi -no-config -dmenu -i -p "Control" -theme-str '
        configuration { location: 0; }
        * {
            bg: #161320;
            card: #2a1f3d;
            purple: #cba6f7;
            normal-background: @card;
            alternate-normal-background: @card;
            normal-foreground: #ffffff;
            alternate-normal-foreground: #ffffff;
            selected-normal-background: @purple;
            selected-normal-foreground: #161320;
            background-color: transparent;
        }
        window {
            background-color: @bg;
            border: 2px solid;
            border-color: @purple;
            border-radius: 36px;
            width: 560px;
        }
        mainbox {
            children: [ listview ];
            padding: 24px 26px;
        }
        listview {
            layout: vertical;
            columns: 5;
            lines: 1;
            spacing: 16px;
            fixed-height: true;
            fixed-columns: true;
        }
        element {
            border: 1px solid;
            border-color: #463566;
            border-radius: 22px;
            padding: 18px 0px;
        }
        element selected {
            border-color: @purple;
        }
        element-text {
            font: "JetBrainsMono Nerd Font Mono 24";
            expand: true;
            horizontal-align: 0.5;
            vertical-align: 0.5;
        }
    '
}

# --- ESTILO 2: SUBMENÚS MORADOS ---
rofi_menu() {
    rofi -no-config -dmenu -i -p "$1" -theme-str '
        * {
            bg: #161320;
            card: #2a1f3d;
            accent: #cba6f7;
            normal-background: @card;
            alternate-normal-background: @card;
            normal-foreground: #ffffff;
            alternate-normal-foreground: #ffffff;
            selected-normal-background: @accent;
            selected-normal-foreground: #161320;
            background-color: transparent;
        }
        window {
            location: center;
            anchor: center;
            width: 460px;
            background-color: @bg;
            border: 2px solid;
            border-color: @accent;
            border-radius: 20px;
            padding: 18px;
        }
        mainbox { children: [ inputbar, listview ]; spacing: 12px; }
        inputbar {
            background-color: @card;
            border-radius: 12px;
            padding: 10px 14px;
            children: [ prompt, entry ];
            spacing: 10px;
        }
        prompt { text-color: @accent; }
        entry { text-color: #ffffff; placeholder: "Filtrar..."; placeholder-color: #9e8ab8; }
        listview { lines: 7; columns: 1; spacing: 8px; dynamic: true; }
        element { padding: 10px 14px; border-radius: 12px; }
    '
}

# --- 1. AUDIO (CON SLIDER VISUAL) ---
menu_audio() {
    while true; do
        VOL=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -o '[0-9]\+%' | head -n1 | tr -d '%')
        [ -z "$VOL" ] && VOL=50
        SLIDER=$(barra_slider "$VOL")

        MUTE_STATE=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}')
        [ "$MUTE_STATE" = "yes" ] && MUTE_TXT="$ICO_AUDIO  Activar sonido (Desmutear)" || MUTE_TXT="$ICO_MUTE  Silenciar sonido (Mutear)"

        SINKS=$(pactl -f json list sinks 2>/dev/null | python3 -c "
import sys, json
for s in json.load(sys.stdin):
    print(f\"{s['name']}|{s['description']}\")
" 2>/dev/null)
        [ -z "$SINKS" ] && SINKS=$(pactl list short sinks 2>/dev/null | awk '{print $2 "|" $2}')

        DEFAULT_SINK=$(pactl get-default-sink 2>/dev/null)
        LISTA="$ICO_BACK  Volver\n$SLIDER\n$ICO_PLUS  Subir volumen (+10%)\n$ICO_MINUS  Bajar volumen (-10%)\n$MUTE_TXT"
        while IFS='|' read -r name desc; do
            [ -z "$name" ] && continue
            if [ "$name" = "$DEFAULT_SINK" ]; then
                LISTA="$LISTA\n$ICO_OK  $desc [$name]"
            else
                LISTA="$LISTA\n$ICO_AUDIO  $desc [$name]"
            fi
        done <<< "$SINKS"

        ELECCION=$(printf "%b" "$LISTA" | rofi_menu "$ICO_AUDIO  Volumen ($VOL%)")
        [ -z "$ELECCION" ] && exit 0
        [[ "$ELECCION" == *"Volver"* ]] && return

        if [[ "$ELECCION" == *"Subir volumen"* ]]; then
            pactl set-sink-volume @DEFAULT_SINK@ +10%
        elif [[ "$ELECCION" == *"Bajar volumen"* ]]; then
            pactl set-sink-volume @DEFAULT_SINK@ -10%
        elif [[ "$ELECCION" == *"●"* ]]; then
            # Si das Enter directo sobre el slider, permite escribir un número exacto (0-100)
            NUEVO=$(rofi -no-config -dmenu -p "$ICO_AUDIO  Porcentaje (0-100)" -theme-str '
                window { width: 320px; background-color: #161320; border: 2px solid; border-color: #cba6f7; border-radius: 16px; padding: 14px; }
                mainbox { children: [ inputbar ]; }
                inputbar { background-color: #241b35; border-radius: 10px; padding: 10px; children: [ prompt, entry ]; spacing: 8px; }
                prompt { text-color: #cba6f7; }
                entry { text-color: #e2d5f8; }
            ')
            [[ "$NUEVO" =~ ^[0-9]+$ ]] && pactl set-sink-volume @DEFAULT_SINK@ "${NUEVO}%"
        elif [[ "$ELECCION" == *"Mutear"* || "$ELECCION" == *"Desmutear"* ]]; then
            pactl set-sink-mute @DEFAULT_SINK@ toggle
        else
            SINK_NAME=$(echo "$ELECCION" | sed -n 's/.*\[\(.*\)\].*/\1/p')
            [ -n "$SINK_NAME" ] && pactl set-default-sink "$SINK_NAME"
        fi
    done
}

# --- 2. BRILLO Y LUZ AMARILLA (REDSHIFT) ---
menu_brillo() {
    while true; do
        MAX_B=$(brightnessctl max 2>/dev/null)
        CUR_B=$(brightnessctl get 2>/dev/null)
        if [ -n "$MAX_B" ] && [ "$MAX_B" -gt 0 ]; then
            PCT=$((CUR_B * 100 / MAX_B))
        else
            PCT=100
        fi
        SLIDER=$(barra_slider "$PCT")

        # Verificar estado de luz amarilla (usamos un archivo bandera ligero sin dejar procesos abiertos)
        if [ -f /tmp/redshift_activo ]; then
            RED_TXT="$ICO_MOON  Luz Amarilla: ACTIVADA (Apagar)"
        else
            RED_TXT="$ICO_MOON  Luz Amarilla: APAGADA (Activar)"
        fi

        LISTA="$ICO_BACK  Volver\n$SLIDER\n$ICO_PLUS  Subir brillo (+10%)\n$ICO_MINUS  Bajar brillo (-10%)\n$RED_TXT"

        ELECCION=$(printf "%b" "$LISTA" | rofi_menu "$ICO_BRIGHT  Brillo ($PCT%)")
        [ -z "$ELECCION" ] && exit 0
        [[ "$ELECCION" == *"Volver"* ]] && return

        if [[ "$ELECCION" == *"Subir brillo"* ]]; then
            brightnessctl set +10% >/dev/null
        elif [[ "$ELECCION" == *"Bajar brillo"* ]]; then
            brightnessctl set 10%- >/dev/null
        elif [[ "$ELECCION" == *"●"* ]]; then
            NUEVO=$(rofi -no-config -dmenu -p "$ICO_BRIGHT  Brillo (10-100)" -theme-str '
                window { width: 320px; background-color: #161320; border: 2px solid; border-color: #cba6f7; border-radius: 16px; padding: 14px; }
                mainbox { children: [ inputbar ]; }
                inputbar { background-color: #241b35; border-radius: 10px; padding: 10px; children: [ prompt, entry ]; spacing: 8px; }
                prompt { text-color: #cba6f7; }
                entry { text-color: #e2d5f8; }
            ')
            [[ "$NUEVO" =~ ^[0-9]+$ ]] && brightnessctl set "${NUEVO}%" >/dev/null
        elif [[ "$ELECCION" == *"Luz Amarilla"* ]]; then
            if [ -f /tmp/redshift_activo ]; then
                redshift -x >/dev/null 2>&1
                rm -f /tmp/redshift_activo
            else
                redshift -O 3800 >/dev/null 2>&1
                touch /tmp/redshift_activo
            fi
        fi
    done
}

# --- 3. BLUETOOTH ---
menu_bluetooth() {
    while true; do
        ESTADO=$(bluetoothctl show 2>/dev/null | grep "Powered:" | awk '{print $2}')
        if [ "$ESTADO" = "yes" ]; then
            TOGGLE="$ICO_BT  Apagar Bluetooth"
            DISPOSITIVOS=$(bluetoothctl devices Paired 2>/dev/null | while read -r _ mac nombre; do
                CONECTADO=$(bluetoothctl info "$mac" 2>/dev/null | grep "Connected:" | awk '{print $2}')
                if [ "$CONECTADO" = "yes" ]; then
                    echo "$ICO_OK  $nombre (Conectado) [$mac]"
                else
                    echo "$ICO_BT  $nombre [$mac]"
                fi
            done)
        else
            TOGGLE="$ICO_BT  Encender Bluetooth"
            DISPOSITIVOS=""
        fi

        LISTA="$ICO_BACK  Volver\n$TOGGLE"
        [ -n "$DISPOSITIVOS" ] && LISTA="$LISTA\n$DISPOSITIVOS"

        ELECCION=$(printf "%b" "$LISTA" | rofi_menu "$ICO_BT  Bluetooth")
        [ -z "$ELECCION" ] && exit 0
        [[ "$ELECCION" == *"Volver"* ]] && return

        if [[ "$ELECCION" == *"Apagar Bluetooth"* ]]; then
            bluetoothctl power off
        elif [[ "$ELECCION" == *"Encender Bluetooth"* ]]; then
            bluetoothctl power on
            sleep 1
        else
            MAC=$(echo "$ELECCION" | sed -n 's/.*\[\(.*\)\].*/\1/p')
            if [[ "$ELECCION" == *"(Conectado)"* ]]; then
                bluetoothctl disconnect "$MAC"
            else
                bluetoothctl connect "$MAC"
            fi
        fi
    done
}

# --- 4. WI-FI ---
menu_wifi() {
while true; do
WIFI_STATE=$(nmcli radio wifi 2>/dev/null)
if [ "$WIFI_STATE" = "enabled" ]; then
TOGGLE="$ICO_WIFI Apagar Wi-Fi"
REDES=$(nmcli -t -f ACTIVE,SSID,SIGNAL dev wifi list 2>/dev/null | awk -F: -v ok="$ICO_OK" -v wf="$ICO_WIFI" '$2 != "" {
icon = ($1 == "yes") ? ok : wf;
print icon " " $2 " (" $3 "%)"
}' | sort -u)
else
TOGGLE="$ICO_WIFI Encender Wi-Fi"
REDES=""
fi
LISTA="$ICO_BACK Volver\n$TOGGLE"
[ -n "$REDES" ] && LISTA="$LISTA\n$REDES"
ELECCION=$(printf "%b" "$LISTA" | rofi_menu "$ICO_WIFI Wi-Fi")
[ -z "$ELECCION" ] && exit 0
[[ "$ELECCION" == "Volver" ]] && return
if [[ "$ELECCION" == "Apagar Wi-Fi" ]]; then
nmcli radio wifi off
elif [[ "$ELECCION" == "Encender Wi-Fi" ]]; then
nmcli radio wifi on
sleep 2
else
SSID=$(echo "$ELECCION" | sed -E 's/^[^ ]+ (.*)
⁠$/\1/')
if ! nmcli dev wifi connect "$SSID" 2>/dev/null; then
PASS=$(rofi -no-config -dmenu -password -p "$ICO_LOCK Clave para $SSID" -theme-str '
window { width: 380px; background-color: #161320; border: 2px solid; border-color: #cba6f7; border-radius: 18px; padding: 15px; }
mainbox { children: [ inputbar ]; }
inputbar { background-color: #241b35; border-radius: 12px; padding: 10px; children: [ prompt, entry ]; spacing: 8px; }
prompt { text-color: #cba6f7; }
entry { text-color: #e2d5f8; }
')
[ -n "$PASS" ] && nmcli dev wifi connect "$SSID" password "$PASS"
fi
fi
done
}
--- 5. ETHERNET ---
menu_ethernet() {
while true; do
ETH_INFO=$(nmcli -t -f DEVICE,TYPE,STATE,CONNECTION dev 2>/dev/null | awk -F: '$2 == "ethernet" {print $1 "|" $3 "|" $4}')
LISTA="$ICO_BACK Volver"
while IFS='|' read -r dev state conn; do
[ -z "$dev" ] && continue
if [ "$state" = "connected" ]; then
LISTA="$LISTA\n$ICO_ETH $dev: Conectado ($conn) — [Desconectar]"
else
LISTA="$LISTA\n$ICO_ETH $dev: Desconectado — [Conectar]"
fi
done <<< "$ETH_INFO"
ELECCION=$(printf "%b" "$LISTA" | rofi_menu "$ICO_ETH Ethernet")
[ -z "$ELECCION" ] && exit 0
[[ "$ELECCION" == "Volver" ]] && return
DEV=$(echo "$ELECCION" | awk '{print $2}' | tr -d ':')
if [[ "$ELECCION" == "[Desconectar]" ]]; then
nmcli dev disconnect "$DEV"
elif [[ "$ELECCION" == "[Conectar]" ]]; then
nmcli dev connect "$DEV"
fi
done
}
--- BUCLE PRINCIPAL ---
while true; do
ICONO=$(rofi_iconos)
[ -z "$ICONO" ] && exit 0
case "$ICONO" in
"$ICO_AUDIO") menu_audio ;;
"$ICO_BRIGHT") menu_brillo ;;
"$ICO_BT") menu_bluetooth ;;
"$ICO_WIFI") menu_wifi ;;
"$ICO_ETH") menu_ethernet ;;
esac
done
