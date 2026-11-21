{ ... }: {
  imports = [
    ./ssh.nix
    ./firefox.nix # TODO nix-wrapper-modules
  ];
}
