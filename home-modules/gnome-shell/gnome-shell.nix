# SPDX-FileCopyrightText: 2026 Riki Nakamura
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.local.desktop.enable {
    programs.gnome-shell = {
      enable = true;
      extensions = [
        { package = pkgs.gnomeExtensions.gtile; }
        { package = pkgs.gnomeExtensions.soft-brightness-plus; }
      ];
    };
  };
}
