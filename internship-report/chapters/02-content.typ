// 第二章：实习内容
#import "../template/utils.typ": *
#import "@preview/gb7714-bilingual:0.2.3": multicite

= 实习内容

== 项目背景

企业内部知识库积累了大量的制度文档与技术说明，而员工提问往往比较口语化，传统的关键词检索难以覆盖。检索增强生成@lewis2020rag 通过"先检索、再生成"的方式把外部知识注入大模型，可以显著缓解模型幻觉；思维链提示@wei2022cot 则进一步改善了复杂问题的推理质量。本实习参与的项目即为该思路在企业知识库场景中的工程落地。

== 系统总体设计

系统分为文档解析、索引构建、在线检索与答案生成四个模块，如图 2-1 所示。

// 图：图题在下，编号自动为「图 章-序号」；图片放在项目根目录 images/ 下
#fig([系统总体架构（示例图，可替换为实际架构图）], [
  #image("../images/test-fig-a.svg", width: 55%)
])

各模块的职责与主要技术如表 2-1 所示。

#tbl([模块职责与主要技术], table(
  columns: (auto, 1.6fr, 1.4fr),
  align: (center, left, left),
  stroke: 0.5pt,
  table.header([模块], [职责], [主要技术]),
  [文档解析], [切分文档并保留章节结构], [规则切分 + 重叠窗口],
  [索引构建], [生成向量并写入索引], [双塔编码器、HNSW],
  [在线检索], [召回候选并重排序], [向量检索、交叉编码器],
  [答案生成], [拼接上下文并生成回答], [大语言模型、提示模板],
))

== 关键实现

在线检索服务的核心流程是：将用户问题编码为向量，在索引中取回前 $k$ 条候选，再按融合得分排序。向量相似度与融合得分分别由#eqref(<sim>)、#eqref(<rank>) 计算。

// 独立公式：前后留空格即为行间公式，自动按章编号为「(章-序号)」
// 公式必须命名：在末尾加 <名字>（名字随意），正文用 #eqref(<名字>) 引用
$ "sim"(q, d) = (bold(q) dot bold(d)) / (norm(bold(q)) norm(bold(d))) $ <sim>

$ "rank"(q, d) = alpha "sim"(q, d) + (1 - alpha) "bm25"(q, d) $ <rank>

其中 $bold(q)$ 为问题向量，$bold(d)$ 为文档向量，$alpha$ 为向量得分与字面得分的融合权重。

检索服务的主要逻辑如代码 2-1 所示。

// 代码块：标题在上，编号自动为「代码 章-序号」
#codefig([向量检索服务核心流程（伪代码）], [
  ```python
  def retrieve(query, index, k=50, alpha=0.6):
      vec = encoder.encode(query)
      cands = index.search(vec, k)
      scored = []
      for doc in cands:
          s = alpha * dense(query, doc) + (1 - alpha) * bm25(query, doc)
          scored.append((doc, s))
      scored.sort(key=lambda x: -x[1])
      return [doc for doc, _ in scored[:10]]
  ```
])

== 效果评测

为评估检索质量，参照向量检索相关研究#multicite("chen2020gpu", "song2026vector")，采用#eqref(<recall>)计算前 $k$ 条结果的召回率，并在 300 条真实问句上进行测试，结果如表 2-2 所示。

$ "Recall"@k = frac(1, |Q|) sum_(q in Q) frac(|R(q, k) inter G(q)|, |G(q)|) $ <recall>

其中 $Q$ 为问句集合，$R(q, k)$ 为返回的前 $k$ 条结果，$G(q)$ 为该问句的标准答案集合。

#tbl([不同参数下的检索效果（示例数据）], table(
  columns: (auto, auto, auto, auto),
  align: center,
  stroke: 0.5pt,
  table.header([$k$], [$alpha$], [Recall\@10], [平均耗时]),
  [20], [0.4], [0.72], [48 ms],
  [50], [0.6], [0.85], [62 ms],
  [100], [0.6], [0.87], [95 ms],
))

从结果可以看出，增大候选数 $k$ 可以小幅提升召回率，但查询耗时随之上升；融合权重 $alpha$ 取 0.6 时效果较好，如图 2-2 所示。

#fig([不同 $alpha$ 取值下的召回率变化（示例图）], [
  #image("../images/test-fig-b.svg", width: 42%)
])
