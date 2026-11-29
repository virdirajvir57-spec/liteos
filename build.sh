#!/bin/sh
set -e
mkdir -p liteos && cd liteos

lb config \
  --distribution bookworm \
  --architectures i386 \
  --linux-flavours 686 \
  --debian-installer none \
  --bootloaders syslinux \
  --binary-images iso-hybrid \
  --archive-areas "main contrib non-free non-free-firmware" \
  --apt-recommends false \
  --memtest none \
  --chroot-squashfs-compression-type gzip \
  --iso-volume LiteOS \
  --bootappend-live "boot=live components quiet noswap"

mkdir -p config/package-lists
cat > config/package-lists/liteos.list.chroot << 'EOF'
xserver-xorg-core
xserver-xorg-input-libinput
xserver-xorg-video-fbdev
xserver-xorg-video-vesa
xserver-xorg-video-intel
xinit
openbox
pcmanfm
lxterminal
mousepad
netsurf-gtk
feh
wpasupplicant
isc-dhcp-client
EOF

mkdir -p config/includes.chroot_after_packages/etc/skel
cat > config/includes.chroot_after_packages/etc/skel/.bash_profile << 'EOF'
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec startx
fi
EOF
cat > config/includes.chroot_after_packages/etc/skel/.xinitrc << 'EOF'
exec openbox-session
EOF

mkdir -p config/hooks/normal
cat > config/hooks/normal/9000-slim.hook.chroot << 'EOF'
#!/bin/sh
systemctl mask apt-daily.timer apt-daily-upgrade.timer \
  man-db.timer e2scrub_all.timer fstrim.timer \
  ModemManager.service bluetooth.service \
  avahi-daemon.service cups.service 2>/dev/null || true
EOF
chmod +x config/hooks/normal/9000-slim.hook.chroot

lb build
