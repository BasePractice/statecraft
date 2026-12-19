#import "/lectures/template/theme.typ": fonts, palette

#set text(font: fonts.diagram)

#let notation(letter, index) = [#letter#sub(index)]

#let current = (
  symbol: notation("I", "св"), description: "сварочный ток", color: "красный",
  stroke: (paint: rgb("#b3262d"), thickness: 1.2pt),
)
#let arc = (
  symbol: notation("U", "д"), description: "напряжение дуги", color: "синий",
  stroke: (paint: rgb("#1856a1"), thickness: 1.15pt, dash: "dashed"),
)
#let travel = (
  symbol: notation("V", "св"), description: "скорость сварки", color: "фиолетовый",
  stroke: (paint: rgb("#78439c"), thickness: 1.2pt),
)
#let gas = (
  // В osifont глиф «ё» отображается чёрным прямоугольником.
  symbol: notation("Q", "г"), description: "расход защитного газа", color: "зеленый",
  stroke: (paint: rgb("#19724b"), thickness: 1.2pt),
)
#let wire = (
  symbol: notation("V", "пп"), description: "скорость подачи проволоки", color: "охристый",
  stroke: (paint: rgb("#9a5a0e"), thickness: 1.2pt),
)
#let oscillator = (
  symbol: notation("U", "осц"), description: "напряжение осциллятора", color: "бирюзовый",
  stroke: (paint: rgb("#007c80"), thickness: 1.2pt),
)

// Вершины сняты с рис. 48. Наклон скана убран с горизонтальных участков.
// Координаты показывают форму и взаимное положение кривых, без шкал.
#let shared-axis(title, curves) = align(center, block[
  #text(weight: "bold", size: 9pt)[#title]
  #v(1mm)
  #block(width: 117mm, height: 54mm)[
    #let point((t, level)) = ((2 + 0.21 * t) * 1mm, (49 - 0.15 * level) * 1mm)
    #let segment(start, end, ink) = place(top + left,
      line(start: point(start), end: point(end), stroke: ink),
    )
    #let axis = 0.65pt + palette.ink
    #segment((0, 0), (500, 0), axis)
    #segment((0, 0), (0, 313), axis)
    #for (signal, vertices, anchor, label) in curves {
      for (start, end) in vertices.windows(2) {
        segment(start, end, signal.stroke)
      }
      segment(anchor, label, 0.55pt + signal.stroke.paint)
      let (x, y) = point(label)
      place(top + left, dx: x + 0.8mm, dy: y - 2.9mm,
        text(size: 10pt, fill: signal.stroke.paint, signal.symbol),
      )
    }
    #place(top + left, dx: 108mm, dy: 49mm, [t])
  ]
])

#let fixed = (
  (gas, ((27, 0), (64, 162), (408, 162), (439, 0)), (425, 72), (448, 107)),
  (current, ((95, 0), (143, 197), (327, 197), (374, 0)), (268, 197), (299, 235)),
  (arc, ((95, 0), (145, 140), (327, 140), (371, 0)), (305, 140), (380, 200)),
  (travel, ((95, 0), (114, 118), (328, 118), (328, 0)), (193, 118), (208, 66)),
  (oscillator, ((76, 0), (76, 291), (92, 291), (92, 0)), (92, 256), (119, 278)),
)

#let melting = (
  (gas, ((51, 0), (81, 161), (415, 161), (456, 0)), (433, 90), (464, 111)),
  (current, ((99, 0), (149, 199), (337, 199), (397, 0)), (248, 199), (276, 245)),
  (arc, ((99, 0), (153, 131), (336, 131), (392, 0)), (291, 131), (365, 202)),
  (travel, ((100, 0), (111, 97), (335, 97), (335, 0)), (179, 97), (195, 47)),
  (wire, ((100, 0), (112, 109), (336, 109), (336, 0)), (247, 109), (267, 58)),
)

#let legend-item(signal) = grid(
  columns: (8mm, 1fr),
  align: left + horizon,
  box(width: 7mm, height: 1em, place(horizon + left,
    line(length: 6mm, stroke: signal.stroke),
  )),
  text(size: 8.4pt)[#signal.symbol #h(0.5mm) #signal.description (#signal.color)],
)

#figure(
  block[
    #shared-axis([а) Неплавящийся электрод], fixed)
    #shared-axis([б) Плавящийся электрод], melting)
    #grid(
      columns: (1fr, 1fr),
      column-gutter: 3mm,
      row-gutter: 0.8mm,
      ..(current, gas, arc, wire, travel, oscillator).map(legend-item),
    )
  ],
  kind: image,
  caption: [Циклограммы сварки в защитных газах (по О. И. Стеклову, рис. 48)],
)
