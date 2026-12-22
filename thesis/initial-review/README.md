# 本科毕业设计（论文）初期报告 Typst 模板

电子科技大学信息与软件工程学院本科毕业设计（论文）初期报告模板。支持中英文摘要、目录、图表代码公式按章编号、GB/T 7714 参考文献。

本目录是**独立的 Typst 项目**，所有文件都在本目录内，不依赖其它目录。

## 一、快速开始

```bash
cd thesis/initial-review
typst compile main.typ      # 编译，生成同目录下的 main.pdf
typst watch main.typ        # 边写边编译（改了自动重新生成）
```

用 VSCode 的话装 [Tinymist Typst](https://marketplace.visualstudio.com/items?itemName=myriad-dreamin.tinymist) 插件，打开 `main.typ` 即可实时预览。

环境要求：

- 已安装 [Typst](https://github.com/typst/typst/releases)（`typst --version` 能输出版本号）；
- 已安装字体 `SimSun`（宋体）、`SimHei`（黑体）、`Times New Roman`、`Consolas`（Windows 自带，其它系统需自行安装，或改 `template/utils.typ` 里的字体变量）；
- 首次编译会自动下载 `gb7714-bilingual:0.2.3` 参考文献包，需要联网。

## 二、你需要改哪些文件

按下面的顺序改，就完成一份报告：

| 顺序 | 文件                   | 改什么                                                         |
| ---- | ---------------------- | -------------------------------------------------------------- |
| 1    | `cover.typ`            | 封面信息（学号、姓名、专业方向、单位名称、毕设课题、校内教师） |
| 2    | `abstract.typ`         | 中文摘要 + 关键词、英文摘要 + Keywords                         |
| 3    | `chapters/`            | 正文章节（每章一个文件）                                       |
| 4    | `chapters.typ`         | 章节顺序（新增章节时加一行）                                   |
| 5    | `acknowledgements.typ` | 致谢                                                           |
| 6    | `refs.bib`             | 参考文献条目                                                   |

一般**不需要**改 `template/` 下的文件，除非要调整版式（见第六节）。

### 1. 封面：`cover.typ`

找到 `#grid(...)` 里的各行，把「待填写」替换成自己的信息：

```typst
#grid(
  columns: (3fr, 10fr),
  align: (left, center),
  row-gutter: 30pt,
  [学　　号：], underlined-text([2021000000]),
  [姓　　名：], underlined-text([张三]),
  [专业方向：], underlined-text([软件工程]),
  [单位名称：], underlined-text([电子科技大学信息与软件工程学院]),
  [毕设课题：], underlined-text([面向企业知识库的检索增强问答系统]),
  [校外导师：], underlined-text([修改或删除本行]),
  [校内导师：], underlined-text([王五]),
)
```

需要增删行时，保持「标签, 内容」成对出现即可（`underlined-text()` 负责画下划线）。

### 2. 摘要：`abstract.typ`

把「在此撰写中文摘要内容……」那一段替换成自己的摘要，紧随其后是「关键词」；同一文件的后半部分是英文摘要与 Keywords，一并替换。摘要页页码是罗马数字（I、II），由 `template/report.typ` 统一控制，不用手改。

### 3. 正文：`chapters/` + `chapters.typ`

正文按章拆成多个文件，`chapters.typ` 决定顺序：

```typst
#include "chapters/01-background.typ"
#include "chapters/02-progress.typ"
#include "chapters/03-plan.typ"
```

每个章节文件都以 `= 章标题` 开头，并导入模板函数：

```typst
#import "../template/utils.typ": *

= 初期工作进展

== 需求分析

正文……
```

**新增一章**：在 `chapters/` 下新建文件（如 `04-detail.typ`），然后在 `chapters.typ` 里按顺序加一行
`#include "chapters/04-detail.typ"`。章节编号、目录、页眉都会自动更新，不需要手写「第四章」。

> 章标题用 `=`，节标题用 `==`，小节用 `===`，四级标题用 `====`。
> 每章会自动另起一页，图表代码公式的编号也会随章重置。

### 4. 致谢：`acknowledgements.typ`

直接替换文件里的正文即可，标题「致 谢」与页眉已经写好。

### 5. 参考文献：`refs.bib` + 正文引用

文献条目写在 `refs.bib`（BibLaTeX 格式，推荐用 Zotero + Better BibTeX 导出后整体替换）。正文中用 `@引用键` 引用：

```typst
检索增强生成@lewis2020rag 可以缓解模型幻觉。      // 上标 [1]
多篇一起引用：#multicite("chen2020gpu", "song2026vector")   // 显示 [2-3]
```

用 `#multicite` 的章节文件需要在开头导入：

```typst
#import "@preview/gb7714-bilingual:0.2.3": multicite
```

只有正文中被引用过的条目，才会出现在参考文献里。格式已按 GB/T 7714—2025 排好。

## 三、正文常用写法

下面这些写法在 `chapters/01-background.typ`、`02-progress.typ` 里都有完整例子。

### 标题

```typst
= 第一章标题        // 章：居中、黑体小三、自动编为「第一章」
== 第一节标题        // 节：黑体四号
=== 第一小节标题     // 黑体四号
==== 四级标题        // 宋体小四
```

### 列表

本模板的列表是「首行缩进两字符、序号在缩进内、回行顶格」，用下面的函数书写：

```typst
// 有序列表：（1）（2）（3）……
#ol(
  [第一条内容；],
  [第二条内容；],
  [第三条内容。],
)

// 续号：接着上面从（4）开始
#resume(4,
  [续号的第一条；],
  [续号的第二条。],
)

// 无序列表：•
#ul(
  [第一条内容；],
  [第二条内容。],
)
```

需要多级列表时，可直接用 Typst 原生 `-` 并缩进（样式与 `#ul` 略有差异）。

### 图

图片放在本目录的 `images/` 下，章节文件里用 `../images/` 引用。图题在图下方，编号自动为「图 章-序号」。

```typst
#fig([系统总体架构], [
  #image("../images/test-fig-a.svg", width: 55%)
])
```

图题的标题写成 `[...]`（内容块）而不是 `"..."`，这样标题里可以写公式（如 `$alpha$`）。

### 表

表题在表上方，编号自动为「表 章-序号」。跨页时 `table.header(...)` 会自动重复表头。

```typst
#tbl([模块职责], table(
  columns: (auto, 1fr, 1fr),
  align: (center, left, left),
  stroke: 0.5pt,
  inset: (x: 6pt, y: 4pt),
  table.header([模块], [职责], [技术]),
  [文档解析], [切分文档], [规则切分],
  [索引构建], [写入向量], [HNSW],
))
```

### 代码

标题在代码上方，外框为黑色实线，编号自动为「代码 章-序号」。

````typst
#codefig([向量检索流程], [
  ```python
  def search(query, index, k=50):
      return index.search(encoder.encode(query), k)
  ```
])
````

代码块宽度固定为版心宽度，单行过长会自动折行，建议源码每行不超过 70 个字符。

### 公式

行内公式用 `$...$`，独立公式用前后带空格的 `$ ... $`，独立公式自动按章编号为「(章-序号)」。

**每个行间公式都要命名**：在公式末尾加 `<名字>` 标签（名字随意，如 `<sim>`、`<eq:sim>`）。正文引用用 `#eqref(<名字>)`，会显示为可点击的「公式2-1」，点击即跳转到该公式；章号或编号变化后引用自动更新，不需要手写「公式2-1」。名字就是普通的 Typst 标签，建议加个 `eq:` 前缀（如 `<eq:sim>`）与图表标签区分开，不强制。

```typst
相似度按 $cos theta$ 计算……

$ "sim"(q, d) = (bold(q) dot bold(d)) / (norm(bold(q)) norm(bold(d))) $ <sim>

向量相似度由#eqref(<sim>)计算。   // 显示为「公式2-1」，可点击跳转
#eqref("sim")                    // 用字符串指定名字，等价写法
```

引用方式不限：`@sim`、`#ref(<sim>)` 引用公式时同样显示为「公式2-1」并可点击（`ref(<sim>, form: "page")` 等原生写法不受影响），三种写法格式一致，不会出现英文 "Equation" 或手写的「式 2-1」。

唯一会编译报错的情况：行间公式没有命名（缺 `<名字>` 标签），因为这样的公式无法被引用。

### 分页与页眉

```typst
#pagebreak()                    // 手动分页
#header-state.update("附 录")   // 临时改变奇数页页眉文字
```

页眉规则：奇数页显示当前章标题，偶数页显示文档标题（`main.typ` 里的 `doc-title`）。

## 四、目录结构

```
├── main.typ               # 入口：文档标题 + 各部分装配
├── chapters.typ           # 正文装配：按顺序 include 各章节
├── chapters/              # 正文，一个文件一章
│   ├── 01-background.typ
│   ├── 02-progress.typ
│   └── 03-plan.typ
├── template/              # 格式（通常不用改）
│   ├── report.typ         # 全局版式 + 封面/摘要/目录/正文/致谢/参考文献的顺序
│   └── utils.typ          # 字体、页眉页脚、图表代码编号、列表等函数
├── cover.typ              # 封面
├── abstract.typ           # 中英文摘要
├── acknowledgements.typ   # 致谢
├── refs.bib               # 参考文献
├── images/                # 图片（校徽 + 正文插图）
└── README.md
```

## 五、入口文件长什么样

```typst
#import "template/report.typ": report

#report(
  doc-title: "本科毕业设计（论文）初期报告",   // 偶数页页眉标题
  cover: include("cover.typ"),
  abstract: include("abstract.typ"),
  body: include("chapters.typ"),
  acknowledgements: include("acknowledgements.typ"),
)
```

## 六、调整版式（可选）

| 想改什么                       | 改哪里                                                                    |
| ------------------------------ | ------------------------------------------------------------------------- |
| 纸张、页边距                   | `template/report.typ` 中的 `set page(...)`                                |
| 正文字体、字号、行距、首行缩进 | `template/report.typ` 中的 `set text(...)`、`set par(...)`                |
| 章/节标题字体字号              | `template/report.typ` 中的 `show heading`                                 |
| 字体名称                       | `template/utils.typ` 中的 `font-cn`、`font-title`、`font-en`、`font-code` |
| 页眉页脚内容                   | `template/utils.typ` 中的 `report-header`、`report-footer`                |
| 图/表/代码题注字号             | `template/utils.typ` 中的 `fig()`、`tbl()`、`codefig()`                   |
| 列表样式                       | `template/utils.typ` 中的 `list-*` 变量                                   |

## License

MIT
