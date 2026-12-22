{
  profiles.workstations = { pkgs, flakePkgs, ... }: {
    users.users.nino.packages = (with flakePkgs; [
      neovide
    ]) ++ (with pkgs; [
      signal-desktop
      obs-studio
      vlc
      codex # TODO open code nix-wrapper-modules
      # TODO firefox nix-wrapper-modules
    ]);
  };
}
