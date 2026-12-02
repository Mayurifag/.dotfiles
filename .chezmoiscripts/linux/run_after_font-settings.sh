#!/bin/sh

set -eu

echo '[chezmoi] running linux/font-settings'

# Set only font keys; KDE and GTK keep ownership of unrelated desktop settings.
kwriteconfig6 --file kdeglobals --group General --key XftAntialias --type bool true
kwriteconfig6 --file kdeglobals --group General --key XftHintStyle hintfull
kwriteconfig6 --file kdeglobals --group General --key XftSubPixel none
kwriteconfig6 --file kdeglobals --group General --key font 'SF Pro Text,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
kwriteconfig6 --file kdeglobals --group General --key menuFont 'SF Pro Text,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
kwriteconfig6 --file kdeglobals --group General --key smallestReadableFont 'SF Pro Text,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
kwriteconfig6 --file kdeglobals --group General --key toolBarFont 'SF Pro Text,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
kwriteconfig6 --file kdeglobals --group General --key fixed 'JuliaMono Nerd Font Mono,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'

for version in 3.0 4.0; do
  file="${XDG_CONFIG_HOME:-$HOME/.config}/gtk-$version/settings.ini"
  kwriteconfig6 --file "$file" --group Settings --key gtk-font-name 'SF Pro Text 11'
  kwriteconfig6 --file "$file" --group Settings --key gtk-xft-antialias 1
  kwriteconfig6 --file "$file" --group Settings --key gtk-xft-hinting 1
  kwriteconfig6 --file "$file" --group Settings --key gtk-xft-hintstyle hintfull
  kwriteconfig6 --file "$file" --group Settings --key gtk-xft-rgba none
done
