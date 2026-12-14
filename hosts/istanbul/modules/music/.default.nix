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

{ config, vars, ... }:

{
    # Need user and group, mound MUSIC label to /data/music, create /tmp/music for downloads
    users.groups.music = { };

    users.users.music = {
        isSystemUser = true;
        group = "music";
    };

    fileSystems."/data/music" = {
        device = "/dev/disk/by-label/MUSIC";
        fsType = "ext4";
        options = [
            "nofail"
        ];
    };

    systemd.tmpfiles.rules = [
      "d /data/music 02750 music music - -" # Final music destination dir
      "d /tmp/music  02770 music music - -" # Torrent download dir
    ];

    imports = [
        ./navidrome.nix
        #./lidarr.nix
        #./prowlarr.nix
        #./flaresolverr.nix
        #./qbittorrent.nix
        #./netns.nix
        #./vpn.nix
    ];
}