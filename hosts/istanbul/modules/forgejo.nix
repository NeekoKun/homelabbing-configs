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

{ config, vars, flakeRoot, ... }:

let
    vhost = "git.${vars.network.DNS.domain}.${vars.network.DNS.tld}";
in
{
    services.nginx.vhost = config.my.nginx.commonVHost // {
        extraConfig = ''
            client_max_body_size 512M;
        '';

        location."/" = {
            proxyPass = "http://localhost:${toString vars.network.services.forgejo.http_port}";
        }
    };

    age.secrets.forgejoMailerPassword = {
        file = "${flakeRoot}/secrets/forgejo-mailer-password.age";
        mode = "400";
        owner = "forgejo";
    };

    services.forgejo = {
        enable = true;
        database.type = "postgres";
        lfs.enable = true;

        settings = {
            server = {
                DOMAIN = vhost;
                ROOT_URL = "https://${vhost}/";
                HTTP_PORT = vars.network.services.forgejo.http_port;
            };

            service.DISABLE_REGISTRATION = true;

            actions = {
                ENABLED = true;
                DEFAULT_ACTIONS_URL = "github";
            };

            mailer = {
                ENABLED = true;
                SMTP_ADDR = "${vars.network.DNS.domain}.${vars.network.DNS.tld}";
                FROM = "noreply@${vars.network.DNS.domain}.${vars.network.DNS.tld}";
                USER = "noreply@${vars.network.DNS.domain}.${vars.network.DNS.tld}";
            };
        };

        secrets = {
            mailer.PASSWD = config.age.secrets.forgejo-mailer-password.path;
        };
    };
}