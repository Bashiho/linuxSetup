#!/bin/bash

# This is to be run on a mostly clean install of Archlinux
# Arguments:
# $1 System Type: Options {laptop, desktop}
# $2 Desktop Environment: Options {kde, hypr}
# $3 Japanese Keyboard: Options {y, n}

# Exit on any error
set -e

# Source utility functions
source ./utils.sh

# Update the system first
echo "Updating before setup"
sudo pacman -Syu --noconfirm

echo "Starting installs"

# Install yay AUR helper if not present
if ! command -v yay &> /dev/null; then
  echo "Installing yay"
  sudo pacman -S --needed git base-devel --noconfirm
  git clone https://aur.archlinux.org/yay.git
  cd yay
  echo "building yay"
  makepkg -si --noconfirm
  # Clean up files
  cd ..
  rm -rf yay
else
  echo "yay is already installed"
fi

# First argument determines which kind of system I am trying to set up, laptop vs desktop
if [[ $1 == 'laptop']]; then
	echo "Installing laptop packages"
	# Install packages by category
	echo "Installing utils"
	cat ./packages/laptop/utils.txt | xargs yay -S --needed --noconfirm 
	echo "Installing Game tools"
	cat ./packages/laptop/games.txt | xargs yay -S --needed --noconfirm 

elif [[ $1 = desktop ]]; then
	echo "Installing desktop packages"
	# Install packages by category
	echo "Installing utils"
	cat ./packages/desktop/utils.txt | xargs yay -S --needed --noconfirm
	echo "Installing Game Tools"
	cat ./packages/desktop/games.txt | xargs yay -S --needed --noconfirm 
fi

echo "Installing Generic Packages"
echo "Installing Desktop Setup"
# Second argument determines desktop environment, kde vs hypr
if [[ $2 = kde ]]; then
	echo "Installing KDE"
	cat ./packages/kde.txt | xargs yay -S --needed --noconfirm
elif [[ $2 = hypr ]]; then
	echo "Installing hyprland"
	cat ./packages/hyprland.txt | xargs yay -S --needed --noconfirm
	sudo systemctl enable sddm.service
fi
echo "Installing Dev Tools"
cat ./packages/dev.txt | xargs yay -S --needed --noconfirm
echo "Installing Fonts" 
cat ./packages/fonts.txt | xargs yay -S --needed --noconfirm

# Third argument determines if japanese keyboard is setup or not, y vs n
if [[ $3 = y ]]; then
	echo "Installing packages for Japanese Keyboard Support"
	cat ./packages/japanese.txt | xargs yay -S --needed --noconfirm
	echo "Updating /etc/environment for japanese keyboard"
	echo "GTK_IM_MODULE=fcitx" >> /etc/environment
	echo "QT_IM_MODULE=fcitx" >> /etc/environment
	echo "XMODIFIERS=@im=fcitx" >> /etc/environment
fi

# Install flatpaks, unused rn
# echo "Installing Flatpaks"
# . install-flatpaks.sh

# Download dotfiles repository
echo "Preparing Dotfiles"
mkdir ~/Documents
mkdir ~/Documents/Code
cd ~/Documents/Code/
echo "Cloning repository"
git clone https://github.com/bashiho/dotfiles.git
cd dotfiles/
# Some are not used anymore, can always remove them (alacritty, tofi, wezterm)
echo "Stowing files"
cat ~/linuxsetup/packages/stow.txt | xargs stow -vt ~ 
# If using hyprland, stows waybar config
if [[ $2 = hypr ]]; then
	echo "Stowing Waybar Config"
	stow -vt ~ waybar
fi

echo "Cleaning up linuxsetup files"
cd ~
rm -rf linuxsetup

echo "Setup complete, please reboot (rebooting twice can fix some problems)"
