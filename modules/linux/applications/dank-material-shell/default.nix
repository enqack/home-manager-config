{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  cfg = config.modules.applications.dank-material-shell;
in

{
  options.modules.applications.dank-material-shell = {
    enable = lib.mkEnableOption "dank-material-shell";
  };

  config = lib.mkIf (cfg.enable) {
    home.packages = with pkgs; [
      adw-gtk3
      dux-calendar
      dux-gop
      dux-search
      qt6.qtbase
      qt6Packages.qt6ct
      matugen
      linux-wallpaperengine
    ];

    programs.dux-files = {
      enable = true;

      settings = {
        defaultView = "columns";
        dateFormat = "iso";
        searchHidden = true;
        radiusStrength = 16;
      };

      systemd.enable = true;
    };

    programs.dank-material-shell = {
      enable = true;
      niri.includes.override = false;

      clipboardSettings = {
        clearAtStartup = true;
      };

      settings = {
        enableFprint = true;
        theme = "purple";
        matugenScheme = "scheme-monochrome";
        runUserMatugenTemplates = true;
        widgetColorMode = "colorful";
        useFahrenheit = true;

        dynamicTheming = true;

        blurEnabled = true;
        blurStrength = 32;
        blurBorderEnabled = true;
        blurBorderSeeded = false;
        blurBorderOpacity = 1;

        radiusStrength = 16;
        popupTransparency = 0.7;

        showSeconds = true;
        workspaceColorMode = "primaryContainer";

        dockConfigs = [
          {
            id = "dock";
            enabled = false;
          }
        ];

        barConfigs = [
          {
            id = "default";
            name = "Top";
            enabled = true;
            position = 0;
            screenPreferences = [
              "all"
            ];
            showOnLastDisplay = true;
            followInterfaceStyle = true;
            leftWidgets = [
              {
                id = "launcherButton";
                enabled = true;
                launcherLogoMode = "os";
                launcherColorMode = "colorful";
              }
              {
                id = "workspaceSwitcher";
                enabled = true;
                showWorkspaceIndex = true;
                showWorkspaceApps = true;
              }
              {
                id = "focusedWindow";
                enabled = true;
                focusedWindowCompactMode = false;
              }
            ];
            centerWidgets = [
              {
                id = "music";
                enabled = true;
              }
              {
                id = "clock";
                enabled = true;
              }
              {
                id = "weather";
                enabled = true;
              }
            ];
            rightWidgets = [
              {
                id = "claudeCodeUsage";
                enabled = true;
              }
              {
                id = "controlCenterButton";
                enabled = true;
              }
              {
                id = "powerMenuButton";
                enabled = true;
              }
            ];
            spacing = 10;
            innerPadding = 4;
            bottomGap = 0;
            widgetTransparency = 1;
            squareCorners = false;
            noBackground = false;
            gothCornersEnabled = true;
            gothCornerRadiusOverride = true;
            gothCornerRadiusValue = 16;
          }
          {
            id = "bottom";
            name = "Bottom";
            enabled = true;
            position = 1;
            screenPreferences = [
              {
                name = "DP-1";
              }
            ];
            showOnLastDisplay = false;
            followInterfaceStyle = true;
            leftWidgets = [
              {
                id = "userathost";
                enabled = true;
              }
            ];
            centerWidgets = [
              {
                id = "dankcommandticker";
                enabled = true;
              }
            ];
            rightWidgets = [
              {
                id = "sysmon";
                enabled = true;
              }
            ];
            spacing = 10;
            innerPadding = 4;
            bottomGap = 0;
            widgetTransparency = 1;
            squareCorners = false;
            noBackground = false;
            gothCornersEnabled = true;
            gothCornerRadiusOverride = true;
            gothCornerRadiusValue = 16;
          }
        ];

      };

      systemd = {
        enable = true;
        restartIfChanged = true;
      };

      enableSystemMonitoring = true;
      enableVPN = true;
      enableDynamicTheming = true;
      enableAudioWavelength = true;
      enableCalendarEvents = true;

      plugins = {
        userathost = {
          enable = true;
          src = pkgs.fetchFromGitHub {
            owner = "enqack";
            repo = "dms-plugin-userathost";
            rev = "v0.1.0";
            sha256 = "sha256-96ckrhf0KjiavEWaZCDXAdMFX14Af5F03Rn0vnSZSxI=";
          };
        };
        dankcommandticker = {
          enable = true;
          src = pkgs.fetchFromGitHub {
            owner = "enqack";
            repo = "dms-plugin-dankcommandticker";
            rev = "v0.1.0";
            sha256 = "sha256-Ijvu5OYGB1TvElkIcC1659KFBTu/BqUGvGaSoPReVpA=";
          };
        };
        bongoCat = {
          enable = true;
        };
        claudeCodeUsage = {
          enable = true;
        };
      };
    };

  };
}
