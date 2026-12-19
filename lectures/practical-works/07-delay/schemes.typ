#import "/practical-works/vector-figures.typ": *

#let delay-model = vector-figure(
  schematic(
    (
      node(17, 5, 33, 13, [input:0], port: true),
      node(65, 2, 27, 19, [a   PL   b]),
      node(107, 5, 33, 13, [out:0], port: true),
    ),
    (
      wire((50, 11.5), (65, 11.5)),
      wire((92, 11.5), (107, 11.5)),
    ),
    23,
  ),
  [Схема модуля «Задержка»],
)

#let delay-dll = vector-figure(
  schematic(
    (
      node(17, 16, 14, 8, [0]),
      node(62, 13, 25, 14, [DLL]),
      node(114, 10, 31, 18, [График]),
    ),
    (
      wire((31, 20), (62, 20)),
      wire((87, 20), (114, 20)),
      wire((41, 20), (41, 3), (104, 3), (104, 14), (114, 14)),
    ),
    30,
    joins: ((41, 20),),
  ),
  [Подключение DLL к модели],
)
