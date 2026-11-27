import QtQuick
import "."

// 所有动态文字都走这里：纯文本，主题字体。
Text {
  textFormat: Text.PlainText
  color: Theme.fg
  font.family: Theme.font
  font.pixelSize: Theme.body
  elide: Text.ElideRight
  verticalAlignment: Text.AlignVCenter
  renderType: Text.NativeRendering
}
