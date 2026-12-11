{
  profiles.common = { lib, flakePkgs, ... }: {
    environment.variables = {
      EDITOR = lib.getExe flakePkgs.neovim;
    };
    security.sudo.extraConfig = ''
      Defaults env_keep += "EDITOR"
    '';
  };
}
