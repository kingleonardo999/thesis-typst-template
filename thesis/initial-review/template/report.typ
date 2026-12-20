#import "utils.typ": *
#import "@preview/gb7714-bilingual:0.2.3": init-gb7714, gb7714-bibliography

// --- 文档模板 ---
// 版本、章节顺序与全局版式集中在这里；入口文件（main.typ）只需传入
// 文档标题、封面、摘要、正文与致谢，即可得到完整文档。
//
// doc-title      文档标题，用于偶数页页眉
// cover          封面内容（项目根目录下的 cover.typ）
// abstract       中英文摘要（项目根目录下的 abstract.typ）
// body           正文内容（由 chapters.typ 装配各章节）
// acknowledgements 致谢（项目根目录下的 acknowledgements.typ）
#let report(
  doc-title: "",
  cover: none,
  abstract: none,
  body: none,
  acknowledgements: none,
) = {
  doc-title-state.update(doc-title)

  // 全局设置
  set page(
    paper: "a4",
    margin: (left: 30mm, right: 30mm, top: 30mm, bottom: 30mm),
  )

  set text(
    font: (font-en, font-cn),
    size: 12pt,
    lang: "zh",
    top-edge: "ascender",
    bottom-edge: "descender",
  )

  set par(
    justify: true,
    leading: 8pt,
    spacing: 8pt,
    first-line-indent: (amount: 2em, all: true),
  )

  // 列表模板
  // 有序列表
  set enum(
    numbering: "（1）",
    indent: 0em,
    body-indent: 0.5em,
  )

  // 无序列表
  set list(
    indent: 0em,
    body-indent: 0.5em,
  )

  // 章标题（level 1）：黑体小三 (≈15pt)，居中，"第X章"，段前24pt，段后18pt，每章另起一页
  // 致谢、参考文献等后记标题不加章节编号
  // 节标题（level 2）：黑体四号 (≈14pt)，顶格，段前18pt，段后6pt
  // 子节标题（level 3）：黑体四号 (≈14pt)，段前12pt，段后6pt
  // level 4+：黑体小四 (≈12pt)，段前12pt，段后6pt
  show heading: it => {
    set par(first-line-indent: 0em)
    if it.level == 1 {
      pagebreak(weak: true)
      // 每章重置图表代码计数器
      fig-num.update(0)
      tbl-num.update(0)
      code-num.update(0)
      let is-back-matter = (it.body == [致 谢] or it.body == [参考文献])
      let title = if is-back-matter {
        it.body
      } else {
        [第#counter(heading).display("一")章 #it.body]
      }
      align(center, [
        #text(font: font-title, size: 15pt, weight: "regular")[#title]
      ])
      v(18pt)
    } else if it.level == 2 {
      block(
        sticky: true,
        text(font: font-title, size: 14pt, weight: "regular")[
          #counter(heading).display() #it.body
        ],
      )
      v(6pt)
    } else if it.level == 3 {
      block(
        sticky: true,
        text(font: font-title, size: 14pt, weight: "regular")[
          #counter(heading).display() #it.body
        ],
      )
      v(6pt)
    } else if it.level == 4 {
      block(
        sticky: true,
        text(font: font-cn, size: 12pt, weight: "regular")[
          #counter(heading).display() #it.body
        ],
      )
      v(6pt)
    }
  }

  // 标题编号格式：目录中 level 1 为"第一章"，level 2/3 为"1.1 / 1.1.1"
  set heading(numbering: (..numbers) => {
    let nums = numbers.pos()
    if nums.len() == 1 {
      [第#numbering("一", ..nums)章]
    } else {
      numbering("1.1.1", ..nums)
    }
  })

  // 中文粗体修复：仅为粗体中的汉字添加描边，英文使用字体自身的正常粗体
  show strong: it => text(weight: "bold", it.body)
  show text.where(weight: "bold"): it => {
    show regex("\p{Han}+"): set text(stroke: 0.3pt + black)
    it
  }

  set page(
    header: report-header,
    header-ascent: 10mm,
    footer: report-footer,
    footer-descent: 10mm,
  )

  // --- 封面（页码不显示）---
  cover

  // --- 摘要（中+英），罗马数字页码 ---
  set page(numbering: "I")
  counter(page).update(1)
  abstract

  // --- 目录 ---
  header-state.update("目 录")
  pagebreak()
  align(center, [
    #text(font: (font-en, font-title), size: 15pt, weight: "bold")[目 录]
  ])
  v(10pt)
  outline(target: heading, indent: 2em, title: none)

  // --- 参考文献样式 ---
  // refs.bib 位于项目根目录；须在正文前启用，且不可提前到封面之前，
  // 否则 init-gb7714 内部隐藏的 bibliography 会占位而导致多出一页。
  show: init-gb7714.with(read("../refs.bib"), style: "numeric", version: "2025")

  // --- 正文，阿拉伯数字页码 ---
  set page(numbering: "1")
  counter(page).update(1)
  header-state.update(none)
  // 公式按章编号 (章-序号)
  show: math-style
  body

  // --- 致谢 ---
  acknowledgements

  // --- 参考文献 ---
  header-state.update("参考文献")
  pagebreak()
  heading(level: 1, numbering: none)[参考文献]
  // 参考文献字号：五号 (10.5pt)
  set text(size: 10.5pt)
  gb7714-bibliography(title: none)
}
