// 本科毕业设计（论文）初期报告 —— 入口文件
// 格式（版式、函数）在 template/ 下，正文在 chapters/ 下；
// 本文件只决定文档标题（偶数页页眉）与各部分装配。
#import "template/report.typ": report

#report(
  doc-title: "本科毕业设计（论文）初期报告",
  cover: include("cover.typ"),
  abstract: include("abstract.typ"),
  body: include("chapters.typ"),
  acknowledgements: include("acknowledgements.typ"),
)
