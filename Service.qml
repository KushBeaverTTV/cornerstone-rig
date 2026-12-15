import QtQuick
import Quickshell
import Quickshell.Io
import "Rig.js" as Rig

// Single session-wide service for Cornerstone Rig: monitors LAN Mouse,
// Sunshine, Elgato Wave:3 audio/USB, /mnt/storage, and OneDrive, and owns
// the `cornerstone-rig` IPC target.
Item {
  id: service

  property var shell: null
  readonly property string pluginId: "cornerstone.rig"
  readonly property string probePath: Qt.resolvedUrl("bin/rig-state.py").toString().replace(/^file:\/\//, "")
  // Optional: a script that resets the Elgato Wave:3 USB device (see README).
  readonly property string elgatoResetScript: Quickshell.env("CORNERSTONE_RIG_ELGATO_RESET") || ""

  property var state: ({
    deviceName: "", lanMouse: false, lanMouseGuard: false, sunshine: false,
    storageMounted: true, onedrive: true, wave3Alsa: true, wave3Usb: true,
    jarvisActive: false, jarvisWake: false, jarvisGated: false, powerProfile: "",
    capabilities: { jarvis: false, lanMouse: false, sunshine: false, wave3: false, pipewire: true, storage: false, onedrive: false, powerProfile: false }
  })
  property int watchers: 0

  readonly property var issues: Rig.issues(state)
  readonly property bool hasIssue: issues.length > 0

  function refresh() {
    if (!probeProc.running) probeProc.running = true
  }

  function run(argv) {
    Quickshell.execDetached(argv)
    refreshSoon.restart()
  }

  function toggleLanMouse() {
    var stopping = state.lanMouse
    // Stop/start both lan-mouse and its guard so the guard doesn't immediately restart it.
    run(["systemctl", "--user", stopping ? "stop" : "start", "lan-mouse-guard.service", "lan-mouse.service"])
    Quickshell.execDetached(["omarchy-shell", "dynamic-island", "toast",
      stopping ? "LAN Mouse paused" : "LAN Mouse active",
      stopping ? "Cursor locked to this PC" : "Edge switching enabled", "󰍽", stopping ? "orange" : "green"])
  }

  function toggleSunshine() {
    var stopping = state.sunshine
    run(["systemctl", "--user", stopping ? "stop" : "start", "sunshine.service"])
    Quickshell.execDetached(["omarchy-shell", "dynamic-island", "toast",
      stopping ? "Sunshine stopped" : "Sunshine started",
      stopping ? "Stream host offline" : "Ready for Moonlight", "󰢹", stopping ? "dim" : "green"])
  }

  function restartPipewire() {
    run(["systemctl", "--user", "restart", "pipewire.service", "pipewire-pulse.service", "wireplumber.service"])
    Quickshell.execDetached(["omarchy-shell", "dynamic-island", "toast",
      "Audio restarted", "PipeWire & WirePlumber reloaded", "󰕾", "accent"])
  }

  function notSetUp(title, hint) {
    Quickshell.execDetached(["omarchy-shell", "dynamic-island", "toast", title, hint, "󰀦", "dim"])
  }

  function resetElgatoWave3() {
    if (!elgatoResetScript) {
      notSetUp("USB reset not set up", "Set CORNERSTONE_RIG_ELGATO_RESET to a reset script")
      return
    }
    // Runs in a visible interactive terminal so sudo can prompt cleanly.
    Quickshell.execDetached(["omarchy-launch-tui", "sh", "-c",
      'sudo "$1"; echo ""; read -r -p "Press Enter to close..." _', "sh", elgatoResetScript])
    refreshSoon.restart()
  }

  function restartOneDrive() {
    run(["systemctl", "--user", "restart", "onedrive-mount.service"])
  }

  function restartStorage() {
    if (!state.storageRemountUnit) {
      notSetUp("Remount not set up", "No cornerstone-storage user service was found")
      return
    }
    run(["systemctl", "--user", "restart", "cornerstone-storage.service"])
  }

  function toggleJarvisWake() {
    run(["cornerstone-jarvis", "wake", "toggle"])
  }

  function cyclePowerProfile() {
    var next = Rig.nextPowerProfile(state.powerProfile)
    run(["powerprofilesctl", "set", next])
    Quickshell.execDetached(["omarchy-shell", "dynamic-island", "toast",
      "Power profile", next, "󰾅", next === "performance" ? "orange" : (next === "power-saver" ? "green" : "accent")])
  }

  Process {
    id: probeProc
    command: ["python3", service.probePath]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var parsed = Rig.parseState(this.text)
        if (parsed) service.state = parsed
      }
    }
  }

  Timer {
    interval: service.watchers > 0 ? 2000 : 12000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: service.refresh()
  }

  Timer {
    id: refreshSoon
    interval: 900
    onTriggered: service.refresh()
  }

  IpcHandler {
    target: "cornerstone-rig"

    function toggle(): string { if (service.shell) service.shell.toggle(service.pluginId); return "ok" }
    function toggleLanMouse(): string { service.toggleLanMouse(); return "ok" }
    function toggleSunshine(): string { service.toggleSunshine(); return "ok" }
    function refresh(): string { service.refresh(); return "ok" }
  }
}
