{
  description = "Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    determinate.inputs.nixpkgs.follows = "nixpkgs";
    
    home-manager.url = "github:nix-community/home-manager?ref=release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    stylix.url = "github:nix-community/stylix/release-26.11";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    niri.url = "github:sodiboo/niri-flake";
    niri.inputs.nixpkgs.follows = "nixpkgs";

    mangowm.url = "github:mangowm/mango";
    mangowm.inputs.nixpkgs.follows = "nixpkgs";

    dux-shell.url = "github:duxlabs-dev/dux-shell/stable";
    dux-shell.inputs.nixpkgs.follows = "nixpkgs";

    dux-plugin-registry.url = "github:duxlabs-dev/dux-plugin-registry";
    dux-plugin-registry.inputs.nixpkgs.follows = "nixpkgs";

    dsearch.url = "github:duxlabs-dev/dux-search";
    dsearch.inputs.nixpkgs.follows = "nixpkgs";

    dfiles.url = "github:duxlabs-dev/dux-files";
    dfiles.inputs.nixpkgs.follows = "nixpkgs";    

    awelauncher.url = "github:enqack/awelauncher";
    awelauncher.inputs.nixpkgs.follows = "nixpkgs";

    claude-desktop.url = "github:aaddrick/claude-desktop-debian";
    claude-desktop.inputs.nixpkgs.follows = "nixpkgs";

    cognosis.url = "github:enqack/cognosis";
    cognosis.inputs.nixpkgs.follows = "nixpkgs";

    analytica.url = "github:enqack/analytica";
    analytica.inputs.nixpkgs.follows = "nixpkgs";

    paseo.url = "github:getpaseo/paseo";
    paseo.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      stylix,
      niri,
      mangowm,
      dux-shell,
      dux-plugin-registry,
      dsearch,
      dfiles,
      awelauncher,
      claude-desktop,
      ...
    }:
    let
      lib = nixpkgs.lib;

      inventory = import ./homes.nix {
        inherit
          niri
          mangowm
          dux-shell
          dux-plugin-registry
          dsearch
          dfiles
          stylix
          ;
      };
      linuxHosts = inventory.linuxHosts;
      darwinHosts = inventory.darwinHosts;
      homesRaw = inventory.homes;

      isValidHome =
        h:
        lib.isAttrs h
        && lib.hasAttr "user" h
        && lib.isString h.user
        && lib.hasAttr "host" h
        && lib.isString h.host
        && lib.hasAttr "system" h
        && lib.isString h.system
        && lib.hasAttr "extraModules" h
        && lib.isList h.extraModules
        && lib.hasAttr "critical" h
        && lib.isBool h.critical;

      validHomes = lib.filter isValidHome homesRaw;

      expandWildcards =
        homes:
        lib.concatMap (
          h:
          if h.host == "*" then
            let
              hosts = if lib.hasSuffix "linux" h.system then linuxHosts else darwinHosts;
            in
            map (hn: h // { host = hn; }) hosts
          else
            [ h ]
        ) homes;

      expandedHomes = expandWildcards validHomes;

      homeKey = h: "${h.user}@${h.host}";

      dedupeByKeyPreferLast =
        list:
        let
          keys = lib.unique (map homeKey list);
        in
        map (k: lib.last (lib.filter (h: homeKey h == k) list)) keys;

      allHomes = dedupeByKeyPreferLast expandedHomes;

      mkPkgs =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;

          overlays = [
            (final: prev: {
              unstable = import nixpkgs-unstable {
                inherit system;
                config.allowUnfree = true;
              };
            })
          ];
        };

      mkHome =
        h:
        let
          pkgs = mkPkgs h.system;
          hostPath = ./users/${h.user}/hosts/${h.host}.nix;
          basePath = ./users/${h.user}/home.nix;
          baseModule = if builtins.pathExists hostPath then hostPath else basePath;
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;

          extraSpecialArgs = {
            inherit inputs;
            userName = h.user;
            hostName = h.host;
          };

          modules = [ baseModule ] ++ h.extraModules;
        };
    in
    {
      homeConfigurations = lib.genAttrs (map homeKey allHomes) (
        k:
        let
          h = lib.findFirst (x: homeKey x == k) null allHomes;
        in
        mkHome h
      );
    };
}
