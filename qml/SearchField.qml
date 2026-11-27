import QtQuick
import "."

// 搜索框：/ 聚焦；Esc 先清空再失焦；Enter / Shift+Enter、↑ ↓、Tab 交给外面决定做什么。
Rectangle {
  id: f
  property alias text: input.text
  property string placeholder: Tr.t("search.placeholder")
  property string hint: "/"
  property string count: ""
  signal next(bool back)
  signal escaped()
  signal moved(int dy)        // ↑ ↓：焦点仍在框里
  signal tabbed(int dir)      // Tab / Shift+Tab：先失焦，再交给外面换区域
  function focusIt() { input.forceActiveFocus(); input.selectAll() }
  function blur() { input.focus = false }
  readonly property bool editing: input.activeFocus
  implicitHeight: Theme.s(30)
  radius: Theme.s(7)
  color: Theme.fill
  border.width: input.activeFocus || input.text !== "" ? 1.5 : 1
  border.color: input.activeFocus || input.text !== "" ? Theme.accent : Theme.line
  Glyph { id: ic; g: ""; x: Theme.s(10); anchors.verticalCenter: parent.verticalCenter; font.pixelSize: Theme.body; color: Theme.faint }
  TextInput {
    id: input
    anchors.left: ic.right; anchors.leftMargin: Theme.s(8)
    anchors.right: tail.left; anchors.rightMargin: Theme.s(6)
    anchors.verticalCenter: parent.verticalCenter
    color: Theme.fg
    selectionColor: Theme.a(Theme.accent, 0.4)
    font.family: Theme.font
    font.pixelSize: Theme.sub
    clip: true
    maximumLength: 120
    Keys.onPressed: function(e) {
      if (e.key === Qt.Key_Escape) { if (input.text !== "") input.text = ""; else { input.focus = false; f.escaped() } e.accepted = true }
      else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { f.next(!!(e.modifiers & Qt.ShiftModifier)); e.accepted = true }
      else if (e.key === Qt.Key_Down || e.key === Qt.Key_Up) { f.moved(e.key === Qt.Key_Down ? 1 : -1); e.accepted = true }
      else if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab) { input.focus = false; f.tabbed(e.key === Qt.Key_Backtab || (e.modifiers & Qt.ShiftModifier) ? -1 : 1); e.accepted = true }
    }
    T { anchors.fill: parent; visible: input.text === "" ; text: f.placeholder; color: Theme.faint; font.pixelSize: Theme.sub }
  }
  Row {
    id: tail
    anchors.right: parent.right; anchors.rightMargin: Theme.s(6)
    anchors.verticalCenter: parent.verticalCenter
    spacing: Theme.s(6)
    T { visible: f.count !== "" && input.text !== ""; text: f.count; color: Theme.dim; font.pixelSize: Theme.small; anchors.verticalCenter: parent.verticalCenter }
    Rectangle {
      visible: input.text !== ""
      width: Theme.s(18); height: width; radius: width / 2; color: Theme.fill2
      anchors.verticalCenter: parent.verticalCenter
      Glyph { anchors.centerIn: parent; g: ""; font.pixelSize: Theme.caption }
      MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: input.text = "" }
    }
    Rectangle {
      visible: input.text === "" && f.hint !== ""
      width: Theme.s(20); height: Theme.s(18); radius: Theme.s(4); color: "transparent"; border.width: 1; border.color: Theme.line
      anchors.verticalCenter: parent.verticalCenter
      T { anchors.centerIn: parent; text: f.hint; font.pixelSize: Theme.small; color: Theme.dim }
    }
  }
  MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton; cursorShape: Qt.IBeamCursor }
}
