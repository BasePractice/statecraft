#import "/practical-works/vector-figures.typ": *

#let br-response = vector-figure(
  plot(
    (trace([Выход], red, values((0, 0.22, 0.4, 0.53, 0.63, 0.72, 0.78, 0.83, 0.87, 0.9, 0.92, 0.94, 0.952, 0.963, 0.971, 0.978, 0.984, 0.987, 0.99, 0.993, 0.994), step: 0.25, first: 0)),),
    (0, 5), (0, 1), (0, 1, 2, 3, 4, 5), (0, 0.2, 0.4, 0.6, 0.8, 1), ylabel: [REG_OUTPUT], xlabel: [Время, с]
  ),
  [Выход модели в SimInTech],
)

#let br-trace = vector-figure(
  plot(
    (trace([Выход], red, values((0, 0.41, 0.65, 0.79, 0.89, 0.94, 0.97, 0.985, 0.994, 0.998, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1), step: 50, first: 0)),),
    (0, 1000), (0, 1), (0, 100, 200, 300, 400, 500, 600, 700, 800, 900, 1000), (0, 0.2, 0.4, 0.6, 0.8, 1), ylabel: [reg_output], xlabel: [Шкала Trace, UnitX]
  ),
  [Трасса выходного сигнала в Automation Studio],
)
