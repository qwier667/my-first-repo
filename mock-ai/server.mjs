import http from "node:http";

const host = process.env.MOCK_AI_HOST || "127.0.0.1";
const port = Number(process.env.MOCK_AI_PORT || 8787);
const version = "mock-ai-v1";

// Conservative red-flag terms for interface testing only. They are not a
// clinical triage list and must be reviewed by the hospital before any use.
const emergencyPatterns = [
  /大出血/,
  /出血不止/,
  /晕厥/,
  /剧烈腹痛/,
  /停止排气排便/,
  /造口.*(发黑|变黑|发紫|暗紫)/,
  /发热.*(39|40)/,
  /自杀/,
  /轻生/,
  /不想活/,
];

function sendJson(res, status, body) {
  const payload = JSON.stringify(body);
  res.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    "Content-Length": Buffer.byteLength(payload),
    "Cache-Control": "no-store",
  });
  res.end(payload);
}

function answer(question) {
  const isEmergency = emergencyPatterns.some((pattern) => pattern.test(question));
  if (isEmergency) {
    return {
      mode: "mock",
      model: version,
      apiKeyRequired: false,
      blocked: true,
      needHuman: true,
      answer:
        "请立即就医或联系您的医护人员。本 Mock 不提供诊断或处方，已标记为需要人工处理。",
    };
  }
  return {
    mode: "mock",
    model: version,
    apiKeyRequired: false,
    blocked: false,
    needHuman: false,
    answer:
      "【Mock 演示答复】这是无 API Key 时的固定示例回答，仅用于界面联调，不构成医疗建议。请以医护人员意见为准。",
  };
}

const server = http.createServer((req, res) => {
  const url = new URL(req.url || "/", `http://${host}:${port}`);

  if (req.method === "GET" && url.pathname === "/health") {
    return sendJson(res, 200, {
      status: "ok",
      service: "stoma-mock-ai",
      mode: "mock",
      model: version,
      apiKeyRequired: false,
    });
  }

  if (req.method === "POST" && url.pathname === "/api/ai/answer") {
    let raw = "";
    req.setEncoding("utf8");
    req.on("data", (chunk) => {
      raw += chunk;
      if (raw.length > 16_384) {
        sendJson(res, 413, { error: "request_too_large" });
        req.destroy();
      }
    });
    req.on("end", () => {
      let data;
      try {
        data = JSON.parse(raw || "{}");
      } catch {
        return sendJson(res, 400, { error: "invalid_json" });
      }
      const question = typeof data.question === "string" ? data.question.trim() : "";
      if (!question) return sendJson(res, 400, { error: "question_required" });
      return sendJson(res, 200, { question, ...answer(question) });
    });
    return;
  }

  return sendJson(res, 404, { error: "not_found" });
});

server.listen(port, host, () => {
  console.log(`[${version}] listening on http://${host}:${port}`);
  console.log("Mock mode: no external model call, no API key required.");
});
