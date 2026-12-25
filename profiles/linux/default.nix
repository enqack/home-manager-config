{
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ../base # base profile

    ../../modules/shared/applications/zsh

    ../../modules/linux/applications/niri
    ../../modules/linux/applications/mangowm
    ../../modules/linux/applications/dank-material-shell
    ../../modules/linux/applications/hyprstart
    ../../modules/linux/applications/conky
    ../../modules/linux/applications/zed-editor
  ];

  xdg = {
    enable = true;
    autostart.enable = true;
    userDirs = {
      enable = true;
      createDirectories = true;
      setSessionVariables = false;
    };
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = lib.mkDefault pkgs.xcursor-themes;
    name = lib.mkDefault "redglass";
    size = lib.mkDefault 64;
  };

  home.packages = with pkgs; [
    adwaita-qt6
    adwsteamgtk
    fluxer-bin
  ];

  gtk = {
    enable = true;
  };

  qt = {
    enable = true;
  };

  modules.applications = {
    zsh.enable = true;
    conky.enable = true;
    zed-editor.enable = true;
  };
}

