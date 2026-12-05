# Copyright (C) 2026 NeekoKun
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

{ config, pkgs, flakeRoot, ... }:

let
  hysteriaTemplate = pkgs.writeText "hysteria-server.yaml.template" ''
    listen: :443

    tls:
      cert: /var/lib/hysteria/fullchain.pem
      key: /var/lib/hysteria/key.pem

    auth:
      type: password
      password: "@AUTH_PASSWORD@"

    masquerade:
      type: proxy
      proxy:
        url: http://127.0.0.1:4533
        rewriteHost: true

    #obfs:
    #  type: salamander
    #  salamander:
    #    password: "@OBFS_PASSWORD@"
  '';

  prepareConfig = pkgs.writeShellScript "hysteria-prepare-config" ''
    set -eu
    install -m 600 ${hysteriaTemplate} /run/hysteria/server.yaml
    ${pkgs.replace-secret}/bin/replace-secret '@AUTH_PASSWORD@' ${config.age.secrets.hysteriaAuth.path} /run/hysteria/server.yaml
  '';
in
{
    age.secrets.hysteriaAuth = {
        file = "${flakeRoot}/secrets/hysteria-auth.age";
        owner = "hysteria";
    };

    users.users.hysteria = {
        isSystemUser = true;
        group = "hysteria";
    };
    users.groups.hysteria = {};

    systemd.services.hysteria = {
        description = "Hysteria2 server (Navidrome masquerade + ssh tunnel)";
        after = [ "network-online.target" "acme-navidrome.neekokun.com.service" ];
        wants = [ "network-online.target" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
            ExecStartPre = prepareConfig;
            ExecStart = "${pkgs.hysteria}/bin/hysteria server -c /run/hysteria/server.yaml";
            User = "hysteria";
            Group = "hysteria";
            RuntimeDirectory = "hysteria";
            RuntimeDirectoryMode = "0700";
            StateDirectory = "hysteria";
            AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
            Restart = "on-failure";
        };
    };

    networking.firewall.allowedUDPPorts = [
        443
    ];
}