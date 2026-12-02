# SPDX-FileCopyrightText: 2026 Riki Nakamura
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, lib, ... }:

let
  inherit (lib.hm.gvariant) mkArray mkTuple type;

  strings = mkArray type.string;

  folders = {
    LibreOffice = {
      name = "LibreOffice";
      apps = [
        "libreoffice-startcenter.desktop"
        "libreoffice-writer.desktop"
        "libreoffice-calc.desktop"
        "libreoffice-impress.desktop"
        "libreoffice-math.desktop"
      ];
    };
    Documents = {
      name = "Documents";
      apps = [
        "org.gnome.Papers.desktop"
        "com.github.jeromerobert.pdfarranger.desktop"
        "diffpdf.desktop"
        "simple-scan.desktop"
      ];
    };
    Graphics = {
      name = "Graphics";
      categories = [ "Graphics" ];
      excluded-apps = [
        "org.gnome.Papers.desktop"
        "simple-scan.desktop"
      ];
    };
    AudioVideo = {
      name = "Audio & Video";
      categories = [ "AudioVideo" ];
    };
    Internet = {
      name = "Internet & Communication";
      categories = [ "Network" ];
      excluded-apps = [ "snap-store_snap-store.desktop" ];
    };
    System = {
      name = "System";
      apps = [
        "net.nokyan.Resources.desktop"
        "org.gnome.Logs.desktop"
        "org.gnome.baobab.desktop"
        "org.gnome.DiskUtility.desktop"
        "usb-creator-gtk.desktop"
      ];
    };
    Software = {
      name = "Software";
      apps = [
        "snap-store_snap-store.desktop"
        "update-manager.desktop"
        "firmware-updater_firmware-updater.desktop"
        "org.gnome.Extensions.desktop"
      ];
    };
    Language = {
      name = "Language & Text";
      apps = [
        "gnome-language-selector.desktop"
        "org.freedesktop.IBus.Setup.desktop"
        "setup-mozc.desktop"
        "org.gnome.Characters.desktop"
        "org.gnome.font-viewer.desktop"
      ];
    };
    Accessories = {
      name = "Accessories";
      apps = [
        "org.gnome.Calculator.desktop"
        "org.gnome.Calendar.desktop"
        "org.gnome.clocks.desktop"
        "org.gnome.TextEditor.desktop"
        "vim.desktop"
      ];
    };
    Utilities = {
      name = "Utilities";
      apps = [
        "org.gnome.DejaDup.desktop"
        "org.gnome.FileRoller.desktop"
        "org.gnome.seahorse.Application.desktop"
        "org.gnome.Sysprof.desktop"
        "org.gnome.Yelp.desktop"
      ];
    };
  };

  mkFolder =
    {
      name,
      apps ? [ ],
      categories ? [ ],
      excluded-apps ? [ ],
    }:
    {
      inherit name;
      translate = false;
      apps = strings apps;
      categories = strings categories;
      excluded-apps = strings excluded-apps;
    };
in
{
  config = lib.mkIf config.local.desktop.enable {
    dconf.settings = {
      "org/gnome/desktop/input-sources" = {
        sources = [
          (mkTuple [
            "ibus"
            "mozc-jp"
          ])
        ];
      };

      "org/gnome/desktop/interface" = {
        accent-color = "teal";
        clock-show-seconds = true;
        clock-show-weekday = true;
        color-scheme = "prefer-dark";
        gtk-theme = "Yaru-prussiangreen-dark";
        icon-theme = "Yaru-prussiangreen-dark";
        show-battery-percentage = true;
      };

      "org/gnome/desktop/calendar".show-weekdate = true;
      "org/gnome/desktop/notifications".show-in-lock-screen = false;
      "org/gnome/desktop/privacy".report-technical-problems = true;

      "org/gnome/nautilus/preferences".default-folder-viewer = "list-view";
      "org/gtk/settings/file-chooser".sort-directories-first = true;

      "org/gnome/shell" = {
        favorite-apps = [
          "org.gnome.Settings.desktop"
          "org.gnome.Nautilus.desktop"
          "org.gnome.Ptyxis.desktop"
          "com.microsoft.VSCode.desktop"
          "google-chrome.desktop"
          "slack.desktop"
        ];
      };
      "org/gnome/shell/app-switcher".current-workspace-only = true;

      "org/gnome/shell/extensions/dash-to-dock" = {
        dash-max-icon-size = 36;
        isolate-monitors = true;
        isolate-workspaces = true;
        show-trash = false;
      };
      "org/gnome/shell/extensions/ding".show-home = false;

      "org/gnome/desktop/app-folders".folder-children = lib.attrNames folders;
    }
    // lib.mapAttrs' (
      id: folder: lib.nameValuePair "org/gnome/desktop/app-folders/folders/${id}" (mkFolder folder)
    ) folders;
  };
}
