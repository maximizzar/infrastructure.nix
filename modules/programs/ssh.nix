# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.programs =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.ssh = {
        forwardX11 = false;
        knownHosts = {
          codeberg = {
            hostNames = [ "codeberg.org" ];
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIVIC02vnjFyL+I4RHfvIGNtOgJMe769VTF1VR4EB3ZB";
          };

          forgejo = {
            hostNames = [ "ssh.forgejo.maximizzar.io" ];
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGhfTDt0pHZ92otpjS8nu7BLE7F+obi+rTzlctcHYHWb";
          };

          github = {
            hostNames = [ "github.com" ];
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
          };

          gitlab = {
            hostNames = [ "gitlab.com" ];
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAfuCHKVTjquxvt6CM6tdG4SLp1Btn/nOeHHE5UOzRdf";
          };

          gitlabAachen = {
            hostNames = [ "git-ce.rwth-aachen.de" ];
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILcDTk51mR9P2vUuMPOoAJgialLWOz3LJwnYbGkIyk0C";
          };

        };
        startAgent = lib.mkDefault config.features.desktop.enable;
        askPassword =
          if config.services.desktopManager.plasma6.enable then
            "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass"
          else
            "${pkgs.x11_ssh_askpass}/libexec/x11-ssh-askpass";
      };
    };
}
