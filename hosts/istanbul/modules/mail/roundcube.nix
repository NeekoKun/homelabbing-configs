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

{ config, vars, pkgs, ... }:

let
    vhost = "webmail.${vars.network.DNS.domain}.${vars.network.DNS.tld}";
in
{
    services.roundcube = {
        enable = true;
        hostName = vhost;

        extraConfig = ''
            $config['imap_host'] = 'ssl://mail.${vars.network.DNS.domain}.${vars.network.DNS.tld}:993';
            $config['smtp_host'] = 'tls://mail.${vars.network.DNS.domain}.${vars.network.DNS.tld}:465';
            $config['smtp_user'] = '%u';
            $config['smtp_pass'] = '%p';
        '';

        dicts = with pkgs.aspellDicts; [
            en
            it
        ];

        plugins = [
            "persistent_login"
            "ident_switch"
        ];
    };

    services.nginx.virtualHosts.${config.services.roundcube.hostName} = {
        forceSSL = false;
        enableACME = false;
        listen = [
            {
                addr = "127.0.0.1";
                port = 8000;
            }
        ];
    };
}