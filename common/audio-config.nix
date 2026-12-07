{ ... }:
let
  # start from 32, go higher if it causes problems
  # fosdem audio board doesn't like less than 128
  audio_quant = 64;
in
{
  imports = [
    ./dark-magic-sourcery.nix
  ];

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
    extraConfig.pipewire."92-low-latency" = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.quantum" = audio_quant;
        "default.clock.min-quantum" = audio_quant;
        "default.clock.max-quantum" = audio_quant;
      };
    };
  };
}
