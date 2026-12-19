#import "/practical-works/vector-figures.typ": *

#let br-scheme = vector-figure(
  schematic(
    (
      node(6, 14, 18, 8, [k = 1]),
      node(39, 11, 13, 14, [#text("+ / −")]),
      node(67, 11, 17, 14, [k/s]),
      node(115, 1, 32, 9, [График]),
      node(115, 14, 32, 8, [REG_OUTPUT], port: true),
    ),
    (
      wire((24, 18), (39, 18)),
      wire((52, 18), (67, 18)),
      wire((84, 18), (115, 18)),
      wire((100, 18), (100, 5.5), (115, 5.5)),
      wire((100, 18), (100, 35), (45.5, 35), (45.5, 25)),
    ),
    38,
    joins: ((100, 18),),
  ),
  [Модель с отрицательной обратной связью],
)
