#import "sty.typ": *

#show: book.with(
  title: [人生十九],
  subtitle: [十九岁生日纪念],
  author: [ckb 著],
  preface: [
    #include "chapters/preface.typ"
  ],
  postface: [
    #include "chapters/postface.typ"
  ],
  show-toc: true,       // 目录默认开启
  chapter-start: "page", // 每章另起一页
)

// #include "chapters/chapter01.typ"
// #include "chapters/chapter02.typ"
