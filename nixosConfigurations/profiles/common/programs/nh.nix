{ inputs, ... }: {
  profiles.common = { pkgs, hostName, ... }: {
    programs.nh = {
      enable = true;
      package = inputs.wrappers.lib.wrapPackage ({ wlib, ... }: {
        inherit pkgs;
        package = pkgs.nh;
        runtimePkgs = with pkgs; [ rom ];
        envDefault.NH_FLAKE = "/etc/nixos#${hostName}";
      });
      clean = {
        enable = true;
        dates = "daily";
        extraArgs = "--keep-since 7d --keep 25";
      };
    }; 
  };
}
