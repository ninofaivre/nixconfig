{ flake, ... }: {
  profiles.workstations = { ... }: {
    imports = map (wrapper: wrapper.install) (with flake.wrappers; [
      triad
    ]);
    wrappers = {
      triad.enable = true;
    };
  };
}
