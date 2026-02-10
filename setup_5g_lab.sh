#!/usr/bin/env bash
set -euo pipefail

# SAE-5G Lab Bootstrap: Open5GS (Docker) + srsRAN 4G + UHD (USRP)
# Tested target OS: Ubuntu 22.04 LTS
#
# Usage:
#   chmod +x setup_5g_lab.sh
#   sudo ./setup_5g_lab.sh
#
# Notes:
# - This script installs packages and adds the current user to the docker group.
# - You MUST logout/login (or reboot) after the script to use docker without sudo.

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root (use sudo)."
  exit 1
fi

USER_NAME="${SUDO_USER:-$USER}"

echo "[1/7] apt update"
apt update

echo "[2/7] Base utilities"
apt install -y git curl wget ca-certificates gnupg lsb-release \
  build-essential cmake pkg-config \
  net-tools iproute2 iputils-ping tcpdump wireshark iperf3

echo "[3/7] UHD (USRP driver) + images"
apt install -y uhd-host uhd-images || true
# Some distros provide an image downloader helper
uhd_images_downloader || true

echo "[4/7] Docker + Compose plugin (for Open5GS)"
apt install -y docker.io docker-compose-plugin
systemctl enable --now docker

echo "[5/7] srsRAN 4G build dependencies"
apt install -y libfftw3-dev libmbedtls-dev \
  libboost-program-options-dev libconfig++-dev \
  libsctp-dev lksctp-tools libzmq3-dev

echo "[6/7] Useful kernel/sysctl settings (non-persistent)"
# Avoid very aggressive power savings that can affect USB stability on some laptops
echo on > /sys/bus/usb/devices/usb1/power/control 2>/dev/null || true
echo on > /sys/bus/usb/devices/usb2/power/control 2>/dev/null || true

echo "[7/7] Add user to docker group"
usermod -aG docker "${USER_NAME}" || true

echo
echo "Done."
echo "Next steps:"
echo "  1) Logout/login (or reboot) to apply docker group membership."
echo "  2) Plug in the USRP and run: uhd_find_devices && uhd_usrp_probe"
echo "  3) Clone Open5GS: git clone https://github.com/open5gs/open5gs"
echo "  4) Start Open5GS Docker: cd open5gs/docker && docker compose up -d"
echo "  5) Clone/build srsRAN: git clone https://github.com/srsran/srsRAN_4G"
