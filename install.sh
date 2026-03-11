#!/bin/bash
# can-lock SDDM Theme Installer

THEME_NAME="can-lock"
THEME_DIR="/usr/share/sddm/themes/$THEME_NAME"
SDDM_CONF="/etc/sddm.conf"

echo "Installing $THEME_NAME..."

# Theme klasörünü kopyala
sudo mkdir -p "$THEME_DIR"
sudo cp -r ./* "$THEME_DIR/"

# SDDM config
if grep -q "\[Theme\]" "$SDDM_CONF" 2>/dev/null; then
    sudo sed -i "s/^Current=.*/Current=$THEME_NAME/" "$SDDM_CONF"
else
    echo -e "\n[Theme]\nCurrent=$THEME_NAME" | sudo tee -a "$SDDM_CONF"
fi

# Qt6 multimedia (Arch tabanlı)
if command -v pacman &>/dev/null; then
    sudo pacman -S --needed --noconfirm \
        sddm qt6-multimedia qt6-multimedia-ffmpeg \
        gst-plugins-good gst-plugins-bad gst-libav
fi

echo "Done! Restart SDDM: sudo systemctl restart sddm"