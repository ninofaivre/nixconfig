# TODO doc : add examples to options
# TODO output.monitors (https://triadwm.org/configuration/monitors/) low priority as ill probably manage
# my monitors imperatively...
# TODO shells (https://triadwm.org/configuration/shell-setup/#the-shells-block) low priority, I won't use it
# TODO workspace-rules
# TODO input.devices
# TODO janet mid priority, will do it at some point when I want to use it
# note that everything should still be doable without having to edit this module, those TODOs are just
# nicer way to do things without having to dive too deep to generators.toKdl or to create derivations
{
  wrapperModules.triad = ({wlib, lib, pkgs, config, ...}@args: let
    kdlConfigExample = ''
      bindings {
        bind "Super+a" "spawn touch /tmp/testoa"
        bind "Super+b" "spawn touch /tmp/testoa"
      }
    '';
    kdlPrimitives = with lib.types; oneOf [ bool int str ];
    singleValueAttrsOf = valueType: lib.types.addCheck (lib.types.attrsOf valueType) (v:
      builtins.length (builtins.attrNames v) == 1
    );
    attrsToListOfSingleValueAttrs = attr: lib.mapAttrsToList (n: v: { ${n} = v; }) attr;
    attrsToKdlProps = attr: node: _: node // { props = attrsToListOfSingleValueAttrs attr; };
    firstLevelRepeat = with lib; {
      spawn-at-startup = {
        type = with types; listOf (coercedTo str toList (listOf str));
        default = [];
        description = ''
          Startup Commands
          See <https://triadwm.org/configuration/basics/#startup-commands>
        '';
        example = literalCode "nix" ''
          settings.spawn-at-startups = [
            [ "touch" "/tmp/testoA" ]
            [ "touch" "/tmp/testoB" ]
          ];
        '';
      };
      window-rule = {
        type = with types; listOf (submodule {
          freeformType = attrsOf kdlPrimitives;
          options = let
            matcher = mkOption {
              type = nullOr (attrsOf kdlPrimitives);
              apply = v: if v == null then v else attrsToKdlProps v {};
              default = null;
            };
          in {
            match = matcher;
            exclude = matcher;
          };
        });
        apply = v: map (attrs: filterAttrs (_: v: v != null) attrs) v;
        description = ''
          Window Rules
          See <https://triadwm.org/configuration/window-rules>
        '';
        example = literalCode "nix" ''
          settings.window-rules = [
            {
              match.app-id = "^org\\.keepassxc\\.KeePassXC$";
              open-floating = true;
              center-floating = true;
              default-workspace = 2;
            }
            {
              match = {
                app-id = "^firefox$";
                title = ".*nix-wrapper-modules.*";
              };
              exclude.title = ".*niri.*";
              open-floating = true;
            }
          ];
        '';
      };
      include = {
        type = with types; listOf (coercedTo (either path str) (s: { path = s; }) (submodule {
          options = {
            path = mkOption {
              type = either path str;
              # needed for ./myCoolConfig.kdl :( I would be happy to hear from you if you know a better way
              apply = s: if isPath s then pkgs.copyPathToStore s else toString s;
            };
            args = mkOption {
              type = attrsOf kdlPrimitives;
              default = {};
            };
          };
        }));
        apply = v: map (v: _: { props = [ v.path ] ++ (attrsToListOfSingleValueAttrs v.args); }) v;
        description = ''
          Modular Configuration
          See <https://triadwm.org/configuration/basics/#modular-configuration>
        '';
        example = literalCode "nix" ''
          settings.includes = [
            /* won't work because relative includes are relative from config.kdl
               which sits at .config/''${config.binName}/config.kdl */
            # config.constructFiles.example.relPath

            /* nixuncool AND validate-config will fail unless you disable it via validateConfig.enable or set
               validateConfig.ignoreAbsoluteIncludes, but then this config file won't be validated anymore. */
            # "/some/absolute/path/that/exists/on/my/machine"
            # "~/some/relative/path/from/my/home/directory"

            # BELOW SHOULD WORK #

            /* if you want that bad to be nix uncool, I advise you to have your absolute config be optional
               if you do so you don't need ignoreAbsoluteIncludes for validation and it won't crash at runtime
               if you forgot to setup this file */
            {
              path = "/some/path/that/might/or/might/not/exists/on/my/machine/but/either/way/it/won't/crash/at/runtm";
              args.optional = true;
            }

            # inside the wrapper derivation #
            (lib.removePrefix "${config.relativeConfigDirectory}/" config.constructFiles.relativeExample.relPath)
            "relativeExample.kdl" # same as above

            config.constructFiles.absoluteExample.path
            # inside the wrapper derivation #

            # somewhere else in the nixstore #
            (pkgs.writeText "myCoolConfig.kdl" ''''${kdlConfigExample}'''')
            ./myCoolConfig.kdl
            # somewhere else in the nixstore #
          ];
          constructFiles.absoluteExample = {
            relPath = "some/relative/path/that/exists/in/the/derivation";
            content = ''''
              ${kdlConfigExample}
            '''';
          };
          constructFiles.relativeExample = {
            relPath = "''${config.relativeConfigDirectory}/relativeExample.kdl";
            content = ''''
              ${kdlConfigExample}
            '''';
          };
        '';
      };
    };
  in {

    # not using wlib.modules.default on purpose to avoid symlinkScript
    imports = with wlib.modules; [
      makeWrapper
      constructFiles
      systemd
      stdenvPhases
    ];

    options = with lib; {
      validateConfig = {
        enable = mkEnableOption "whether to validate config via `triad validate-config`" // { default = true; };
        ignoreAbsoluteIncludes = mkEnableOption "whether to remove absolute includes before running `triad validate-config`" // { default = false; };
      };
      relativeConfigDirectory = mkOption {
        type = types.str;
        default = ".config/${config.binName}";
        description = ''
          Relative path where the generated config.kdl will sit.
        '';
        defaultText = ".config/\${config.binName}";
      };
      riverPackage = mkOption {
        type = types.package;
        default = pkgs.river;
        description = ''
          The river package to use as triad backend, make sure its version is in sync with what's
          required by your triad version, otherwise be prepared for a nice crash at startup.
        '';
      };
      handleDbusSystemdActivation = mkEnableOption "whether to handle dbus systemd activation" // {
        default = true;
      };
      handleSessionTargets = mkEnableOption "whether to handle systemd session targets" // {
        default = true;
      };
      portals = {
        enable = mkEnableOption "whether to enable portals" // { default = true; };
        installConf = mkEnableOption "whether to install portals conf" // {
          default = config.portals.enable;
          defaultText = "portals.enable";
        };
        installExtra = mkEnableOption "whether to install extra portals from portals conf" // {
          default = with config.portals; enable && installConf;
          defaultText = "portals.enable && portals.installConf";
        };
        river = {
          enable = mkEnableOption "whether to output share/xdg-desktop-portals/river-portals.conf" // {
            default = with config.portals; enable && river.conf != {};
            defaultText = "portals.enable && portals.river.conf != {}";
          };
          conf = mkOption {
            type = with types; attrsOf (coercedTo (either str package) toList (listOf (either str package)));
            apply = v: builtins.mapAttrs (_: v: map (v:
              if typeOf v == "string" then pkgs."xdg-desktop-portal-${v}" else v
            ) v) v;
            default.default = with pkgs; [ xdg-desktop-portal-wlr xdg-desktop-portal-gtk ];
          };
        };
        triad = {
          enable = mkEnableOption "whether to output share/xdg-desktop-portals/${config.binName}.conf" // {
            default = with config.portals; enable && triad.conf != {};
            defaultText = "portals.enable && portals.triad.conf != {}";
          };
          conf = mkOption {
            type = with types; attrsOf (coercedTo (either str package) toList (listOf (either str package)));
            apply = v: builtins.mapAttrs (_: v: map (v:
              if typeOf v == "string"
                then pkgs."xdg-desktop-portal-${v}"
                else (if v?portalName then v.wrap { portalName.newSuffix = "triad"; } else v)
            ) v) v;
            default = {};
          };
        };
      };
      # TODO figure where to put this description because the package option declaration cannot be merged
      # package = mkOption {
      #   type = types.package;
      #   description = ''
      #     The triad package to use. As of 11/18/2026 triad is not in nixpkgs. You might want to
      #     get it from <https://github.com/dmkhitaryan/river-next-nix-module>, in which case you
      #     probably want to define the riverPackage as river-next from the same repo. Getting
      #     river from nixpkgs-unstable might also work depending on what river version is expected
      #     by triad.
      #     See <#riverPackage>.
      #   '';
      # };
      settings = mkOption {
        type = types.submodule {
          freeformType = wlib.types.attrsRecursive;
          options = {
            bindings =
            let
              leafType = with types; let
                el = either str (singleValueAttrsOf kdlPrimitives);
              in coercedTo el toList (listOf el);
              type = with types; attrsOf leafType;
              bindings = {
                binds = mkOption {
                  type = with types; let
                    self = (either leafType (attrsOf self)) // {
                      description = "tree of ${leafType.description}";
                    };
                  in attrsOf self;
                  default = {};
                  description = ''
                    Keyboard Bindings
                    See <https://triadwm.org/configuration/key-bindings/#keyboard-bindings>
                  '';
                  example = literalCode "nix" ''
                    settings.bindings.binds = {
                      "Super+s" = {
                        "s" = "screenshot --clipboard-only";
                        "Shift+s" = "screenshot";
                        "w" = "screenshot-window --clipboard-only";
                        "Shift+w" = "screenshot-window";
                      };

                      # above should evaluate to the same thing as this
                      # "Super+s,s" = "screenshot --clipboard-only";
                      # "Super+s,Shift+s" = "screenshot";
                      # "Super+s,w" = "screenshot-window --clipboard-only";
                      # "Super+s,Shift+w" = "screenshot-window";

                      "Super+q" = [ "spawn ghostty" { randomOpt = true; } ];
                      "Super+h" = "focus-left";
                    };
                  '';
                };
                pointer-binds = mkOption {
                  inherit type;
                  default = {};
                  description = ''
                    Pointer Bindings
                    See <https://triadwm.org/configuration/key-bindings/#pointer-bindings>
                  '';
                };
                axis-binds = mkOption {
                  inherit type;
                  default = {};
                  description = ''
                    Scroll Wheel Bindings
                    See <https://triadwm.org/configuration/key-bindings/#scroll-wheel-bindings>
                  '';
                };
                gesture-binds = mkOption {
                  inherit type;
                  default = {};
                  description = ''
                    Gesture Bindings
                    See <https://triadwm.org/configuration/key-bindings/#gesture-bindings>
                  '';
                };
              };
            in
            {
              layouts = mkOption {
                type = with types; attrsOf (submodule { options = bindings; });
                default = {};
                description = ''
                  Layout-Scoped Bindings
                  See <https://triadwm.org/configuration/key-bindings/#layout-scoped-bindings>
                '';
              };
            } // bindings;
          } // (mapAttrs' (optionName: optionValue: 
            nameValuePair ("${optionName}s") (mkOption optionValue)
          ) firstLevelRepeat);
        };
        default = {};
        description = ''
          This settings will be passed to </nix-wrapper-modules/lib/generators.html#function-library-wlib.generators.toKdl> with some syntactic sugars being processed beforehand.
        '';
      };
      extraSettings = mkOption {
        type = with types; listOf (attrsOf wlib.types.attrsRecursive);
        default = [];
        description = ''
          Extra settings that needs to go in your triad kdl config
          and needs to be repeated but are not included in <#settings>.
          Will be passed as is to </nix-wrapper-modules/lib/generators.html#function-library-wlib.generators.toKdl>.
        '';
      };
      extraConfig = mkOption {
        type = types.lines;
        default = "";
        description = ''
          This string will be appended to the kdl generated config.
          If you want to add some kdl before the generated config, you can do : ```nix
            settings.includes = [
              (pkgs.writeText "beforeConfig.kdl" ''''
                ${kdlConfigExample}
              '''')
            ];
          ```
        '';
      };
    };

    config = {
      constructFiles =
      let
        desktopName = "river-${config.binName}";
        mkPortalConf = conf: lib.generators.toINI {} (lib.setAttrByPath [ "preferred" ] (lib.mapAttrs (_: v:
          lib.concatMapStringsSep ";" (v: if v?portalName
            then v.portalName
            else (lib.removePrefix "xdg-desktop-portal-" v.pname)
          ) v
        ) conf));
      in
      {
        config = {
          content =
          let
            mkBindings = let
              mkBindingLeaf = bindingsName: bind: action: {
                ${bindingsName} = _: { props = [ bind ] ++ action; };
              };
            in bindings: (builtins.concatLists (
              lib.mapAttrsToList (bindingsName: bindingValue:
                lib.mapAttrsToList (mkBindingLeaf (lib.removeSuffix "s" bindingsName)) bindingValue
              ) (builtins.removeAttrs bindings [ "binds" ])
            )) ++ (lib.mapAttrsToListRecursive (keybindSeq:
              mkBindingLeaf "bind" (builtins.concatStringsSep "," keybindSeq)
            ) bindings.binds);
          in
          (wlib.generators.toKdl (builtins.concatLists [
            # bindings without layouts
            (lib.toList {
              bindings = mkBindings (lib.removeAttrs config.settings.bindings [ "layouts" ]);
            })
            # bindings.layouts
            (lib.toList {
              bindings = lib.mapAttrsToList (layoutName: layoutValue: {
                layout = _: {
                  props = [ layoutName ];
                  content = (mkBindings layoutValue);
                };
              }) config.settings.bindings.layouts;
            })
            # firstLevelRepeat
            (builtins.concatLists (lib.mapAttrsToList (optionName: _: map (v: {
              ${optionName} = v;
            }) (config.settings."${optionName}s")) firstLevelRepeat))
            # freeform without our defined options
            (lib.toList (lib.removeAttrs config.settings ([
              "bindings"
            ] ++ (map (v: "${v}s") (builtins.attrNames firstLevelRepeat)))))
            config.extraSettings
          ]))
          + "\n"
          + config.extraConfig;
          relPath = "${config.relativeConfigDirectory}/config.kdl";
        };

        session = {
          content = let
            gtk = pkgs.writeTextFile {
              name = "gtk-no-title-bar";
              destination = "/gtk.css";
              text = ''
                headerbar.default-decoration {
                  margin-top: -100px;
                  margin-bottom: 50px;
                }
                window.csd,
                window.csd decoration {
                  box-shadow: none;
                }
              '';
            };
          in /*bash*/ ''
            #!${lib.getExe pkgs.bash}
            export TRIAD_RIVER_BIN=${lib.getExe config.riverPackage}
            if [[ "$(${lib.getExe' pkgs.coreutils "realpath"} "$(command -v ${config.binName})" 2>/dev/null)" == "${config.wrapperPaths.placeholder}" ]]; then
              export TRIAD_BIN="${config.binName}"
            else
              export TRIAD_BIN="${config.wrapperPaths.placeholder}"
              echo "WARNING: In order for triad-reload to use your latest wrapped triad, you need to add it to home.packages because triad session rely on the PATH to get it." >&2
            fi
            # mkdir -p "$HOME/.config/gtk-"{3.0,4.0}
            # ${lib.getExe pkgs.fuse-overlayfs} -o "ro,lowerdir=${gtk}" "$HOME/.config/gtk-3.0/"
            # ${lib.getExe pkgs.fuse-overlayfs} -o "ro,lowerdir=${gtk}" "$HOME/.config/gtk-4.0/"
            "$TRIAD_BIN" session
            # umount "$HOME/.config/gtk-"{3.0,4.0}
          '';
          relPath = "share/${config.binName}/tools/river-${config.binName}-session";
          builder = ''cp "$1" "$2" && chmod +x "$2"'';
        };
        
        riverPortalsConf = lib.mkIf config.portals.river.enable {
          content = mkPortalConf config.portals.river.conf;
          relPath = "share/xdg-desktop-portal/river-portals.conf";
        };

        triadPortalsConf = lib.mkIf config.portals.triad.enable {
          content = mkPortalConf config.portals.triad.conf;
          relPath = "share/xdg-desktop-portal/${config.binName}-portals.conf";
        };
        
        triadDesktopEntry = {
          content = let
            displayName = lib.toSentenceCase config.binName;
          in lib.generators.toINI {} (lib.setAttrByPath ["Desktop Entry"] 
          {
            Name = "River (${displayName})";
            Exec = config.constructFiles.session.path;
            Comment = "River Wayland compositor with the ${displayName} window manager";
            Type = "Application";
            DesktopNames = "${desktopName}";
          });
          relPath = "share/wayland-sessions/${config.binName}.desktop";
        };
      };

      systemd.user.target."${config.binName}-session" = {
        Unit.BindsTo = [ "graphical-session.target" ];
      };
      systemd.user.service."${config.binName}-reload" = {
        Install.WantedBy = [ "default.target" ];
        Service = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "-${config.wrapperPaths.placeholder} msg triad-reload";
        };
        Unit = {
          Description = "Reload triad when derivation is rebuilt.";
          X-Restart-Triggers = [ (placeholder "out") ];
        };
      };
      settings.spawn-at-startups = [
        (lib.mkIf config.handleDbusSystemdActivation [
          (lib.getExe' pkgs.dbus "dbus-update-activation-environment")
          "--systemd"
          "WAYLAND_DISPLAY"
          "XDG_CURRENT_DESKTOP"
          "NIRI_SOCKET"
          "TRIAD_SOCKET"
        ])
        (lib.mkIf config.handleSessionTargets [
          "${lib.getExe' pkgs.systemd "systemctl"}"
          "--user"
          "restart"
          "${config.binName}-session.target"
        ])
      ];

      passthru.providedSessions = [ config.binName ];
      install.modules.nixos = { config, pkgs, ... }:
      let
        resConfig = args.config.install.getWrapperConfig config;
      in
      {
        services.displayManager.sessionPackages = [ resConfig.wrapper ];
        xdg.portal = with resConfig.portals; lib.mkIf enable {
          enable = true;
          configPackages = lib.mkIf installConf [ resConfig.wrapper ];
          extraPortals = lib.mkIf installExtra 
            (lib.unique ((lib.concatAttrValues triad.conf) ++ (lib.concatAttrValues river.conf)));
        };
      };
      buildCommand.validateConfig = lib.mkIf config.validateConfig.enable {
        after = [ "constructFiles" ];
        data = /*bash*/ ''
          configFile=$out/${config.constructFiles.config.relPath}
          ${lib.optionalString config.validateConfig.ignoreAbsoluteIncludes /*bash*/ ''
            configFileName="$(basename "$configFile")"
            mkdir -p ${config.relativeConfigDirectory}
            for file in "$out/${config.relativeConfigDirectory}"/*; do
              if [ "$file" == "$configFile" ]; then continue ; fi
              ln -s "$file" ${config.relativeConfigDirectory}/
            done
            # TODO quite ugly
            grep -v \
              -E '^"include".*"(/([^n]|n[^i]|ni[^x]|nix[^/])|~)' \
              "$configFile" > "${config.relativeConfigDirectory}/''${configFileName}"
            configFile="${config.relativeConfigDirectory}/''${configFileName}"
          ''}
          ${lib.getExe config.package} validate-config --config "$configFile"
        '';
      };
      env = {
        XDG_CURRENT_DESKTOP = "${config.binName}:river";
      };
      appendFlag = [{
        data = ''$([[ ( $# -eq 1 && "$1" == "validate-config" ) || $# -eq 0 ]] && echo "--config=${config.constructFiles.config.path}")'';
        esc-fn = s: ''"${s}"'';
      }];
    };
  });
}
