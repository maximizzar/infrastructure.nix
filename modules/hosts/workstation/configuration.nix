# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.workstationConfiguration =
    { upkgs, pkgs, ... }:
    let
      modules = with self.nixosModules; [
        systemdBoot
        kdePlasma
        networkingDefault
        music-production

        psysonic

        ./_disko-config.nix
        ./_networking.nix
      ];
    in
    {
      imports = modules;
      hardware.facter.reportPath = ./facter.json;

      swapDevices = [
        {
          device = "/swap/swapfile";
          size = 8 * 1024; # Creates an 8GB swap file
        }
      ];

      features = {
        command-line.enable = true;
        desktop.enable = true;
        dev-tooling.enable = true;
        gaming.enable = true;
      };

      users.users = {
        maximizzar.enable = true;
        Linix.enable = true;
      };

      # As long as password is set
      security.sudo.wheelNeedsPassword = false;

      musnix.kernel.realtime = false;

      # List packages installed in system profile.
      environment.systemPackages = with pkgs; [
        upkgs.bitwarden-desktop

        keepassxc
        translate-shell

        jellyfin-desktop

        maple-mono.NF-CN
      ];

    };
}
