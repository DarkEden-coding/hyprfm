#!/usr/bin/env bash
# Makes Papirus-Dark overlay icon themes with recoloured folders, used only by
# HyprFM (config icon_theme), so other apps keep their icon theme.
# Papirus-Ember: orange folders. Papirus-Pastel: Papirus pink, recoloured to
# the bar's soft pastel pink (copies, not links).
set -euo pipefail
src=/usr/share/icons/Papirus
dest="${XDG_DATA_HOME:-$HOME/.local/share}/icons"
make() {
  local name="$1" color="$2" recolor="${3:-}" out="$dest/$1"
  rm -rf "$out"; mkdir -p "$out"
  sed -e "s/^Name=.*/Name=$name/" -e "s/^Inherits=.*/Inherits=Papirus-Dark,breeze-dark,hicolor/" \
    /usr/share/icons/Papirus-Dark/index.theme > "$out/index.theme"
  for dir in "$src"/*/places; do
    local rel="${dir#"$src"/}"
    mkdir -p "$out/$rel"
    # Every link whose chain ends at a blue icon (folder.svg, and aliases
    # like folder-desktop.svg -> user-desktop.svg -> user-blue-desktop.svg).
    for link in "$dir"/*.svg; do
      [ -L "$link" ] || continue
      case "$(basename "$link")" in *-blue-*|*-blue.svg) continue ;; esac
      local target; target="$(basename "$(readlink -f "$link")")"
      case "$target" in *-blue-*|*-blue.svg) ;; *) continue ;; esac
      local file="${target/-blue-/-$color-}"
      file="$dir/${file/-blue.svg/-$color.svg}"
      [ -f "$file" ] || continue
      if [ -n "$recolor" ]; then
        sed "$recolor" "$file" > "$out/$rel/$(basename "$link")"
      else
        ln -s "$file" "$out/$rel/$(basename "$link")"
      fi
    done
  done
}
make Papirus-Ember orange
make Papirus-Pastel pink "s/#ec407a/#e49ac4/gI; s/#f06292/#f7b5d6/gI; s/#542233/#5a3150/gI"
gtk-update-icon-cache -q "$dest/Papirus-Ember" 2>/dev/null || true
gtk-update-icon-cache -q "$dest/Papirus-Pastel" 2>/dev/null || true
