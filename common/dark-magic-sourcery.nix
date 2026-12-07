{ inputs, lib, pkgs, ... }: {
  imports = [ inputs.musnix.nixosModules.musnix ];

  musnix = {
    enable = true;

    kernel = {
      realtime = true;
      packages = pkgs.linuxPackages;
    };

    rtirq.enable = true;

    rtcqs.enable = true;

    alsaSeq.enable = false;
    ffado.enable = false;
  };

  security.rtkit.enable = true;

  # musnix does set these values, but nixpkgs pipewire overrides them.
  # override the override (mkAfter):
  security.pam.loginLimits = lib.mkAfter [
    {
      domain = "@audio";
      type = "-";
      item = "memlock";
      value = "unlimited";
    }
    {
      domain = "@audio";
      type = "-";
      item = "rtprio";
      value = "99";
    }
  ];

  services.pipewire.extraConfig.pipewire."91-rt" = {
    "context.modules" = [
      {
        name = "libpipewire-module-rt";
        args = {
          "nice.level" = -11;
          "rt.prio" = 19;
        };
      }
    ];
  };

  # set the controls for the heart of the sun
  systemd.tmpfiles.settings."85-rtc-max-freq" = {
    "/sys/class/rtc/rtc0/max_user_freq".w = {
      mode = "0644";
      user = "root";
      group = "root";
      argument = "2048";
    };
    "/proc/sys/dev/hpet/max-user-freq".w = {
      mode = "0644";
      user = "root";
      group = "root";
      argument = "4096";
    };
  };

  # superseded by musnix.enable
  # boot.kernelParams = [ "threadirqs" ];
  #
  # services.udev.extraRules = ''
  #   DEVPATH=="/devices/virtual/misc/cpu_dma_latency", OWNER="root", GROUP="audio", MODE="0660"
  #   DEVPATH=="/devices/virtual/misc/hpet", OWNER="root", GROUP="audio", MODE="0660"
  # '';
}
