{
  profiles.common = { pkgs, flakePkgs, ... }: {
    environment.systemPackages = (with pkgs; [
      age rom
    ]) ++ (with flakePkgs; [
      neovim
    ]);
  };
}
