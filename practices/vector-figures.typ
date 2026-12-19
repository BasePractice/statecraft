#import "/lectures/template/theme.typ": fonts, palette

#let vector-figure(body, caption) = text(font: fonts.diagram, figure(body, caption: caption))
#let red = rgb("#b3262d")
#let green = rgb("#19724b")
#let blue = rgb("#1856a1")
#let violet = rgb("#6a4195")
#let ochre = rgb("#9a5a0e")

#let trace(label, color, points, dash: none) = (label: label, color: color, points: points, dash: dash)
#let values(points, step: 1, first: 0) = points.enumerate().map(((i, y)) => (first + step * i, y))

#let plot(series, x, y, xticks, yticks, width: 150mm, height: 48mm,
          xlabel: [Время, с], ylabel: [Значение], title: none) = {
  let left-margin = 10mm
  let top-margin = 6mm
  let w = width - 12mm
  let h = height - 16mm
  let point((t, v)) = (
    left-margin + w * (t - x.at(0)) / (x.at(1) - x.at(0)),
    top-margin + h * (y.at(1) - v) / (y.at(1) - y.at(0)),
  )
  let segment(a, b, ink) = place(top + left,
    line(start: point(a), end: point(b), stroke: ink))
  let grid-line = 0.35pt + palette.rule
  let border = 0.6pt + palette.ink
  let number(value) = str(value).replace(".", ",")
  let canvas = block(width: width, height: height)[
    #place(top + left, dx: left-margin, text(size: 8pt, ylabel))
    #for tick in xticks {
      segment((tick, y.at(0)), (tick, y.at(1)), grid-line)
      let (px, py) = point((tick, y.at(0)))
      place(top + left, dx: px - 5mm, dy: py + 1mm,
        box(width: 10mm, align(center, text(size: 7.8pt, number(tick)))))
    }
    #for tick in yticks {
      segment((x.at(0), tick), (x.at(1), tick), grid-line)
      let (_, py) = point((x.at(0), tick))
      place(top + left, dy: py - 1.75mm,
        box(width: left-margin - 1.2mm, align(right, text(size: 7.8pt, number(tick)))))
    }
    #segment((x.at(0), y.at(0)), (x.at(1), y.at(0)), border)
    #segment((x.at(0), y.at(0)), (x.at(0), y.at(1)), border)
    #for curve in series {
      for (a, b) in curve.points.windows(2) {
        segment(a, b, (paint: curve.color, thickness: 0.85pt, dash: curve.dash))
      }
    }
    #place(bottom + left, dx: left-margin, box(width: w, align(center, text(size: 8pt, xlabel))))
  ]
  block[
    #if title != none { align(center, text(size: 9pt, title)) }
    #align(center, canvas)
    #if series.len() > 1 {
      let color-name(color) = if color == red { "красный" }
      else if color == green { "зеленый" }
      else if color == blue { "синий" }
      else if color == violet { "фиолетовый" }
      else { "охристый" }
      let items = series.map(curve => grid(
        columns: (7mm, auto),
        column-gutter: 1mm,
        align: left + horizon,
        line(length: 7mm, stroke: (paint: curve.color, thickness: 0.85pt, dash: curve.dash)),
        text(size: 8.4pt)[#(curve.label) (#color-name(curve.color))],
      ))
      grid(columns: (1fr, 1fr), gutter: 1.5mm, ..items)
    }
  ]
}

// Координаты узлов и изгибов в миллиметрах, от левого верхнего угла.
#let node(x, y, w, h, label, port: false) = (x: x, y: y, w: w, h: h, label: label, port: port)
#let wire(..points) = points.pos()
#let schematic(nodes, wires, height, notes: (), joins: ()) = block(width: 158mm, height: height * 1mm)[
  #let point((x, y)) = (x * 1mm, y * 1mm)
  #let ink = 0.65pt + palette.ink
  #let sign(value) = if value == 0 { 0 } else if value > 0 { 1 } else { -1 }
  #let segment(a, b) = place(top + left, line(start: point(a), end: point(b), stroke: ink))
  #for n in nodes {
    let fill = if n.port { rgb("#edf4f8") } else { white }
    place(top + left, dx: n.x * 1mm, dy: n.y * 1mm,
      rect(width: n.w * 1mm, height: n.h * 1mm, inset: 0.5mm, stroke: ink, fill: fill,
        align(center + horizon, text(size: 8.1pt, n.label))))
  }
  #for path in wires {
    for (a, b) in path.windows(2) { segment(a, b) }
    let (x, y) = path.last()
    let (px, py) = path.at(-2)
    let (dx, dy) = (sign(x - px), sign(y - py))
    let a = (x - 1.7 * dx + 1.0 * dy, y - 1.7 * dy - 1.0 * dx)
    let b = (x - 1.7 * dx - 1.0 * dy, y - 1.7 * dy + 1.0 * dx)
    let (ox, oy) = (calc.min(x, a.at(0), b.at(0)), calc.min(y, a.at(1), b.at(1)))
    place(top + left, dx: ox * 1mm, dy: oy * 1mm,
      polygon(fill: palette.ink, ..((x, y), a, b).map(((u, v)) => point((u - ox, v - oy)))))
  }
  #for (x, y) in joins {
    place(top + left, dx: (x - 0.65) * 1mm, dy: (y - 0.65) * 1mm,
      circle(radius: 0.65mm, fill: palette.ink))
  }
  #for (x, y, label) in notes {
    place(top + left, dx: x * 1mm, dy: y * 1mm, text(size: 8.2pt, label))
  }
]
