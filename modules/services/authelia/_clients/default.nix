# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ lib, ... }: {
  imports = [
    ./forgejo.nix
    ./grafana.nix
    ./immich.nix
    ./mealie.nix
    ./navidrome.nix
    ./opencloud.nix
  ];

  options.autheliaClientDefaults = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
  };

  config.autheliaClientDefaults = {
    authorization_policy = "two_factor";
    consent_mode = "implicit";
  };
}
