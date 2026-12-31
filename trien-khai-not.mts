// Triển khai những bài chưa có trên Sepolia, chỉ mở kho khóa của Hardhat một lần.
// Khóa chỉ nằm trong bộ nhớ của tiến trình này và tiến trình con, không in ra và không ghi xuống đĩa.
import { spawnSync } from "node:child_process";
import { existsSync, readdirSync } from "node:fs";
import path from "node:path";

const CONTRACT_CHINH = ["YourCollectible", "CrowdFund", "Vendor", "RiggedRoll", "DEX", "OptimisticOracle"];
const goc = import.meta.dirname;
const envGoc = { ...process.env };

async function main() {
  const thieu = CONTRACT_CHINH.flatMap((ten, so) => {
    const thuMuc = path.join(goc, readdirSync(goc).find(t => t.startsWith(`challenge-${so}-`))!);
    return existsSync(path.join(thuMuc, "packages/hardhat/deployments/sepolia", `${ten}.json`)) ? [] : [{ so, thuMuc }];
  });
  if (!thieu.length) return console.log("Cả sáu bài đã có trên Sepolia.");
  console.log(`Sẽ triển khai bài: ${thieu.map(t => t.so).join(", ")}`);

  const { DEPLOYER_KEY, readDeployerKey } = await import("./challenge-0-tokenization/packages/hardhat/scripts/keystoreHelpers.js");
  const { privateKey } = await readDeployerKey();

  const hong: number[] = [];
  for (const { so, thuMuc } of thieu) {
    console.log(`\n=== ${path.basename(thuMuc)} ===`);
    const kq = spawnSync(process.execPath, [".yarn/releases/yarn-4.18.1.cjs", "deploy", "--network", "sepolia", "--skip-prompts"], {
      cwd: thuMuc,
      stdio: "inherit",
      env: { ...envGoc, [DEPLOYER_KEY]: privateKey },
    });
    if (kq.status !== 0) hong.push(so);
  }
  console.log(hong.length ? `\nBài lỗi: ${hong.join(", ")}` : "\nXong, không có bài lỗi.");
  process.exitCode = hong.length ? 1 : 0;
}

main();
