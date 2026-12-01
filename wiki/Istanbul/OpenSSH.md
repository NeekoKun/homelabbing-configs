#service/openssh #host/istanbul #status/active #area/access

> [!abstract] Purpose
> OpenSSH provides administrative access, but is bound locally so the public entry path can be multiplexed by SSH-over-QUIC.

## Configuration

- Listens on `127.0.0.1:22` and `0.0.0.0:4343`
    - To access ssh through `0.0.0.0:4343` an fwknop knock is required
    - To access ssh through `127.0.0.1:22` the connection has to be proxied through QUIC thanks to [Hysteria2](https://github.com/HyNetworks/hysteria)
- Password authentication is disabled.
- Root password login is prohibited.
- Fail2ban protects the SSH jail on port `4343`, with five retries and a one-hour initial ban; the ban can grow to seven days.

## Dependencies

- The public access path depends on fwknop.
- LAN administration depends on firewall reachability and the configured admin key.
- TBAC is implemented through [ssh-key-manager](https://codeberg.org/NeekoKun02/key-manager)

## Client requirements
To connect, the preferred way is using Hysteria2 with a config.yaml as such:
```
server: navidrome.neekokun.com:443

auth: '[REDACTED]'

tls:
  sni: navidrome.neekokun.com
  insecure: false

transport:
  type: udp

socks5:
  listen: 127.0.0.1:1080
```
## Operations

```bash
journalctl -u sshd -n 50
journalctl -u fail2ban -n 50
fail2ban-client status sshd
sudo -u nobody ssh-key-manager retrieve
```

[^source]: `hosts/istanbul/modules/openssh.nix`
