import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

Item {
  id: root

  property var shell: null
  property string status: "Starting"
  property bool ready: false
  property bool busy: false
  readonly property string pluginDir: Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, "")

  function synchronize() {
    if (busy) return
    busy = true
    status = "Synchronizing"
    syncProcess.command = ["bash", pluginDir + "/install.sh"]
    syncProcess.running = true
  }

  Process {
    id: syncProcess
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: if (text.trim() !== "") root.status = text.trim().split("\n").slice(-1)[0]
    }
    stderr: StdioCollector {
      waitForEnd: true
      onStreamFinished: if (text.trim() !== "") root.status = text.trim().split("\n").slice(-1)[0]
    }
    onExited: function(exitCode) {
      root.busy = false
      root.ready = exitCode === 0
      root.status = exitCode === 0 ? "Omarchy Current selected" : "Sync failed"
    }
  }

  Component.onCompleted: synchronize()

  ShellIpc {
    target: "dvogeldev.easycliproxyapi-sync"
    function sync(): string { root.synchronize(); return "started" }
    function status(): string {
      return JSON.stringify({ ready: root.ready, busy: root.busy, status: root.status })
    }
  }
}
