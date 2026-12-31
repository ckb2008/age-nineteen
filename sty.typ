// ============================================================================
//  sty.typ · 书籍写作专用 Typst 样式（Book Edition）
//  适配 Typst 0.13+（已在 Typst 0.15.2 上完整编译验证）· 零第三方包依赖
//
//  适用场景：中文图书、教材讲义成书、专著、技术书稿、多章节长文。
//  核心书籍特性：
//    · 开本与装订：支持纸张名或自定义开本（如 16 开），支持左右装订（binding: left / right），
//      使用 inside / outside 装订线内外侧镜像页边距；
//    · 双面阅读页眉页脚：奇偶页不对称页眉（偶数页靠左放书名、奇数页靠右放当前章名），
//      页码默认放外侧（奇右偶左）；章首页自动隐藏页眉、保留页脚页码；
//    · 三段式页码：书名页与版权页不显示页码 → 前置部分（前言/目录）用小写罗马数字 i、ii …
//      → 正文第一页重新从阿拉伯数字 1 开始，目录页码同步区分罗马与阿拉伯数字；
//    · 章节层级：一级标题即“章”，默认显示“第1章”（可自定义前后缀与中英文数字格式），
//      二、三级标题编号为 1.1、1.1.1；提供篇标题 part(...) 与附录环境 appendix；
//    · 前置与后置：内置书名页（扉页）、可选版权页、可选前言、自动目录、参考文献（GB/T 7714）；
//    · 内容组件：图/表（fig / tbl）、四种提示框（note / tip / warning / important）、
//      定理家族（theorem / lemma / proposition / corollary 共用编号，definition 与 example 独立编号，
//      proof 带 □）——全部支持 <标签> 与 @标签 交叉引用。
//
//  快速开始（目录结构示例）：
//    main.typ
//    sty.typ
//    chapters/ch01.typ, ch02.typ ...
//    refs.bib
//
//  main.typ 写法：
//    #import "sty.typ": *
//    #show: book.with(
//      title: [深入理解 Typst 排版],
//      subtitle: [从单页到成书],
//      author: [张三 著],
//      publisher: [某某出版社],   // 可选，书名页底部；不传则不显示
//      preface: [                // 可选，前言（罗马页码，自动进入目录）
//        写给读者的话……
//      ],
//      show-toc: true,           // 自动生成目录（默认 true）
//      toc-depth: 2,
//    )
//
//    #include "chapters/ch01.typ"
//    #include "chapters/ch02.typ"
//
//    #references("refs.bib")     // 参考文献自动另起一页
//
//    #appendix[                 // 可选：附录（附录 A、附录 B 编号）
//      = 常用符号表
//      附录内容……
//    ]
//
//  章节文件 chapters/ch01.typ：
//    注意 #include 的章节文件不会继承 main.typ 里的 #import 函数名——
//    · 只写纯标记（标题、段落、公式、`figure` 等）：全局样式会自动生效，无需 import；
//    · 若用到 note / fig / theorem 等自定义函数，在章节开头写一行：
//        #import "../sty.typ": *      （路径相对于该章节文件自身计算）
//      `import` 只引入函数名，不会重复插入正文或叠加样式。
//
//  注意：`book` 也有别名 `project`（即 `project` == `book`），便于习惯 `#show: project.with(...)` 的写法。
// ============================================================================


// ── 主题、字体与细节配置（按需修改）─────────────────────────────────────────

#let _theme = (
  ink: rgb("#20262b"),          // 正文墨色
  muted: rgb("#626d76"),        // 次要文字：页眉、图注、副标题、日期
  accent: rgb("#2c5f68"),       // 主强调色：章号、装饰线、定理强调（印刷灰度下也清晰）
  tint: rgb("#f5f7f7"),         // 浅底色：摘要/前言框、表头
  rule: rgb("#d2dadd"),         // 细分隔线、表格线
  code-bg: rgb("#f4f6f7"),      // 代码块底色
  code-inline: rgb("#eef2f3"),  // 行内代码底色
  note: rgb("#3568a8"),         // 备注 / 定义
  warn: rgb("#a86a12"),         // 注意 / 例题
  danger: rgb("#a33c3c"),       // 重要
)

// 关于“华文仿宋”与“仿宋”：
//   · Windows 自带的是「仿宋」（字体族名 FangSong，文件 simfang.ttf），本机已安装、编译无警告；
//   · macOS 自带的是「华文仿宋」（字体族名 STFangsong）。若你在 macOS 上排版、或在本机安装了
//     STFANGSO.TTF，只需把下方 heading / title / preface / toc 列表的第一项改为 "STFangsong" 即可。
//   · FangSong 没有单独的粗体字重，标题会自动以仿宋常规笔画显示（清秀书版效果，不会变回黑体）。
// 正文字体说明：西文优先 Times New Roman，中文默认优先 Windows 自带的「宋体」（SimSun，simsun.ttc）；
//   若在 macOS/Linux 上缺少 SimSun，可手动在 body 列表加入本机宋体（如 "Songti SC"）。
#let _font = (
  body: ("Times New Roman", "Libertinus Serif", "SimSun", "Noto Serif SC", "Source Han Serif SC"), // 正文：中文宋体、西文 Times
  heading: ("FangSong", "SimSun"),     // 各级标题、章标题、前言/文献标题、页眉、提示框与定理标题等
  title: ("FangSong", "SimSun"),       // 书名页大标题
  toc: ("FangSong", "SimSun"),         // 目录标题与目录条目字体 → 仿宋
  preface: ("FangSong", "SimSun"),     // 前言正文字体
  mono: ("Consolas", "DejaVu Sans Mono", "Noto Sans SC", "SimSun"),
)

// 定理类环境的编号格式（"1" 表示全书连续编号 1, 2, 3 ……）
#let _thm-numbering = "1"


// ── 内部辅助函数 ─────────────────────────────────────────────────────────────

#let _thm-color(kind) = {
  if kind == "def" { _theme.note }
  else if kind == "exm" { _theme.warn }
  else { _theme.accent }
}

// 书名页（扉页）
#let _title-page(
  title,
  subtitle: none,
  author: none,
  publisher: none,
  series: none,
  edition: none,
  date: none,
) = layout(size => {
  // 用当前版心可用高度撑满一页，把出版社信息压在底部而不溢出下一页
  set par(first-line-indent: 0pt, justify: false, leading: 0.8em)
  block(width: 100%, height: size.height, {
    v(1.5em)
    if series != none {
      align(center, text(font: _font.heading, size: 0.95em, weight: "semibold", fill: _theme.accent, tracking: 0.14em, series))
      v(1.6em)
    } else {
      v(0.8em)
    }

    align(center, text(font: _font.title, size: 2.5em, weight: "bold", fill: _theme.ink, title))

    if subtitle != none {
      v(0.9em)
      align(center, text(font: _font.heading, size: 1.2em, fill: _theme.muted, subtitle))
    }

    v(1.8em)
    align(center, line(length: 38%, stroke: 0.8pt + _theme.accent))

    v(2.4em)
    if author != none {
      align(center, text(font: _font.body, size: 1.15em, fill: _theme.ink, author))
    }
    if edition != none {
      v(0.9em)
      align(center, text(font: _font.heading, size: 0.92em, fill: _theme.muted, edition))
    }

    v(1fr)
    align(center, {
      if publisher != none {
        text(font: _font.heading, size: 1.05em, weight: "semibold", fill: _theme.ink, publisher)
      }
      if date != none {
        v(0.7em)
        text(font: _font.heading, size: 0.9em, fill: _theme.muted, date)
      }
    })
    v(0.5em)
  })
})

// 版权页：内容完全由使用者提供（本样式不编造书号、印次或定价），文字靠页面下部排版
#let _copyright-page(copyright) = layout(size => {
  set par(first-line-indent: 0pt, justify: false, leading: 0.8em, spacing: 0.65em)
  block(width: 100%, height: size.height, {
    v(1fr)
    line(length: 100%, stroke: 0.5pt + _theme.rule)
    v(0.9em)
    set text(font: _font.body, size: 0.88em, fill: _theme.muted)
    copyright
    v(0.5em)
  })
})

// 章标题外观：上方留白（章题下沉）、编号或章名强调、下方双细线
#let _chapter-block(it, size, above, below) = block(
  width: 100%,
  above: above,
  below: below,
  breakable: false,
  {
    set par(first-line-indent: 0pt, justify: false, leading: 0.5em, spacing: 0.4em)
    set text(size: size, weight: "bold")

    let num-text = if it.numbering != none {
      let raw = counter(heading).display(it.numbering)
      // 一级章号用主题色突出；无编号时跳过
      text(fill: if it.level == 1 { _theme.accent } else { _theme.ink }, raw)
    } else { none }

    let title-content = {
      if num-text != none {
        num-text
        h(if it.level == 1 { 0.65em } else { 0.5em })
      }
      it.body
    }

    if it.level == 1 {
      // 传统书版的“文武线”：上粗下细、间距紧凑，与标题拉开距离
      let double-rule = stack(
        dir: ttb,
        spacing: 0.14em,
        line(length: 100%, stroke: 1.15pt + _theme.accent),
        line(length: 100%, stroke: 0.4pt + _theme.accent),
      )
      stack(
        dir: ttb,
        spacing: 0.48em,
        title-content,
        double-rule,
      )
    } else {
      title-content
    }
  },
)

#let _callout(body, title, color) = block(
  width: 100%,
  above: 0.8em,
  below: 0.8em,
  fill: color.lighten(91%),
  stroke: (left: 2.8pt + color),
  radius: 3pt,
  inset: (x: 0.95em, y: 0.8em),
  breakable: false, // 提示框不跨页拆开，避免标题孤零零留在上一页底部
  {
    set par(first-line-indent: 0pt, justify: true, leading: 0.72em, spacing: 0.5em)
    text(font: _font.heading, size: 0.86em, weight: "bold", fill: color, title)
    v(0.35em)
    body
  },
)


// ── 对外：提示框 ─────────────────────────────────────────────────────────────

#let note(body, title: [备注]) = _callout(body, title, _theme.note)
#let tip(body, title: [提示]) = _callout(body, title, _theme.accent)
#let warning(body, title: [注意]) = _callout(body, title, _theme.warn)
#let important(body, title: [重要]) = _callout(body, title, _theme.danger)


// ── 对外：定理、定义、例题与证明环境 ─────────────────────────────────────────

// 直接返回 figure 作为最外层元素，保证 <标签> 附着在 figure 上、跨章 @标签 引用准确。
#let _thm-figure(kind, supplement, title: none, body) = figure(
  body,
  kind: kind,
  supplement: supplement,
  numbering: _thm-numbering,
  caption: if title == none { none } else { title },
  placement: none,
)

#let theorem(title: none, body) = _thm-figure("thm", [定理], title: title, body)
#let lemma(title: none, body) = _thm-figure("thm", [引理], title: title, body)
#let proposition(title: none, body) = _thm-figure("thm", [命题], title: title, body)
#let corollary(title: none, body) = _thm-figure("thm", [推论], title: title, body)
#let definition(title: none, body) = _thm-figure("def", [定义], title: title, body)
#let example(title: none, body) = _thm-figure("exm", [例], title: title, body)

#let proof(body, title: [证明]) = block(
  width: 100%,
  above: 0.7em,
  below: 0.9em,
  breakable: true,
  {
    set par(first-line-indent: 0pt, justify: true, leading: 0.72em, spacing: 0.45em)
    text(font: _font.heading, weight: "bold", fill: _theme.muted, title)
    h(0.5em)
    body
    block(width: 100%, above: 0.2em, align(right, text(fill: _theme.muted)[$square$]))
  },
)


// ── 对外：图与表、参考文献 ───────────────────────────────────────────────────

// 图、表、定理编号默认全书连续编号，跨章引用 @fig-… 始终准确。
#let fig(body, caption: none, placement: none) = figure(
  body,
  caption: caption,
  supplement: [图],
  kind: image,
  placement: placement,
)

#let tbl(body, caption: none, placement: none) = figure(
  body,
  caption: caption,
  supplement: [表],
  kind: table,
  placement: placement,
)

#let references(path, title: [参考文献], style: "gb-7714-2015-numeric") = bibliography(
  path,
  title: title,
  style: style,
)


// ── 对外：篇标题 part 与附录 appendix ─────────────────────────────────────────

// 篇/部分隔页：另起一页、不编号、不进入目录、带 PDF 书签。
// 用法：#part[第一编　基础]  —— 之后的 = 章节会另起一页继续编号（篇不重置章号）。
#let part(title) = {
  // 注意：不要把 heading 包进 block(...) 容器，否则 show 中的 pagebreak 会被视为容器内分页而报错
  heading(
    level: 1,
    numbering: none,
    outlined: false,
    bookmarked: true,
    title,
  )
}


// 附录环境：放在全部正文章节之后，一级标题变为“附录 A”“附录 B”，二三级变为“A.1”。
// 用法一（推荐，包住所有附录文件）：
//   #appendix[
//     #include "chapters/appendix-a.typ"
//   ]
// 用法二：在附录区域前写 #show: appendix
// 注意：用 #show: appendix 时它会作用于其后的全部内容，因此放在正文所有章之后、#references 之前；
//       若希望参考文献编号不受附录影响，推荐用用法一 `#appendix[ ... ]` 明确包住附录部分。
#let appendix(body) = {
  counter(heading).update(0)
  set heading(
    numbering: (..nums) => {
      let a = nums.pos()
      let a-str = numbering("A", a.at(0))
      if a.len() == 1 { "附录 " + a-str }
      else { a-str + "." + numbering("1.1", ..a.slice(1)) }
    },
    supplement: none,
  )
  body
}


// ── 对外：书籍主样式 book（别名 project）────────────────────────────────────

// 参数说明：
//   【元信息与书名页】
//   title            书名（内容块 [...]）；为 none 且不开启 title-page 时不生成书名页
//   subtitle         副标题
//   author           著者（如 [张三 著]）
//   publisher        出版机构（由你填写，默认 none，不显示；本样式不编造出版社或书号）
//   series           丛书名（书名页顶部小字，可选）
//   edition          版次说明（如 [第 2 版]，可选）
//   date             书名页底部日期（可选，默认 none）
//   title-page       是否生成书名页（默认 true，title 不为 none 时生效）
//   copyright        版权页内容块（可选，完全由你提供文字；书名页背面或第 1 页，不显示页眉页码）
//
//   【前置部分：前言、自定义前置页、目录】
//   preface          前言内容块（可选）；自动加上标题（默认“前　言”），不进目录、保留 PDF 书签
//   preface-title    前言标题（默认 [前　言]）
//
//   【后置部分：后记】
//   postface         后记内容块（可选）；排在正文与附录（body 中全部内容）之后，自动另起一页、
//                    使用独立的罗马页码（默认从 i 起算）、不占章号、不进目录（保留 PDF 书签）
//   postface-title   后记标题（默认 [后　记]）
//   postface-numbering  后记页码格式（默认 "i"，小写罗马数字；可传 "I" 大写罗马数字）
//   front-matter     额外前置内容块（可选，放在前言之后、目录之前；可自定义使用 #heading(numbering: none)[...]）
//   show-toc         是否生成目录（默认 true）
//   toc-title        目录标题（默认 [目　录]，目录自身不出现在目录列表里）
//   toc-depth        目录层级深度（默认 2）
//   front-numbering  前置部分页码格式（默认 "i"，即小写罗马数字 i、ii ……）
//
//   【正文版式与分页】
//   main-numbering   正文起始页码格式（默认 "1"，正文从阿拉伯数字 1 重新起算）
//   main-start       正文第一页开始方式："page"（另起新页，默认）或 "odd"（从奇数右手页开始）
//   chapter-start    每一章开始方式："page"（另起新页，默认）/ "odd"（奇数页起章）/ "none"（连续排版）
//   chapter-numbering  一级章数字格式（默认 "1"；中文数字用 "一"，罗马数字用 "I"）
//   chapter-prefix     一级章号前缀（默认 "第"；设 "" 可关闭）
//   chapter-suffix     一级章号后缀（默认 "章"；设 "" 可关闭）
//   section-numbering  二、三级标题编号格式（默认 "1.1.1"）
//
//   【开本、装订与页眉页脚】
//   paper            纸张名（默认 "a5"）或自定义开本字典（如 (width: 170mm, height: 240mm) 为 16 开）
//   binding          装订侧（默认 left 左装订；线装或日文书右装订可设 right）
//   margin           页边距（默认 (inside: 2.2cm, outside: 1.8cm, top: 2.0cm, bottom: 2.2cm)）
//                    inside / outside 会自动按奇偶页镜像（装订侧留宽边）
//   show-header      是否显示非章首页的页眉（默认 true）
//   header-on-chapter-page  章首页是否也显示页眉（默认 false，章首页留白更干净）
//   outer-folio      页码是否放在页脚外侧（奇右偶左，默认 true；false 则居中）
//   short-title      页眉/短标题（默认使用 title，建议长书名设置一个简短短标题）
//
//   【字体微调（可选覆盖）】
//   heading-font     标题字体列表或名称（默认 none → 使用 _font.heading，即仿宋 FangSong）
//   toc-font         目录标题与目录条目字体（默认 none → 使用 _font.toc，即仿宋 FangSong）
//   preface-font     前言正文字体列表或名称（默认 none → 使用 _font.preface，即仿宋 FangSong）
//   postface-font    后记正文字体列表或名称（默认 none → 与前言一致，使用 _font.preface）
//
//   【字号与行距】
//   base-size        正文字号（默认 10.5pt，即五号字，中文书常用）
//   leading          行内行距（默认 0.85em）
//   par-spacing      段间距（默认 0.55em）
//   first-indent     首行缩进（默认 2em；西文风格可设 0pt）
//   equation-numbering  公式编号格式（默认 "(1)"，书籍默认开启公式编号便于引用；不需要传 none）
#let book(
  title: none,
  subtitle: none,
  author: none,
  publisher: none,
  series: none,
  edition: none,
  date: none,
  title-page: true,
  copyright: none,
  preface: none,
  preface-title: [前　言],
  postface: none,
  postface-title: [后　记],
  postface-numbering: "i",
  front-matter: none,
  show-toc: true,
  toc-title: [目　录],
  toc-depth: 2,
  front-numbering: "i",
  main-numbering: "1",
  main-start: "page",
  chapter-start: "page",
  chapter-numbering: "1",
  chapter-prefix: "第",
  chapter-suffix: "章",
  section-numbering: "1.1.1",
  paper: "a5",
  binding: left,
  margin: (inside: 2.2cm, outside: 1.8cm, top: 2.0cm, bottom: 2.2cm),
  show-header: true,
  header-on-chapter-page: false,
  outer-folio: true,
  short-title: none,
  heading-font: none,
  toc-font: none,
  preface-font: none,
  postface-font: none,
  base-size: 10.5pt,
  leading: 0.85em,
  par-spacing: 0.55em,
  first-indent: 2em,
  equation-numbering: "(1)",
  body,
) = {
  let has-title-page = title-page and title != none
  let has-copyright = copyright != none
  let lead-count = (if has-title-page { 1 } else { 0 }) + (if has-copyright { 1 } else { 0 })
  let has-frontmatter = (preface != none) or (front-matter != none) or show-toc
  let need-main-break = has-frontmatter or (lead-count > 0)
  let running-title = if short-title != none {
    short-title
  } else if title != none {
    title
  } else { none }
  let running-front = if title != none { title } else { running-title }
  let heading-font-final = if heading-font != none { heading-font } else { _font.heading }
  let toc-font-final = if toc-font != none { toc-font } else { _font.toc }
  let preface-font-final = if preface-font != none { preface-font } else { _font.preface }
  let postface-font-final = if postface-font != none { postface-font } else { _font.preface }

  // 自定义开本支持字典 (width:, height:)；字符串纸张名时不要额外传 width/height
  let is-paper-dict = type(paper) == dictionary
  let page-size-args = if is-paper-dict {
    (width: paper.width, height: paper.height)
  } else {
    (paper: paper)
  }

  // 标题编号函数：一级按章格式，二三级按节格式
  let heading-num-func = (..nums) => {
    let a = nums.pos()
    if a.len() == 1 {
      chapter-prefix + numbering(chapter-numbering, a.at(0)) + chapter-suffix
    } else {
      numbering(section-numbering, ..a)
    }
  }

  // 页面、装订线镜像边距、奇偶页眉与页码
  // 注意：所有 set 都放在 book 顶层作用域或包裹对应内容的块内，确保作用于后续内容
  set page(
    ..page-size-args,
    binding: binding,
    margin: margin,
    numbering: front-numbering,
    header: context {
      let phys = here().page()
      let n = counter(page).get().first()
      // 书名页与版权页隐藏页眉
      if phys <= lead-count or not show-header {
        []
      } else {
        let h1s = query(heading.where(level: 1))
        let on-this-page = h1s.filter(h => h.location().page() == phys)
        let is-chapter-opening = on-this-page.len() > 0
        if is-chapter-opening and not header-on-chapter-page {
          []
        } else {
          // 当前章标题：当前页有章标题则取当前页，否则取前面最近一个章标题
          let current-chapter = if on-this-page.len() > 0 {
            on-this-page.first().body
          } else {
            let prev = h1s.filter(h => h.location().page() < phys)
            if prev.len() > 0 { prev.last().body } else { running-front }
          }
          set text(font: _font.heading, size: 8.5pt, fill: _theme.muted)
          set par(first-line-indent: 0pt, justify: false)
          if calc.odd(n) {
            // 奇数页（右手页）：外侧在右 → 页眉靠右放章名
            align(right, current-chapter)
          } else {
            // 偶数页（左手页）：外侧在左 → 页眉靠左放书名
            align(left, running-title)
          }
          v(0.35em)
          line(length: 100%, stroke: 0.4pt + _theme.rule)
        }
      }
    },
    footer: context {
      let phys = here().page()
      let n = counter(page).get().first()
      if phys <= lead-count {
        []
      } else {
        set text(font: _font.heading, size: 9pt, fill: _theme.ink)
        set par(first-line-indent: 0pt, justify: false)
        let folio = counter(page).display() // 不带参数 → 自动沿用当前页 number 格式（罗马 i 或阿拉伯 1）
        if not outer-folio {
          align(center, folio)
        } else if calc.odd(n) {
          align(right, folio) // 奇右
        } else {
          align(left, folio)  // 偶左
        }
      }
    },
  )

  // 正文与段首缩进（五号字 + 舒适行距 + 中文断行规则）
  set text(font: _font.body, size: base-size, fill: _theme.ink, lang: "zh", region: "cn")
  set par(justify: true, leading: leading, spacing: par-spacing, first-line-indent: (amount: first-indent, all: true))

  // 标题：numbering 用纯字符串函数，supplement 设为 none，使 @标签 引用章时只显示“第1章”、不串出“小节”
  set heading(numbering: heading-num-func, supplement: none)

  // 公式编号（书籍默认 "(1)"，可关）
  set math.equation(numbering: equation-numbering)

  // 列表与术语表：无首行缩进
  set list(marker: [•], indent: 0.8em, body-indent: 0.5em, spacing: 0.4em)
  set enum(indent: 0.8em, body-indent: 0.5em, spacing: 0.4em)
  show list: set par(first-line-indent: 0pt, justify: false)
  show enum: set par(first-line-indent: 0pt, justify: false)
  show terms: set par(first-line-indent: 0pt, justify: false)

  // 标题样式（章首页下沉留白、章下双线）
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set text(font: heading-font-final, fill: _theme.ink)

  // 一级标题前分页：show 必须定义在 book 顶层作用域，不能包在 if 块里（否则只作用于 if 内部）
  show heading.where(level: 1): it => {
    if chapter-start == "odd" {
      pagebreak(to: "odd", weak: true)
    } else if chapter-start == "page" {
      pagebreak(weak: true)
    }
    _chapter-block(it, 1.7em, 2.8em, 1.3em)
  }
  show heading.where(level: 2): it => _chapter-block(it, 1.26em, 1.35em, 0.65em)
  show heading.where(level: 3): it => _chapter-block(it, 1.1em, 1.1em, 0.5em)
  show heading.where(level: 4): it => _chapter-block(it, 1em, 0.95em, 0.4em)

  // 表格：书版细线表风格（浅底表头）
  show table: set par(first-line-indent: 0pt, justify: false)
  show table: set text(size: 0.88em)
  set table(
    stroke: 0.5pt + _theme.rule,
    inset: (x: 6pt, y: 5pt),
    fill: (x, y) => if y == 0 { _theme.tint } else { none },
    align: (x, y) => if y == 0 { center + horizon } else { left + horizon },
  )
  show table.cell.where(y: 0): set text(weight: "bold")

  // 图与定理盒子
  show figure: it => {
    if it.kind == "thm" or it.kind == "def" or it.kind == "exm" {
      let c = _thm-color(it.kind)
      block(
        width: 100%,
        above: 0.9em,
        below: 0.9em,
        breakable: true,
        fill: c.lighten(92%),
        stroke: (left: 2.6pt + c),
        radius: (right: 3pt),
        inset: (x: 0.95em, y: 0.75em),
        {
          set align(left)
          set par(first-line-indent: 0pt, justify: true, leading: 0.72em, spacing: 0.45em)
          block(above: 0em, below: 0.35em, width: 100%, {
            set par(first-line-indent: 0pt, justify: false, leading: 0.5em)
            text(font: _font.heading, size: 0.9em, weight: "bold", fill: c, {
              it.supplement
              h(0.4em)
              context counter(figure.where(kind: it.kind)).display(it.numbering)
              if it.caption != none { [（#it.caption.body）] }
            })
          })
          it.body
        },
      )
    } else {
      it
    }
  }

  set figure(gap: 0.65em)
  show figure: set par(first-line-indent: 0pt, justify: false)
  show figure.caption: set figure.caption(separator: [　])
  show figure.caption: it => {
    set par(first-line-indent: 0pt, justify: false)
    block(above: 0.45em, below: 0.4em, width: 100%, {
      set text(font: _font.heading, size: 8.5pt, fill: _theme.muted)
      align(center, it)
    })
  }

  // 代码
  show raw: set text(font: _font.mono, size: 0.86em)
  show raw.where(block: false): it => box(
    fill: _theme.code-inline,
    inset: (x: 2.5pt, y: 1pt),
    outset: (y: 0.5pt),
    radius: 2pt,
    it,
  )
  show raw.where(block: true): it => block(
    width: 100%,
    fill: _theme.code-bg,
    stroke: (left: 2.5pt + _theme.accent),
    radius: 3pt,
    inset: (x: 0.85em, y: 0.7em),
    breakable: true,
    {
      set par(first-line-indent: 0pt, justify: false)
      it
    },
  )

  // 链接、引用块、脚注
  show link: set text(fill: _theme.accent)
  show quote: it => block(
    width: 100%,
    fill: _theme.tint,
    stroke: (left: 2.5pt + _theme.accent),
    radius: 2pt,
    inset: (x: 0.95em, y: 0.7em),
    above: 0.8em,
    below: 0.8em,
    {
      set par(first-line-indent: 0pt, justify: false, leading: 0.72em)
      set text(size: 0.94em, fill: _theme.muted)
      it
    },
  )
  show footnote.entry: set par(first-line-indent: 0pt, justify: false)
  show footnote.entry: set text(size: 0.8em, fill: _theme.muted)

  // 目录样式：目录标题与条目统一使用 toc-font（默认仿宋）；带点线引导和页码
  show outline: set par(first-line-indent: 0pt)
  show outline.entry: set text(font: toc-font-final, size: 0.9em)
  show outline.entry.where(level: 1): it => {
    v(0.45em)
    text(weight: "bold", fill: _theme.ink, it)
  }
  show outline.entry.where(level: 2): it => text(fill: _theme.muted, it)
  show outline.entry.where(level: 3): it => text(size: 0.85em, fill: _theme.muted, it)

  // ── 正式排版顺序：书名页 → 版权页 → 罗马页码前置部分 → 阿拉伯页码正文 ──

  // 1. 书名页与版权页（页眉页码已在 page 的 header/footer 中按物理页 1..lead-count 隐藏）
  if has-title-page {
    _title-page(
      title,
      subtitle: subtitle,
      author: author,
      publisher: publisher,
      series: series,
      edition: edition,
      date: date,
    )
  }
  if has-copyright {
    if has-title-page {
      pagebreak()
    }
    _copyright-page(copyright)
  }

  // 2. 前置部分（小写罗马页码 i、ii ……；用 heading(numbering: none) 不占章号）
  if has-frontmatter {
    if lead-count > 0 {
      pagebreak(weak: true)
    }
    counter(page).update(1)
    set page(numbering: front-numbering)

    // 用局部 show 覆盖前置标题的分页规则：前置部分的换页全部由下面显式 pagebreak 控制，
    // 避免“先 reset 页码 → 标题内部又判断奇偶页分页”导致多插空白页。
    {
      show heading.where(level: 1): it => _chapter-block(it, 1.6em, 1.5em, 1.2em)

      if preface != none {
        heading(
          level: 1,
          numbering: none,
          outlined: false, // 按要求：前言不进入目录
          bookmarked: true, // 但仍保留 PDF 侧边栏书签，方便电子书跳转
          preface-title,
        )
        text(font: preface-font-final, preface)
      }

      if front-matter != none {
        if preface != none {
          pagebreak()
        }
        front-matter
      }

      if show-toc {
        if preface != none or front-matter != none {
          pagebreak()
        }
        {
          // 局部覆盖目录标题字体为 toc-font（默认仿宋），使目录标题与条目字体保持一致
          show heading.where(level: 1): set text(font: toc-font-final)
          heading(
            level: 1,
            numbering: none,
            outlined: false,
            bookmarked: true,
            toc-title,
          )
        }
        outline(title: none, depth: toc-depth, indent: 1.4em)
      }
    }
  }

  // 3. 正文开始：重新从阿拉伯页码 1 起算（顺序：先分页，再 update(1)，再 set page(numbering:)）
  if need-main-break {
    if main-start == "odd" {
      pagebreak(to: "odd", weak: true)
    } else {
      pagebreak(weak: true)
    }
  }
  counter(page).update(1)
  set page(numbering: main-numbering)

  body

  // 4. 后记（后置部分）：在 body（含正文章节、文献、附录）之后另起一页；
  //    不延续正文页码，重新从 1（格式为罗马数字 i）起算，不占章号，不进目录，但保留 PDF 书签。
  if postface != none {
    // 顺序很关键：先分页，再 update(1)，再 set page(numbering:)，保证页眉页脚都读到新页码
    pagebreak(weak: true)
    counter(page).update(1)
    set page(numbering: postface-numbering)
    {
      // 局部关闭标题自带的 pagebreak：分页已在上面完成，避免双分页多插空白页
      show heading.where(level: 1): it => _chapter-block(it, 1.6em, 1.5em, 1.2em)
      heading(
        level: 1,
        numbering: none,
        outlined: false,
        bookmarked: true,
        postface-title,
      )
      text(font: postface-font-final, postface)
    }
  }
}

// 兼容别名：习惯写 #show: project.with(...) 的文档同样可用
#let project = book
