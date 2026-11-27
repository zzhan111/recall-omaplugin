import QtQuick
import "."
import "Util.js" as U

// 日期弹层：单日＝浏览哪天；范围＝搜哪些天（有关键词时才出现）
Rectangle {
  id: dp
  property string date: ""
  property bool searching: false
  property string range: "7d"
  property string cursor: ""
  property bool showCursor: false
  signal pickDate(string date)
  signal pickRange(string range)
  signal close()
  implicitWidth: searching ? Theme.s(440) : Theme.s(300)
  implicitHeight: Theme.s(300)
  radius: Theme.s(10)
  color: Theme.bg
  border.width: 1
  border.color: Theme.line
  Column {
    visible: dp.searching
    x: Theme.s(10); y: Theme.s(12)
    width: Theme.s(130)
    spacing: Theme.s(4)
    T { text: Tr.t("range.title"); font.pixelSize: Theme.small; color: Theme.faint; font.weight: Font.DemiBold; leftPadding: Theme.s(6) }
    Repeater {
      model: ["day", "7d", "30d", "90d"]
      delegate: Rectangle {
        required property string modelData
        width: parent.width; height: Theme.s(28); radius: Theme.s(6)
        color: modelData === dp.range ? Theme.selSoft : (rma.containsMouse ? Theme.fill2 : "transparent")
        T { x: Theme.s(8); anchors.verticalCenter: parent.verticalCenter; text: Tr.t("range." + modelData); color: modelData === dp.range ? Theme.accent : Theme.fg }
        MouseArea { id: rma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: dp.pickRange(modelData) }
      }
    }
    T { width: parent.width; text: Tr.t("range.note"); wrapMode: Text.WordWrap; elide: Text.ElideNone; font.pixelSize: Theme.caption; color: Theme.faint; leftPadding: Theme.s(6); topPadding: Theme.s(6) }
  }
  CalendarRail {
    x: dp.searching ? Theme.s(146) : 0
    width: dp.searching ? parent.width - Theme.s(150) : parent.width
    height: Theme.s(250)
    date: dp.date
    cursor: dp.cursor
    showCursor: dp.showCursor
    onPicked: function(d) { dp.pickDate(d) }
    clip: true
  }
  T { anchors.right: parent.right; anchors.rightMargin: Theme.s(12); anchors.bottom: parent.bottom; anchors.bottomMargin: Theme.s(10)
      text: Tr.t(dp.searching ? "range.keys" : "date.keys"); color: Theme.faint; font.pixelSize: Theme.caption }
}
