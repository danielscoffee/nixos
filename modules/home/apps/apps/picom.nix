{
  # Compositor for the Apple-style look: rounded windows, soft shadows, short
  # fades. Radius matches dshell/dunst. No blur: with xrender it runs in the X
  # server on the CPU (~300 ms per frame for a 1440p backdrop in testing).
  services.picom = {
    enable = true;
    # xrender: in testing, glx didn't composite dshell's translucent bar at all.
    # (Tested on Xvfb only; glx may work on real GPUs if you want to try it.)
    backend = "xrender";
    vSync = true;

    fade = true;
    fadeDelta = 4;
    fadeSteps = [
      0.06
      0.06
    ];

    shadow = true;
    shadowOpacity = 0.4;
    shadowOffsets = [
      (-24)
      (-18)
    ];
    # i3's own frame windows (class i3-frame) only carry the stacked/tabbed
    # title strip, which i3 can't hide; make them invisible. App windows match
    # their own class, so they're unaffected.
    #
    # dshell's click catcher (a transparent full-screen window under its
    # popups, named dshell-catcher) only needs to receive clicks; not painting
    # or fading it keeps opening a dropdown cheap.
    opacityRules = [
      "0:class_g = 'i3-frame'"
      "0:name = 'dshell-catcher'"
    ];
    # Launchers open from $mod+d many times a day: show them instantly.
    fadeExclude = [
      "name = 'dshell-catcher'"
      "name = 'dshell-launcher'"
      "class_g = 'Ulauncher'"
    ];

    shadowExclude = [
      "fullscreen"
      "class_g = 'i3-frame'"
      "name = 'dshell-catcher'"
      # dshell's bar is a transparent full-width strip; it draws its own pill.
      "window_type = 'dock'"
      "class_g = 'i3lock'"
      "window_type = 'dnd'"
      # GTK client-side-decorated windows draw their own shadow.
      "_GTK_FRAME_EXTENTS@"
      # Ulauncher draws its own rounded card and shadow inside a transparent
      # 20px margin; picom's would outline that margin instead.
      "class_g = 'Ulauncher'"
    ];

    settings = {
      corner-radius = 12;
      rounded-corners-exclude = [
        "fullscreen"
        "window_type = 'dock'"
        "class_g = 'i3lock'"
        "class_g = 'Ulauncher'"
      ];
      shadow-radius = 24;
    };
  };
}
