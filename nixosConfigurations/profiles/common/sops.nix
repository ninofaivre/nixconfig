{ flakeRoot, inputs, ... }: {
  profiles.common = { config, pkgs, hostName, defaultSopsDir, ... }: {
    _module.args.defaultSopsDir = lib.path.append flakeRoot (lib.path.subpath.join [
      "nixosConfigurations"
      "secrets"
      hostName
    ]);
    sops = {
      defaultSopsFile = lib.path.append defaultSopsDir "secrets.yaml";
      age.keyFile = "/root/sops-age-key_${hostName}.txt";
    };
    environment.systemPackages = [
      inputs.wrappers.lib.evalPackages = [
        { inherit pkgs; };
        ({ wlib, pkgs, ... }: {
          imports = [ wlib.modules.default ];
          package = pkgs.sops;
          chdir = [ "/etc/nixos/nixosConfigurations/secrets" ];
          runShell = [/*bash*/''
            if [ "$USER" != "root" ]; then
              exec sudo -- "$0" "$@"
            fi
          ''];
          envDefault.SOPS_AGE_KEY_FILE = config.sops.age.keyFile;
        })
      ];
    ];
  };
}
