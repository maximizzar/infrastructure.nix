# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { config, lib, ... }: {
    services.jellyfin = {
      forceEncodingConfig = true;

      hardwareAcceleration = {
        device = "";
        enable = false;
        type = "";
      };
      openFirewall = lib.mkDefault true;
      transcoding = {
        enableHardwareEncoding = config.services.jellyfin.hardwareAcceleration.enable;
        encodingPreset = "slow";
        hardwareDecodingCodecs = {
          h264 = true;
          h265 = true;
        };
        hardwareEncodingCodecs = {
          h264 = true;
          h265 = true;
        };
        maxConcurrentStreams = 2;
      };

    };
  };
}
