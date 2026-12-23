# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.security = { config, lib, ... }: {
    security.auditd.enable = lib.mkDefault config.security.apparmor.enable;
  };
}
