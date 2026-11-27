#!/usr/bin/env bash
set -euo pipefail

echo "==> Applying macOS preferences..."

# --- Appearance ---
defaults write -g AppleInterfaceStyle -string "Dark"

# --- Keyboard ---
# Fast key repeat & short initial delay
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
# Disable press-and-hold accent menu so keys repeat (great for Vim/Neovim)
defaults write -g ApplePressAndHoldEnabled -bool false

# Swap Caps Lock <-> Control (built-in keyboard)
defaults -currentHost write -g com.apple.keyboard.modifiermapping.0-0-0 -array \
  '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771129</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771300</integer></dict>' \
  '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771300</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771129</integer></dict>' \
  '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771296</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771129</integer></dict>'

# --- Trackpad ---
# Tracking speed (1.5)
defaults write -g com.apple.trackpad.scaling -float 1.5
# Tap to click
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write -g com.apple.mouse.tapBehavior -int 1
# Light click threshold
defaults write com.apple.AppleMultitouchTrackpad FirstClickThreshold -int 0

# --- Dock ---
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-time-modifier -float 0
defaults write com.apple.dock orientation -string "left"
defaults write com.apple.dock tilesize -int 43
defaults write com.apple.dock show-recents -bool false
# Group windows by application in Mission Control (recommended for AeroSpace)
defaults write com.apple.dock expose-group-apps -bool true

# --- Finder ---
defaults write -g AppleShowAllExtensions -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# Apply Dock & Finder changes immediately
killall Dock Finder 2>/dev/null || true

echo "Done! Log out and log back in (or restart) for all keyboard/trackpad settings to take effect."
