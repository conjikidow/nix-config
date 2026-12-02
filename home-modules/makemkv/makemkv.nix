# SPDX-FileCopyrightText: 2026 Riki Nakamura
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{
  config,
  lib,
  pkgs,
  nixpkgsUnstable,
  ...
}:

{
  nixpkgs.overlays = [
    (_final: prev: {
      inherit
        (import nixpkgsUnstable {
          inherit (prev.stdenv.hostPlatform) system;
          inherit (prev) config;
        })
        makemkv
        ;
    })
  ];

  home.packages = lib.mkIf (config.local.desktop.enable && pkgs.stdenv.hostPlatform.isx86_64) [
    pkgs.makemkv
  ];
}
