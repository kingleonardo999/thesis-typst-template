#import "@preview/gb7714-bilingual:0.2.3": gb7714-bibliography, init-gb7714, multicite

// 字体定义
#let font-cn = "SimSun"       // 宋体
#let font-title = "SimHei"    // 黑体
#let font-en = "Times New Roman" // 英文/数字
#let font-code = "Consolas" // 代码

// 列表：字体、字号、行距与两端对齐与正文一致；不采用悬挂缩进
// 版式：每条为普通段落，首行缩进两个全角字符（序号在缩进之内，含序号），回行顶格；序号后空一个半角空格
// 用法：#ol([第一条], [第二条]) / #ul([甲], [乙]) / #resume(4, [续号条目])
#let list-indent = 2em
#let list-gap = 0.5em
#let list-numbering = "（1）"
#let list-bullet = "•"

// 列表主体：条目按正文段落排（首行缩进沿用正文设置，回行顶格）
#let list-body(items, render) = {
  set par(first-line-indent: (amount: list-indent, all: true))
  items.enumerate().map(render).join(parbreak())
}

// 有序列表
#let ol(..items) = list-body(
  items.pos(),
  ((i, item)) => [#numbering(list-numbering, i + 1)#h(list-gap)#item],
)

// 有序列表：从 start 开始续号，例如 #resume(4, [续号条目])
#let resume(start, ..items) = list-body(
  items.pos(),
  ((i, item)) => [#numbering(list-numbering, i + start)#h(list-gap)#item],
)

// 无序列表
#let ul(..items) = list-body(items.pos(), pair => [#list-bullet#h(list-gap)#pair.at(1)])

// 颜色定义
#let black = rgb("#000000")

// 文档全局标题（用于偶数页页眉），由 template.typ 的 report() 通过参数写入
#let doc-title-state = state("doc-title", "")

// 页眉状态追踪：none 表示正文模式（奇数页=章标题，偶数页=文档标题），字符串表示直接使用该标题
#let header-state = state("header-state", none)

// 图表代码按章编号计数器
#let fig-num = counter("fig-num")
#let tbl-num = counter("tbl-num")
#let code-num = counter("code-num")

#let report-header = context {
  let page-num = counter(page).get().first()
  let physical-page = here().page()
  let is-odd = calc.rem(page-num, 2) == 1
  let current = header-state.get()

  let header-text = if not is-odd {
    // 偶数页页眉固定为文档标题
    doc-title-state.get()
  } else if current != none {
    current
  } else {
    let chapters = query(heading.where(level: 1)).filter(
      ch => ch.location().page() <= physical-page,
    )
    if chapters.len() > 0 {
      let ch = chapters.last()
      let ch-num = counter(heading).at(ch.location()).first()
      [第#numbering("一", ch-num)章 #ch.body]
    } else {
      doc-title-state.get()
    }
  }

  block(
    width: 100%,
    [
      #text(font: (font-en, font-cn), size: 10.5pt, align(center, header-text))
      #v(-8pt)
      #line(length: 100%, stroke: 1pt + black)
    ],
  )
}

#let report-footer = context {
  text(font: font-en, size: 9pt, align(center, counter(page).display()))
}


// 图：图题在下，图片与图题不分离
#let fig(cap, body) = context {
  let ch = counter(heading).get().at(0, default: 0)
  fig-num.step()
  // 同一 context 内 get() 读到 step 前的值，故 +1 得到本次编号
  let n = fig-num.get().first() + 1

  block(width: 100%, above: 6pt, below: 12pt, align(center, [
    // 图片与图题粘在一起，防止图题独留一页
    #block(sticky: true, above: 6pt, below: 12pt, body)
    #text(font: (font-en, font-cn), size: 10.5pt)[图#{ ch }-#{ n } #cap]
  ]))
}

// 表：表题在上，表题与表体不分离
#let tbl(cap, body) = context {
  let ch = counter(heading).get().at(0, default: 0)
  tbl-num.step()
  // 同一 context 内 get() 读到 step 前的值，故 +1 得到本次编号
  let n = tbl-num.get().first() + 1

  block(width: 100%, above: 12pt, below: 6pt, align(center, [
    // 表题与表体粘在一起，保证至少一行表体与标题同页
    #block(sticky: true, above: 12pt, below: 6pt, text(font: (font-en, font-cn), size: 10.5pt)[表#{ ch }-#{ n } #cap])
    #body
  ]))
}

// 代码块：标题居中在上，代码左对齐，标题与代码不分离，黑色实线边框包裹
#let codefig(cap, body) = context {
  let ch = counter(heading).get().at(0, default: 0)
  code-num.step()
  // 同一 context 内 get() 读到 step 前的值，故 +1 得到本次编号
  let n = code-num.get().first() + 1

  block(width: 100%, above: 12pt, below: 6pt, [
    // 代码标题与代码粘在一起，保证至少一行代码与标题同页
    #block(sticky: true, width: 100%, above: 12pt, below: 6pt, align(center, text(
      font: (font-en, font-cn),
      size: 10.5pt,
    )[代码#{ ch }-#{ n } #cap]))
    #rect(
      stroke: 1pt + black,
      width: 100%,
      inset: 10pt,
      [
        // 仅在 codefig 内生效：英文 Consolas 五号，中文宋体五号，单倍行距
        #show raw: set text(font: (font-code, font-cn), size: 10.5pt)
        #show raw: set par(leading: 0.2em)
        #align(left, body)
      ],
    )
  ])
}

// 公式：另起一行居中，右侧分章连续编号 (5-1)，不加引导线；小四(12pt)，单倍行距，段前段后 6pt
// 模块内的 set/show 不会作用到引用方，故以 show 配方导出：正文写 #show: math-style
// 公式编号由 math.equation 计数器与当前章号拼接，章号随一级标题更新，计数器随章归零
#let eq-chapter = state("eq-chapter", 1)

// 公式命名与引用
// 命名：行间公式末尾加 <名字> 标签即可，名字随意，例如
//   $ "sim"(q, d) = ... $ <sim>
// 引用：#eqref(<sim>)（亦可写 #eqref("sim")），输出可点击的「公式2-1」，点击跳转到该公式
// 说明：@标签 / #ref() 引用公式时也按同一格式显示为「公式2-1」（见下方 show ref），不必禁用；
//   只有要求行间公式必须命名，否则无法引用
#let eq-text(loc) = {
  let n = counter(math.equation).at(loc).first()
  let ch = eq-chapter.at(loc)
  [公式#numbering("1-1", ch, n)]
}

#let eqref(target) = context {
  let lbl = if type(target) == label {
    target
  } else if type(target) == str {
    label(target)
  } else {
    panic("eqref 只接受标签或名字，例如 #eqref(<sim>) 或 #eqref(\"sim\")")
  }
  link(lbl, eq-text(lbl))
}

#let math-style(doc) = {
  show heading.where(level: 1): it => {
    eq-chapter.update(counter(heading).get().first())
    counter(math.equation).update(0)
    it
  }
  show math.equation: set text(size: 12pt)
  // 行距不单独调整：正文已为 8pt 行距（小四单倍行距），公式行沿用
  show math.equation: it => {
    if it.block {
      // 行间公式必须命名（名字随意），否则无法被引用
      if not it.has("label") {
        panic("行间公式必须命名：在公式末尾写 <名字>，正文用 #eqref(<名字>) 引用")
      }
      block(above: 6pt, below: 6pt, align(center, it))
    } else {
      it
    }
  }
  // @标签 / #ref() 引用公式时也统一显示为「公式2-1」，保持可点击；
  // form 不是 normal（如 form: "page"）时保留原生行为
  show ref: it => {
    if it.element != none and it.element.func() == math.equation and it.form == "normal" {
      link(it.element.location(), eq-text(it.element.location()))
    } else {
      it
    }
  }
  set math.equation(numbering: (..n) => numbering("(1-1)", eq-chapter.get(), n.pos().first()))
  doc
}
