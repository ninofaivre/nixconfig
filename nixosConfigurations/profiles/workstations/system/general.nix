{
  profiles.workstations = { ... }: {
    services.pipewire = {
      enable = true;
      wireplumber.enable = true;
      audio.enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
    services.desktopManager.plasma6.enable = true;
  };
}
