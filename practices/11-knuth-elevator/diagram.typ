#import "/lectures/template/theme.typ": palette
#import "/practices/vector-figures.typ": blue, green, vector-figure

// Размеры условные. Координаты заданы в миллиметрах от левого верхнего угла.
#let elevator-drawing = block(width: 154mm, height: 105mm)[
  #let ink = 0.65pt + palette.ink
  #let drive = 0.9pt + blue
  #let feedback = 0.85pt + green
  #let outline = 0.45pt + palette.rule
  #let point((x, y)) = (x * 1mm, y * 1mm)
  #let segment(start, end, pen: ink) = place(top + left,
    line(start: point(start), end: point(end), stroke: pen),
  )
  #let box-at(x, y, w, h, pen: ink, paint: white) = place(top + left,
    dx: x * 1mm, dy: y * 1mm,
    rect(width: w * 1mm, height: h * 1mm, stroke: pen, fill: paint),
  )
  #let mark(x, y, pen: feedback) = place(top + left,
    dx: (x - 1) * 1mm, dy: (y - 1) * 1mm,
    circle(radius: 1mm, stroke: pen, fill: white),
  )
  #let label(x, y, body, size: 8.6pt, color: palette.ink) = place(
    top + left, dx: x * 1mm, dy: y * 1mm, text(size: size, fill: color, body),
  )

  #segment((79, 0), (79, 104), pen: outline)
  #label(1, 1, [Шахта лифта], size: 10.5pt)
  #label(83, 1, [Дверной механизм. Вид спереди], size: 10.5pt)

  // Тяговый двигатель, барабан, датчик хода и подвес кабины.
  #box-at(29, 10, 14, 8, pen: drive, paint: rgb("#edf4fa"))
  #label(33, 11.7, [М1], color: blue)
  #segment((43, 14), (46, 14), pen: drive)
  #place(top + left, dx: 46mm, dy: 11mm, circle(radius: 3mm, stroke: drive))
  #segment((49, 17), (49, 55), pen: drive)
  #segment((49, 14), (56, 14), pen: feedback)
  #mark(57, 14)
  #label(60, 12.1, [Д1], color: green)
  #label(1, 23, [Уровень])
  #label(57, 23, [Концевик])

  #box-at(27, 29, 27, 72, paint: luma(249))
  #segment((49, 29), (49, 55), pen: drive)
  #for floor in range(5).rev() {
    let y = 99 - 16 * floor
    segment((2, y), (27, y), pen: outline)
    segment((54, y), (69, y), pen: outline)
    mark(57, y)
    label(3, y - 4.6, [#floor])
    label(60, y - 4.6, [К#floor], color: green)
  }
  #box-at(31, 55, 20, 12, pen: drive, paint: rgb("#edf4fa"))
  #label(34, 59, [Кабина], color: blue)
  #label(7, 61.5, [домашний], color: palette.muted)

  // Двери кабины в закрытом положении. Стрелки показывают ход при открытии.
  #box-at(108, 10, 14, 8, pen: drive, paint: rgb("#edf4fa"))
  #label(112, 11.7, [М2], color: blue)
  #segment((115, 18), (115, 35), pen: drive)
  #segment((122, 14), (133, 14), pen: feedback)
  #mark(134, 14)
  #label(137, 12.1, [Д2], color: green)
  #segment((89, 35), (141, 35), pen: drive)
  #box-at(92, 39, 46, 27, paint: luma(249))
  #box-at(100, 39, 15, 27, pen: drive, paint: rgb("#edf4fa"))
  #box-at(115, 39, 15, 27, pen: drive, paint: rgb("#edf4fa"))
  #segment((112, 51), (102, 51), pen: drive)
  #segment((102, 51), (104, 49.6), pen: drive)
  #segment((102, 51), (104, 52.4), pen: drive)
  #segment((118, 51), (128, 51), pen: drive)
  #segment((128, 51), (126, 49.6), pen: drive)
  #segment((128, 51), (126, 52.4), pen: drive)
  #label(100, 69, [Открытие створок], color: blue)

  // Концевики двух крайних положений на условной шкале хода двери.
  #label(89, 81, [Ход двери])
  #label(129, 81, [в шагах])
  #segment((92, 89), (140, 89), pen: outline)
  #mark(92, 89)
  #mark(140, 89)
  #label(86, 91.5, [0  КД0], color: green)
  #label(129, 91.5, [100  КД1], color: green)
  #label(86, 96, [Закрыто])
  #label(131, 96, [Открыто])
]

#let elevator-legend = grid(
  columns: (auto, auto),
  column-gutter: 8mm,
  text(size: 8.6pt, fill: blue)[Синий — приводы и механическая передача],
  text(size: 8.6pt, fill: green)[Зеленый — датчики и концевики],
)

#align(center, vector-figure(
  block(width: 154mm)[
    #elevator-drawing
    #align(center, elevator-legend)
  ],
  [Шахта лифта и дверной механизм],
))
