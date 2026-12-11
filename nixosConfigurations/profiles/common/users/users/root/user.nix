{
  profiles.common = { config, lib, defaultSopsDir, ... }: {
    sops.secrets."users/root" = {
      sopsFile = lib.path.append defaultSopsDir "common/users/secrets.yaml";
      neededForUsers = true;
    };
    users.users.root = with config.users; {
      createHome = true;
      group = groups.root.name;
      hashedPasswordFile = config.sops.secrets."users/root".path;
    };
  };
}
