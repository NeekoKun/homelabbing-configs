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
  description = "NixOS configuration for my homeserver";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    owasp-crs = {
      url = "github:coreruleset/coreruleset";
      flake = false;
    };

    sshKeyManager = {
      url = "git+https://codeberg.org/NeekoKun02/key-manager";
    };

    wikiContent = {
      url = "path:./wiki";
      flake = false;
    };

    myWiki = {
      url = "git+https://codeberg.org/NeekoKun02/homelab-wiki.git";
      #inputs.contents.follows = "wikiContent";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    authentik-nix = {
      url = "github:nix-community/authentik-nix";
    };

  };

  outputs = inputs@{ self, nixpkgs, agenix, authentik-nix, sshKeyManager, owasp-crs, ... }:
    let
      vars = {
        services = {
          prometheus = {
            http_port = 9696;
          };

          loki = {
            http_port = 3100;
            grpc_port = 9096;
          };

          grafana = {
            port = 2342;
          };

          navidrome = {
            http_port = 4533;
          };

          flaresolverr = {
            http_port = 8191;
          };

          prowlarr = {
            http_port = 9696;
          };

          lidarr = {
            http_port = 8686;
          };

          qbittorrent = {
            http_port = 8181;
          };

          synapse = {
            http_port = 8008;
          };

          coturn = {
            port = 3478;
            tls_port = 3480;
          };

          vaultwarden = {
            http_port = 8222;
          };

          forgejo = {
            http_port = 3000;
          };
        };

        network = {
          DNS = {
            domain = "neekokun";
            tld = "com";
            token = "9c347773-7657-4258-88e1-5ff06eab805e";
          };

          netns = {
            media-isolated-vpn = "media-vpn";
            media-isolated-vpn-host = "media-vpn-host";
          };

          interfaces = {
            wan = "enp0s20u3c2";
            lan = "enp0s3";
          };

          internal = {
            istanbul = "192.168.2.1";
            rome = "192.168.2.2";
            babylon = "192.168.2.3";
            alexandria = "192.168.2.4";
            subnet  = "192.168.2.0/24";
            mask = "255.255.255.0";
          };
        };
      };

      mkHost = name: extraModules: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit vars inputs;
          flakeRoot = ./.;
        };
        modules = [
          agenix.nixosModules.default
          ./configuration.nix
          ./hosts/${name}/.default.nix
        ] ++ extraModules;
      };
    in
    {
      nixosConfigurations = {

        # Gateway Configs
        istanbul = mkHost "istanbul" [
          authentik-nix.nixosModules.default
          sshKeyManager.nixosModules.default
        ];

        # Data Aggregation Configs
        rome = mkHost "rome" [];

        # Synapse Configs
        babylon = mkHost "babylon" [];

        # Navidrome + Nextcloud + Vaultwarden Configs
        alexandria = mkHost "alexandria" [];
      };
    };
}

