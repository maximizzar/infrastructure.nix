# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.features = { config, lib, ... }: {
    options.features.server.enable = lib.mkEnableOption "Collection of Options and packages for a server deployment.";
    config = lib.mkIf config.features.server.enable { };
  };
}
