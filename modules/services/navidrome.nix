# SPDX-FileCopyrightText: 2026 maximizzar <mail@maximizzar.de>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  flake.nixosModules.services = { inventory, ... }: {
    services.navidrome = {
      withPlugins = p: [
        p.apple-music
        p.listenbrainz-daily-playlist
      ];

      settings = {
        # Basic configuration
        MusicFolder = "/media/music";
        LogLevel = "WARN";
        Address = "unix:/navidrome.sock";
        BaseUrl = inventory.services.navidrome.BaseUrl;
        EnableInsightsCollector = true;

        # Advanced configuration
        CoverArtQuality = 100;
        DefaultTheme = "Gruvbox Dark";
        DefaultUIVolume = 50;
        EnforceNonRootUser = true;
        EnableArtworkUpload = false;
        # Sort names containing numbers in human order (Foo 2 before Foo 10).
        # Off by default because it can slow down large libraries, see #6015
        EnableNaturalSorting = false;
        EnableWebPEncoding = true;
        ImageCacheSize = "256GB";
        LastFM.Enabled = false;
        # PasswordEncryptionKey = ""; # TODO add key with sops
        Prometheus = {
          #Enabled = cfg.metrics.enable;
          Password = ""; # TODO add key with sops
        };
        RecentlyAddedByModTime = false;

        Scanner = {
          GroupAlbumReleases = true;

          WatcherWait = "30s";
          ScanOnStartup = false;
          PurgeMissing = "never";
        };
        SessionTimeout = "32h";
        Subsonic = {
          ArtistParticipations = true;
          EnableAverageRating = false;
        };
        Transcoding = {
          EnableCancellation = true;
          MaxConcurrent = 8;
          MaxConcurrentPerUser = 3;
        };
        TranscodingCacheSize = "150MiB";
        UICoverArtSize = 800;
        UIPlaybackReportInterval = "45s";
      };

    };
  };
}
