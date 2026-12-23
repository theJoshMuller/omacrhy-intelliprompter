pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import qs.Ui as Ui
import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons

ColumnLayout {
  id: drawer

  required property color fg
  required property int panelWidth
  required property int panelHeight
  required property string posAnchor
  required property int fontSize
  required property real bgOpacity
  required property bool countdownEnabled
  required property bool mirrored
  required property bool showGuide
  required property bool hideInCapture
  required property string pluginVersion
  required property string pinnedMonitor
  required property string activeScreenName
  required property var sizePresets
  required property var placementPresets

  signal sizePresetSelected(string presetId)
  signal placementSelected(string anchorId)
  signal fontSizeDelta(int delta)
  signal cycleOpacityRequested()
  signal toggleCountdownRequested()
  signal toggleMirroredRequested()
  signal toggleGuideRequested()
  signal togglePrivateRequested()
  signal monitorSelected(string monitorName)

  spacing: 4
  required property var voiceCommand
  property string provider: ""
  property var models: ({})
  property string notice: ""
  property string server: ""
  property bool loading: true
  property string payload: ""

  function selectProvider(name) {
    connection.clear()
    provider = name
    modelField.text = models[name] || ""
    connection.text = name === "ollama" ? server : ""
    notice = name === "ollama" ? "Tests a sample, not your microphone." : "Cloud: test may cost money. Listen sends text, not audio."
  }
  onVisibleChanged: {
    if (!visible) connection.clear()
    else if (!request.running) {
      loading = true
      provider = ""
      notice = "Loading providers…"
      request.prepare(); request.running = true
    }
  }
  Process {
    id: request
    command: drawer.voiceCommand
    stdinEnabled: true
    onStarted: {
      write(drawer.payload + "\n")
      drawer.payload = ""
    }
    function prepare() {
      const local = drawer.provider === "ollama"
      drawer.payload = JSON.stringify(drawer.loading ? {action:"load"} : {
        action:"save", provider:drawer.provider, model:modelField.text,
        url:local ? connection.text : "", key:local ? "" : connection.text
      })
      if (!local) connection.clear()
    }
    stdout: SplitParser {
      onRead: data => {
        const result = JSON.parse(data)
        if (result.error) { drawer.notice = result.error; return }
        drawer.models = result.models
        if (result.saved) {
          if (drawer.provider === "ollama") drawer.server = connection.text
          drawer.notice = "Connected and saved. Press Listen in Follow or List."
        } else {
          drawer.server = result.url
          if (result.provider) drawer.selectProvider(result.provider)
          else drawer.notice = "Choose a provider for Follow and List. Timer needs none."
        }
      }
    }
    onExited: code => { drawer.payload = ""; if (code !== 0) drawer.notice = "Could not start. Check uv and network." }
  }
  RowLayout {
    enabled: !request.running && Object.keys(drawer.models).length > 0
    Ui.PanelSectionHeader { text: "Provider" }
    Repeater {
      model: ["Ollama", "OpenRouter", "OpenAI", "Jev"]
      delegate: ControlButton {
        required property string modelData
        label: modelData
        active: drawer.provider === modelData.toLowerCase()
        onClicked: if (!active) drawer.selectProvider(modelData.toLowerCase())
      }
    }
  }
  RowLayout {
    visible: drawer.provider !== ""
    enabled: !request.running
    Text { text: "Model"; color: drawer.fg; font.pixelSize: 14 }
    Ui.TextField {
      id: modelField
      Layout.fillWidth: true
      Layout.preferredHeight: 30
      Accessible.name: "Model ID"
      selectByMouse: true
      onTextEdited: drawer.notice = "Unsaved. Test & save to apply."
    }
    ControlButton {
      label: "Test & save"
      onClicked: {
        drawer.loading = false
        drawer.notice = "Testing…"
        request.prepare(); request.running = true
      }
    }
  }
  RowLayout {
    visible: drawer.provider !== ""
    enabled: !request.running
    Text { text: drawer.provider === "ollama" ? "Server" : "API key"; color: drawer.fg; font.pixelSize: 14 }
    Ui.TextField {
      id: connection
      Layout.fillWidth: true
      Layout.preferredHeight: 30
      Accessible.name: drawer.provider === "ollama" ? "Ollama URL" : "API key"
      password: drawer.provider !== "ollama"
      placeholderText: drawer.provider === "ollama" ? "Ollama URL" : "Paste key or leave blank to reuse"
      selectByMouse: true
    }
  }
  Text { text: drawer.notice; color: drawer.fg; font.pixelSize: 13 }
  Ui.PanelSeparator { Layout.fillWidth: true }
  Ui.PanelSectionHeader { text: "Display" }

  RowLayout {
    Layout.fillWidth: true
    spacing: 4

    Text {
      textFormat: Text.PlainText
      text: "Size"
      color: Qt.rgba(drawer.fg.r, drawer.fg.g, drawer.fg.b, 0.85)
      font.family: Commons.Style.font.family
      font.pixelSize: 13

    }

    Repeater {
      model: drawer.sizePresets
      delegate: ControlButton {
        id: sizeBtn
        required property var modelData
        buttonWidth: 24
        label: sizeBtn.modelData.id
        active: drawer.panelWidth === sizeBtn.modelData.w && drawer.panelHeight === sizeBtn.modelData.h
        onClicked: drawer.sizePresetSelected(sizeBtn.modelData.id)
      }
    }

    Item { Layout.preferredWidth: 6 }

    Text {
      textFormat: Text.PlainText
      text: "Position"
      color: Qt.rgba(drawer.fg.r, drawer.fg.g, drawer.fg.b, 0.85)
      font.family: Commons.Style.font.family
      font.pixelSize: 13

    }

    Repeater {
      model: drawer.placementPresets
      delegate: ControlButton {
        id: placeBtn
        required property var modelData
        buttonWidth: 24
        label: placeBtn.modelData.label
        active: drawer.posAnchor === placeBtn.modelData.id
        onClicked: drawer.placementSelected(placeBtn.modelData.id)
      }
    }

    Item { Layout.fillWidth: true }
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: 4

    Text {
      textFormat: Text.PlainText
      text: "Text"
      color: Qt.rgba(drawer.fg.r, drawer.fg.g, drawer.fg.b, 0.85)
      font.family: Commons.Style.font.family
      font.pixelSize: 13

    }

    ControlButton { buttonWidth: 26; label: "A-"; onClicked: drawer.fontSizeDelta(-2) }
    Text {
      textFormat: Text.PlainText
      text: drawer.fontSize + "px"
      color: Qt.rgba(drawer.fg.r, drawer.fg.g, drawer.fg.b, 0.75)
      font.family: Commons.Style.font.family
      font.pixelSize: 13
      horizontalAlignment: Text.AlignHCenter

    }
    ControlButton { buttonWidth: 26; label: "A+"; onClicked: drawer.fontSizeDelta(2) }

    Item { Layout.preferredWidth: 6 }

    Text {
      textFormat: Text.PlainText
      text: "Opacity"
      color: Qt.rgba(drawer.fg.r, drawer.fg.g, drawer.fg.b, 0.85)
      font.family: Commons.Style.font.family
      font.pixelSize: 13
    }
    ControlButton { buttonWidth: 36; label: Math.round(drawer.bgOpacity * 100) + "%"; onClicked: drawer.cycleOpacityRequested() }

    ControlButton {
      label: "3s delay: " + (active ? "On" : "Off")
      active: drawer.countdownEnabled
      onClicked: drawer.toggleCountdownRequested()
    }
    Item { Layout.fillWidth: true }
  }

  RowLayout {
    spacing: 6
    Text { text: "Mirror text"; color: drawer.fg; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.body }
    Ui.ToggleSwitch { checked: drawer.mirrored; cursorRing: false; Accessible.name: "Mirror text"; onToggled: drawer.toggleMirroredRequested() }
    Text { text: "Reading guide"; color: drawer.fg; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.body }
    Ui.ToggleSwitch { checked: drawer.showGuide; cursorRing: false; Accessible.name: "Reading guide"; onToggled: drawer.toggleGuideRequested() }
    Text { text: "Hide in capture"; color: drawer.fg; font.family: Commons.Style.font.family; font.pixelSize: Commons.Style.font.body }
    Ui.ToggleSwitch { checked: drawer.hideInCapture; cursorRing: false; Accessible.name: "Hide in capture"; onToggled: drawer.togglePrivateRequested() }
    Item { Layout.fillWidth: true }

    Text {
      textFormat: Text.PlainText
      visible: drawer.width > 600
      text: "v" + drawer.pluginVersion
      color: Qt.rgba(drawer.fg.r, drawer.fg.g, drawer.fg.b, 0.4)
      font.family: Commons.Style.font.family
      font.pixelSize: 13
    }
  }

  RowLayout {
    visible: Quickshell.screens.length > 1
    Layout.fillWidth: true
    spacing: 4

    Text {
      textFormat: Text.PlainText
      text: "Display"
      color: Qt.rgba(drawer.fg.r, drawer.fg.g, drawer.fg.b, 0.85)
      font.family: Commons.Style.font.family
      font.pixelSize: 13

    }

    ControlButton {
      buttonWidth: 36
      label: "Auto"
      active: drawer.pinnedMonitor === ""
      onClicked: drawer.monitorSelected("auto")
    }

    Repeater {
      model: Quickshell.screens
      delegate: ControlButton {
        id: screenBtn
        required property var modelData
        readonly property string screenName: String(screenBtn.modelData.name || "")
        buttonWidth: Math.min(84, Math.max(42, screenName.length * 7 + 14))
        label: screenName
        active: drawer.pinnedMonitor === screenName || (drawer.pinnedMonitor === "" && drawer.activeScreenName === screenName)
        onClicked: drawer.monitorSelected(screenName)
      }
    }

    Item { Layout.fillWidth: true }
  }
}
