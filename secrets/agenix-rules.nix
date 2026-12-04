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

let
  admin    = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILgKYlvJErcUXAZXsnhaU47dkfrURUT/qQuHFVDg571o admin@istanbul";
  
  istanbul = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBreLL9YCDhyqRmtEr/ieAU8sJ/igt8FQ1gj7hpUCgP0 root@istanbul";
  rome     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC0yYswP+ivHjRZmM25CIhgN0AsDz+qJfRzuQdPZ6Q5Q root@rome";
  babylon  = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGEz/MWFcawlr329O1dCeuQo/fDWXLwbybgJRZAaaOXi root@babylon";
  alexandria   = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICFKu+epULjNWFQRLVqMWb9+O0QNbLimHu648QvPM6Vn root@alexandria";

  allHosts = [ admin istanbul rome babylon alexandria ];
in
{
  "admin-password.age".publicKeys = allHosts;
  "ssh-key-manager-password.age".publicKeys = [ admin istanbul ];
  "cloudflare-env.age".publicKeys = [ admin istanbul ];           #TODO: REENCRYPT ASAP
  "cloudflare-acme.age".publicKeys = [ admin istanbul ];          #TODO: REENCRYPT ASAP
  "authentik-secrets.age".publicKeys = [ admin istanbul ];        #TODO: REENCRYPT ASAP
  "proton-private-key.age".publicKeys = [ admin istanbul ];       #TODO: REENCRYPT ASAP
  "maxmind-license-key.age".publicKeys = [ admin istanbul ];      #TODO: REENCRYPT ASAP
  "nextcloud-admin-password.age".publicKeys = [ admin istanbul ];
  "nextcloud-database-password.age".publicKeys = [ admin istanbul ];
  "forgejo-mailer-password.age".publicKeys = [ admin istanbul ];
  "forgejo-admin-password.age".publicKeys = [ admin istanbul ];

  "coturn-secret.age".publicKeys = [ admin istanbul babylon ];
  "vaultwarden-env.age".publicKeys = [ admin alexandria ];
}
