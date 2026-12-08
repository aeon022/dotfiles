#!/bin/sh
# Theme umschalten: theme.sh [name]. Ein Theme = themes/<name>-{dark,light,font}.conf
cd "$(dirname "$0")" || exit 1
names=$(ls themes/*-dark.conf | sed 's|themes/||; s|-dark\.conf$||')
name=$1
if [ -z "$name" ]; then
  echo "$names" | nl
  printf 'Nummer (Enter = abbrechen): '; read -r n
  case $n in ''|*[!0-9]*) exit 0;; esac
  name=$(echo "$names" | sed -n "${n}p")
  [ -n "$name" ] || exit 0
fi
echo "$names" | grep -qxF -- "$name" || { echo "Unbekannt: $name. Vorhanden:" $names >&2; exit 1; }
# Die *.auto.conf haben in kitty Vorrang vor current-theme.conf, deshalb alle ersetzen.
cp "themes/$name-dark.conf" current-theme.conf
cp "themes/$name-dark.conf" dark-theme.auto.conf
cp "themes/$name-dark.conf" no-preference-theme.auto.conf
cp "themes/$name-light.conf" light-theme.auto.conf
cp "themes/$name-font.conf" current-font.conf
[ -z "$KITTY_PID" ] || kill -USR1 "$KITTY_PID"   # kitty liest die Konfiguration neu
echo "Theme: $name"
