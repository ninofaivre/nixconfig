{
  profiles.common = { config, ... }: {
    users.groups.ssh.members = [ config.users.users.root.name ];
    sops.secrets.sshKey = {
      group = config.users.groups.ssh.name;
      mode = "0440";
    };
    programs.ssh.extraConfig = ''
      Match localuser ${builtins.concatStringsSep "," config.users.groups.ssh.members}
        IdentityFile ${config.sops.secrets.sshKey.path}
        IdentitiesOnly yes
    '';
  };
}
