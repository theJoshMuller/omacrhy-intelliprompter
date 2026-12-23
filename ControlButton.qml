pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons

Rectangle {
  id: btn

  property string label: ""
  property bool active: false
  property int buttonWidth: 44
  property int fontSize: 13
  readonly property color fgColor: Commons.Color.menu.text
  readonly property color accentColor: Commons.Color.accent !== undefined ? Commons.Color.accent : "#89b4fa"

  signal clicked()

  Layout.minimumWidth: Math.max(buttonWidth, Math.ceil(caption.implicitWidth) + 10)
  Accessible.role: Accessible.Button
  Accessible.name: label
  Accessible.onPressAction: clicked()
  Layout.preferredHeight: 24
  radius: 6
  opacity: btn.enabled ? 1.0 : 0.55
  color: {
    if (btnArea.pressed) {
      return Qt.rgba(btn.fgColor.r, btn.fgColor.g, btn.fgColor.b, 0.22)
    }
    if (btn.active) {
      return Qt.rgba(btn.accentColor.r, btn.accentColor.g, btn.accentColor.b, btnArea.containsMouse ? 0.52 : 0.42)
    }
    return Qt.rgba(btn.fgColor.r, btn.fgColor.g, btn.fgColor.b, btnArea.containsMouse ? 0.16 : 0.10)
  }

  Behavior on color {
    ColorAnimation { duration: Commons.Style.duration(120) }
  }

  Text {
    anchors.centerIn: parent
    id: caption
    horizontalAlignment: Text.AlignHCenter
    textFormat: Text.PlainText
    text: btn.label
    color: btn.fgColor
    font.family: Commons.Style.font.family
    font.pixelSize: btn.fontSize
    font.weight: Font.Medium
  }

  MouseArea {
    id: btnArea
    anchors.fill: parent
    enabled: btn.enabled
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: btn.clicked()
  }
}
