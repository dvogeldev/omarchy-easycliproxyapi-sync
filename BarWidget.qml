import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "dvogeldev.easycliproxyapi-sync"

  property bool popupOpen: false
  readonly property var syncService: null
  property bool ready: false
  property bool busy: false
  property string syncStatus: "Ready to sync"
  readonly property string pluginDir: Qt.resolvedUrl(".").toString().replace(/^file:\/\//, "").replace(/\/$/, "")

  function synchronize() {
    if (busy) return
    busy = true
    syncStatus = "Synchronizing"
    syncProcess.command = ["bash", pluginDir + "/install.sh"]
    syncProcess.running = true
  }

  Process {
    id: syncProcess
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: if (text.trim() !== "") root.syncStatus = text.trim().split("\n").slice(-1)[0]
    }
    stderr: StdioCollector {
      waitForEnd: true
      onStreamFinished: if (text.trim() !== "") root.syncStatus = text.trim().split("\n").slice(-1)[0]
    }
    onExited: function(exitCode) {
      root.busy = false
      root.ready = exitCode === 0
      root.syncStatus = exitCode === 0 ? "Omarchy Current selected" : "Sync failed"
    }
  }

  function close() { popupOpen = false }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰏘"
    tooltipText: strings.t("tooltip")
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) root.synchronize()
      else root.popupOpen = !root.popupOpen
    }
  }

  PopupCard {
    id: popup
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: popup.fittedContentWidth(Style.space(320))
    contentHeight: popup.fittedContentHeight(column.implicitHeight)

    Column {
      id: column
      anchors.fill: parent
      spacing: Style.space(10)

      Text {
        textFormat: Text.PlainText
        text: strings.t("title")
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }
      Text {
        width: parent.width
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: root.syncStatus
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
      }
      Text {
        width: parent.width
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        text: strings.t("reloadHint")
        color: Qt.darker(Commons.Color.popups.text, 1.35)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
      Button {
        text: root.busy ? strings.t("syncing") : strings.t("syncNow")
        foreground: root.bar?.foreground ?? Commons.Color.foreground
        enabled: !root.busy
        onClicked: root.synchronize()
      }
      Button {
        text: strings.t("openApp")
        foreground: root.bar?.foreground ?? Commons.Color.foreground
        onClicked: root.bar.run("~/.local/bin/EasyCLIProxyAPI")
      }
    }
  }
}
