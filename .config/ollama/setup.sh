#!/bin/sh
# Ollama einrichten und die Modelle aus models.txt laden. Beliebig oft ausführbar.
# Nicht in die Dotfiles gehört ~/.ollama (privater Schlüssel, Modelle).
set -eu
dir=$(cd "$(dirname "$0")" && pwd)
command -v ollama >/dev/null 2>&1 || brew install ollama
brew services start ollama
n=0
until curl -fs http://localhost:11434 >/dev/null 2>&1; do
  n=$((n + 1))
  # brew meldet manchmal Erfolg, ohne dass launchd den Dienst startet.
  if [ "$n" -eq 5 ]; then
    # Der Dienstname hängt von der Homebrew-Version ab.
    launchctl kickstart -kp "gui/$(id -u)/sh.brew.ollama" 2>/dev/null ||
      launchctl kickstart -kp "gui/$(id -u)/homebrew.mxcl.ollama" || true
  fi
  [ "$n" -ge 30 ] && { echo "Ollama antwortet nicht auf Port 11434." >&2; exit 1; }
  sleep 1
done
sed 's/#.*//' "$dir/models.txt" | while read -r model _; do
  if [ -n "$model" ]; then ollama pull "$model" </dev/null; fi
done
ollama list
