{
  config,
  pkgs,
  lib,
  ...
}:

{
  options.modules.applications.helix.enable = lib.mkEnableOption "helix";

  config = lib.mkIf config.modules.applications.helix.enable {
    programs.helix = {
      enable = true;
      settings = {
        theme = "base16_default";
      };
      languages.language = [
        {
          name = "nix";
          auto-format = true;
          formatter.command = "${pkgs.nixfmt}/bin/nixfmt";
        }
        {
          name = "python";
          auto-format = true;
          language-servers = [ "ruff" ];
        }
        {
          name = "go";
          auto-format = true;
          formatter.command = "goimports";
          language-servers = [ "gopls" ];
        }
      ];
      extraPackages = with pkgs; [
        nixd
        ruff
        gopls
        go-import-lint
      ];
    };
  };
}
