#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: ChatGPT draft
# License: MIT
# Source: https://github.com/ollisulopuisto/viritin

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Viritin"
fetch_and_deploy_gh_release "viritin" "ollisulopuisto/viritin" "prebuild" "latest" "/opt/viritin" "viritin-*-$(arch_resolve)-linux.tar.gz"
msg_ok "Installed Viritin"

msg_info "Configuring Viritin"
id -u viritin >/dev/null 2>&1 || useradd --system --home-dir /opt/viritin --no-create-home --shell /usr/sbin/nologin viritin
mkdir -p /opt/viritin/config /opt/viritin/cache /opt/viritin/db
test -x /opt/viritin/viritin
test -f /opt/viritin/viritin.ini
sed -i '/^\[Configuration\]/,/^\[/{s/^LocalCountry=.*/LocalCountry=Poland/; s/^ResolvePlaylists=.*/ResolvePlaylists=1/;}' /opt/viritin/viritin.ini
sed -i '/^\[WebServer\]/,/^\[/{s/^WebServerPort=.*/WebServerPort=80/;}' /opt/viritin/viritin.ini
sed -i '/^\[DNSServer\]/,/^\[/{s/^Enable=.*/Enable=0/;}' /opt/viritin/viritin.ini
chown -R viritin:viritin /opt/viritin
msg_ok "Configured Viritin"

msg_info "Creating Viritin Service"
cat <<'EOF' >/etc/systemd/system/viritin.service
[Unit]
Description=Viritin - internet radio for AV receivers whose vTuner service shut down
Documentation=https://github.com/ollisulopuisto/viritin/blob/master/doc/STANDALONE.md
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=viritin
Group=viritin
WorkingDirectory=/opt/viritin
ExecStart=/opt/viritin/viritin
Restart=on-failure
RestartSec=5
AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
RestrictNamespaces=yes
LockPersonality=yes
MemoryDenyWriteExecute=yes
SystemCallArchitectures=native
RestrictAddressFamilies=AF_UNIX AF_NETLINK AF_INET AF_INET6
ReadWritePaths=/opt/viritin
MemoryMax=256M

[Install]
WantedBy=multi-user.target
EOF
systemctl enable -q --now viritin
if ! systemctl is-active --quiet viritin; then
  journalctl -u viritin -n 30 --no-pager
  msg_error "Viritin service failed to start"
  exit 1
fi
msg_ok "Created and started Viritin Service"

motd_ssh
customize
cleanup_lxc
