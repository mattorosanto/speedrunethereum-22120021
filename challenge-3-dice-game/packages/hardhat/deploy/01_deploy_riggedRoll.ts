import { artifacts, deployScript } from "../rocketh/deploy.js";

export default deployScript(
  async env => {
    const diceGame = env.get("DiceGame");
    const diceGameAddress = diceGame.address;

    const riggedRoll = await env.deploy("RiggedRoll", {
      account: env.namedAccounts.deployer,
      artifact: artifacts.RiggedRoll,
      args: [diceGameAddress],
    });

    // Chủ sở hữu là ví dùng trên giao diện, đặt trong packages/hardhat/.env.
    // Để trống thì ví triển khai giữ quyền.
    const frontendAddress = process.env.FRONTEND_ADDRESS;
    if (frontendAddress) {
      await env.execute(riggedRoll, {
        functionName: "transferOwnership",
        args: [frontendAddress as `0x${string}`],
        account: env.namedAccounts.deployer,
      });
    }
  },
  { tags: ["RiggedRoll"] },
);
