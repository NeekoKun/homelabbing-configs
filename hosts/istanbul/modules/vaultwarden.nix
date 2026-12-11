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

{ config, vars, pkgs, flakeRoot, ... }:
let
    vhost = "warden.${vars.network.DNS.domain}.${vars.network.DNS.tld}";
in
{
    age.secrets.vaultwardenEnv = {
        file = "${flakeRoot}/secrets/vaultwarden-env.age";
    };

    services.vaultwarden = {
        enable = true;
        package = pkgs.vaultwarden-postgresql;
        dbBackend = "postgresql";
        
        configurePostgres = true;

        environmentFile = config.age.secrets.vaultwardenEnv.path;

        config = {
            DOMAIN = "https://${vhost}";
            SIGNUPS_ALLOWED = false;

            ROCKET_ADDRESS = "127.0.0.1";
            ROCKET_PORT = vars.services.vaultwarden.http_port;
            ROCKET_LOG = "critical";

            SMTP_HOST = "mail.${vars.network.DNS.domain}.${vars.network.DNS.tld}";
            SMTP_SECURITY = "force_tls";
            SMTP_FROM = "noreply@warden.neekokun.com"; # Requires SMTP_PASSWORD in the env file
            SMTP_USERNAME = "noreply@warden.neekokun.com";
            SMTP_FROM_NAME = "neekokun.com Vaultwarden server";
        };
    };

    services.nginx.virtualHosts."${vhost}" = config.my.nginx.commonVHost // {
        locations."/" = {
            proxyPass = "http://127.0.0.1:${toString vars.services.vaultwarden.http_port}";
            proxyWebsockets = true;
        };
    };
}