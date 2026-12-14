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

{ config, vars, lib, pkgs, flakeRoot, ... }:

let
    vhost = "git.${vars.network.DNS.domain}.${vars.network.DNS.tld}";
    inherit (lib.lists) head;
in
{
    imports = [
        ../postgresql.nix
        ../mail/.default.nix
        ./fail2ban.nix
    ];

    services.nginx.virtualHosts."${vhost}" = config.my.nginx.commonVHost // {
        extraConfig = ''
            client_max_body_size 512M;
            modsecurity on;
            modsecurity_rules_file /etc/nginx/modsecurity.conf;
        '';

        locations."/" = {
            proxyPass = "http://localhost:${toString vars.services.forgejo.http_port}";
        };
    };

    users.groups."forgejo-mail".members = [ "forgejo" "postgres" ];
    age.secrets.forgejoMailerPassword = {
        file = "${flakeRoot}/secrets/forgejo-mailer-password.age";
        mode = "440";
        owner = "forgejo";
        group = "forgejo-mail";
    };

    services.forgejo = {
        enable = true;
        database.type = "postgres";
        lfs.enable = true;

        settings = {
            server = {
                DOMAIN = vhost;
                ROOT_URL = "https://${vhost}/";
                HTTP_PORT = vars.services.forgejo.http_port;
                SSH_PORT = head config.services.openssh.ports;
                ENABLE_CAPTCHA = true;
                REQUIRE_CAPTCHA_FOR_LOGIN = true;
            };

            service.DISABLE_REGISTRATION = true;

            actions = {
                ENABLED = true;
                DEFAULT_ACTIONS_URL = "github";
            };

            mailer = {
                ENABLED = true;
                PROTOCOL = "smtps";
                SMTP_ADDR = "mail.${vars.network.DNS.domain}.${vars.network.DNS.tld}";
                SMTP_PORT = 465;
                FROM = "noreply@${vhost}";
                USER = "noreply@${vhost}";
            };
        };

        secrets = {
            mailer.PASSWD = config.age.secrets.forgejoMailerPassword.path;
        };
    };

    age.secrets.forgejoAdminPassword = {
        file = "${flakeRoot}/secrets/forgejo-admin-password.age";
        owner = "forgejo";
    };

    # Create a default root (admin) account as well as provisioning the mailer user and domain
    systemd.services.forgejo.preStart = let
        adminCmd = "${lib.getExe config.services.forgejo.package} admin user";
        pwd = config.age.secrets.forgejoAdminPassword.path;
        user = "root";
    in ''
        ${adminCmd} create --admin --email "root@localhost" --username ${user} --password "$(tr -d '\n' < ${pwd})" || true
    '';


    systemd.services.forgejo-db-setup = {
        description = "Initialize Forgejo-related DB data (mail domain and username)";

        requires = [ "postgresql.service" ];
        after = [ "postgresql.service" ];

        before = [ "forgejo.service" ];
        requiredBy = [ "forgejo.service" ];

        serviceConfig = {
            Type = "oneshot";
            User = "postgres";
        };

        script = ''
            PASSWORD=$(cat ${config.age.secrets.forgejoMailerPassword.path})
            HASH=$(${config.services.dovecot2.package}/bin/doveadm pw -s ARGON2ID -p "$PASSWORD")

            ${pkgs.postgresql}/bin/psql -d mail -v ON_ERROR_STOP=1 -v hash="$HASH" <<'SQL'
                INSERT INTO domains (name)
                VALUES ('git.${vars.network.DNS.domain}.${vars.network.DNS.tld}')
                ON CONFLICT DO NOTHING;

                INSERT INTO users (localpart, domain, password_hash)
                VALUES ('noreply', 'git.${vars.network.DNS.domain}.${vars.network.DNS.tld}', :'hash')
                ON CONFLICT (localpart, domain)
                DO UPDATE SET password_hash = EXCLUDED.password_hash;
            SQL

            unset PASSWORD HASH
        '';
    };
}