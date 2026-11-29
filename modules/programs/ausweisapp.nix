# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.programs = { config, lib, ... }: {
    programs.ausweisapp = {
      enable = lib.mkDefault config.features.desktop.enable;
      openFirewall = true;
    };
  };
}
