// Таблица соответствий под схемой. Объекты одного типа можно объединять в строку.
#let block-types = heading.with(level: 3, outlined: false, bookmarked: false, numbering: none)

#let object-map(..rows) = {
  set par(justify: false)
  block(
    grid(
      columns: (38%, 1fr),
      column-gutter: 4mm,
      row-gutter: 1.8mm,
      [*На схеме*], [*В SimInTech*],
      ..rows.pos().flatten(),
    ),
    above: 1mm,
  )
}

// Соседние PDF из комплекта. Именованные назначения не зависят от пагинации.
#let in-practice(file, anchor, body) = link(
  file + ".pdf#nameddest=" + anchor,
  body,
)
