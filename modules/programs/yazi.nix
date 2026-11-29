# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.programs =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.yazi = {
        enable = lib.mkDefault (config.features.command-line.enable && config.features.desktop.enable);
        flavors.gruvbox-dark =
          let
            gruvbox-dark = pkgs.fetchFromGitHub {
              owner = "bennyyip";
              repo = "gruvbox-dark.yazi";
              rev = "main";
              hash = "sha256-ctGclLIOVQIXSM+8RJL43hEx1C7ecxAgjPs7BzZHo4A=";
            };
          in
          gruvbox-dark;

        settings.theme.flavor = {
          dark = "gruvbox-dark";
        };

      };

    };
}
