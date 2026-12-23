# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, lib, ... }: {
    services.jellyfin = {
      openFirewall = lib.mkDefault true;
      transcoding = {
        enableHardwareEncoding = config.services.jellyfin.hardwareAcceleration.enable;
        encodingPreset = "slow";
        maxConcurrentStreams = 2;
      };
    };
  };
}
