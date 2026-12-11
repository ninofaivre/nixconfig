{
  profiles.common = { config, lib, defaultSopsDir, ... }: {
    sops.secrets."users/nino" = {
      sopsFile = lib.path.append defaultSopsDir "common/users/secrets.yaml";
      neededForUsers = true;
    };
    users.users.nino = with config.users; {
      isNormalUser = true;
      createHome = true;
      group = groups.users.name;
      extraGroups = map (g: g.name) (with groups; [
        wheel
        nix-config
      ]);
      hashedPasswordFile = config.sops.secrets."users/nino".path;
      description = "6e696e6f private user";
    };
  };
}
