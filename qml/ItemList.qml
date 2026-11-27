import QtQuick
import "."
import "Util.js" as U

// 片段列表：同一时段的两路合并成一张卡；排序可切“早的在上 / 晚的在上”
Item {
  id: il
  property var items: []
  property string selectedKey: ""
  property bool newestFirst: false
  property bool compact: false
  signal picked(var item)
  signal activated(var item)
  readonly property var model: newestFirst ? items.slice().reverse() : items
  function indexOfKey(k) { for (var i = 0; i < model.length; i++) if (model[i].key === k) return i; return -1 }
  function step(dir) {
    if (!model.length) return
    var i = indexOfKey(selectedKey)
    i = i < 0 ? (dir > 0 ? 0 : model.length - 1) : U.clamp(i + dir, 0, model.length - 1)
    picked(model[i])
    list.positionViewAtIndex(i, ListView.Contain)
  }
  function edge(last) { if (model.length) { picked(model[last ? model.length - 1 : 0]); list.positionViewAtIndex(last ? model.length - 1 : 0, ListView.Contain) } }
  onSelectedKeyChanged: { var i = indexOfKey(selectedKey); if (i >= 0) list.positionViewAtIndex(i, ListView.Contain) }

  ListView {
    id: list
    anchors.fill: parent
    clip: true
    spacing: Theme.s(6)
    boundsBehavior: Flickable.StopAtBounds
    model: il.model
    delegate: Rectangle {
      id: card
      required property var modelData
      readonly property var it: modelData
      readonly property bool sel: it.key === il.selectedKey
      width: list.width
      height: il.compact ? Theme.s(52) : Theme.s(58)
      radius: Theme.s(8)
      color: sel ? Theme.selSoft : (cma.containsMouse ? Theme.fill2 : Theme.fill)
      border.width: sel ? 0 : 1
      border.color: Theme.line
      Rectangle { visible: card.sel; x: 0; y: Theme.s(8); width: 3; height: parent.height - Theme.s(16); radius: 1.5; color: Theme.accent }
      Row {
        id: top
        x: Theme.s(12); y: Theme.s(9)
        spacing: Theme.s(4)
        Repeater { model: card.it.lanes; delegate: Glyph { required property string modelData; g: modelData === "sys" ? "" : ""; font.pixelSize: Theme.small; color: card.sel ? Theme.accent : Theme.dim; width: Theme.s(14) } }
        T { text: U.hm(card.it.s) + " – " + U.hm(card.it.e); font.weight: Font.DemiBold; leftPadding: Theme.s(2) }
      }
      T { anchors.right: parent.right; anchors.rightMargin: Theme.s(12); y: Theme.s(9); text: U.dur(card.it.e - card.it.s, Tr); font.pixelSize: Theme.small; color: Theme.dim }
      Row {
        x: Theme.s(12); anchors.bottom: parent.bottom; anchors.bottomMargin: Theme.s(8)
        width: parent.width - Theme.s(24)
        spacing: Theme.s(6)
        Chip { visible: card.it.n === 0; text: card.it.textonly ? Tr.t("state.textonly.short") : (card.it.pending ? Tr.t("state.pending.short") : (card.it.unknown ? Tr.t("state.unknown.short") : Tr.t("state.notext.short"))); implicitHeight: Theme.s(18) }
        T { width: parent.width - (card.it.n === 0 ? Theme.s(80) : 0); font.pixelSize: Theme.small; color: card.it.n === 0 ? Theme.faint : Theme.dim
            text: card.it.n > 0 ? card.it.title : (card.it.textonly ? Tr.t("state.textonly.body") : (card.it.pending ? Tr.t("state.pending.body") : (card.it.unknown ? Tr.t("state.unknown.body") : Tr.t("state.notext.body")))) }
      }
      MouseArea { id: cma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                  onClicked: il.picked(card.it); onDoubleClicked: il.activated(card.it) }
    }
  }
}
