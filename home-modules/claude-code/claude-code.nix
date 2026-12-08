# SPDX-FileCopyrightText: 2026 Intelligent Space Systems Laboratory, The University of Tokyo
# SPDX-FileCopyrightText: 2026 Riki Nakamura
#
# SPDX-License-Identifier: MIT OR Apache-2.0

{ config, ... }:

{
  imports = [ ./managed-settings.nix ];

  programs.claude-code = {
    enable = true;
    context = ./CLAUDE.md;
    rulesDir = ../agents/rules;
    skills = ../agents/skills;
  };

  local.claudeCode.managedSettings = {
    inherit (config.local.agents) permissions;

    defaults = {
      "$schema" = "https://json.schemastore.org/claude-code-settings.json";
      theme = "dark";
      model = "opus";
      modelSettings.claude-opus-5-5.effortLevel = "high";
      attribution = {
        pr = "";
        sessionUrl = false;
      };
    };

    hooks.PreToolUse = [
      {
        matcher = "Bash";
        hooks = [
          {
            type = "command";
            inherit (config.local.agents.subcommandGuard) command;
            timeout = 30;
            onFailure = "block";
          }
        ];
      }
    ];
  };
}
