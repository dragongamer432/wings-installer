#!/bin/bash

# =========================================
# DragonCloud / ZassHosting Wings Installer
# =========================================

clear

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Banner (fixed quotes)
echo -e "${GREEN}========================================================================================"
echo "██╗    ██╗██╗███╗   ██╗ ██████╗ ███████╗    ██████╗  █████╗ ███████╗███╗   ███╗ ██████╗ ███╗   ██╗"
echo "██║    ██║██║████╗  ██║██╔════╝ ██╔════╝    ██╔══██╗██╔══██╗██╔════╝████╗ ████║██╔═══██╗████╗  ██║"
echo "██║ █╗ ██║██║██╔██╗ ██║██║  ███╗███████╗    ██║  ██║███████║█████╗  ██╔████╔██║██║   ██║██╔██╗ ██║"
echo "██║███╗██║██║██║╚██╗██║██║   ██║╚════██║    ██║  ██║██╔══██║██╔══╝  ██║╚██╔╝██║██║   ██║██║╚██╗██║"
echo "╚███╔███╔╝██║██║ ╚████║╚██████╔╝███████║    ██████╔╝██║  ██║███████╗██║ ╚═╝ ██║╚██████╔╝██║ ╚████║"
echo " ╚══╝╚══╝ ╚═╝╚═╝  ╚═══╝ ╚═════╝ ╚══════╝    ╚═════╝ ╚═╝  ╚═╝╚══════╝╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═══╝"
echo "                                                                                                  "
echo "            ██╗███╗   ██╗███████╗████████╗ █████╗ ██╗     ██╗     ███████╗██████╗                 "
echo "            ██║████╗  ██║██╔════╝╚══██╔══╝██╔══██╗██║     ██║     ██╔════╝██╔══██╗               "
echo "            ██║██╔██╗ ██║███████╗   ██║   ███████║██║     ██║     █████╗  ██████╔╝               "
echo "            ██║██║╚██╗██║╚════██║   ██║   ██╔══██║██║     ██║     ██╔══╝  ██╔══██╗               "
echo "            ██║██║ ╚████║███████║   ██║   ██║  ██║███████╗███████╗███████╗██║  ██║               "
echo "            ╚═╝╚═╝  ╚═══╝╚══════╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝╚═╝  ╚═╝               "
echo "===================================================================================================${NC}"

# Ask user for required inputs
read -p "Enter Panel URL (e.g., https://panel.example.com): " PANEL_URL
read -p "Enter Node UUID: " NODE_UUID
read -p "Enter Node Token: " NODE_TOKEN
read -p "Enter Wings port [default 8080]: " WINGS_PORT
WINGS_PORT=${WINGS_PORT:-8080}

# Dependencies
echo -e "${YELLOW}Installing required dependencies...${NC}"
apt update -y
apt install -y curl wget tar unzip sudo lsb-release apt-transport-https ca-certificates gnupg software-properties-common docker.io

# Enable Docker
systemctl enable docker
systemctl start docker

# Create config folder
mkdir -p /etc/pterodactyl

# Detect architecture
ARCH=$(uname -m)
if [[ "$ARCH" == "x86_64" ]]; then
    ARCH="amd64"
else
    ARCH="arm64"
fi

# Download Wings binary (official GitHub release)
echo -e "${GREEN}Downloading Wings binary...${NC}"
curl -sLo /usr/local/bin/wings \
"https://github.com/pterodactyl/wings/releases/latest/download/wings_linux_$ARCH"
chmod +x /usr/local/bin/wings

# Generate config.yml automatically
cat <<EOF > /etc/pterodactyl/config.yml
panel_url: "$PANEL_URL"
uuid: "$NODE_UUID"
token: "$NODE_TOKEN"
http:
  host: 0.0.0.0
  port: $WINGS_PORT
EOF

# Create systemd service
cat <<EOF > /etc/systemd/system/wings.service
[Unit]
Description=Pterodactyl Wings Daemon
After=docker.service
Requires=docker.service

[Service]
User=root
ExecStart=/usr/local/bin/wings
Restart=always
KillMode=process

[Install]
WantedBy=multi-user.target
EOF

# Enable and start Wings
systemctl daemon-reload
systemctl enable wings
systemctl start wings

echo -e "${GREEN}✅ Wings installation complete!${NC}"
echo -e "Panel URL: $PANEL_URL"
echo -e "UUID: $NODE_UUID"
echo -e "Token: $NODE_TOKEN"
echo -e "Port: $WINGS_PORT"
echo -e "${YELLOW}Press Enter to exit...${NC}"
read
