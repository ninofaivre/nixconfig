{
  profiles.workstations = { ... }: {
    services.mullvad-vpn = {
      enable = true;
      gui.enable = true;
    };
  };
}

