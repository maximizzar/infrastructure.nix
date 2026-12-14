# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.programs = { config, lib, ... }: {
    programs.chromium = {
      enable = lib.mkDefault config.features.desktop.enable;
      extraOpts = {
        "BrowserSignin" = 0;
        "SyncDisabled" = true;
        "PasswordManagerEnabled" = false;
        "SpellcheckEnabled" = true;
        "SpellcheckLanguage" = [
          "de"
          "en-US"
        ];

        extensions = [ "ddkjiahejlhfcafbddmgiahcphecmpfh" ];
        enablePlasmaBrowserIntegration = config.services.desktopManager.plasma6.enable;
      };

    };

    security.chromiumSuidSandbox.enable = lib.mkDefault config.programs.chromium.enable;
  };
}
