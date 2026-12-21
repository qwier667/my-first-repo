# 重医附一院肠外科造口术术后随访系统

个人项目仓库，用于《1221课堂实操》个人立项与后续课程开发。

本项目涉及医疗业务场景，**只允许使用自造演示数据**。禁止提交真实患者姓名、手机号、住院号、病历、数据库连接串和 API Key。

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
