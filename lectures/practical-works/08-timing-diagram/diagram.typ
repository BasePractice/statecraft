#import "/template/theme.typ": fonts, palette

// Координаты условные; порядок фронтов и спадов взят из рис. 48 Стеклова.
#let signal(name, vertices) = grid(
  columns: (13mm, 1fr),
  align: (center + horizon, left),
  name,
  block(width: 115mm, height: 8mm)[
    #let point((t, level)) = (t * 1mm, (6 - 4 * level) * 1mm)
    #place(top + left, line(start: (0mm, 6mm), end: (114mm, 6mm), stroke: 0.4pt + palette.rule))
    #for ((t1, v1), (t2, v2)) in vertices.windows(2) {
      place(top + left, line(start: point((t1, v1)), end: point((t2, v2)), stroke: 1pt + palette.ink))
    }
  ],
)

#let trapezoid(onset, high, fall, end) = ((onset, 0), (high, 1), (fall, 1), (end, 0))
#let profile(title, melting: false) = block[
  #strong(title)
  #set text(font: fonts.diagram)
  #grid(
    columns: 1,
    row-gutter: 0.6mm,
    signal($Q_"г"$, trapezoid(6, 14, 95, 102)),
    signal($I_"св"$, trapezoid(22, 31, 73, 84)),
    signal($U_"д"$, trapezoid(22, 32, 73, 84)),
    signal($V_"св"$, trapezoid(22, 26, 73, 74)),
    if melting {
      signal($V_"пп"$, trapezoid(23, 29, 73, 74))
    } else {
      signal($U_"осц"$, ((18, 0), (18, 1), (22, 1), (22, 0)))
    },
  )
  #align(right, [Время $t$])
]

#figure(
  block[
    #profile[а) Неплавящийся электрод]
    #v(1mm)
    #profile(melting: true)[б) Плавящийся электрод]
  ],
  kind: image,
  caption: [Циклограммы сварки в защитных газах (по О. И. Стеклову, рис. 48)],
)

Обозначения: $I_"св"$ — сварочный ток, $U_"д"$ — напряжение дуги,
$V_"св"$ — скорость сварки, $Q_"г"$ — расход защитного газа,
$V_"пп"$ — скорость подачи проволоки, $U_"осц"$ — напряжение осциллятора.
