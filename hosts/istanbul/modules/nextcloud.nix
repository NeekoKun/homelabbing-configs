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

{ config, vars, flakeRoot, lib, ... }:

{
    age.secrets.nextcloudAdminPassword = {
        file = "${flakeRoot}/secrets/nextcloud-admin-password.age";
    };

    age.secrets.nextcloudDBPassword = {
        file = "${flakeRoot}/secrets/nextcloud-database-password.age";
    };

    services.postgresql = {
        enable = true;
        ensureDatabases = [ "nextcloud" ];
        ensureUsers = [
            {
                name = "nextcloud";
                ensureDBOwnership = true;
                ensureClauses = {
                    password = "nextcloud"; # bruh
                };
            }
        ];
    };

    services.nextcloud = {
        enable = true;
        https = true;
        hostName = "nextcloud.${vars.network.DNS.domain}.${vars.network.DNS.tld}";

        config = {
            adminpassFile = config.age.secrets.nextcloudAdminPassword.path;
            dbtype = "pgsql";
            dbhost = "localhost";
            dbuser = "nextcloud";
            dbname = "nextcloud";
            dbpassFile = config.age.secrets.nextcloudDBPassword.path;
        };

        extraApps = {
            inherit (config.services.nextcloud.package.packages.apps) mail contacts calendar tasks;
        };

        settings = {
            maintenance_window_start = 1;
            default_phone_region = "EN";
            log_type = "systemd";
            serverid = 0;
        };
    };

    services.nginx.virtualHosts.${config.services.nextcloud.hostName} = {
        forceSSL = true;
        useACMEHost = "${vars.network.DNS.domain}.${vars.network.DNS.tld}";
    };
}