{
  profiles.workstations = { lib, flakePkgs, ... }: {
    environment.variables = {
      VISUAL = lib.getExe flakePkgs.neovide;
    };
    security.sudo.extraConfig = ''
      Defaults env_keep += "VISUAL"
    '';
  };
}
