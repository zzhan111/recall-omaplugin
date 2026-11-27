.pragma library
// 回听：纯函数工具。tests/test_util_js.mjs 用 node 跑这里的函数（去掉第一行 .pragma）。

function pad2(n) { return (n < 10 ? "0" : "") + n }

function hm(ms) {
  if (ms === null || ms === undefined || isNaN(ms)) return "--:--"
  var d = new Date(ms)
  return pad2(d.getHours()) + ":" + pad2(d.getMinutes())
}

function hms(ms) {
  if (ms === null || ms === undefined || isNaN(ms)) return "--:--:--"
  var d = new Date(ms)
  return pad2(d.getHours()) + ":" + pad2(d.getMinutes()) + ":" + pad2(d.getSeconds())
}

// 本机时区的 'YYYY-MM-DD'
function dateKey(d) {
  if (typeof d === "number") d = new Date(d)
  return d.getFullYear() + "-" + pad2(d.getMonth() + 1) + "-" + pad2(d.getDate())
}

function parseKey(key) {
  var p = String(key).split("-")
  return new Date(Number(p[0]), Number(p[1]) - 1, Number(p[2]))
}

function addDays(key, n) {
  var d = parseKey(key)
  d.setDate(d.getDate() + n)
  return dateKey(d)
}

function dayStart(key) { return parseKey(key).getTime() }

function weekday(key) { return (parseKey(key).getDay() + 6) % 7 }   // 周一 = 0

function clamp(v, a, b) { return Math.max(a, Math.min(b, v)) }

function minutes(ms) { return Math.max(0, Math.round(ms / 60000)) }

// 时长文案：tr 提供 dur.hm / dur.h / dur.m
function dur(ms, tr) {
  var m = minutes(ms)
  if (m >= 60) {
    var h = Math.floor(m / 60), r = m % 60
    return r ? tr.t("dur.hm").arg(h).arg(r) : tr.t("dur.h").arg(h)
  }
  if (m === 0 && ms > 0) return tr.t("dur.s").arg(Math.max(1, Math.round(ms / 1000)))
  return tr.t("dur.m").arg(m)
}

// 只用于 Text.StyledText：先转义全部标记字符，再给关键词加粗着色。
// 数据里的任何 < > & " ' 都会变成实体，不会被当成标签（含 <img>）。
function escapeHtml(s) {
  return String(s === null || s === undefined ? "" : s)
    .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;").replace(/'/g, "&#39;")
}

function highlight(text, q, color) {
  var src = String(text === null || text === undefined ? "" : text)
  var needle = String(q || "").trim()
  if (!needle) return escapeHtml(src)
  var low = src.toLowerCase(), n = needle.toLowerCase()
  var out = "", i = 0
  var safeColor = /^#[0-9a-fA-F]{6,8}$/.test(String(color)) ? String(color) : "#e0a020"
  while (true) {
    var j = low.indexOf(n, i)
    if (j < 0) break
    out += escapeHtml(src.slice(i, j)) + "<b><font color=\"" + safeColor + "\">" + escapeHtml(src.slice(j, j + n.length)) + "</font></b>"
    i = j + n.length
  }
  return out + escapeHtml(src.slice(i))
}

// lines 已按 ms 升序：返回 ms 之前（含）最后一句的下标
function lineAt(lines, ms) {
  var lo = 0, hi = lines.length - 1, ans = -1
  while (lo <= hi) {
    var mid = (lo + hi) >> 1
    if (lines[mid].ms <= ms) { ans = mid; lo = mid + 1 } else hi = mid - 1
  }
  return ans
}

// 压缩长空档：把 [t0,t1] 内超过 limit 的空档折成 gapPx 宽
function segments(runs, t0, t1, width, compress, limitMs, gapPx) {
  if (!compress || width <= 0) return [{ t0: t0, t1: t1, x0: 0, x1: width, gap: false }]
  var iv = []
  for (var i = 0; i < runs.length; i++) {
    var r = runs[i]
    if (r.e <= t0 || r.s >= t1) continue
    iv.push([Math.max(r.s, t0), Math.min(r.e, t1)])
  }
  iv.sort(function(a, b) { return a[0] - b[0] })
  var merged = []
  for (i = 0; i < iv.length; i++) {
    if (merged.length && iv[i][0] <= merged[merged.length - 1][1] + limitMs) merged[merged.length - 1][1] = Math.max(merged[merged.length - 1][1], iv[i][1])
    else merged.push([iv[i][0], iv[i][1]])
  }
  var parts = [], cur = t0
  for (i = 0; i < merged.length; i++) {
    if (merged[i][0] - cur > limitMs) parts.push({ t0: cur, t1: merged[i][0], gap: true })
    else if (merged[i][0] > cur) merged[i][0] = cur
    parts.push({ t0: merged[i][0], t1: merged[i][1], gap: false })
    cur = merged[i][1]
  }
  if (t1 - cur > limitMs) parts.push({ t0: cur, t1: t1, gap: true })
  else if (parts.length) parts[parts.length - 1].t1 = t1
  else parts.push({ t0: t0, t1: t1, gap: false })
  var gaps = 0, real = 0
  for (i = 0; i < parts.length; i++) { if (parts[i].gap) gaps++; else real += parts[i].t1 - parts[i].t0 }
  var k = real > 0 ? Math.max(0, width - gaps * gapPx) / real : 0
  var x = 0
  for (i = 0; i < parts.length; i++) {
    var w = parts[i].gap ? gapPx : (parts[i].t1 - parts[i].t0) * k
    parts[i].x0 = x; parts[i].x1 = x + w; x += w
  }
  return parts
}

function xOf(segs, ms) {
  for (var i = 0; i < segs.length; i++) {
    var s = segs[i]
    if (ms <= s.t1 || i === segs.length - 1) {
      if (ms < s.t0) return s.x0
      var f = s.t1 > s.t0 ? (ms - s.t0) / (s.t1 - s.t0) : 0
      return s.x0 + clamp(f, 0, 1) * (s.x1 - s.x0)
    }
  }
  return 0
}

function msAt(segs, x) {
  for (var i = 0; i < segs.length; i++) {
    var s = segs[i]
    if (x <= s.x1 || i === segs.length - 1) {
      var f = s.x1 > s.x0 ? (x - s.x0) / (s.x1 - s.x0) : 0
      return s.t0 + clamp(f, 0, 1) * (s.t1 - s.t0)
    }
  }
  return 0
}

// 来源筛选：lanes = ["mic","sys"] 的子集
function laneOk(lane, src) { return src === "all" || !src || lane === src }
