# 重医附一院肠外科造口术术后随访系统

个人项目仓库，用于《1221课堂实操》个人立项与后续课程开发。

本项目涉及医疗业务场景，**只允许使用自造演示数据**。禁止提交真实患者姓名、手机号、住院号、病历、数据库连接串和 API Key。

## 界面原型设计（pen.dev）

- [原型索引页](prototype/index.html)：浏览器直接打开，可放大查看 8 个界面。
- [pen.dev 可编辑源文件](prototype/stoma-followup-prototype.pen)：在 VS Code 中安装并启用 pen.dev 后打开。
- [2× PNG 导出](prototype/exports/)：5 个桌面界面 + 3 个患者端 H5 界面。
- [原型说明](prototype/README.md)：界面清单、设计规范、页面编号与 FR 映射。
- [更新后的《架构和系统设计》](docs/design/architecture-interface-design.docx)：第 10 节已替换为 pen.dev 主要界面原型（PDF 副本同目录）。

所有界面中的姓名、手机号、日期与统计数字均为虚构演示数据；绑定二维码为原型示意图形。

## 已准备的环境辅助文件

- `.gitignore`：忽略本地环境文件、密钥、构建产物与 IDE 临时文件。
- `.env.example`：只列变量名与占位值，不含真实凭据。
- `mock-ai/`：无 API Key 时可运行的 AI Mock 服务与烟雾测试。
- `postman/`：用于验证 Mock 服务 `GET /health` 与问答接口的 Postman Collection。

## 无 API Key 的 AI Mock

当 `AI_API_KEY` 尚未配置时，使用本地 Mock 服务完成界面联调，不调用任何外部模型：

```powershell
node mock-ai/server.mjs
```

默认监听 `http://127.0.0.1:8787`：

- `GET /health`：返回 `{"status":"ok","mode":"mock","apiKeyRequired":false}`；
- `POST /api/ai/answer`，JSON 请求体为 `{"question":"造口袋多久更换一次？"}`：返回带 **Mock 演示** 标识的固定答复；
- 命中急症/心理危机关键词时，不生成医学建议，固定提示立即就医或联系医护人员，并标记 `needHuman: true`。

在另一个终端运行烟雾测试：

```powershell
node mock-ai/smoke-test.mjs
```

该 Mock 仅用于开发联调，不是医疗服务，也不能替代医护人员的评估与处置。正式接入通义千问 API 时再切换到真实 Provider；没有 Key 时必须显式处于 Mock/降级模式。

## 本地项目环境（不覆盖系统默认版本）

本机同时保留原有 JDK 21 / MySQL 5.7；本项目另用便携环境：

- Microsoft Build of OpenJDK **17.0.21.1**
- Apache Maven **3.9.12**
- MySQL Community Server **8.0.46**（仅监听 `127.0.0.1:3307`，数据目录独立）
- Node.js **v24.9.0** / npm **11.6.0**
- Postman **12.41.7**（并已用 Postman 的 Newman CLI 执行 Collection）

在 PowerShell 中激活项目环境（注意前面的点号，表示写入当前会话）：

```powershell
. .\scripts\env.ps1
java -version     # 17.0.21.1
mvn -v            # Java version: 17.0.21.1
```

MySQL 8.0 独立实例的启动／停止脚本：

```powershell
.\scripts\mysql8-start.ps1
.\scripts\mysql8-stop.ps1
```

AI Mock 同样提供独立于 Harness 的启动／停止脚本（启动后关闭终端也继续运行）：

```powershell
.\scripts\mock-ai-start.ps1
.\scripts\mock-ai-stop.ps1
```

电脑重启后，按需重新运行这两个 start 脚本即可；`.\scripts\check-env.ps1` 会同时复核 MySQL 8 与 Mock 服务。

数据库连接账号、密码与 Mock 地址只保存在本地 `.env`（已被 `.gitignore` 忽略）；仓库中只有 `.env.example` 的占位值。

复核本机环境：

```powershell
.\scripts\check-env.ps1
```
