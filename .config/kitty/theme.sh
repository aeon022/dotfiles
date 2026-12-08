#!/bin/sh
# Theme umschalten: theme.sh [name], ohne Name ein Menü. Ein Theme = themes/<name>-{dark,light,font}.conf
cd "$(dirname "$0")" || exit 1
names=$(ls themes/*-dark.conf | sed 's|themes/||; s|-dark\.conf$||')

apply() {
  echo "$names" | grep -qxF -- "$1" || { echo "Unbekannt: $1. Vorhanden:" $names >&2; return 1; }
  # Die *.auto.conf haben in kitty Vorrang vor current-theme.conf, deshalb alle ersetzen.
  cp "themes/$1-dark.conf" current-theme.conf
  cp "themes/$1-dark.conf" dark-theme.auto.conf
  cp "themes/$1-dark.conf" no-preference-theme.auto.conf
  cp "themes/$1-light.conf" light-theme.auto.conf
  cp "themes/$1-font.conf" current-font.conf
  [ -z "$KITTY_PID" ] || kill -USR1 "$KITTY_PID"   # kitty liest die Konfiguration neu
}

# Farbfelder eines Themes in seinen eigenen Farben (24-bit)
swatch() {
  f="themes/$1-dark.conf"
  rgb() { h=$(awk -v k="$1" '$1==k {print substr($2,2); exit}' "$f"); printf '%d;%d;%d' "0x$(echo "$h" | cut -c1-2)" "0x$(echo "$h" | cut -c3-4)" "0x$(echo "$h" | cut -c5-6)"; }
  printf '\033[48;2;%sm' "$(rgb background)"
  for c in foreground cursor color1 color2 color3 color5; do printf ' \033[38;2;%sm●' "$(rgb $c)"; done
  printf ' \033[0m'
}

if [ -n "$1" ]; then apply "$1" && echo "Theme: $1"; exit; fi

# Menü: bleibt offen, damit man sich durchprobieren kann
list=$(i=0; for n in $names; do i=$((i+1)); printf '%2d  %-12s %s' $i "$n" "$(swatch "$n")"; [ $((i % 2)) = 0 ] && echo || printf '     '; done)
now=
while :; do
  printf '\033[H\033[2J%s\n\n' "$list"
  [ -z "$now" ] || printf 'Aktiv: %s\n' "$now"
  printf 'Nummer oder Name (Enter = fertig): '; read -r n || break
  case $n in
    '') break;;
    *[!0-9]*) name=$n;;
    *) name=$(echo "$names" | sed -n "${n}p");;
  esac
  [ -n "$name" ] && apply "$name" 2>/dev/null && now=$name
done
