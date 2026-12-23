# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.security =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      security.apparmor = {
        #enable = lib.mkDefault config.features.server.enable;

        includes = {
          "abstractions/base" = ''
            /nix/store/*/bin/** mr,
            /nix/store/*/lib/** mr,
            /nix/store/** r,
            ${lib.getExe' pkgs.coreutils "coreutils"} rix,
            ${lib.getExe' pkgs.coreutils-full "coreutils"} rix,
          '';
        };

        policies = {
          hello = {
            enable = true;
            enforce = true;
            profile = ''
              abi <abi/4.0>,
              include <tunables/global>
              profile hello ${lib.getExe pkgs.hello} {
                include <abstractions/base>
              }
            '';
          };

        };

      };
    };
}
