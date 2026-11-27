import QtQuick
import "."

// Nerd Font 图标。g 用 Font Awesome 码位（在 Nerd Fonts 里保持不变）。
Text {
  property string g: ""
  text: g
  textFormat: Text.PlainText
  color: Theme.dim
  font.family: Theme.iconFont
  font.pixelSize: Theme.sub
  horizontalAlignment: Text.AlignHCenter
  verticalAlignment: Text.AlignVCenter
  renderType: Text.NativeRendering
}
