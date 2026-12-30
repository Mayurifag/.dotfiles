#!/bin/sh

set -eu

echo "[chezmoi] running macos/setup-trueclose"

defaults write com.trueclose.app isPaused -bool false
defaults write com.trueclose.app delaySeconds -float 2
defaults write com.trueclose.app hideMenuBarIcon -bool true
defaults write com.trueclose.app filterMode -string blacklist
defaults write com.trueclose.app blacklistAppList -array \
  com.apple.finder \
  com.apple.systempreferences \
  com.apple.ActivityMonitor \
  com.apple.AppStore \
  com.apple.DiskUtility \
  com.vicinaehq.Vicinae \
  org.pqrs.Karabiner-Elements.Settings \
  org.qbittorrent.qBittorrent \
  com.googlecode.iterm2 \
  one.ayugram.AyuGramDesktop \
  dev.kdrag0n.MacVirt \
  eu.opencloud.desktop \
  org.m0k.transmission \
  com.lwouis.alt-tab-macos \
  com.federicoterzi.espanso \
  org.localsend.localsendApp \
  mega.mac \
  org.keepassxc.keepassxc \
  com.steipete.codexbar

if [ -d /Applications/TrueClose.app ]; then
  domain="gui/$(id -u)"
  if launchctl print "$domain/local.trueclose-login" >/dev/null 2>&1; then
    launchctl bootout "$domain/local.trueclose-login"
  fi
  if pgrep -x TrueClose >/dev/null; then
    killall TrueClose
  fi
  launchctl bootstrap "$domain" "$HOME/Library/LaunchAgents/local.trueclose-login.plist"
fi
