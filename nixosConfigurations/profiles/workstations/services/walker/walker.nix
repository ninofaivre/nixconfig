{
  profiles.workstations = { ... }: {
    imports = [ ./_options.nix ];
    services.walker = {
      enable = true;
      xdgEnabledDesktops = [ "triad" ];
    };
  };
};
