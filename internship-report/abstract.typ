#import "template/utils.typ": *
// --- 中文摘要（页码与页眉已由 template/report.typ 统一设置）---
#header-state.update("摘 要")
#pagebreak()
#align(center, [
  #text(font: (font-en, font-title), size: 15pt, weight: "bold")[摘 要]
])
#v(10pt)
#par(justify: true, first-line-indent: 2em)[
  在此撰写中文摘要内容。摘要应概括实习任务、主要工作内容和取得的成果。
]

#v(10pt)
#par(
  first-line-indent: 0em,
)[#text(weight: "bold")[关键词：] 关键词1，关键词2，关键词3，关键词4]

// --- 英文摘要 ---
#header-state.update("ABSTRACT")
#pagebreak()
#align(center, [
  #text(font: (font-en, font-title), size: 15pt, weight: "bold")[ABSTRACT]
])
#v(10pt)
#text(font: font-en)[
  #par(justify: true, first-line-indent: 2em)[
    Write the English abstract here. It should briefly summarize the background, main work, and achievements of the internship.
  ]
]

#v(10pt)
#par(
  first-line-indent: 0em,
)[#text(font: font-en, weight: "bold")[Keywords:] Keyword1, Keyword2, Keyword3, Keyword4]
