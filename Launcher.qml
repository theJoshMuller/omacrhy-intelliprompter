import QtQuick
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.thejoshmuller.intelliprompter"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: ""
    tooltipText: "Intelliprompter · Show or hide script"
    onPressed: button => {
      if (button === Qt.LeftButton) root.bar.shell.toggle(root.moduleName, "{}")
    }
  }
}
