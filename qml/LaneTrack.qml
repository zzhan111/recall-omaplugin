import QtQuick
import QtQuick.Shapes
import "."
import "Util.js" as U

// 两路轨道（上：麦克风；下：系统声）。斜纹底＝没有录音；
// 片段内按块状态画：无转写＝虚线空心，转写中＝点线，只剩文字＝浅底，损坏＝红虚线。
Item {
  id: track
  property var day: null
  property real t0: 0
  property real t1: 1
  property string src: "all"
  property bool onlyText: false
  property real laneH: 14
  property real gap: 4
  property bool labels: false
  property bool compress: false
  property var selected: []
  property string playKey: ""
  property var playKeys: []        // 混播时同时在播的几段；为空时退回 playKey
  property real playPos: -1
  property var hits: []
  property real nowMs: -1
  property bool interactive: true
  property bool showHiddenNote: true
  readonly property var lanes: ["mic", "sys"]

  signal pick(real ms, string lane, string runKey, bool dbl)
  signal hoverRun(var run, real x, real y)
  signal hoverEnd()
  signal scrub(real ms, bool done)
  signal pan(real dms)
  signal zoom(real factor, real ms)

  implicitHeight: laneH * 2 + gap

  readonly property var runsIn: {
    var out = []
    var rs = day && day.runs ? day.runs : []
    for (var i = 0; i < rs.length; i++) if (rs[i].e > t0 && rs[i].s < t1) out.push(rs[i])
    return out
  }
  readonly property var segs: U.segments(runsIn, t0, t1, width, compress, 10 * 60000, Theme.s(44))
  function xOf(ms) { return U.xOf(segs, ms) }
  function msAt(x) { return U.msAt(segs, x) }
  function laneY(lane) { return lane === "mic" ? 0 : laneH + gap }
  function hidden(lane) { return src !== "all" && src !== lane }
  function isSel(key) { return selected && selected.indexOf(key) !== -1 }
  function runAt(x, y) {
    var lane = y < laneH + gap / 2 ? "mic" : "sys"
    if (hidden(lane)) return null
    var ms = msAt(x)
    var best = null
    for (var i = 0; i < runsIn.length; i++) {
      var r = runsIn[i]
      if (r.lane !== lane) continue
      var x0 = xOf(r.s), x1 = Math.max(xOf(r.e), x0 + 4)
      if (x >= x0 - 2 && x <= x1 + 2) { best = r; break }
    }
    return best
  }

  Repeater {
    model: track.lanes
    delegate: Item {
      required property string modelData
      y: track.laneY(modelData)
      width: track.width
      height: track.laneH
      opacity: track.hidden(modelData) ? 0.35 : 1
      Rectangle { anchors.fill: parent; radius: Math.min(4, height / 3); color: Theme.fill }
      Hatch { anchors.fill: parent; color: Theme.line; step: Math.max(5, track.laneH / 2) }
    }
  }

  // 压缩后的空档：写明折掉多久
  Repeater {
    model: track.compress ? track.segs : []
    delegate: Item {
      required property var modelData
      visible: modelData.gap
      x: modelData.x0
      width: modelData.x1 - modelData.x0
      height: track.height
      Rectangle { anchors.fill: parent; color: Theme.bg; opacity: 0.7 }
      T { anchors.centerIn: parent; text: U.dur(modelData.t1 - modelData.t0, Tr); font.pixelSize: Theme.caption; color: Theme.dim; width: parent.width; horizontalAlignment: Text.AlignHCenter }
    }
  }

  Repeater {
    model: track.runsIn
    delegate: Item {
      id: rd
      required property var modelData
      readonly property var run: modelData
      readonly property bool mic: run.lane === "mic"
      readonly property bool sel: track.isSel(run.key)
      readonly property bool hid: track.hidden(run.lane) || (track.onlyText && run.n === 0)
      x: track.xOf(Math.max(run.s, track.t0))
      width: Math.max(2.5, track.xOf(Math.min(run.e, track.t1)) - x)
      y: track.laneY(run.lane)
      height: track.laneH
      opacity: hid ? 0.25 : 1
      readonly property color base: run.textonly ? Theme.fill2 : (sel ? (mic ? Theme.accent : Theme.a(Theme.accent, 0.45)) : (mic ? Theme.mic : Theme.sys))

      Rectangle { anchors.fill: parent; radius: Math.min(3, height / 3); color: rd.base }
      // 块状态
      Repeater {
        model: rd.run.spans
        delegate: Item {
          id: spd
          required property var modelData
          readonly property var sp: modelData
          visible: sp.st !== "ok"
          x: track.xOf(Math.max(sp.s, track.t0)) - rd.x
          width: Math.max(2, track.xOf(Math.min(sp.e, track.t1)) - track.xOf(Math.max(sp.s, track.t0)))
          height: rd.height
          readonly property color edge: sp.st === "broken" ? Theme.err : (sp.st === "recording" ? Theme.accent : (rd.sel ? Theme.accent : Theme.mic))
          Rectangle {
            anchors.fill: parent
            color: spd.sp.st === "unknown" ? Theme.a(rd.base, 0.5) : (spd.sp.st === "textonly" || spd.sp.st === "pending" ? Theme.fill2 : Theme.bg)
          }
          Shape {
            id: shp
            anchors.fill: parent
            visible: spd.sp.st !== "unknown" && spd.sp.st !== "textonly" && spd.width > 3
            ShapePath {
              strokeColor: spd.edge
              strokeWidth: 1
              strokeStyle: ShapePath.DashLine
              dashPattern: spd.sp.st === "pending" ? [1, 3] : [3, 2]
              fillColor: "transparent"
              startX: 0.5; startY: 0.5
              PathLine { x: shp.width - 0.5; y: 0.5 }
              PathLine { x: shp.width - 0.5; y: shp.height - 0.5 }
              PathLine { x: 0.5; y: shp.height - 0.5 }
              PathLine { x: 0.5; y: 0.5 }
            }
          }
          Glyph { anchors.centerIn: parent; visible: spd.sp.st === "textonly" && spd.width > 14 && track.laneH > 12; g: ""; font.pixelSize: Math.min(track.laneH * 0.6, Theme.small); color: Theme.dim }
        }
      }
      // 片段内 2–60 秒的小缺口
      Repeater {
        model: rd.run.notches
        delegate: Rectangle {
          required property var modelData
          x: track.xOf(modelData[0]) - rd.x
          width: Math.max(1.5, track.xOf(modelData[1]) - track.xOf(modelData[0]))
          height: rd.height
          color: Theme.bg
        }
      }
      // 已播部分
      Rectangle {
        visible: (track.playKeys.length ? track.playKeys.indexOf(rd.run.key) !== -1 : track.playKey === rd.run.key) && track.playPos > rd.run.s
        width: Math.max(0, Math.min(rd.width, track.xOf(Math.min(track.playPos, rd.run.e)) - rd.x))
        height: rd.height
        radius: Math.min(3, height / 3)
        color: "#000000"
        opacity: 0.22
      }
      Rectangle {
        visible: rd.sel
        anchors.fill: parent
        anchors.margins: -2
        radius: Math.min(5, height / 3)
        color: "transparent"
        border.width: 2
        border.color: Theme.accent
      }
      Column {
        visible: track.labels && rd.width > Theme.s(70) && track.laneH >= Theme.s(30) && !rd.hid
        x: Theme.s(7)
        anchors.verticalCenter: parent.verticalCenter
        width: rd.width - Theme.s(12)
        spacing: 1
        readonly property color tc: (rd.mic || rd.sel) && !rd.run.textonly ? Theme.bg : Theme.fg
        T { width: parent.width; text: U.hm(rd.run.s) + " · " + U.dur(rd.run.e - rd.run.s, Tr); font.pixelSize: Theme.small; font.weight: Font.DemiBold; color: parent.tc }
        T { width: parent.width; text: rd.run.textonly ? Tr.t("state.textonly.short") : (rd.run.n > 0 ? rd.run.title : Tr.t("state.notext.short")); font.pixelSize: Theme.small; color: parent.tc; opacity: 0.9 }
      }
    }
  }

  // 被筛掉的轨道
  Repeater {
    model: track.showHiddenNote ? track.lanes : []
    delegate: Rectangle {
      required property string modelData
      visible: track.hidden(modelData) && track.laneH >= 22
      x: track.width / 2 - width / 2
      y: track.laneY(modelData) + track.laneH / 2 - height / 2
      width: note.implicitWidth + Theme.s(18)
      height: Theme.s(20)
      radius: height / 2
      color: Theme.bg
      border.width: 1
      border.color: Theme.line
      T { id: note; anchors.centerIn: parent; text: Tr.t(modelData === "sys" ? "lane.sys.hidden" : "lane.mic.hidden"); font.pixelSize: Theme.small; color: Theme.dim }
    }
  }

  // 关键词命中
  Repeater {
    model: track.hits
    delegate: Rectangle {
      required property var modelData
      visible: modelData >= track.t0 && modelData <= track.t1
      x: track.xOf(modelData) - width / 2
      y: -height * 0.55
      width: Math.max(6, Math.min(10, track.laneH * 0.7))
      height: width
      rotation: 45
      color: Theme.hit
    }
  }

  // 现在
  Rectangle {
    visible: track.nowMs >= track.t0 && track.nowMs <= track.t1
    x: track.xOf(track.nowMs)
    y: -3
    width: 1.5
    height: track.height + 6
    color: Theme.accent
    opacity: 0.8
  }

  // 播放头
  Item {
    visible: track.playPos >= track.t0 && track.playPos <= track.t1
    x: track.xOf(track.playPos)
    height: track.height
    Rectangle { x: -1; y: -4; width: 2; height: parent.height + 8; color: Theme.accent }
    Rectangle { x: -4; y: -8; width: 8; height: 8; radius: 4; color: Theme.accent }
  }

  MouseArea {
    id: ma
    anchors.fill: parent
    enabled: track.interactive
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    property real px: 0
    property bool moved: false
    property string mode: ""
    property var pressRun: null
    cursorShape: pressed ? (mode === "pan" ? Qt.ClosedHandCursor : Qt.SizeHorCursor) : (track.runAt(mouseX, mouseY) ? Qt.PointingHandCursor : Qt.OpenHandCursor)
    onPressed: function(m) {
      px = m.x
      moved = false
      pressRun = track.runAt(m.x, m.y)
      mode = pressRun && track.isSel(pressRun.key) ? "scrub" : "pan"
    }
    onPositionChanged: function(m) {
      if (pressed) {
        if (Math.abs(m.x - px) > 3) moved = true
        if (!moved) return
        if (mode === "pan") { track.pan(track.msAt(px) - track.msAt(m.x)); px = m.x }
        else track.scrub(track.msAt(m.x), false)
        return
      }
      var r = track.runAt(m.x, m.y)
      if (r) track.hoverRun(r, m.x, m.y)
      else track.hoverEnd()
    }
    onExited: track.hoverEnd()
    onReleased: function(m) {
      if (moved && mode === "scrub") track.scrub(track.msAt(m.x), true)
      else if (!moved) {
        var r = track.runAt(m.x, m.y)
        track.pick(track.msAt(m.x), r ? r.lane : (m.y < track.laneH ? "mic" : "sys"), r ? r.key : "", false)
      }
    }
    onDoubleClicked: function(m) {
      var r = track.runAt(m.x, m.y)
      if (r) track.pick(track.msAt(m.x), r.lane, r.key, true)
    }
    onWheel: function(w) {
      var d = w.angleDelta.y !== 0 ? w.angleDelta.y : w.angleDelta.x
      if (w.modifiers & Qt.ControlModifier) track.zoom(d > 0 ? 0.8 : 1.25, track.msAt(w.x))
      else track.pan(-(d / 120) * (track.t1 - track.t0) * 0.1)
    }
  }
}
