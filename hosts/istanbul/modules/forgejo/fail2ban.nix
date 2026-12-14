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

{ pkgs, ... }:

{
    imports = [ ../fail2ban.nix ];

    services.fail2ban = {
        jails = {
            forgejo-logins.settings = {
                enabled = true;
                port = "http,https";
                backend = "systemd";
                filter = "forgejo-failed-login";
                journalmatch = "_SYSTEMD_UNIT=forgejo.service";

                maxretry = 5;
                findtime = "10m";
                bantime = "1h";
            };
        };
    };

    environment.etc = {
        "fail2ban/filter.d/forgejo-failed-login.conf".text = ''
            [Definition]
            failregex = ^.*Failed authentication attempt for \S+ from <HOST>:\d+:.*$
            ignoreregex =
        '';
    };
}
