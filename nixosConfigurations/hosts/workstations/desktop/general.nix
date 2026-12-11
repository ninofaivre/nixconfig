hosts: {
  hosts.workstations-desktop = { ... }: {
    imports = [
      ./_hardware-configuration.nix
      hosts.config.profiles.workstations
    ];
    /*
    /!\ Do not update unless uk wtf ur doin' /!\
    https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
    */
    system.stateVersion = "26.05"; # Did you read the comment?
  };
}
