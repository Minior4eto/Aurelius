// Aurelius session shell, setup stage. It creates no windows on purpose:
// bar layout, theme and motion are left for the design stage.
import Quickshell
import Quickshell.Io

ShellRoot {
    IpcHandler {
        target: "aurelius"

        // Proves that the running instance loaded this file.
        function ping(): string {
            return "aurelius-setup";
        }
    }
}
