{ ... }:
{
  # The touchpad is armed as a wakeup source by default, and it is by far the
  # noisiest one on this machine: measured 2026-11-17, `i2c-PIXA3854:00` had
  # ~150000 entries in /sys/class/wakeup against single digits for every other
  # source (battery, USB-C PD, lid).
  #
  # With the lid shut — in a bag, say — that produces a suspend loop: the
  # touchpad wakes the machine within a second or two, logind sees the lid is
  # still closed and re-suspends about ten seconds later, and around it goes.
  # Observed bursts of 8 cycles over 3.5 minutes, and 205 cycles in one earlier
  # boot. Each cycle interrupts Kanata's poll and appears to leave keys stuck
  # repeating, which is how this surfaced in the first place: stray modifiers
  # firing global shortcuts, including the keyboard layout switcher (see
  # system-modules/kde/default.nix).
  #
  # Nothing is lost by disarming it. Opening the lid wakes the machine through
  # the lid switch, and with the lid open a keypress or the power button does.
  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="i2c", KERNEL=="i2c-PIXA3854:00", ATTR{power/wakeup}="disabled"
  '';
}
