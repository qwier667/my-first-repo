# 开发环境实测记录

实测时间：2026-12-21 11:09（Asia/Shanghai）

| 序号 | 检查项 | 状态 | 实测摘要 |
|---|---|---|---|
| 1 | JDK 17 | √ | 便携 Microsoft Build of OpenJDK 17.0.21.1；执行 `. .\scripts\env.ps1` 后 `java -version` 显示 17.0.21.1。系统默认 JDK 21 保留未改。 |
| 2 | Maven 3.9 | √ | Maven 3.9.12；在项目 JDK 17 环境下 `mvn -v` 显示 Java 17.0.21.1。 |
| 3 | MySQL 8.0 | √ | 独立 MySQL 8.0.46，监听 127.0.0.1:3307；`stoma_app` 已连接 `stoma_followup`。原 MySQL 5.7（3306）保留运行。 |
| 4 | Node 18+ / npm | √ | Node v24.9.0，npm 11.6.0。 |
| 5 | Git 与个人远端仓库 | √ | Git 2.45.1；已配置全局提交身份；已克隆、提交并 push 至 GitHub main。 |
| 6 | Apifox / Postman | √ | Postman 12.41.7 已安装；通过 Newman 运行 Collection，GET `/health` 200，POST Mock 断言通过。 |
| 7 | IDEA 或 VS Code | √ | IntelliJ IDEA 2025.2.6.1 与 VS Code 1.150.0 已安装可调用。 |
| 8 | AI 编码工具 | √ | DeepSeek Harness 可用；`mock-ai` 不依赖 API Key，4 项烟雾测试通过，含急症拦截。 |

## 复现命令

```powershell
. .\scripts\env.ps1
java -version
mvn -v
node --version
npm --version
.\scripts\check-env.ps1
node mock-ai/server.mjs
node mock-ai/smoke-test.mjs
```

MySQL 8 独立实例：

```powershell
.\scripts\mysql8-start.ps1
.\scripts\mysql8-stop.ps1
```

本地密码不进入仓库：`stoma-followup/.env` 被 `.gitignore` 忽略；MySQL 管理凭据在本机 `[LOCAL_WORKSPACE]\tools\secrets\mysql8-admin.txt`，不在项目目录内。

## 证据文件

- `env-check.txt`：JDK/Maven/Node/MySQL/Postman/Git 汇总实测输出；
- `mysql8-connect.txt`：MySQL 8.0.46、端口 3307、数据库与连接用户；
- `ai-mock-smoke.txt`：Mock 服务四项烟雾测试；
- `postman-newman.txt`：Postman Collection 的 3 个请求 / 6 个断言执行记录。

> 说明：`env-check.txt` 中的 PID 会随 MySQL 启停变化；核心判定是版本 8.0.46 与端口 3307、账号连接成功。
