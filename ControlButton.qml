import QtQuick
import QtQuick.Layouts
import qs.Ui as Ui

Ui.Button {
  property string label: ""
  property int buttonWidth: 0
  text: label
  selected: active
  horizontalPadding: 4
  verticalPadding: 2
  Layout.minimumWidth: Math.max(buttonWidth, Math.ceil(implicitWidth))
  Layout.preferredHeight: Math.max(24, implicitHeight)
  Accessible.role: Accessible.Button
  Accessible.name: label
  Accessible.onPressAction: clicked()
}
