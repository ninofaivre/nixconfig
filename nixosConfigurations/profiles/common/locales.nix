{
  profiles.common = { pkgs, ... }: {
    time.timeZone = "Europe/Paris";
    i18n.defaultLocale = "en_US.UTF-8";
    services.xserver.xkb = {
      layout = "fr";
      options = "terminate:ctrl_alt_bksp";
    };
    console = {
      font = "ter-v16n";
      packages = with pkgs; [ terminus_font ];
      useXkbConfig = true;
    };
  };
}
