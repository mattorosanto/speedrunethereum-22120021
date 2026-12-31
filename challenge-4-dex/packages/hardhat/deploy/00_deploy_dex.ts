import { parseEther } from "viem";
import { artifacts, deployScript } from "../rocketh/deploy.js";

/**
 * Deploys "Balloons" and "DEX".
 *
 * On localhost, the deployer is a test account that is already funded.
 *
 * To deploy to a live network (e.g. `yarn deploy --network sepolia`), create a deployer account
 * with `yarn generate`, fund it, and check its balance with `yarn account`.
 */
export default deployScript(
  async ({ deploy, execute, namedAccounts, name }) => {
    const { deployer } = namedAccounts;

    const balloons = await deploy("Balloons", {
      account: deployer,
      artifact: artifacts.Balloons,
      args: [],
    });

    const dex = await deploy("DEX", {
      account: deployer,
      artifact: artifacts.DEX,
      args: [balloons.address],
    });

    // Gửi 10 BAL cho ví dùng trên giao diện, đặt trong packages/hardhat/.env.
    // Mặc định là tài khoản thử số 1 của Hardhat, chỉ dùng khi chạy trên máy.
    const isLocal = name === "default" || name === "localhost";
    const frontendAddress =
      process.env.FRONTEND_ADDRESS || (isLocal ? "0x70997970C51812dc3A010C7d01b50e0d17dc79C8" : deployer);
    if (frontendAddress !== deployer) {
      await execute(balloons, {
        functionName: "transfer",
        args: [frontendAddress as `0x${string}`, parseEther("10")],
        account: deployer,
      });
    }

    // Mở bể với tỷ lệ 1 ETH : 1 BAL. Trên testnet giảm DEX_INIT_ETH cho vừa số ETH đang có.
    const initAmount = parseEther(process.env.DEX_INIT_ETH || "5");
    console.log("Approving DEX (" + dex.address + ") to take Balloons from main account...");
    await execute(balloons, { functionName: "approve", args: [dex.address, initAmount], account: deployer });
    console.log("INIT exchange...");
    await execute(dex, { functionName: "init", args: [initAmount], value: initAmount, account: deployer });
  },
  // Tags are useful if you have multiple deploy files and only want to run one of them.
  // e.g. yarn deploy --tags DEX
  { tags: ["Balloons", "DEX"] },
);
