// Đăng mã nguồn các contract đã triển khai lên Sourcify (không cần khóa API). Chạy: node xac-minh.mjs
import { existsSync, readdirSync, readFileSync } from "node:fs";
import path from "node:path";

const API = "https://sourcify.dev/server/v2";
const CHUOI = 11155111;
const cho = ms => new Promise(r => setTimeout(r, ms));

async function xacMinh(file) {
  const d = JSON.parse(readFileSync(file, "utf8"));
  const { compiler, language, sources, settings } = JSON.parse(d.metadata);
  const { compilationTarget, ...caiDat } = settings;
  const [[nguon, ten]] = Object.entries(compilationTarget);
  const body = {
    stdJsonInput: {
      language,
      sources: Object.fromEntries(Object.entries(sources).map(([k, v]) => [k, { content: v.content }])),
      settings: { ...caiDat, libraries: {}, outputSelection: { "*": { "*": ["*"] } } },
    },
    compilerVersion: compiler.version,
    contractIdentifier: `${nguon}:${ten}`,
    creationTransactionHash: d.transaction?.hash,
  };
  const gui = await fetch(`${API}/verify/${CHUOI}/${d.address}`, {
    method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify(body),
  });
  const kq = await gui.json();
  if (!kq.verificationId) return `${ten} ${d.address}: ${kq.customCode ?? gui.status} ${kq.message ?? ""}`;
  for (let i = 0; i < 20; i++) {
    await cho(2000);
    const job = await (await fetch(`${API}/verify/${kq.verificationId}`)).json();
    if (job.isJobCompleted) {
      const ngoai = Object.entries(job.externalVerifications ?? {}).map(([k, v]) => `${k}: ${v.error ?? v.explorerUrl ?? v.statusUrl ?? "đã gửi"}`);
      return `${ten} ${d.address}: ${job.contract?.match ?? job.error?.message} ${ngoai.join(" | ")}`;
    }
  }
  return `${ten} ${d.address}: chưa có kết quả`;
}

const goc = import.meta.dirname;
const files = readdirSync(goc).filter(t => t.startsWith("challenge-")).flatMap(t => {
  const dir = path.join(goc, t, "packages/hardhat/deployments/sepolia");
  return existsSync(dir) ? readdirSync(dir).filter(f => f.endsWith(".json")).map(f => path.join(dir, f)) : [];
});
for (const kq of await Promise.all(files.map(f => xacMinh(f).catch(e => `${path.basename(f)}: ${e.message}`)))) console.log(kq);
