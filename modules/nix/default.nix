# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.nix = { lib, ... }: {
    nix.enable = true;
    system.stateVersion = lib.mkDefault "26.11";
  };
}
