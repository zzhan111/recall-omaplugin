import QtQuick
import "."

// 空 / 无转写 / 无录音 等状态：说清发生了什么、还能做什么、下一步按哪
Item {
  id: m
  property string g: ""
  property string title: ""
  property string body: ""
  property var actions: []   // [{label, key, primary}]
  property var chips: []     // [{label, key}]
  signal action(string key)
  signal chipClosed(string key)
  implicitHeight: col.implicitHeight
  Column {
    id: col
    anchors.centerIn: parent
    width: Math.min(parent.width - Theme.s(24), Theme.s(460))
    spacing: Theme.s(8)
    Glyph { visible: m.g !== ""; g: m.g; anchors.horizontalCenter: parent.horizontalCenter; font.pixelSize: Theme.heading + 4; color: Theme.faint }
    T { width: parent.width; text: m.title; horizontalAlignment: Text.AlignHCenter; font.pixelSize: Theme.title; font.weight: Font.DemiBold; wrapMode: Text.WordWrap; elide: Text.ElideNone }
    T { visible: m.body !== ""; width: parent.width; text: m.body; horizontalAlignment: Text.AlignHCenter; color: Theme.dim; wrapMode: Text.WordWrap; elide: Text.ElideNone }
    Flow {
      visible: m.chips.length > 0
      anchors.horizontalCenter: parent.horizontalCenter
      width: Math.min(parent.width, implicitWidth)
      spacing: Theme.s(6)
      Repeater { model: m.chips; delegate: Chip { required property var modelData; text: modelData.label; closable: true; onClosed: m.chipClosed(modelData.key) } }
    }
    Row {
      visible: m.actions.length > 0
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: Theme.s(8)
      topPadding: Theme.s(4)
      Repeater { model: m.actions; delegate: Btn { required property var modelData; text: modelData.label; g: modelData.g || ""; primary: !!modelData.primary; onClicked: m.action(modelData.key) } }
    }
  }
}
