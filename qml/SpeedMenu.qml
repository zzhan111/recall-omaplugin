import QtQuick
import "."

// 倍速菜单：0.5×–2× 七档，变速不变调（mpv）
Rectangle {
  id: m
  property real current: 1
  signal picked(real rate)
  readonly property var speeds: [0.5, 0.75, 1, 1.25, 1.5, 1.75, 2]
  implicitWidth: Theme.s(130)
  implicitHeight: col.implicitHeight + Theme.s(12)
  radius: Theme.s(8)
  color: Theme.bg
  border.width: 1
  border.color: Theme.line
  Column {
    id: col
    x: Theme.s(6); y: Theme.s(6)
    width: parent.width - Theme.s(12)
    Repeater {
      model: m.speeds
      delegate: Rectangle {
        required property var modelData
        width: col.width; height: Theme.s(24); radius: Theme.s(5)
        color: Math.abs(modelData - m.current) < 0.01 ? Theme.selSoft : (sma.containsMouse ? Theme.fill2 : "transparent")
        Glyph { x: Theme.s(8); anchors.verticalCenter: parent.verticalCenter; visible: Math.abs(modelData - m.current) < 0.01; g: ""; color: Theme.accent; font.pixelSize: Theme.small }
        T { x: Theme.s(28); anchors.verticalCenter: parent.verticalCenter; text: modelData + "×"; color: Math.abs(modelData - m.current) < 0.01 ? Theme.accent : Theme.fg }
        MouseArea { id: sma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: m.picked(modelData) }
      }
    }
    Rectangle { width: col.width; height: 1; color: Theme.line }
    T { width: col.width; height: Theme.s(22); text: Tr.t("speed.keys"); color: Theme.faint; font.pixelSize: Theme.caption; leftPadding: Theme.s(6) }
  }
}
