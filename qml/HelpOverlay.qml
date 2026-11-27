import QtQuick
import "."

// ? 键盘速查
Rectangle {
  id: h
  signal close()
  color: Theme.a("#000000", 0.45)
  MouseArea { anchors.fill: parent; onClicked: h.close() }
  readonly property var groups: [
    ["help.play", [["Space", "key.space"], ["← →", "key.lr"], ["Shift ← →", "key.slr"], ["[ ]", "key.brackets"], [", .", "key.comma"], ["- =", "key.speed"], ["0", "key.zero"], ["L", "key.l"]]],
    ["help.nav", [["PgUp PgDn", "key.pg"], ["T", "key.t"], ["D", "key.d"], ["Home End", "key.home"], ["Tab ⇧Tab", "key.tab"], ["↑ ↓", "key.ud"], ["↵", "key.enter"], ["Esc", "key.esc"]]],
    ["help.filter", [["/", "key.slash"], ["↵ Shift+↵", "key.next"], ["1 2 3", "key.src"], ["H", "key.h"], ["Z Shift+Z", "key.z"], ["G", "key.g"], ["C", "key.c"], ["?", "key.help"]]]
  ]
  Rectangle {
    anchors.centerIn: parent
    width: Math.min(parent.width - Theme.s(40), Theme.s(760))
    height: Math.min(parent.height - Theme.s(40), col.implicitHeight + Theme.s(40))
    radius: Theme.s(12)
    color: Theme.bg
    border.width: 1; border.color: Theme.line
    MouseArea { anchors.fill: parent }
    Column {
      id: col
      x: Theme.s(20); y: Theme.s(18); width: parent.width - Theme.s(40)
      spacing: Theme.s(12)
      Item { width: parent.width; height: Theme.s(24)
        T { text: Tr.t("help.title"); font.pixelSize: Theme.heading; font.weight: Font.DemiBold }
        T { anchors.right: parent.right; text: Tr.t("help.close"); color: Theme.faint; font.pixelSize: Theme.small; anchors.verticalCenter: parent.verticalCenter } }
      Flow {
        width: parent.width
        spacing: Theme.s(18)
        Repeater {
          model: h.groups
          delegate: Column {
            id: grp
            required property var modelData
            width: (col.width - Theme.s(36)) / 3 < Theme.s(180) ? col.width : (col.width - Theme.s(36)) / 3
            spacing: Theme.s(6)
            T { text: Tr.t(modelData[0]); color: Theme.accent; font.weight: Font.DemiBold }
            Repeater {
              model: modelData[1]
              delegate: Row {
                required property var modelData
                spacing: Theme.s(8)
                Rectangle { id: kc; width: Math.max(Theme.s(70), kt.implicitWidth + Theme.s(12)); height: Theme.s(20); radius: 4; color: Theme.fill; border.width: 1; border.color: Theme.line
                            T { id: kt; anchors.centerIn: parent; text: modelData[0]; font.pixelSize: Theme.small } }
                // 说明不越过本栏（长的省略），不会压到右边一栏
                T { width: Math.max(0, grp.width - kc.width - Theme.s(12)); text: Tr.t(modelData[1]); color: Theme.dim; font.pixelSize: Theme.small; anchors.verticalCenter: parent.verticalCenter }
              }
            }
          }
        }
      }
      T { width: parent.width; text: Tr.t("help.foot"); color: Theme.faint; font.pixelSize: Theme.small; wrapMode: Text.WordWrap; elide: Text.ElideNone }
    }
  }
}
