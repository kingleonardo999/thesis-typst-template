#import "template/utils.typ": *

// --- 封面 ---
#set page(header: none, footer: none, numbering: none)
#place(
  top + left,
  rect(
    width: 100%,
    height: 100%,
    stroke: (paint: rgb(52, 113, 176), thickness: 2.5pt),
    fill: none,
  ),
)
#align(center, [
  #v(20pt)
  #image("images/电子科技大学-logo-512px.png", width: 3.8cm)
  #v(5pt)
  #rect(
    stroke: (dash: "dashed", thickness: 1pt),
    inset: (top: 20pt, right: 20pt, bottom: 20pt, left: 20pt),
    text(font: font-cn, size: 26pt, weight: "bold")[信息与软件工程学院],
  )
  #block(
    spacing: 15pt,
    text(font: font-title, size: 28pt, weight: "bold")[本科毕业设计（论文）\
      初期报告],
  )
  #v(40pt)
  #block(
    width: 100%,
    inset: (left: 11%, right: 11%),
    [
      #set text(
        font: font-cn,
        size: 16pt,
      )
      #let underlined-text(content) = layout(size => {
        let leading = 6pt
        let body = [#set par(leading: leading)
          #content]
        let single = measure([国]).height
        let double = measure([#set par(leading: leading)
          国#linebreak()国]).height
        let step = double - single
        let height = measure(block(width: size.width, body)).height
        let count = calc.max(1, calc.round((height - single) / step) + 1)
        block(width: 100%, [
          #body
          #for i in range(int(count)) {
            place(bottom, dy: 2pt - i * step, line(length: 100%, stroke: 1pt + black))
          }
        ])
      })
      #grid(
        columns: (3fr, 10fr),
        align: (left, center),
        row-gutter: 30pt,
        [学　　号：], underlined-text([待填写]),
        [姓　　名：], underlined-text([待填写]),
        [专业方向：], underlined-text([待填写]),
        [单位名称：], underlined-text([电子科技大学信息与软件工程学院]),
        [毕设课题：], underlined-text([待填写]),
        [校外导师：], underlined-text([修改或删除本行]),
        [校内导师：], underlined-text([待填写]),
      )
    ],
  )
])
