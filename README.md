# Typst 多模板项目

一个基于 [Typst](https://typst.com/) 的学术文档模板集合，支持多种文档类型，模版格式符合学校规范。

## 模板列表

| 模板                         | 目录                     | 状态    |
| ---------------------------- | ------------------------ | ------- |
| 企业实习总结报告             | `internship-report/`     | ✅ 可用 |
| 本科毕业设计（论文）初期报告 | `thesis/initial-review/` | ✅ 可用 |

两个模板的结构完全一致（`main.typ` 入口 + `template/` 格式 + `chapters/` 分章正文），区别仅在于文档标题（偶数页页眉）和封面。每个模板目录都是独立的 Typst 项目，可单独编译、单独修改格式。

## 快速开始

### 安装 Typst编译器

**命令行包管理器安装**

```bash
# Windows (scoop)
scoop install typst

# macOS
brew install typst

# Linux
sudo apt install typst
```

**Typst Github Releases平台**

从 `github` [Typst官方项目](https://github.com/typst/typst/releases) 下载相应系统的二进制文件, 解压后把可执行文件所在目录加入`PATH`

### 编译

进入模板目录后直接编译即可：

```bash
# 编译实习报告
cd internship-report
typst compile main.typ

# 编译本科毕业设计（论文）初期报告
cd thesis/initial-review
typst compile main.typ

# 监听变化自动编译
typst watch main.typ
```

VSCode 用户推荐安装 [Tinymist Typst](https://marketplace.visualstudio.com/items?itemName=myriad-dreamin.tinymist) 扩展，支持语法高亮、自动补全和实时预览。

## 项目结构

```
├── internship-report/          # 企业实习总结报告（独立项目）
│   ├── main.typ                # 入口：文档标题 + 各部分装配
│   ├── chapters.typ            # 正文装配：按顺序 include 各章节
│   ├── chapters/               # 正文，一个文件一章（以 = 开头）
│   │   ├── 01-overview.typ     # 实习概述
│   │   ├── 02-content.typ      # 实习内容
│   │   └── 03-summary.typ      # 实习总结与体会
│   ├── template/               # 格式（通常不用改）
│   │   ├── report.typ          # 全局版式 + 封面/摘要/目录/正文/致谢/参考文献的顺序
│   │   └── utils.typ           # 字体、页眉页脚、图表代码公式编号、列表等函数
│   ├── cover.typ               # 封面
│   ├── abstract.typ            # 中英文摘要
│   ├── acknowledgements.typ    # 致谢
│   ├── refs.bib                # 参考文献
│   ├── images/                 # 图片资源
│   └── README.md               # 使用说明（怎么改、怎么写）
│
├── thesis/
│   └── initial-review/         # 本科毕业设计（论文）初期报告（结构同上）
│       └── ...
│
├── resume/                     # 简历模板
├── .gitignore
└── README.md
```

详细使用说明见各模板目录下的 `README.md`（封面填写、摘要、新增章节、图表代码公式、参考文献引用等）。

入口文件很短，只决定「文档标题」与「各部分装配」：

```typ
#import "template/report.typ": report

#report(
  doc-title: "企业实习总结报告",
  cover: include("cover.typ"),
  abstract: include("abstract.typ"),
  body: include("chapters.typ"),
  acknowledgements: include("acknowledgements.typ"),
)
```

## 特性

- **Typst 原生**：无需 LaTeX 环境，秒级编译
- **分章编写**：正文按章节拆分为多个文件，`chapters.typ` 决定顺序
- **格式与内容分离**：版式集中在 `template/`，内容（章节、摘要、致谢）在项目根目录
- **GB/T 7714 参考文献**：内置国家标准格式，支持中英文双语
- **自动编号**：图、表、代码块、公式按章自动编号，随章节重置
- **公式命名引用**：行间公式必须命名（`<名字>`，前缀不限），`#eqref(<名字>)` 生成可点击的「公式5-1」引用并跳转到公式；`@标签`、`#ref()` 引用公式时也自动显示为同一格式
- **Git 友好**：纯文本源码，方便版本控制和协作

## 参考文献管理

推荐使用 [Zotero](https://www.zotero.org/) 管理文献，通过 Better BibTeX 插件导出 `.bib` 文件，替换各模板目录下的 `refs.bib` 即可。

## License

[MIT](LICENSE)
