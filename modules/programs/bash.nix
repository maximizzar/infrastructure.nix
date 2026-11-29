# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.programs = {
    programs.bash = {
      enable = true;
      blesh.enable = true;
    };
  };
}
