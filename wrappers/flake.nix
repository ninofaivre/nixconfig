{
  description = "6e696e6f personal nix-wrapper-modules collection";
  inputs = {
    import-tree.url = "github:vic/import-tree";
    nixpkgs-lib.url = "github:nix-community/nixpkgs.lib";
  };
  outputs = { self, import-tree, nixpkgs-lib }:
    (nixpkgs-lib.lib.evalModules { modules = [ (import-tree ./modules (_: true)) ]; }).config;
    # wrapperModules = {
    #   triad = import ./triad.nix;
    #   xdg-desktop-portals = import ./xdg-desktop-portals;
    # };
}
