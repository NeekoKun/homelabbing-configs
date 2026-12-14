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

{
  imports = [
    ./kmscon.nix
    #./vector.nix
    
    ./openssh.nix
    
    #./suricata.nix
    ./nginx.nix
    ./hysteria.nix
    ./ddns.nix
    #./coturn.nix
    #./geoip.nix
    ./dns.nix

    ./mail/.default.nix

    ./forgejo/.default.nix
    ./fail2ban.nix
    #./authentik/.default.nix
    #./nextcloud.nix
    ./music/.default.nix
  ];
}
