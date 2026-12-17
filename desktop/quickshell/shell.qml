import Quickshell
import Quickshell.Io

ShellRoot {
    Desktop { layered: true }
    IpcHandler {
        target: "aurelius"

        // Proves that the running instance loaded this file.
        function ping(): string {
            return "aurelius-desktop";
        }
    }
}
