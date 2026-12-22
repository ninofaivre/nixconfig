{ self, my-wrappers, triad, ... }:
{ lib, config, wlib, pkgs, ... }: let
  myWrapperModules = my-wrappers.wrapperModules;
  flakePkgs = self.packages.${pkgs.stdenv.system};
in {
  imports = [ myWrapperModules.triad ];

  package = triad.packages.${pkgs.stdenv.system}.triad;
  riverPackage = pkgs.river;

  portals.triad.conf = {
    default = [
      (wlib.evalPackage [{ inherit pkgs; } ({ pkgs, ... }: {
        imports = [ myWrapperModules.xdg-desktop-portal-wlr ];
        runtimePkgs = with flakePkgs; [ fuzzel ];
        settings = {
          chooser_type = "dmenu";
          chooser_cmd = "fuzzel --dmenu";
        };
      })])
    ];
    "org.freedesktop.impl.portal.FileChooser" = (wlib.evalPackage [{ inherit pkgs; } ({ wlib, pkgs, ... }: {
      imports = [ myWrapperModules.xdg-desktop-portal-termfilechooser ];
      runtimePkgs = with pkgs; [ yazi kitty ];
      # env.TERMCMD = "foot -T 'terminal filechooser'";
      # settings = {
      #   cmd = "yazi-wrapper.sh";
      #   default_dir = "$HOME";
      # };
    })]);
  };

  runtimePkgs = (with flakePkgs; [
    fuzzel
    ghostty
  ]) ++ (with pkgs; [
    slurp grim # screenshot
    wl-clipboard-rs
    foot
  ]);

  env.TERMINAL = "ghostty";
  # env.LD_PRELOAD = "${pkgs.gtk-nocsd}/lib/libgtk-nocsd.so";

  settings = {
    allow-exit-session = true;

    input.keyboard.xkb = {
      layout = "fr";
      options = "terminate:ctrl_alt_bksp";
    };

    layout = {
      gaps = 16;
      center-focused-column = "on-overflow";
      default-column-width = { proportion = 0.5; };
      default-window-width = { proportion = 0.5; };
      default-window-height = { proportion = 1.0; };
      master = {
        count = 1;
        split-ratio = 0.55;
      };
      enable-animations = true;
      smart-gaps = true;
    };

    workspaces = {
      default-count = 5;
      default-layout = "tile";
    };
    workspace-rules = [
      { "workspace" = [ 5 { name = "null"; } ]; }
    ];
    window-rules = [
      {
        match = {
          app-id = "com.obsproject.Studio";
          title = ".*Profile: test.*";
        };
        default-workspace = 5;
      }
    ];

    screenshot = {
      directory = "~/Pictures/Screenshots";
      filename-prefix = config.binName;
      capture-command = "grim";
      region-selector-command = "slurp";
      clipboard-command = "wl-copy --type image/png";
      show-pointer = false;
    };
    terminal.command = "ghostty";
    bindings.binds = {
      "Super+q" = [ "spawn ghostty" ];
      "Super+w" = "spawn foot";
      "Super+d" = "spawn fuzzel";

      "Super+s" = {
        "s" = "screenshot --clipboard-only";
        "Shift+s" = "screenshot";
        "w" = "screenshot-window --clipboard-only";
        "Shift+w" = "screenshot-window";
        "r"  = "spawn ${lib.getExe (pkgs.writeShellApplication {
          name = "recorder";
          runtimeInputs = with pkgs; [ gpu-screen-recorder ];
          text = let
            outputDir = "~/Videos/screen-records";
          in /*bash*/ ''
            if ! pgrep -f "gpu-screen-recorder"; then
              mkdir -p ${outputDir}
              gpu-screen-recorder -w portal -k hevc_10bit -a default_output \
                -o ${outputDir}/"$(date --iso-8601=seconds)".mp4
              exit 0
            fi
            pkill -SIGINT -f "gpu-screen-recorder"
          '';
        })}";
      };

      "Super+c" = "close-window";
      "Super+m" = "exit-session";
      "Super+x" = "triad-reload";
    

      "Super+h" = "focus-left";
      "Super+l" = "focus-right";
      "Super+k" = "focus-up";
      "Super+j" = "focus-down";

      "Super+Shift+h" = "move-column-left";
      "Super+Shift+l" = "move-column-right";
      "Super+Shift+k" = "move-window-up";
      "Super+Shift+j" = "move-window-down";


      "Super+a" = "focus-workspace 1";
      "Super+z" = "focus-workspace 2";
      "Super+e" = "focus-workspace 3";
      "Super+r" = "focus-workspace 4";

      "Super+Shift+a" = "move-to-workspace 1";
      "Super+Shift+z" = "move-to-workspace 2";
      "Super+Shift+e" = "move-to-workspace 3";
      "Super+Shift+r" = "move-to-workspace 4";
    };
  };
}
