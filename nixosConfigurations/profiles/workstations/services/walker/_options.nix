{ config, pkgs, lib, ... }: let
  cfg = config.services.walker;
  tomlFormat = pkgs.formats.toml { };
in {
  options.services.walker = with lib; {
    enable = mkEnableOption "Walker";
    daemon = {
      enable = (mkEnableOption "Walker daemon") // { default = cfg.enable; };
      package = mkPackageOption pkgs "walker" { };
      config = mkOption {
        type = tomlFormat.type;
        default = { };
      };
    };
    elephant = {
      package = mkPackageOption pkgs "elephant" { };
    };
    xdgEnabledDesktops = mkOption {
      type = with types; listOf str;
      default = [];
    };
  };
  config = lib.mkIf cfg.enable {
    systemd.user.services = {
      elephant = {
        description = "Elephant application launcher backend";
        partOf = [
          "graphical-session.target"
          "walker.service"
        ];
        bindsTo = [ "walker.service" ];
        after = [ "graphical-session.target" ];
        serviceConfig = {
          Restart = "on-failure";
          ExecStart = lib.getExe cfg.elephant.package;
        };
      };
      walker = {
        partOf = [ "graphical-session.target" ];
        after = [
          "graphical-session.target"
          "elephant.service"
        ];
        serviceConfig = {
          Restart = "on-failure";
          ExecStart = "${lib.getExe cfg.daemon.package} --gapplication-service";
          ConditionEnvironment = [
            "XDG_CURRENT_DESKTOP"
          ];
          ExecCondition = lib.getExe (pkgs.writeShellApplication {
            name = "walker-exec-condition";
            text = /*bash*/ ''
              enabledDesktops=(${lib.escapeShellArgs cfg.xdgEnabledDesktops})
              IFS=':' read -r -a currentDesktops <<< "$XDG_CURRENT_DESKTOP"
              for currentDesktop in "''${currentDesktops[@]}"; do
                for enabledDesktop in "''${enabledDesktops[@]}"; do
                  if [ "$currentDesktop" == "$enabledDesktop" ]; then
                    exit 0;
                  fi
                done
              done
              exit 1;
            '';
          });
          BindReadOnlyPaths = "${tomlFormat.generate "walker.toml" cfg.daemon.config}:~/.config/walker.toml";
        };
      };
    };
  };
}
