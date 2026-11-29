{...}: {
  wrapperModules.xdg-desktop-portal-wlr = { config, lib, pkgs, ... }: {
    imports = [ (import ./_base.nix) ];
    options = with lib; {
      settings = mkOption {
        type = types.attrs;
        default = {};
      };
    };
    config = {
      constructFiles.config = {
        content = lib.generators.toINI {} (lib.setAttrByPath [ "screencast" ] config.settings);
        relPath = ".config/xdg-desktop-portal-wlr/config";
      };
      flags."--config" = config.constructFiles.config.path;
      sourceFilesToPatch = lib.mkDefault "src/core/main.c";
      package = lib.mkDefault pkgs.xdg-desktop-portal-wlr;
    };
  };
}
