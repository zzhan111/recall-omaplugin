import QtQuick
import "."

// 斜纹底：表示“这段没有录音”
Canvas {
  id: c
  property color color: Theme.line
  property real step: 7
  onWidthChanged: requestPaint()
  onHeightChanged: requestPaint()
  onColorChanged: requestPaint()
  onPaint: {
    var ctx = getContext("2d")
    ctx.reset()
    ctx.strokeStyle = c.color
    ctx.lineWidth = 1
    ctx.beginPath()
    for (var x = -height; x < width; x += step) { ctx.moveTo(x, height); ctx.lineTo(x + height, 0) }
    ctx.stroke()
  }
}
