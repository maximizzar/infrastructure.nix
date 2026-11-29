# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ inventory, ... }:
let
  host = inventory.overlay.sites.genesis.hosts.workstation;
in
{
  networking = { inherit (host) hostName domain; };
  maximizzar.networking.default = {
    Interface = "enp7s9";
    inherit (host) MACAddress;
  };
}
