import QtQuick
import "."

// 小胶囊：状态或筛选条件
Rectangle {
  id: c
  property string text: ""
  property color dot: "transparent"
  property color tint: Theme.fg
  property bool closable: false
  signal closed()
  implicitHeight: Theme.s(22)
  implicitWidth: row.implicitWidth + Theme.s(16)
  radius: height / 2
  color: Theme.a(tint, 0.08)
  Row {
    id: row
    anchors.centerIn: parent
    spacing: Theme.s(6)
    Rectangle { visible: c.dot.a > 0; width: Theme.s(7); height: width; radius: width / 2; color: c.dot; anchors.verticalCenter: parent.verticalCenter }
    T { text: c.text; color: c.tint; font.pixelSize: Theme.small; anchors.verticalCenter: parent.verticalCenter }
    Glyph { visible: c.closable; g: ""; font.pixelSize: Theme.caption; color: c.tint; anchors.verticalCenter: parent.verticalCenter
      MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: c.closed() } }
  }
}
