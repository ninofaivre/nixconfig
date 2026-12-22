{ inputs, ... }: {
  profiles.common = { pkgs, hostName, ... }: {
    programs.nh = {
      enable = true;
      package = inputs.wrappers.lib.wrapPackage ({ wlib, ... }: {
        inherit pkgs;
        imports = [ wlib.wrapperModules.nh ];
        flake = "/etc/nixos#${hostName}";
      });
      clean = {
        enable = true;
        dates = "daily";
        extraArgs = "--keep-since 7d --keep 25";
      };
    }; 
  };
}
