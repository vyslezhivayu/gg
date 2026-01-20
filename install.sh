#!/bin/bash
set -e

echo "=== Checking git ==="
if ! command -v git &>/dev/null; then
  echo "Installing git..."
  pacman -S --noconfirm git
fi

echo "=== Cloning repository vyslezhivayu/gg ==="
if [ ! -d "/root/gg" ]; then
  git clone https://github.com/vyslezhivayu/gg /root/gg || true
fi

echo "=== Installing system drivers ==="
pacman -S --noconfirm \
  intel-ucode \
  iwd \
  bluez bluez-utils \
  tlp \
  powertop \
  mesa \
  vulkan-intel \
  xf86-video-intel || true

systemctl enable iwd
systemctl enable bluetooth
systemctl enable tlp

echo "=== Installing desktop environment ==="
pacman -S --noconfirm \
  xorg-server xorg-xinit xorg-drivers \
  xfce4 xfce4-goodies xfce4-terminal xfce4-appfinder \
  lightdm lightdm-gtk-greeter \
  thunar thunar-volman gvfs \
  noto-fonts ttf-dejavu ttf-liberation \
  xfburn mpv vlc moc moc-ffmpeg-plugin libdvdcss

systemctl enable lightdm

echo "=== Creating user ==="
if ! id onofreychuk &>/dev/null; then
  useradd -m -G wheel -s /bin/bash onofreychuk
fi
echo "Set password for user onofreychuk:"
passwd onofreychuk

USER_HOME="/home/onofreychuk"
XFCE_CONF="$USER_HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
mkdir -p "$XFCE_CONF"

echo "=== Writing XFCE panel config ==="
cat >"$XFCE_CONF/xfce4-panel.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="panels" type="array">
    <value type="int" value="0"/>
  </property>
  <property name="panels/panel-0" type="empty">
    <property name="position" type="string" value="p=8;x=0;y=-1"/>
    <property name="length" type="uint" value="100"/>
    <property name="size" type="uint" value="32"/>
    <property name="plugin-ids" type="array">
      <value type="int" value="1"/>
      <value type="int" value="2"/>
      <value type="int" value="3"/>
      <value type="int" value="4"/>
      <value type="int" value="5"/>
    </property>
  </property>
  <property name="plugins/plugin-1" type="string" value="applicationsmenu"/>
  <property name="plugins/plugin-2" type="string" value="tasklist"/>
  <property name="plugins/plugin-3" type="string" value="separator"/>
  <property name="plugins/plugin-4" type="string" value="notification-plugin"/>
  <property name="plugins/plugin-5" type="string" value="clock"/>
</channel>
EOF

echo "=== Writing XFWM4 config ==="
cat >"$XFCE_CONF/xfwm4.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Clearlooks-Phenix"/>
    <property name="title_alignment" type="string" value="center"/>
    <property name="button_layout" type="string" value="O|HMC"/>
    <property name="double_click_action" type="string" value="maximize"/>
  </property>
</channel>
EOF

echo "=== Writing appearance config ==="
cat >"$XFCE_CONF/xsettings.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Clearlooks-Phenix"/>
    <property name="IconThemeName" type="string" value="Tango"/>
  </property>
</channel>
EOF

echo "=== Writing keyboard layout config ==="
cat >"$XFCE_CONF/keyboard-layout.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="keyboard-layout" version="1.0">
  <property name="Default" type="empty">
    <property name="layouts" type="string" value="us,de,ru"/>
    <property name="options" type="string" value="grp:alt_shift_toggle"/>
  </property>
</channel>
EOF

echo "=== Writing GTK config ==="
mkdir -p "$USER_HOME/.config/gtk-3.0"
cat >"$USER_HOME/.config/gtk-3.0/gtk.css" <<'EOF'
* {
  font-family: "DejaVu Sans", sans-serif;
  font-size: 10pt;
}
EOF

chown -R onofreychuk:wheel "$USER_HOME/.config"

echo "=== IMPORTANT: enable sudo ==="
echo "Run: EDITOR=nano visudo"
echo "Uncomment: %wheel ALL=(ALL:ALL) ALL"

echo "=== Installation complete ==="
echo "=== Installing paru (AUR helper) ==="
pacman -S --noconfirm base-devel

su - onofreychuk -c "
  cd ~
  git clone https://aur.archlinux.org/paru.git
  cd paru
  makepkg -si --noconfirm
"

echo "=== Installing moc from AUR ==="
su - onofreychuk -c "paru -S --noconfirm moc"
