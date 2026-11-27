import QtQuick
import "."

Rectangle {
  id: t
  property string text: ""
  function show(s) { text = s; opacity = 1; hide.restart() }
  visible: opacity > 0
  opacity: 0
  implicitHeight: Theme.s(32)
  implicitWidth: label.implicitWidth + Theme.s(28)
  radius: height / 2
  color: Theme.a(Theme.fg, 0.92)
  Behavior on opacity { NumberAnimation { duration: Theme.d(150); easing.type: Easing.OutCubic } }
  T { id: label; anchors.centerIn: parent; text: t.text; color: Theme.bg; font.pixelSize: Theme.body }
  Timer { id: hide; interval: 2200; onTriggered: t.opacity = 0 }
}
