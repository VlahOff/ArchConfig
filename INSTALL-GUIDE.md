# Arch Linux Post-Install Guide

This guide documents every step performed by [`install-archV6.sh`](./install-archV6.sh) so you can understand what the installer changes or walk through the setup manually on a clean Arch Linux installation.

---

## Prerequisites

- A clean Arch Linux installation with internet access.
- Run as your **normal user** (not `root` / not via `sudo ./install-archV6.sh`); `sudo` is invoked only where needed.
- This repository cloned locally (referred to below as `$REPO_DIR`, e.g. `~/Code/ArchConfig`).

## Quick Automated Run

```bash
./install-archV6.sh
```

Useful flags:

| Command | Behavior |
| --- | --- |
| `./install-archV6.sh` | Starts a fresh install, or resumes an interrupted run at the last incomplete stage |
| `./install-archV6.sh --restart` | Starts over from the `system` stage |
| `./install-archV6.sh --from STAGE` | Starts at a specific stage (`system`, `packages`, `services`, `aur`, `flatpak`, `appimages`, `configs`, `shell`, `grub`) |
| `./install-archV6.sh --help` | Prints usage without modifying the system |

Checkpoints and lock state are stored per checkout in `${XDG_STATE_HOME:-~/.local/state}/archconfig/install-arch-v6/<sha256-of-repo-path>/`.

---

## Stage 1: System (`system`)

### 1.1 Enable the `multilib` repository

Check if `multilib` already has configured servers:

```bash
pacman-conf --repo multilib Server
```

If it produces no output, uncomment `[multilib]` and its `Include = /etc/pacman.d/mirrorlist` line in `/etc/pacman.conf`:

```bash
sudo sed -Ei \
  '/^[[:space:]]*#?[[:space:]]*\[multilib\][[:space:]]*$/,/^[[:space:]]*#?[[:space:]]*\[[^]]+\][[:space:]]*$/ {
    s/^[[:space:]]*#[[:space:]]*(\[multilib\][[:space:]]*)$/\1/
    s|^[[:space:]]*#[[:space:]]*(Include[[:space:]]*=[[:space:]]*/etc/pacman.d/mirrorlist[[:space:]]*)$|\1|
  }' /etc/pacman.conf
```

Verify that servers are now listed with `pacman-conf --repo multilib Server`.

### 1.2 Refresh databases and upgrade the system

Always perform a full upgrade immediately after enabling `multilib`:

```bash
sudo pacman -Syu
```

---

## Stage 2: Packages (`packages`)

### 2.1 Remove unwanted default packages

Remove any of these packages (along with their unused dependencies) if installed:

```bash
sudo pacman -Rs \
  snapshot \
  gnome-connections \
  gnome-maps \
  decibels \
  gnome-contacts \
  showtime \
  gnome-music \
  dolphin \
  gnome-weather \
  epiphany \
  gnome-software \
  gnome-calendar \
  loupe
```

> `gnome-calendar` and `loupe` are reinstalled as Flatpaks in Stage 5.

### 2.2 Install official repository packages

Install the core package set (189 packages):

```bash
sudo pacman -S --needed \
  aria2 baobab base base-devel bind bleachbit blueman bluez bluez-utils \
  brightnessctl btop cantarell-fonts chromium clamav cmake cronie cups curl \
  dmidecode dnsmasq docker docker-compose dunst edk2-ovmf efibootmgr \
  ex-vi-compat fastfetch file-roller flatpak fontconfig fuse2 gamemode \
  gamescope gdm ggml-vulkan git github-cli gnome-backgrounds gnome-calculator \
  gnome-characters gnome-clocks gnome-color-manager gnome-console \
  gnome-control-center gnome-disk-utility gnome-font-viewer gnome-keyring \
  gnome-logs gnome-menus gnome-remote-desktop gnome-session \
  gnome-settings-daemon gnome-shell gnome-system-monitor gnome-text-editor \
  gnome-themes-extra gnome-tour gnome-tweaks gnome-user-docs gnome-user-share \
  goverlay gparted gpu-screen-recorder-ui grilo-plugins grim grub \
  gst-plugin-pipewire gvfs gvfs-afc gvfs-dnssd gvfs-goa gvfs-gphoto2 gvfs-mtp \
  gvfs-nfs gvfs-onedrive gvfs-smb gvfs-wsdd hplip htop hypridle hyprland \
  hyprlock hyprpaper hyprpicker hyprpolkitagent inxi iptables iwd jq kitty \
  libpulse libvirt linux linux-firmware linux-lts llama-cpp lxappearance mako \
  malcontent man-db man-pages mangohud mesa-demos nano nautilus ncdu nemo \
  neovim network-manager-applet networkmanager ninja noto-fonts-cjk nvme-cli \
  openssh orca otf-font-awesome pacman-contrib papers pipewire pipewire-alsa \
  pipewire-jack pipewire-pulse playerctl polkit-gnome powertop python-pip \
  python-pipx qemu-full qt5-wayland qt6-wayland reflector ripgrep rofi rygel \
  samba shfmt simple-scan slurp smartmontools solaar spirv-headers sqlite \
  steam sudo sushi swtpm sysstat tecla tesseract tesseract-data-bul timeshift \
  tldr tmux tree ttf-fira-code ttf-firacode-nerd ttf-jetbrains-mono \
  ttf-jetbrains-mono-nerd ttf-liberation ufw unrar util-linux uwsm v4l-utils \
  vim virt-manager virt-viewer vulkan-headers vulkan-tools waybar wget wine \
  wireless_tools wireplumber wl-clipboard wlr-randr wofi woff2-font-awesome \
  wpa_supplicant xdg-desktop-portal-gnome xdg-desktop-portal-hyprland \
  xdg-user-dirs-gtk xdg-utils xorg-server xorg-xhost xorg-xinit yelp \
  zram-generator zsh
```

### 2.3 Install matching kernel headers

Install `*-headers` for whichever of `linux`, `linux-lts`, `linux-zen`, or `linux-hardened` are installed:

```bash
for k in linux linux-lts linux-zen linux-hardened; do
  if pacman -Q "$k" >/dev/null 2>&1; then
    sudo pacman -S --needed "${k}-headers"
  fi
done
```

### 2.4 Optional: AMD GPU tools (PC / AMD machines)

Skip this on Intel/NVIDIA machines (e.g., your Intel laptop). On AMD systems, install the Vulkan driver and monitoring tools:

```bash
sudo pacman -S --needed amdgpu_top amdsmi rocm-smi-lib vulkan-radeon
```

---

## Stage 3: Services, Groups & Firewall (`services`)

### 3.1 Enable core system services

```bash
sudo systemctl enable --now NetworkManager
sudo systemctl enable --now bluetooth.service
sudo systemctl enable --now libvirtd
sudo systemctl enable --now docker
sudo systemctl enable --now cronie.service
sudo systemctl enable --now cups.socket
```

> `reflector.timer` is intentionally **not** enabled automatically because Arch's default `/etc/xdg/reflector/reflector.conf` has no country filter and would overwrite your local mirrorlist with global mirrors.

### 3.2 Optional: Enable SSH server

Only if you want incoming SSH access on this machine:

```bash
sudo systemctl enable --now sshd
```

### 3.3 ClamAV database updates

Run an initial virus-database update (non-fatal if mirrors rate-limit) and enable the daily timer:

```bash
sudo systemctl start clamav-freshclam-once.service || echo "Warning: initial freshclam sync failed; timer will retry later."
sudo systemctl enable --now clamav-freshclam-once.timer
```

### 3.4 Start and autostart the libvirt default NAT network

```bash
sudo virsh net-autostart default
sudo virsh net-start default
```

### 3.5 Add your user to `kvm`, `libvirt`, and `docker` groups

```bash
for grp in kvm libvirt docker; do
  if getent group "$grp" >/dev/null; then
    sudo usermod -aG "$grp" "$USER"
  else
    echo "Warning: group '$grp' does not exist."
  fi
done
```

### 3.6 Configure UFW firewall

Set default deny incoming / allow outgoing, rate-limit SSH (only if you enabled `sshd`), allow LocalSend (`53317` TCP/UDP) from **private LAN subnets only**, and enable UFW:

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Run only if you enabled sshd above:
sudo ufw limit 22/tcp

# LocalSend discovery and file transfers (LAN only):
for lan_subnet in 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16 fe80::/10 fc00::/7; do
  sudo ufw allow from "$lan_subnet" to any port 53317 comment 'LocalSend'
done

sudo ufw enable
sudo systemctl enable --now ufw.service
```

---

## Stage 4: AUR Helper & AUR Packages (`aur`)

### 4.1 Install `yay` (prebuilt `yay-bin`)

If `yay` is not already installed:

```bash
sudo pacman -S --needed base-devel git
tmpdir="$(mktemp -d)"
git clone https://aur.archlinux.org/yay-bin.git "$tmpdir/yay-bin"
(cd "$tmpdir/yay-bin" && makepkg -si)
rm -rf -- "$tmpdir"
```

### 4.2 Install AUR packages

```bash
yay -Syu --needed \
  antigravity \
  brave-bin \
  chatgpt-desktop \
  clipman \
  visual-studio-code-bin \
  wlogout
```

---

## Stage 5: Flatpak Applications (`flatpak`)

### 5.1 Add the Flathub remote

```bash
sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

### 5.2 Minimal profile (13 apps)

Installed in both **minimal** and **full** profiles:

```bash
sudo flatpak install --or-update -y flathub \
  io.github.ebonjaeger.bluejay \
  org.gnome.Calendar \
  org.mozilla.firefox \
  com.github.tchx84.Flatseal \
  it.mijorus.gearlever \
  org.gnome.Loupe \
  org.gnome.meld \
  org.videolan.VLC \
  org.pulseaudio.pavucontrol \
  io.github.flattool.Warehouse \
  org.flathub.flatpak-external-data-checker \
  org.gtk.Gtk3theme.Adwaita-dark \
  org.localsend.localsend_app
```

### 5.3 Full profile additions (+22 apps)

Install these as well if you want the **full** profile:

```bash
sudo flatpak install --or-update -y flathub \
  com.anydesk.Anydesk \
  org.blender.Blender \
  com.usebruno.Bruno \
  com.discordapp.Discord \
  org.gimp.GIMP \
  com.google.Chrome \
  fr.handbrake.ghb \
  org.inkscape.Inkscape \
  com.microsoft.Edge \
  io.missioncenter.MissionCenter \
  com.mongodb.Compass \
  org.onlyoffice.desktopeditors \
  com.github.PintaProject.Pinta \
  com.vysp3r.ProtonPlus \
  com.rustdesk.RustDesk \
  com.spotify.Client \
  com.transmissionbt.Transmission \
  com.viber.Viber \
  com.vscodium.codium \
  eu.codepoems.xl-converter \
  one.ablaze.floorp \
  app.zen_browser.zen
```

> In the script, each Flatpak is installed individually with up to 3 automatic retries and an interactive `(r)etry / (s)kip / (q)uit` prompt on failure, tracking progress in `$STATE_DIR/flatpak-completed` and `$STATE_DIR/flatpak-skipped`.

---

## Stage 6: AppImages (`appimages`, Optional)

Installs **Helium** and **Joplin** from their latest GitHub releases with SHA-256 verification and desktop entries:

| App | GitHub Repo | Asset Pattern | Categories |
| --- | --- | --- | --- |
| Helium | `imputnet/helium-linux` | `^helium-.*-x86_64\.AppImage$` | `Network;WebBrowser;` |
| Joplin | `laurent22/joplin` | `^Joplin-[0-9]+\.[0-9]+\.[0-9]+\.AppImage$` | `Office;Utility;` |

For each app, the script:

1. Queries `https://api.github.com/repos/<repo>/releases/latest` (with `-H "Accept: application/vnd.github+json"`) and extracts `.browser_download_url` and `.digest` via `jq`.
2. Checks that `.digest` is a valid `sha256:<64 hex chars>` digest.
3. Skips downloading if `~/Applications/<Name>.AppImage` already matches the SHA-256 digest; otherwise downloads to a temp file, verifies `sha256sum --check`, marks it executable (`chmod +x`), and moves it to `~/Applications/<Name>.AppImage`.
4. Downloads the official icon into `~/.local/share/icons/<Name>.png` (falling back to `application-x-executable` if unavailable):
   - Helium: `https://raw.githubusercontent.com/imputnet/helium/main/resources/branding/product_logo_200.png`
   - Joplin: `https://joplinapp.org/images/Icon512.png`
5. Creates `~/.local/share/applications/<Name>.desktop`:

```ini
[Desktop Entry]
Type=Application
Name=<Name>
Exec="/home/<user>/Applications/<Name>.AppImage" %U
Icon=/home/<user>/.local/share/icons/<Name>.png
Terminal=false
Categories=<Categories>
```

---

## Stage 7: User Files & Dotfiles (`configs`)

### 7.1 Install fonts, icons, and workspace directory

```bash
REPO_DIR="$HOME/Code/ArchConfig"   # adjust if cloned elsewhere
FONTS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fonts"

mkdir -p "$FONTS_DIR" "$HOME/.icons" "$HOME/Code" "$HOME/.config"
cp -a "$REPO_DIR/.fonts/." "$FONTS_DIR/"
rm -f -- "$FONTS_DIR/.uuid"
cp -a "$REPO_DIR/.icons/." "$HOME/.icons/"
fc-cache -f
```

### 7.2 Symlink PC or Laptop configs into `~/.config`

Choose `configs` (PC) or `configs-laptop` (Laptop). Any existing directory at the target path is replaced with a symlink:

```bash
CONFIG_SRC="$REPO_DIR/configs"          # or "$REPO_DIR/configs-laptop"

for item in btop fastfetch hypr kitty llama.cpp mako nvim opencode rofi waybar wlogout; do
  if [[ -e "$CONFIG_SRC/$item" ]]; then
    rm -rf -- "$HOME/.config/$item"
    ln -sT -- "$CONFIG_SRC/$item" "$HOME/.config/$item"
  fi
done
```

> `llama.cpp` and `opencode` exist only in `configs/` (PC) and are automatically skipped when using `configs-laptop/`.

---

## Stage 8: Shell & Node.js Tools (`shell`)

### 8.1 Install Oh My Zsh, Powerlevel10k, and Zsh plugins

```bash
git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"

# Create ~/.zshrc from the template if it does not exist yet
if [[ ! -f "$HOME/.zshrc" ]]; then
  cp -- "$HOME/.oh-my-zsh/templates/zshrc.zsh-template" "$HOME/.zshrc"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  "$ZSH_CUSTOM/themes/powerlevel10k"
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
  "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git \
  "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
```

### 8.2 Configure `~/.zshrc`

Ensure the following block appears before `source "$ZSH/oh-my-zsh.sh"` in `~/.zshrc` (the script backs up the previous `~/.zshrc` and syntax-checks with `zsh -n` first):

```zsh
# >>> ArchConfig V6 shell settings >>>
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting web-search)
# <<< ArchConfig V6 shell settings <<<
```

### 8.3 Set Zsh as your default login shell

```bash
sudo usermod --shell "$(command -v zsh)" "$USER"
```

### 8.4 Install NVM, Node.js LTS, and global npm tools

```bash
mkdir -p "$HOME/.nvm"
curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.6/install.sh \
  | PROFILE="$HOME/.zshrc" NVM_DIR="$HOME/.nvm" bash
```

Verify `~/.zshrc` contains:

```zsh
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
```

Then load NVM, install Node.js LTS, set it as default, and install global npm tools:

```bash
export NVM_DIR="$HOME/.nvm"
. "$NVM_DIR/nvm.sh" --no-use

nvm install --lts
nvm alias default 'lts/*'
nvm use 'lts/*'

npm install --global nodemon eslint typescript http-server @trailhq/trail-code
```

---

## Stage 9: GRUB Configuration (`grub`)

Skipped automatically if `/etc/default/grub` or `/boot/grub` does not exist.

### 9.1 Back up existing GRUB files

```bash
sudo cp -p /etc/default/grub /etc/default/grub.bak
sudo cp --no-preserve=ownership,mode /boot/grub/grub.cfg /boot/grub/grub.cfg.bak
```

### 9.2 Update `/etc/default/grub`

Set these five keys (replacing existing or commented-out entries):

```sh
GRUB_DEFAULT=saved
GRUB_SAVEDEFAULT=true
GRUB_TIMEOUT_STYLE=menu
GRUB_TIMEOUT=5
GRUB_DISABLE_BOOTNEXT=true
```

> **Note for Btrfs / LVM / LUKS `/boot`:** `GRUB_DEFAULT=saved` with `GRUB_SAVEDEFAULT=true` writes to `/boot/grub/grubenv`, which GRUB cannot modify on Btrfs, LVM, dm-crypt, ZFS, or F2FS (causing an `error: sparse file not allowed` pause on boot). This setup works cleanly when `/boot` is ext4 or FAT32.

### 9.3 Validate and regenerate `grub.cfg`

```bash
sh -n /etc/default/grub
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

If `grub-mkconfig` fails, restore `/etc/default/grub.bak` and `/boot/grub/grub.cfg.bak`.

---

## Final Step

Log out and back in—or **reboot**—so that:

- Your `kvm`, `libvirt`, and `docker` group memberships take effect.
- Zsh becomes your active login shell (Powerlevel10k will launch its first-run configuration wizard on first open).
- Your updated GRUB menu and services start cleanly.
