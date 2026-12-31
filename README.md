# SpeedRunEthereum, challenge 0 đến 5

Lab 03, phần cá nhân. Môn Blockchain và ứng dụng (CQ2023/22).
Huỳnh Thái Bảo, MSSV 22120021.

| Challenge | Thư mục | Contract đã viết | Kiểm thử của trang |
|---|---|---|---|
| 0. Tokenization | [challenge-0-tokenization](challenge-0-tokenization) | có sẵn, dùng để làm quen công cụ | 3 qua |
| 1. Crowdfunding | [challenge-1-crowdfunding](challenge-1-crowdfunding) | [CrowdFund.sol](challenge-1-crowdfunding/packages/hardhat/contracts/CrowdFund.sol) | 13 qua |
| 2. Token Vendor | [challenge-2-token-vendor](challenge-2-token-vendor) | [YourToken.sol](challenge-2-token-vendor/packages/hardhat/contracts/YourToken.sol), [Vendor.sol](challenge-2-token-vendor/packages/hardhat/contracts/Vendor.sol) | 13 qua |
| 3. Dice Game | [challenge-3-dice-game](challenge-3-dice-game) | [RiggedRoll.sol](challenge-3-dice-game/packages/hardhat/contracts/RiggedRoll.sol) | 8 qua |
| 4. Build a DEX | [challenge-4-dex](challenge-4-dex) | [DEX.sol](challenge-4-dex/packages/hardhat/contracts/DEX.sol) | 12 qua |
| 5. Oracles | [challenge-5-oracles](challenge-5-oracles) | [WhitelistOracle.sol](challenge-5-oracles/packages/hardhat/contracts/00_Whitelist/WhitelistOracle.sol), [StakingOracle.sol](challenge-5-oracles/packages/hardhat/contracts/01_Staking/StakingOracle.sol), [OptimisticOracle.sol](challenge-5-oracles/packages/hardhat/contracts/02_Optimistic/OptimisticOracle.sol) | 81 qua |

Khung dự án (giao diện, script, bộ kiểm thử) do `create-eth` 3.0.2 của Scaffold-ETH 2 tạo ra.
Phần làm thêm là các contract ở cột thứ ba, script triển khai và phần giao diện mà đề yêu cầu bật lên.

## Chạy kiểm thử

Cần Node.js từ 22.13. Mỗi thư mục là một dự án riêng, ví dụ:

```
cd challenge-4-dex
node .yarn/releases/yarn-4.18.1.cjs install
node .yarn/releases/yarn-4.18.1.cjs test
```

## Chạy giao diện trên máy

Đổi `chains.sepolia` thành `chains.hardhat` trong `packages/nextjs/scaffold.config.ts`, rồi mở ba cửa sổ:
`yarn chain`, `yarn deploy`, `yarn start`.

## Vài điểm đáng chú ý

- **Crowdfunding**: xóa số dư trước khi hoàn ETH; `notCompleted` áp dụng cho cả góp tiền để ETH gửi muộn không bị kẹt.
- **Dice Game**: `blockhash`, địa chỉ và `nonce` đều công khai nên `RiggedRoll` tính trước được kết quả trong cùng giao dịch.
- **DEX**: `withdraw` chuyển token trước, gửi ETH sau cùng. Nếu làm ngược lại, contract nhận ETH có thể gọi lại lúc bể đang lệch.
- **Staking Oracle**: trung vị tính trên bản sao trong bộ nhớ, vì thứ tự báo giá trong storage được dùng khi phạt.

## Bài đã submit

Hồ sơ: https://speedrunethereum.com/builders/0xFc9B0D8BDD47775a0A0439104BCb9487737bccc2

| Challenge | Demo | Contract |
|---|---|---|
| 0. Tokenization | [Vercel](https://sre-22120021-challenge-0-tokenizati.vercel.app) | [Etherscan](https://sepolia.etherscan.io/address/0x34663f22d045a9962c5fa9ea9cc63073b24c3902) |
| 1. Crowdfunding | [Vercel](https://sre-22120021-challenge-1-crowdfundi.vercel.app) | [Etherscan](https://sepolia.etherscan.io/address/0x79e223680d0275fb56fbd420a2ce0d58bf520c29) |
| 2. Token Vendor | [Vercel](https://sre-22120021-challenge-2-token-vend.vercel.app) | [Etherscan](https://sepolia.etherscan.io/address/0x65bc3cddc052e1363e4b5fb8b34fb3bcc46739a1) |
| 3. Dice Game | [Vercel](https://sre-22120021-challenge-3-dice-game.vercel.app) | [Etherscan](https://sepolia.etherscan.io/address/0xe7cbe7b99f09b2ed0df5a62a59f2c22dda622c5e) |
| 4. Build a DEX | [Vercel](https://sre-22120021-challenge-4-dex.vercel.app) | [Etherscan](https://sepolia.etherscan.io/address/0x7462fdfbe6ab5410a261ad53c8bb060eb5db0a3b) |
| 5. Oracles | [Vercel](https://sre-22120021-challenge-5-oracles.vercel.app) | [Etherscan](https://sepolia.etherscan.io/address/0x3aff734a8911aae335499777e5d4094bb2d43874) |

## Triển khai lên Sepolia

Cả sáu bài đã có trên Sepolia, địa chỉ từng contract ở [dia-chi-contract.md](dia-chi-contract.md).

- `trien-khai.ps1` chạy lần lượt các bước. Khóa ví nằm trong kho mã hóa của Hardhat ở ngoài repo này.
- `trien-khai-not.mts` chạy nốt những bài chưa có trên Sepolia.
- `xac-minh.mjs` đăng mã nguồn contract lên Sourcify.
