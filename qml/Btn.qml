import QtQuick
import "."

// 小按钮：图标和/或文字；primary 用强调色；键盘可聚焦（Space / Enter 触发）。
Rectangle {
  id: b
  property string g: ""
  property string text: ""
  property bool primary: false
  property bool flat: false
  property bool checked: false
  property bool danger: false
  property color fgColor: primary ? Theme.bg : (danger ? Theme.err : (checked ? Theme.accent : Theme.fg))
  property int size: Theme.body
  property string tip: ""
  signal clicked()
  activeFocusOnTab: true
  implicitHeight: Theme.s(26)
  implicitWidth: row.implicitWidth + (text !== "" ? Theme.s(18) : Theme.s(10))
  radius: Theme.s(6)
  opacity: enabled ? 1 : 0.4
  color: primary ? Theme.accent : (checked ? Theme.selSoft : (ma.containsMouse ? Theme.fill2 : (flat ? "transparent" : Theme.fill)))
  border.width: activeFocus ? 2 : (flat || primary ? 0 : 1)
  border.color: activeFocus ? Theme.accent : Theme.line
  Keys.onPressed: function(e) { if (e.key === Qt.Key_Space || e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { b.clicked(); e.accepted = true } }
  Row {
    id: row
    anchors.centerIn: parent
    spacing: Theme.s(5)
    Glyph { visible: b.g !== ""; g: b.g; color: b.fgColor; font.pixelSize: b.size + 1; anchors.verticalCenter: parent.verticalCenter }
    T { visible: b.text !== ""; text: b.text; color: b.fgColor; font.pixelSize: b.size; anchors.verticalCenter: parent.verticalCenter; font.weight: b.primary ? Font.DemiBold : Font.Normal }
  }
  MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
