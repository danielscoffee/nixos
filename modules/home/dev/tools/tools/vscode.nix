{ pkgs, ... }: {
  programs.vscode = {
    enable = true;
    profiles = {
      default = {
        extensions = with pkgs.vscode-extensions; [
          jnoortheen.nix-ide
          vscodevim.vim
          golang.go
          ziglang.vscode-zig
          mvllow.rose-pine
          yzhang.markdown-all-in-one
        ];
        userSettings = {
          "window.titleBarStyle" = "native";
          "editor.fontSize" = 18;
          "markdown.extension.preview.autoShowNavigationBar" = false;
          "workbench.colorTheme" = "Rosé Pine";
          "workbench.preferredDarkColorTheme" = "Rosé Pine";
          "workbench.preferredHighContrastColorTheme" = "Rosé Pine";
          "workbench.sideBar.location" = "right";
          "window.menuBarVisibility" = "hidden";
          "workbench.activityBar.location" = "hidden";
          "editor.renderWhitespace" = "none";
          "editor.cursorStyle" = "block";

          "nix.enableLanguageServer" = true;
          "nix.serverPath" = "nixd";
          "nix.formatterPath" = "nixfmt";
          "nix.serverSettings" = {
            "nixd" = {
              "formatting" = {
                "command" = [ "nixfmt" ];
              };
            };
          };
          "zig.zls.enabled" = "on";

          "[zig]" = {

            "editor.suggest.insertMode" = "replace";
            "editor.stickyScroll.defaultModel" = "foldingProviderModel";
            "editor.codeActionsOnSave" = { };
          };
          "editor.semanticTokenColorCustomizations" = {
            "rules" = {
              "*.deprecated" = {
                "strikethrough" = true;
              };
            };
          };
        };
      };
    };
  };
}
