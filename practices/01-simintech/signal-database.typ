#import "/lectures/template/theme.typ": palette
#import "/practices/vector-figures.typ": vector-figure

#let node(body) = rect(
  width: 100%,
  height: 11mm,
  stroke: 0.6pt + palette.rule,
  radius: 2pt,
  align(center + horizon, body),
)

#let exchange = box(width: 8mm, height: 3mm)[
  #place(top + left, line(start: (0.5mm, 1.5mm), end: (7.5mm, 1.5mm), stroke: 0.6pt + palette.ink))
  #place(top + left, polygon(fill: palette.ink, (0.5mm, 1.5mm), (2.2mm, 0.5mm), (2.2mm, 2.5mm)))
  #place(top + left, polygon(fill: palette.ink, (7.5mm, 1.5mm), (5.8mm, 0.5mm), (5.8mm, 2.5mm)))
]

#vector-figure(
  {
    grid(
      columns: (44mm, 9mm, 40mm, 9mm, 44mm),
      row-gutter: 2mm,
      align: center + horizon,
      node[Модель САУ], exchange,
      grid.cell(rowspan: 3, node[База данных сигналов]),
      exchange, node[Модель электрики],
      node[Аппаратура управления], exchange,
      exchange, node[Механическая модель],
      [], [], exchange, node[Теплогидравлическая модель],
    )
  },
  [Обмен сигналами между схемами и аппаратурой через БДС по учебной схеме SimInTech],
)
