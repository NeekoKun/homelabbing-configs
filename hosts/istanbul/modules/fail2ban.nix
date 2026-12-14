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
    services.fail2ban = {
        enable = true;

        ignoreIP = [ "127.0.0.1/8" "::1" ];

        bantime-increment = {
            enable = true;
            formula = "ban.Time * math.exp(float(ban.Count+1)*banFactor)/math.exp(1*banFactor)";
            maxtime = "168h";
            overalljails = true;
        };

        jails = {
            nginx-modsecurity.settings = {
                enabled = true;
                filter = "nginx-modsecurity";
                backend = "systemd";
                journalmatch = "_SYSTEMD_UNIT=nginx.service";

                port = "http,https";
                maxretry = 5;
                findtime = "10m";
                bantime = "1h";
            };

            sshd.settings = {
                enabled = true;
                port = "4343";
                backend = "systemd";
                filter = "sshd";

                maxretry = 5;
                bantime = "1h";
            };
        };
    };

    environment.etc = {
        "fail2ban/filter.d/nginx-modsecurity.conf".text = ''
            [Definition]
            failregex = ^.*ModSecurity: Access denied with code 403\b.*client: <HOST>(?:,|$)
            ignoreregex =
        '';
    };
}
