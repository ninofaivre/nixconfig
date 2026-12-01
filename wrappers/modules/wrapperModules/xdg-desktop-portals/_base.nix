{ wlib, lib, config, pkgs, ... }: {
  # TODO user should not define binName because filesToPatch only patch nixstore path, not binName...
  imports = [ wlib.modules.default ];
  options = with lib; {
    portalName = {
      old = mkOption {
        type = types.str;
        default = lib.removePrefix "xdg-desktop-portal-" config.binName;
      };
      newSuffix = mkOption {
        type = types.str;
        default = "";
      };
      new = mkOption {
        type = types.str;
        default = with config.portalName; "${old}${lib.optionalString (newSuffix != "") "-${newSuffix}"}";
      };
    };
    sourceFilesToPatch = mkOption {
      type = with types; coercedTo str toList (listOf str);
      default = [];
      description = ''
        Which source files from `config.package` to substituteInPlace `config.portalName.old`
        by `config.portalName.new`. Gets applied as an overrideAttrs with postPatch.
      '';
      example = lib.literalCode "nix" ''sourceFilesToPatch = "src/core/main.c";'';
    };
    dbusAddress =
    let
      dbusAddressPrefix = "org.freedesktop.impl.portal.desktop"; 
    in
    {
      old = mkOption {
        internal = true;
        type = types.str;
        default = "${dbusAddressPrefix}.${config.portalName.old}";
      };
      new = mkOption {
        internal = true;
        type = types.str;
        default = "${dbusAddressPrefix}.${config.portalName.new}";
      };
    };
  };
  config = {
    exePath = with config; "${binDir}/${binName}";
    binDir = "libexec";
    # filesToExclude = [ "${config.binDir}/.*" ];
    filesToPatch = [
      "share/systemd/user/*.service"
      "share/dbus-1/services/*.service"
    ];
    buildCommand.patchDbusPortalName = {
      after = [ "runStdenvPhases" ];
      data = ''
        sed -i 's/${lib.escapeRegex config.dbusAddress.old}/${lib.escapeRegex config.dbusAddress.new}/g' \
          $out/share/systemd/user/*.service \
          $out/share/xdg-desktop-portal/portals/*.portal \
          $out/share/dbus-1/services/*.service

        ${lib.getExe' pkgs.util-linux "rename"} ${config.portalName.old} ${config.portalName.new} \
          $out/share/systemd/user/*.service \
          $out/share/xdg-desktop-portal/portals/*.portal \
          $out/share/dbus-1/services/*.service

        sed -ri 's/(SystemdService=xdg-desktop-portal-)${lib.escapeRegex config.portalName.old}/\1${lib.escapeRegex config.portalName.new}/g' \
          $out/share/dbus-1/services/*.service
      '';
    };
    overrides = lib.mkIf (config.sourceFilesToPatch != [])  [{
      name = "Patch static portal dbus address in source files.";
      type = "overrideAttrs";
      data = (prev: {
        postPatch = (prev.postPatch or "") + (with config; ''
          substituteInPlace ${lib.escapeShellArgs sourceFilesToPatch} \
            --replace-warn "${dbusAddress.old}" "${dbusAddress.new}"
        '');
      });
    }];
    passthru.portalName = config.portalName.new;
  };
}
