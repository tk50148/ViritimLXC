# Viritin — Community Scripts installer draft

This package contains a Community Scripts-style Proxmox LXC installer for
[Viritin](https://github.com/ollisulopuisto/viritin).

## Contents

- `ct/viritin.sh` — Proxmox/Community Scripts container entry point
- `install/viritin-install.sh` — in-container installer
- `json/viritin.json` — Community Scripts website metadata

## Defaults

- Debian 13
- 1 vCPU, 256 MiB RAM, 4 GiB disk
- Unprivileged LXC
- Viritin listens directly on TCP/80
- Viritin's built-in DNS listener is disabled
- `LocalCountry=Poland`
- `ResolvePlaylists=1`
- systemd service runs as the dedicated `viritin` user and receives only
  `CAP_NET_BIND_SERVICE` to bind TCP/80

## Network setup after installation

1. Reserve a fixed DHCP lease for the LXC.
2. In AdGuard Home, add a DNS rewrite for `*.vtuner.com` to the LXC IP.
3. Ensure the Yamaha receiver uses AdGuard Home as its DNS resolver.
4. Disable proxy settings on the receiver.
5. Power-cycle the receiver to clear cached DNS answers.

No Caddy reverse proxy is required: the receiver expects Viritin on TCP/80,
and Viritin advertises station and artwork URLs without a port number.

## Configuration and logs

- Main config: `/opt/viritin/viritin.ini`
- User stations: `/opt/viritin/config/stations.ini`
- Service status: `systemctl status viritin`
- Logs: `journalctl -u viritin -f`

The installer intentionally leaves the station editor and Viritin DNS service
disabled. Configure the editor separately only if you need it, and protect it
with a strong password and network-level access controls.

## Updates

The Community Scripts `update` command checks GitHub releases and deploys the
matching Linux archive. The `config`, `cache`, and `db` directories are retained.

## Generator availability

This is structured to follow the Community Scripts `ct/`, `install/`, and
`json/` conventions. It will not automatically appear in the public Generator
until the scripts are hosted in a repository that the Generator indexes and
the project is accepted/registered by Community Scripts. For private testing,
publish the files in your own fork and run `ct/viritin.sh` from that fork.
