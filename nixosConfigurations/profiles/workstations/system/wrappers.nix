{ flakeWrapperModules, ... }: {
  profiles.workstations = { ... }: {
    imports = map (wrapper: wrapper.install) (with flakeWrapperModules; [
      triad
    ]);
    wrappers = {
      triad.enable = true;
    };
  };
}
