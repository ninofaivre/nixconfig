hosts: {
  profiles.workstations = { config, ... }: {
    users.groups.ssh.members = [ config.users.users.nino.name ];
    programs.ssh = {
      # TODO use hosts infos here when nixosnas has been added to this repo
      extraConfig = ''
        Host NixOsNas
          Hostname 192.168.1.99
          User ${config.users.users.nino.name}
          SetEnv TERM=xterm-256color
      '';
    };
  };
}
