const baseUrl = process.env.MOCK_AI_URL || "http://127.0.0.1:8787";

async function check(name, fn) {
  try {
    await fn();
    console.log(`PASS  ${name}`);
  } catch (error) {
    console.error(`FAIL  ${name}: ${error.message}`);
    process.exitCode = 1;
  }
}

await check("GET /health", async () => {
  const res = await fetch(`${baseUrl}/health`);
  const data = await res.json();
  if (res.status !== 200 || data.status !== "ok" || data.apiKeyRequired !== false) {
    throw new Error(JSON.stringify(data));
  }
});

await check("POST /api/ai/answer normal mock answer", async () => {
  const res = await fetch(`${baseUrl}/api/ai/answer`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ question: "造口袋多久更换一次？" }),
  });
  const data = await res.json();
  if (res.status !== 200 || data.mode !== "mock" || data.blocked !== false || !data.answer.includes("Mock 演示")) {
    throw new Error(JSON.stringify(data));
  }
});

await check("POST /api/ai/answer emergency interception", async () => {
  const res = await fetch(`${baseUrl}/api/ai/answer`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ question: "造口大出血并且晕厥怎么办？" }),
  });
  const data = await res.json();
  if (res.status !== 200 || data.blocked !== true || data.needHuman !== true || !data.answer.includes("立即就医")) {
    throw new Error(JSON.stringify(data));
  }
});

await check("POST /api/ai/answer rejects empty question", async () => {
  const res = await fetch(`${baseUrl}/api/ai/answer`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ question: "" }),
  });
  if (res.status !== 400) throw new Error(`expected 400, got ${res.status}`);
});

if (process.exitCode) {
  console.error("Smoke test failed.");
} else {
  console.log("All mock-ai checks passed (no API key, no external model call).");
}
