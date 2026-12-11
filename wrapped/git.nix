{ wlib, ... }@args: {
  imports = [ wlib.wrapperModules.git ];
  settings = {
    user.name = "6e696e6f";
    user.email = "git@6e696e6f.dev";
  };
  install.modules.nixos = { config, ... }:
  let
    cfg = args.config.install.getWrapperConfig config;
  in
  {
    # TODO PR
    # pros : libgit2 uses the git wrapper config when installed
    # cons : might be confusing if trying to launch for instance nixpkgs#git ?
    # mb do some kind of bind around programs using libgit2 when I want them to use
    # this git config ? (ex: nixos-rebuild)
    environment.etc."gitconfig".source = "${cfg.wrapper}/gitconfig";
  };
}
