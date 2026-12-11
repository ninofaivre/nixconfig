{
  profiles.common = { hostName, pkgs, ... }: {
    networking.hostName = "nixos-nino-${hostName}";
    networking.networkmanager.enable = true;
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    # Use the systemd-boot EFI boot loader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Use latest kernel.
    boot.kernelPackages = pkgs.linuxPackages_latest;
  };
}
