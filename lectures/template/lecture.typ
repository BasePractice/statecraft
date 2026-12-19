// lectures/template/lecture.typ — публичный API шаблона.
//
// В файле лекции достаточно двух строк:
//     #import "/template/lecture.typ": *
//     #show: lecture.with(id: "02-fsm")
// Всё остальное — номер, название, дата, автор, институт — берётся из course.typ.

#import "../course.typ": course as _course, lecture-meta, appendix-meta, lab-meta
#import "theme.typ": fonts, palette, sizes, page-setup, par-setup, body-weight, heading-number-gap, heading-gaps, service-heading-align, hyphenation-cost, justify-in-tables
#import "i18n.typ" as i18n
#import "i18n.typ": L, ru-date
#import "blocks.typ": *
#import "blocks.typ" as blocks
#import "code.typ": raw-show-rules, code-file, listing
#import "figures.typ": figure-rules, img, karnaugh-map, karnaugh-map3, subfigures
#import "frontmatter.typ": title-page, front-outlines
#import "appendix.typ": appendix
#import "../shared/glossary.typ": glossary-section
#import "../shared/questions.typ": questions-section
#import "../shared/tasks.typ": tasks-section
#import "../shared/notation.typ" as N

// Ре-экспорт, чтобы в лекции был ровно один импорт.
#let nota = N
#let course = _course

// #todo[...] печатается только при course.show-todo = true.
#let todo(body) = blocks.todo(body, show-todo: _course.show-todo)

#let lecture(
  id: none,
  // Приложения курса печатаются тем же шаблоном: у них нет номера в
  // расписании, поэтому вместо «Лекция N» на титуле и в колонтитуле стоит
  // метка вида «Приложение». Задаётся `appendix-id` (реестр в course.typ).
  appendix-id: none,
  // Лабораторная работа печатается тем же шаблоном: номер у неё свой, а на
  // титуле и в колонтитуле стоит «Лабораторная работа N» (реестр в course.typ).
  lab-id: none,
  // Практические работы передают номер и название напрямую.
  practical: false,
  // Точечные переопределения — обычно не нужны.
  number: none,
  title: none,
  date: none,
  authors: none,
  institute: none,
  department: none,
  discipline: none,
  version: none,
  // Структурные переключатели.
  contents: true,
  figures-list: true,
  tables-list: true,
  listings-list: true,
  bibliography-file: none,
  bib-style: none,
  glossary: none,
  questions: none,
  tasks: none,
  draft: false,
  body,
) = {
  let m = if id != none {
    lecture-meta(id)
  } else if appendix-id != none {
    let a = appendix-meta(appendix-id)
    (n: none, id: a.id, title: a.title, date: a.date)
  } else if lab-id != none {
    let l = lab-meta(lab-id)
    (n: l.n, id: l.id, title: l.title, date: l.date)
  } else {
    (n: number, id: "-", title: title, date: date)
  }
  // Чем документ является: от этого зависит только надпись на титуле и в
  // колонтитуле: вид документа и его номер.
  let kind = if practical { "practical" } else if lab-id != none {
    "lab"
  } else if appendix-id != none {
    "appendix"
  } else {
    "lecture"
  }
  let n = if number != none { number } else { m.n }
  let ttl = if title != none { title } else { m.title }
  let dt = if date != none { date } else { m.date }
  let c = (
    institute: if institute != none { institute } else { _course.institute },
    department: if department != none { department } else { _course.department },
    discipline: if discipline != none { discipline } else { _course.discipline },
    authors: if authors != none { authors } else { _course.authors },
    version: if version != none { version } else { _course.version },
    city: _course.city,
  )
  let bibf = if bibliography-file != none { bibliography-file } else if not practical {
    _course.bib
  }
  let bibs = if bib-style != none { bib-style } else { _course.bib-style }
  let g = if glossary != none { glossary } else { _course.with-glossary }
  let q = if questions != none { questions } else { _course.with-questions }
  let t = if tasks != none { tasks } else { _course.with-tasks }

  set document(title: ttl, author: c.authors, date: dt)

  set text(
    font: fonts.text,
    lang: "ru",
    region: "RU",
    size: sizes.body,
    weight: body-weight,
    fill: palette.ink,
    hyphenate: true,
    // Выключка по формату растягивает пробелы; чтобы вместо этого чаще
    // переносилось слово, перенос сделан дешевле (см. theme.typ).
    costs: (hyphenation: hyphenation-cost),
  )
  show math.equation: set text(font: fonts.math)
  set par(..par-setup)
  set page(..page-setup)

  set heading(numbering: "1.1")
  show heading: set text(font: fonts.head, fill: palette.ink)
  // Номер раздела печатается отдельно от названия: цветом (palette.heading-number)
  // и отбивкой (heading-number-gap). Без этого «6.5» и «Проблема вычислимости»
  // сливаются в одно слово — особенно в моноширинном наборе, где пробел узкий.
  let head-number(it) = if it.numbering == none {
    none
  } else {
    text(fill: palette.heading-number, numbering(
      it.numbering, ..counter(heading).at(it.location()),
    )) + h(heading-number-gap)
  }
  // Отступы вокруг заголовков заданы в theme.typ (`heading-gaps`): правятся
  // в одном месте и одинаковы в отдельной лекции и в сводном томе.
  show heading.where(level: 1): it => block(
    above: heading-gaps.section.above, below: heading-gaps.section.below,
    text(size: sizes.h1, weight: 600, head-number(it) + it.body),
  )
  show heading.where(level: 2): it => block(
    above: heading-gaps.subsection.above, below: heading-gaps.subsection.below,
    text(size: sizes.h2, weight: 600, head-number(it) + it.body),
  )
  show heading.where(level: 3): it => block(
    above: heading-gaps.subsubsection.above, below: heading-gaps.subsubsection.below,
    text(size: sizes.h3, weight: 600, head-number(it) + it.body),
  )
  // Служебный раздел — заголовок без номера: «Содержание», списки рисунков и
  // таблиц, «Обозначения и сокращения», «Контрольные вопросы», «Задачи»,
  // «Список литературы». Такие заголовки центрируются и отделяются от текста
  // заметно большим отступом, чем разделы лекции (`heading-gaps.service`).
  show heading.where(level: 1, numbering: none): it => block(
    above: heading-gaps.service.above, below: heading-gaps.service.below,
    width: 100%,
    align(service-heading-align, text(size: sizes.h1, weight: 600, it.body)),
  )

  show link: set text(fill: palette.accent)
  show ref: set text(fill: palette.accent)

  show: figure-rules
  show: raw-show-rules
  show table: set table(stroke: 0.5pt + palette.rule, inset: 5pt)
  // Внутри таблицы выключка отключена: см. `justify-in-tables` в theme.typ.
  show table: set par(justify: justify-in-tables)
  // Утверждения занимают всю ширину и не центрируются как обычные figure.
  show blocks.stmt-selector: set figure(gap: 0pt)
  show blocks.stmt-selector: set block(width: 100%)

  // Титул
  title-page((n: n, kind: kind, title: ttl, date: dt), c)

  // Фронт-материя, римская нумерация
  set page(numbering: "i", number-align: center)
  counter(page).update(1)
  front-outlines(
    contents: contents,
    figures: figures-list,
    tables: tables-list,
    listings: listings-list,
  )
  if g { glossary-section(only: m.id) }

  // Основной текст, арабская нумерация с единицы
  pagebreak(weak: true)
  set page(
    numbering: "1",
    number-align: center,
    header: context {
      // Только нумерованные заголовки: иначе в колонтитул попадают
      // «Содержание», «Список рисунков» и прочая фронт-материя.
      let hs = query(selector(heading.where(level: 1)).before(here()))
        .filter(h => h.numbering != none)
      let cur = if hs.len() > 0 { hs.last() } else { none }
      set text(font: fonts.head, size: 8.5pt, fill: palette.muted)
      grid(
        columns: (1fr, auto),
        align: (left, right),
        if kind == "appendix" {
          [#L.appendix.~#ttl]
        } else if kind == "lab" {
          [#L.lab-short~#n.~#ttl]
        } else if kind == "practical" {
          [#L.practical-short~#n]
        } else {
          [#L.lecture~#n.~#ttl]
        },
        if cur != none {
          let num = counter(heading).at(cur.location())
          [#numbering(cur.numbering, ..num)~#cur.body]
        } else { [] },
      )
      v(-6pt)
      line(length: 100%, stroke: 0.4pt + palette.rule)
    },
    background: if draft {
      rotate(-45deg, text(size: 90pt, fill: rgb(0, 0, 0, 18), weight: 700)[#L.draft])
    } else { none },
  )
  counter(page).update(1)

  body

  if q { questions-section(m.id) }
  if t { tasks-section(m.id) }

  if bibf != none {
    pagebreak(weak: true)
    bibliography(bibf, style: bibs, title: [#L.refs])
  }
}
