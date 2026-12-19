#import "/lectures/template/theme.typ": palette
#import "/practices/vector-figures.typ": vector-figure

// Сечения из задания. Горизонтальная координата условная.
#let levels = ((0, 2, 3), (2, 1, 4), (4, 1, 4), (5, 2, 3), (6, 2, 3))
#let point((x, h)) = ((20 + 9 * x) * 1mm, (64 - 9 * h) * 1mm)
#let segment(from, to, stroke: 1pt + palette.ink) = place(
  top + left,
  line(start: point(from), end: point(to), stroke: stroke),
)

#vector-figure(
  block(width: 83mm, height: 70mm)[
    #segment((0, 0), (0, 6.4))
    #for (h, x-left, x-right) in levels {
      segment((x-left, h), (x-right, h), stroke: 0.55pt + palette.rule)
      segment((-0.2, h), (0.2, h), stroke: 0.55pt + palette.ink)
      let (_, offset) = point((0, h))
      place(top + left, dx: 11mm, dy: offset - 2mm, [#h])
    }
    #for ((h1, l1, r1), (h2, l2, r2)) in levels.windows(2) {
      segment((l1, h1), (l2, h2))
      segment((r1, h1), (r2, h2))
    }
    #segment((3.5, 1), (5, 1), stroke: 1pt + palette.accent)
    #place(top + left, dx: 66mm, dy: 52mm, [слив])
    #place(top + left, dx: 5mm, dy: 3mm, [h, м])
  ],
  [Профиль цистерны из условия, границы четырех секций и сливное отверстие],
)
