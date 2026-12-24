# 造口术后随访系统 · 界面原型设计

本项目使用 **pen.dev**（VS Code 扩展，`highagency.pencildev`）完成“主要界面原型设计”。设计源文件、8 个界面的 2× PNG、供浏览器直接打开的静态索引页都放在本目录中。

## 直接查看

双击 `index.html`，或在项目根目录执行：

```powershell
start .\prototype\index.html
```

索引页可以按“通用入口 / 医护端 / 管理端 / 患者端 H5”浏览，点击任意界面可放大，并可用 `←` / `→` 切换图片。页面不依赖 CDN 或外部字体。

## 目录

| 路径 | 说明 |
| --- | --- |
| `stoma-followup-prototype.pen` | pen.dev 可编辑设计源文件（8 个界面在同一画布的“主要界面原型”页） |
| `exports/` | 8 个界面的 2× PNG，桌面端 2880×1800，患者端 780×1688 |
| `thumbs/` | 索引页用的 WebP 缩略图，保留圆角透明区域 |
| `images/10-6-patient-h5-triptych.png` | 患者端 H5 三屏合图，已插入《架构和系统设计》第 10 节图 10-6 |
| `index.html` | 静态原型索引页与图片放大查看器 |

## 8 个主要界面

| 编号 | 端 | 界面 | 页面清单 | 主要 FR | 导出文件 |
| --- | --- | --- | --- | --- | --- |
| 01 | 通用 | 登录随访工作台（身份切换、错误提示、首次改密） | P-01 | FR-ADM-01 | `exports/01-login.png` |
| 02 | 医护端 | 今日工作台（提醒、随访队列、异常关注、完成率） | P-14 | FR-PLAN-03、FR-FOLLOW-02、FR-HUMAN-02 | `exports/02-nurse-workbench.png` |
| 03 | 医护端 | 患者管理与绑定二维码 | P-15、P-16 | FR-BIND-01～05 | `exports/03-patient-management-binding.png` |
| 04 | 医护端 | 随访执行与量表录入 | P-21 | FR-FOLLOW-01、FR-SCALE-02、NFR-MEDCL-02 | `exports/04-followup-execution.png` |
| 05 | 管理端 | 全科随访进度 | P-02 | FR-PLAN-03、FR-FOLLOW-03 | `exports/05-admin-followup-progress.png` |
| 06 | 患者端 H5 | 首页 | P-26 | FR-FOLLOW-01、FR-EDU-02、NFR-USA-01 | `exports/06-patient-home.png` |
| 07 | 患者端 H5 | 我的随访 | P-27 | FR-FOLLOW-01、FR-SCALE-02 | `exports/07-patient-followup-plan.png` |
| 08 | 患者端 H5 | AI 智能问答 | P-29 | FR-AI-01、NFR-MEDCL-01、FR-HUMAN-01 | `exports/08-patient-ai-qa.png` |

其余页面（P-03～P-13、P-17～P-20、P-22～P-25、P-28、P-30～P-34）按《架构和系统设计》第 4 节页面清单与第 10.6 节交互规则逐页实现。

## 设计规范

- **色彩**：临床蓝 `#0B63A8` 用于主操作与选中态，深海军蓝 `#0B2942` 用于导航，青绿色 `#0B8F84` 表示完成/可用，琥珀色 `#A95C08` 表示待处理，红色 `#BE3B3B` 表示逾期/风险，紫色 `#6254C8` 用于 AI 问答。
- **桌面端**：顶部导航 + 左侧菜单 + 右侧内容区；主内容卡片圆角 16–18 px，列表每页 20 条。
- **患者端 H5**：390×844 设计画幅，单列布局 + 底部四标签导航；正文 / 重要说明按大字排版，主要操作按钮高度不低于 44 px；页面底部保留免责声明。
- **状态**：同时使用文字、色块与位置表达，不只依赖颜色。
- **安全与合规**：姓名显示为“张* / 李*”，手机号中间 4 位以 `****` 隐藏；AI 问答只引用科室已审核的宣教来源，并显示急症/危机提示；绑定二维码为原型示意图形，不可实际扫描。

所有姓名、手机号、日期和统计数字均为虚构演示数据，不用于临床。二维码图形只用于原型展示。

## 在 pen.dev 中继续编辑

1. 用 VS Code 打开项目根目录。
2. 启用 `highagency.pencildev` 扩展，打开 `prototype/stoma-followup-prototype.pen`。
3. 文档的“主要界面原型”页中包含 8 个顶层 frame：`01 登录 · Login`、`02 医护工作台 · 今日待办`、`03 患者管理 · 绑定患者`、`04 随访执行 · 量表录入`、`05 管理端 · 全科随访进度`、`06 患者端 H5 · 首页`、`07 患者端 H5 · 我的随访`、`08 患者端 H5 · AI 智能问答`。
4. 颜色、字体等设计变量可在 pen.dev 的 Variables 中统一调整；画布修改后保存 `.pen`，再按 2× 比例导出 PNG 到 `exports/`。

## 与课程文档的关系

《架构和系统设计》第 10 节已改为“主要界面原型设计”：图 10-1～图 10-5 分别对应前 5 个桌面界面，图 10-6 是患者端三屏合图。更新后的 Word 与 PDF 副本位于仓库 [`docs/design/`](../docs/design/)。
