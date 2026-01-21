#!/bin/bash

# === ЛОКАЛЬ ===
echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

# === ЧАСОВОЙ ПОЯС ===
ln -sf /usr/share/zoneinfo/Europe/Berlin /etc/localtime
hwclock --systohc

# === HOSTNAME ===
echo "archlinux" > /etc/hostname

# === КОНСОЛЬ (исправляет ошибку mkinitcpio) ===
echo "KEYMAP=us" > /etc/vconsole.conf

# === СЕТЬ ===
pacman -S --noconfirm networkmanager
systemctl enable NetworkManager

# === ЗАГРУЗЧИК systemd-boot ===
bootctl install

cat > /boot/loader/entries/arch.conf <<EOF
title   Arch Linux
linux   /vmlinuz-linux
initrd  /intel-ucode.img
initrd  /initramfs-linux.img
options root=/dev/nvme0n1p6 rw
EOF

# === mkinitcpio ===
mkinitcpio -P

# === ПОЛЬЗОВАТЕЛЬ ===
pacman -S --noconfirm sudo
useradd -m -G wheel ono
echo "ono:archpass" | chpasswd
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers

# === XFCE + LightDM ===
pacman -S --noconfirm xorg xfce4 xfce4-goodies lightdm lightdm-gtk-greeter
systemctl enable lightdm

# === ДРАЙВЕРЫ INTEL ===
pacman -S --noconfirm mesa libva-intel-driver intel-ucode

# === AUR (paru) ===
pacman -S --noconfirm git base-devel
su - ono -c 'git clone https://aur.archlinux.org/paru.git && cd paru && makepkg -si --noconfirm'

echo "=== УСТАНОВКА ЗАВЕРШЕНА ==="
echo "Теперь: exit && umount -R /mnt && reboot"
