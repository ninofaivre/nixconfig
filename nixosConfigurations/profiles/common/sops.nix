{ flakeRoot, inputs, ... }: {
  profiles.common = { config, pkgs, lib, hostName, defaultSopsDir, ... }: {
    _module.args.defaultSopsDir = lib.path.append flakeRoot (lib.path.subpath.join [
      "nixosConfigurations"
      "secrets"
    ]);

    imports = [
      inputs.sops.nixosModules.default
    ];

    sops = {
      defaultSopsFile = lib.path.append defaultSopsDir (lib.path.subpath.join [
        hostName
        "secrets.yaml"
      ]);
      age.keyFile = "/root/sops-age-key_${hostName}.txt";
    };

    environment.systemPackages = [
      (inputs.wrappers.lib.wrapPackage ({ wlib, ... }: {
        inherit pkgs;
        package = pkgs.sops;
        chdir = [ "/etc/nixos/nixosConfigurations/secrets" ];
        runShell = [/*bash*/''
          if [ "$USER" != "root" ]; then
            exec sudo -- "$0" "$@"
          fi
        ''];
        envDefault.SOPS_AGE_KEY_FILE = config.sops.age.keyFile;
      }))
    ];
  };
}
