{ flake, ... }: {
  profiles.common = { ... }: {
    imports = map (wrapper: wrapper.install) (with flake.wrappers; [
      git
    ]);
    wrappers = {
      git = {
        enable = true;
        settings.safe.directory = "/etc/nixos";
      };
    };
  };
}
