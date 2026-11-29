{...}: {
  wrapperModules.xdg-desktop-portal-termfilechooser = { config, lib, pkgs, ... }: {
    imports = [ (import ./_base.nix) ];
    options = with lib; {
      settings = mkOption {
        type = types.attrs;
        default = {};
      };
    };
    config = {
      constructFiles.config = lib.mkIf (config.settings != {}) {
        content = lib.generators.toINI {} (lib.setAttrByPath [ "filechooser" ] config.settings);
        relPath = ".config/xdg-desktop-portal-termfilechooser/config";
      };
      flags."--config" = lib.mkIf (config.settings != {}) config.constructFiles.config.path;
      sourceFilesToPatch = lib.mkDefault "src/core/main.c";
      package = lib.mkDefault pkgs.xdg-desktop-portal-termfilechooser;
      env = {
        XDG_CONFIG_HOME = "${placeholder "out"}/share/xdg-desktop-portal-termfilechooser";
      };

      # I got an inf recur instead or a nice error msg from the throw, yuck !
      # lib/core.nix should use meta.mainProgram... TODO gh issue
      # NOTE xdg-desktop-portal-wlr above which uses pname instead of meta.mainProgram has no issue...
      binName = config.package.meta.mainProgram;
    };
  };
}
