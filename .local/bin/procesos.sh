#!/bin/bash

ICO_KILL=$'\uf057'
ICO_FORCE=$'\uf0e7'
ICO_BACK=$'\uf060'
ICO_APP=$'\uf2db'

rofi_proc() {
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
            width: 520px;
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
        entry { text-color: #ffffff; placeholder: "Buscar proceso (ej. vesktop, firefox)..."; placeholder-color: #9e8ab8; }
        listview { lines: 8; columns: 1; spacing: 8px; dynamic: true; }
        element { padding: 10px 14px; border-radius: 12px; }
    '
}

while true; do
    LISTA=$(ps -u "$USER" -o pid=,rss=,comm= --sort=-rss | awk '
        $3 !~ /^(ps|awk|rofi|bash|sh|eww|i3|Xorg|dbus-daemon|systemd|pipewire|wireplumber|dunst)$/ {
            mb = int($2 / 1024);
            if (mb >= 1) printf "%s  %-22s %4d MB  [PID:%s]\n", "'"$ICO_APP"'", $3, mb, $1
        }
    ' | head -n 25)

    [ -z "$LISTA" ] && LISTA="$ICO_APP  Sin procesos pesados activos"

    ELECCION=$(printf "%b" "$LISTA" | rofi_proc "$ICO_APP  Procesos activos (RAM)")
    [ -z "$ELECCION" ] && exit 0
    [[ "$ELECCION" == *"Sin procesos"* ]] && exit 0

    PID=$(echo "$ELECCION" | sed -n 's/.*\[PID:\([0-9]*\)\].*/\1/p')
    NOMBRE=$(echo "$ELECCION" | awk '{print $2}')

    ACCION=$(printf "%s  Volver\n%s  Cerrar proceso (%s)\n%s  Forzar cierre (Kill -9)" \
        "$ICO_BACK" "$ICO_KILL" "$NOMBRE" "$ICO_FORCE" | rofi_proc "$NOMBRE (PID $PID)")

    [ -z "$ACCION" ] && exit 0
    [[ "$ACCION" == *"Volver"* ]] && continue

    if [[ "$ACCION" == *"Forzar cierre"* ]]; then
        kill -9 "$PID" 2>/dev/null
        notify-send "Proceso eliminado" "Se forzó el cierre de $NOMBRE (PID $PID)"
        sleep 0.3
    elif [[ "$ACCION" == *"Cerrar proceso"* ]]; then
        kill "$PID" 2>/dev/null
        notify-send "Señal enviada" "Cerrando $NOMBRE (PID $PID)"
        sleep 0.5
    fi
done
