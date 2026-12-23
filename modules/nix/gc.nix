# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.nix = {
    nix.gc = {
      automatic = true;
      persistent = true;
      randomizedDelaySec = "1800";
      options = "--delete-older-than 30d";
    };
  };
}
