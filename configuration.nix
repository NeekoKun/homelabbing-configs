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
  imports =
    [
      ./hardware-configuration.nix
      ./nixos/.default.nix
    ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nix.gc = {
    automatic = true;
    dates = "daily";
  };

  # Cleanup old Generations
  systemd.services.nix-delete-old = {
    description = "Delete old Nix generations";
    after = [ "nix-daemon.service" ];

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.nix}/bin/nix-env --delete-generations +5 -p /nix/var/nix/profiles/system";
    };
  };

  systemd.timers.nix-delete-old = {
    description = "Timer for deleting old Nix generations";

    wantedBy = [ "timers.target" ];

    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
    };
  };

  # Make user configuration immutable (forces password from hashedPasswordFile)
  users.mutableUsers = false;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [ "consoleblank=60" "usbcore.autosuspend=-1" ];

  # Set your time zone.
  time.timeZone = "Europe/Rome";

  systemd.services."getti@tty1".enable = false;

  age.secrets.adminPassword.file = ./secrets/admin-password.age;

  users.users.admin = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    password = "1234";
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP1SORqrVF2xg0MlOIi9xT82lBal98BPipIuHZIpQMfN neeko@gremlin"
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAtd6UrnHEsdB1w+bMbmj1dnx/D41Bmxqq8ASVjVrv0x1USXsSLAj/GiN047ohCj18LLzClAdlhyNZmH63FgBWQwHIYGicgBn1OkGM+K1CsIwrnd3BoGoWMo/dKrAhoyONevwlXeFc0vX7moQGoQ1KPJxrCHSD+qGFth6QrxHbrA3cLq9KHoCCVmRGdeBxvzFgzF5ludl+A0fcLAogqQxd6d0Bp7flFu57v+jrdhyz2nu+lBFGrOw0xSA7WDhbsiFd6proUH7zHQupFItIY1iXQiEmvozM3GI/KdaoWB1K36dX1J//NSOmPIAtRWT95tGXLAK6YhDE8WE8ZRF85IHqAFC6q2I1C5Fx6FIxMqvgk3u7qF7T+XSPE3byUC1bSx+WzHN1zNf3f1WD/qEWeW36ic5D5I6vveB1gw+sATvaJHoSNS48gvPxJ/0cNekJgkiGX7RCcl6NYSdN2c8df7liB0Mq8+hFKqzhkzDD6B0TZ53csCxZVnXDMOlJ9Lbps/FeZGss4qob1VJf+Ti4aymcRKkQGHFpRAb0HFcAeAE+THYSlc8kWQFh7uVvLWUXWkYwXz/Y3wA76vh6Q4miIhwmVC/TSLO0abCmOL88ZitfEzm8bMRHmGImAZ6FBrDt2VfmLop7+HnaHRwHhkwtDD/XiVAJ5OwahECFJ+8SgFoRRVlK2IC4OLg8LiMdQRdnBSojN+cspsCRzxLih+yp1SEPHlCMvFugAq3NYpILmiaOGLFOCJqkqJ/qlI/Jd0Hy1DCUjz4rcx8c5DvBowGFKrdAAsGoQ5cLdbxYBL+c3PFXvyC0J6Fmhotbr8Fhv/h7E7G9Du6JxpdcsAVRIICS1VW++7G2CZfqp/hZqdoc90Sau4vP+Fz6Ww/DfIteZCSZcwnuoxDrVpwJhKo65SMJsYtYVHaJBYrbD9Jghpzg7FKfmY/Egc8xLccdeHroHO301dQuY5tRlwLSqqJAT063hXCOowgYFO2d001LkKYOahx8Rc1ongIdPYhuskz7Q99axiphOhwbqMy8Fg1jqy0OgJ+/ROKDnPFGcjLCSkiT1q5Ha5+qU//CPlVNJZHqtgZNQcykkUybJ/jT7kWHDP23RzrcaFXB8IWar2VVSiFtfvl0ptAbLFVQFrRnpP2uDkCLP1aemVQ1XfvqeUrTKKRp+LE5cEHMMFzudHCpxzuyxqj5iLPABUQW4ebfcM7mpNgnSSXiUDIEbaEa+4FdgiRDWNx+u91fTMbGqKiuUhlFjeDfhor21yjMlK30dCXmmbCQYh1r+uRhjt4VAa9/dZTbw9+vcWsbIOkZ4jnOue2kupffHpt9cZ6tMnegELQlnZX2zVqznx/n+yNb7NJ5nTB1rSIPWgD33/9cIS1lv5N4QX1+Jma2HiHnjHep5CgO07oG/wAHgJgJNXwluu1Og1S6tb6w+Q7hxk6m5ViCVGqmJstBhW9yLdG4w4DZWF+Ri9SkD5jWI+K6GtCWNcSlTtgZlLcp5q2UWUgMdI6KWsqXp7IWdsOClSjpDJG6+4C2rp2EkkoleDBNhzMNdksZ0NQS2yT2DC5Fx14Fkacg0CxE8zUdOuMdWk73UHar3vO0fRgsd9FxvP3vOoML7Eold7gnuzctPXpPReIkTdYMbNdTPF2ozdT+hScERjaJzOAxebQsjWrwnQCwLW4BbcJG6YUenFRqBAYJ9tgphJZRhinAaew4ODbsQs3F9DCpC2wwl3Z3GmPzloECN7srjLqm7gW2r3UIe7C8Xa5VAHphVmqQfY3EqMLbr5uvnNhZaj/e8R0v+Qd4 neeko@gremlin"
    ];
  };

  environment.systemPackages = with pkgs; [
    vim
    wget
    tree
    cbonsai
    tmux
    git
    pastel
    nodejs_26

    # Tools
    python3
    zip
    gh
    jq
    stress-ng
    tshark
    dig
    mlocate
    fio
    net-tools
    
    # Monitoring
    usbutils
    pciutils
    btop
    htop
    fastfetch
    duf
    tcpdump
    tshark
  ];
  
  system.stateVersion = "26.05";
}
