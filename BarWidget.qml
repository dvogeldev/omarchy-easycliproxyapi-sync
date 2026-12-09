import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "dvogeldev.easycliproxyapi-sync"

  property bool popupOpen: false
  readonly property var syncService: bar?.shell?.serviceFor("dvogeldev.easycliproxyapi-sync")
  readonly property bool ready: syncService?.ready ?? false
  readonly property bool busy: syncService?.busy ?? false
  readonly property string syncStatus: syncService?.status ?? "Service unavailable"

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
      if (mouseButton === Qt.RightButton) root.syncService?.synchronize()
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
        onClicked: root.syncService?.synchronize()
      }
      Button {
        text: strings.t("openApp")
        foreground: root.bar?.foreground ?? Commons.Color.foreground
        onClicked: root.bar.run("~/.local/bin/EasyCLIProxyAPI")
      }
    }
  }
}
