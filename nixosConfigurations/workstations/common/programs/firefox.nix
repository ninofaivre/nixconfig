# TODO nix-wrapper-modules
{ pkgs, ... }: {
  programs.firefox = {
    enable = true;
    package = pkgs.wrapFirefox (pkgs.firefox-unwrapped.override { pipewireSupport = true; }) {};
    preferences = {
      "widget.use-xdg-desktop-portal.file-picker" = 1;
    };
  };
}
