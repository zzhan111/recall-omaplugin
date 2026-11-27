import QtQuick
import "."

// 横幅：info（离线）/ err（服务出错）/ warn（录音中断）
Rectangle {
  id: b
  property string kind: "info"
  property string text: ""
  property var actions: []   // [{label, key}]
  signal action(string key)
  readonly property color tone: kind === "err" ? Theme.err : (kind === "warn" ? Theme.warn : Theme.fg)
  implicitHeight: Theme.s(34)
  radius: Theme.s(7)
  color: Theme.a(tone, kind === "info" ? 0.06 : 0.12)
  border.width: 1
  border.color: Theme.a(tone, 0.35)
  Glyph { id: ic; x: Theme.s(10); anchors.verticalCenter: parent.verticalCenter; g: b.kind === "err" ? "" : (b.kind === "warn" ? "" : ""); color: b.tone; font.pixelSize: Theme.body }
  T { anchors.left: ic.right; anchors.leftMargin: Theme.s(8); anchors.right: acts.left; anchors.rightMargin: Theme.s(8); anchors.verticalCenter: parent.verticalCenter; text: b.text; color: b.kind === "info" ? Theme.fg : b.tone; font.pixelSize: Theme.body }
  Row {
    id: acts
    anchors.right: parent.right; anchors.rightMargin: Theme.s(6); anchors.verticalCenter: parent.verticalCenter
    spacing: Theme.s(6)
    Repeater { model: b.actions; delegate: Btn { required property var modelData; text: modelData.label; implicitHeight: Theme.s(24); onClicked: b.action(modelData.key) } }
  }
}
