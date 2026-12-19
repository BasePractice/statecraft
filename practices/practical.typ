#import "/lectures/template/lecture.typ": lecture

#let practical(number, title, body) = lecture(
  practical: true,
  number: number,
  title: title,
  contents: false,
  figures-list: false,
  tables-list: false,
  listings-list: false,
  glossary: false,
  questions: false,
  tasks: false,
  body,
)
