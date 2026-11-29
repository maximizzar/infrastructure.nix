# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ self, ... }: {
  flake.nixosModules.qemuVm = { lib, ... }: {
    imports = with self.nixosModules; [
      qemuVmHardware
      host

      kernelLockdown
      nixHardened
      networkingDefault
      sshServer
      cliTooling
    ];

    features = {
      command-line.enable = true;
      qemu-guest.enable = true;
    };

    maximizzar.networking.default.enable = lib.mkDefault true;
  };
}
