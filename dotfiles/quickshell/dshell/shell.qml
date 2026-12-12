//@ pragma UseQApplication
// dshell: Quickshell desktop shell for i3 on X11.
// Must be launched by i3 (exec/exec_always) so $I3SOCK is set.

import Quickshell
import qs.bar
import qs.launcher
import qs.powermenu

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {}
    }

    Launcher {}
    PowerMenu {}
}
