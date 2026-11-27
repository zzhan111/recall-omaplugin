pragma Singleton
import QtQuick
import Quickshell
import qs.Commons as Commons

// 回听的颜色与尺寸：全部取自 Omarchy 主题，只做透明度派生。
Singleton {
  id: th
  function a(c, al) { return Qt.rgba(c.r, c.g, c.b, al) }
  function near(x, y) { return Math.abs(x.r - y.r) + Math.abs(x.g - y.g) + Math.abs(x.b - y.b) < 0.18 }

  readonly property color fg: Commons.Color.popups.text
  readonly property color bg: Commons.Color.popups.background
  // 有些主题的 accent 与前景同色；那样选中态看不出来，就退到一个稳妥的蓝
  readonly property color accent: near(Commons.Color.accent, fg) ? "#5b8def" : Commons.Color.accent
  readonly property color urgent: Commons.Color.urgent
  readonly property color dim: a(fg, 0.66)
  readonly property color faint: a(fg, 0.42)
  readonly property color line: a(fg, 0.14)
  readonly property color fill: a(fg, 0.05)
  readonly property color fill2: a(fg, 0.09)
  readonly property color mic: a(fg, 0.74)
  readonly property color sys: a(fg, 0.32)
  readonly property color sel: accent
  readonly property color selSoft: a(accent, 0.16)
  readonly property color hit: "#e8a317"
  readonly property color ok: "#4caf7a"
  readonly property color warn: "#e0a030"
  readonly property color err: Commons.Color.urgent

  readonly property string font: Commons.Style.font.family
  readonly property string iconFont: "JetBrainsMono Nerd Font"
  readonly property int caption: Commons.Style.font.caption
  readonly property int small: Commons.Style.font.bodySmall
  readonly property int body: Commons.Style.font.body
  readonly property int sub: Commons.Style.font.subtitle
  readonly property int title: Commons.Style.font.title
  readonly property int heading: Commons.Style.font.heading
  function s(px) { return Commons.Style.space(px) }
  function d(ms) { return Commons.Style.duration(ms) }
}
