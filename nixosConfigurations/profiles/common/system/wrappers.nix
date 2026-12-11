{ flakeWrapperModules, ... }: {
  profiles.common = { ... }: {
    imports = map (wrapper: wrapper.install) (with flakeWrapperModules; [
      (git.wrap {
        settings.safe.directory = "/etc/nixos";
      })
    ]);
    wrappers = {
      git.enable = true;
    };
  };
}
