# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      services.printing =
        let
          server = config.features.server.enable;
          desktop = config.features.desktop.enable;
        in
        {
          enable = lib.mkDefault desktop;
          drivers = with pkgs; [ gutenprint ];
          tempDir = lib.mkDefault "/tmp/cups";
          cups-pdf.enable = lib.mkDefault desktop;
          logLevel = lib.mkDefault "error";
          openFirewall = lib.mkDefault server;
          defaultShared = lib.mkDefault server;
          listenAddresses = [ (if server then "*:631" else "localhost:631") ];
          startWhenNeeded = if server then false else true;
        };
    };
}
