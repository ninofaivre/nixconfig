{ lib, config, flakePkgs, ... }: {
  options = with lib; {
    hosts = mkOption {
      type = with types; lazyAttrsOf deferredModule;
    };
    profiles = mkOption {
      type = with types; lazyAttrsOf deferredModule;
    };
    nixosConfigurations = mkOption {
      type = lazyAttrsOf raw;
      readOnly = true;
    };
  };
  config.nixosConfigurations = lib.mapAttrs (hostName: hostModule:
    inputs.nixpkgs-nixos-unstable.lib.nixosSystem {
      specialArgs = {
        inherit hostName;
      };
      modules = [
        config.profiles.common
        hostModule
        ({ pkgs, ... }: {
          _module.args = {
            flakePkgs = flakePkgs.${pkgs.stdenv.system};
          };
        })
      ];
    };
  ) config.hosts;
}
