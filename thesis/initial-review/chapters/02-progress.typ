// 第二章：初期工作进展
#import "../template/utils.typ": *

= 初期工作进展

== 需求分析

结合课题目标与企业知识库的实际使用情况，系统需满足的功能需求如表 2-1 所示。

// 表格：表题在上，编号自动为「表 章-序号」
#tbl([系统功能需求], table(
  columns: (auto, 1.4fr, auto),
  align: (center, left, center),
  stroke: 0.5pt,
  inset: (x: 6pt, y: 4pt),
  table.header([编号], [需求描述], [优先级]),
  [F1], [支持常见格式文档的解析与分块], [高],
  [F2], [支持向量的批量写入与增量更新], [高],
  [F3], [支持按问题返回前 $k$ 条候选文档], [高],
  [F4], [支持融合权重等参数在线配置], [中],
  [F5], [提供离线批量评测脚本], [中],
))

== 技术路线

课题采用"离线建库 + 在线检索"的两段式方案，整体技术路线如图 2-1 所示：离线阶段完成文档解析、向量化与索引构建；在线阶段完成问题编码、候选召回、融合排序与结果输出。

// 图：图题在下，编号自动为「图 章-序号」；图片放在项目根目录 images/ 下
#fig([技术路线（示例图，可替换为实际流程图）], [
  #image("../images/test-fig-c.svg", width: 55%)
])

== 检索模块设计

在线检索的核心是相似度计算与融合排序。向量相似度按#eqref(<sim>)计算，最终的融合得分按#eqref(<rank>)计算，其中 $alpha$ 用于平衡向量得分与字面得分的比重。

// 独立公式：前后留空格即为行间公式，自动按章编号为「(章-序号)」
// 公式必须命名：在末尾加 <名字>（名字随意），正文用 #eqref(<名字>) 引用
$ "sim"(q, d) = (bold(q) dot bold(d)) / (norm(bold(q)) norm(bold(d))) $ <sim>

$ "rank"(q, d) = alpha "sim"(q, d) + (1 - alpha) "bm25"(q, d) $ <rank>

检索流程的主要伪代码如代码 2-1 所示。

// 代码块：标题在上，编号自动为「代码 章-序号」
#codefig([在线检索流程（伪代码）], [
  ```python
  def search(query, index, k=50, alpha=0.6):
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

== 初步实验

在 300 条真实问句上对候选数 $k$ 与融合权重 $alpha$ 进行了初步对比实验，结果如表 2-2 所示。

#tbl([初步实验结果（示例数据）], table(
  columns: (auto, auto, auto, auto),
  align: center,
  stroke: 0.5pt,
  table.header([$k$], [$alpha$], [Recall\@10], [平均耗时]),
  [20], [0.4], [0.71], [45 ms],
  [50], [0.6], [0.84], [60 ms],
  [100], [0.6], [0.86], [92 ms],
))

实验结果表明，增大 $k$ 对召回率有小幅提升，但延迟明显增加；$alpha$ 取 0.6 时综合表现较好，后续将在更大规模数据集上进一步验证，如图 2-2 所示。

#fig([初步实验的召回率对比（示例图）], [
  #image("../images/test-fig-a.svg", width: 42%)
])
