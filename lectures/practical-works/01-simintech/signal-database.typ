#import "/template/theme.typ": fonts, palette

#let node(body) = rect(
  width: 100%,
  height: 11mm,
  stroke: 0.6pt + palette.rule,
  radius: 2pt,
  align(center + horizon, body),
)

#figure(
  {
    set text(font: fonts.diagram)
    grid(
      columns: (44mm, 9mm, 40mm, 9mm, 44mm),
      row-gutter: 2mm,
      align: center + horizon,
      node[Модель САУ], [$arrow.l.r$],
      grid.cell(rowspan: 3, node[База данных сигналов]),
      [$arrow.l.r$], node[Модель электрики],
      node[Аппаратура управления], [$arrow.l.r$],
      [$arrow.l.r$], node[Механическая модель],
      [], [], [$arrow.l.r$], node[Теплогидравлическая модель],
    )
  },
  kind: image,
  caption: [Обмен сигналами между схемами и аппаратурой через БДС по учебной схеме SimInTech],
)
