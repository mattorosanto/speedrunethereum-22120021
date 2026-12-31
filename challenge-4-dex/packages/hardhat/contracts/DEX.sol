// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// Sàn đổi ETH <-> BAL theo x * y = k, phí 0,3%.
contract DEX {
    error DexAlreadyInitialized();
    error TokenTransferFailed();
    error InvalidEthAmount();
    error InvalidTokenAmount();
    error InsufficientTokenBalance(uint256 available, uint256 required);
    error InsufficientTokenAllowance(uint256 available, uint256 required);
    error EthTransferFailed(address to, uint256 amount);
    error InsufficientLiquidity(uint256 available, uint256 required);

    event EthToTokenSwap(address swapper, uint256 tokenOutput, uint256 ethInput);
    event TokenToEthSwap(address swapper, uint256 tokensInput, uint256 ethOutput);
    event LiquidityProvided(address liquidityProvider, uint256 liquidityMinted, uint256 ethInput, uint256 tokensInput);
    event LiquidityRemoved(
        address liquidityRemover,
        uint256 liquidityWithdrawn,
        uint256 tokensOutput,
        uint256 ethOutput
    );

    IERC20 public immutable token;
    uint256 public totalLiquidity;
    mapping(address => uint256) public liquidity;

    constructor(address tokenAddr) {
        token = IERC20(tokenAddr);
    }

    /// Mở bể lần đầu. Tỷ lệ ETH : BAL gửi vào chính là giá ban đầu.
    function init(uint256 tokens) public payable returns (uint256 initialLiquidity) {
        if (totalLiquidity != 0) revert DexAlreadyInitialized();
        initialLiquidity = address(this).balance;
        totalLiquidity = initialLiquidity;
        liquidity[msg.sender] = initialLiquidity;
        if (!token.transferFrom(msg.sender, address(this), tokens)) revert TokenTransferFailed();
    }

    /// Số y nhận được khi đưa vào xInput, đã trừ phí 0,3% trên đầu vào.
    function price(uint256 xInput, uint256 xReserves, uint256 yReserves) public pure returns (uint256 yOutput) {
        uint256 xInputWithFee = xInput * 997;
        return (xInputWithFee * yReserves) / (xReserves * 1000 + xInputWithFee);
    }

    function getLiquidity(address lp) public view returns (uint256 lpLiquidity) {
        return liquidity[lp];
    }

    function ethToToken() public payable returns (uint256 tokenOutput) {
        if (msg.value == 0) revert InvalidEthAmount();
        // Số dư đã gồm msg.value nên phải trừ ra để có dự trữ trước giao dịch
        uint256 ethReserve = address(this).balance - msg.value;
        tokenOutput = price(msg.value, ethReserve, token.balanceOf(address(this)));

        if (!token.transfer(msg.sender, tokenOutput)) revert TokenTransferFailed();
        emit EthToTokenSwap(msg.sender, tokenOutput, msg.value);
    }

    function tokenToEth(uint256 tokenInput) public returns (uint256 ethOutput) {
        if (tokenInput == 0) revert InvalidTokenAmount();
        _checkTokens(tokenInput);
        ethOutput = price(tokenInput, token.balanceOf(address(this)), address(this).balance);

        if (!token.transferFrom(msg.sender, address(this), tokenInput)) revert TokenTransferFailed();
        _sendEth(ethOutput);
        emit TokenToEthSwap(msg.sender, tokenInput, ethOutput);
    }

    /// Góp thêm ETH và lượng BAL đúng tỷ lệ hiện tại, nhận phần sở hữu trong bể.
    function deposit() public payable returns (uint256 tokensDeposited) {
        if (msg.value == 0) revert InvalidEthAmount();
        uint256 ethReserve = address(this).balance - msg.value;
        tokensDeposited = (msg.value * token.balanceOf(address(this))) / ethReserve + 1;
        _checkTokens(tokensDeposited);

        uint256 minted = (msg.value * totalLiquidity) / ethReserve;
        liquidity[msg.sender] += minted;
        totalLiquidity += minted;

        if (!token.transferFrom(msg.sender, address(this), tokensDeposited)) revert TokenTransferFailed();
        emit LiquidityProvided(msg.sender, minted, msg.value, tokensDeposited);
    }

    /// Rút phần sở hữu. Chuyển token trước, gửi ETH sau cùng: nếu gửi ETH trước, contract nhận tiền
    /// có thể gọi lại lúc bể đã mất ETH nhưng chưa mất token và mua token với giá sai.
    function withdraw(uint256 amount) public returns (uint256 ethAmount, uint256 tokenAmount) {
        uint256 available = liquidity[msg.sender];
        if (available < amount) revert InsufficientLiquidity(available, amount);
        ethAmount = (amount * address(this).balance) / totalLiquidity;
        tokenAmount = (amount * token.balanceOf(address(this))) / totalLiquidity;

        liquidity[msg.sender] = available - amount;
        totalLiquidity -= amount;

        if (!token.transfer(msg.sender, tokenAmount)) revert TokenTransferFailed();
        _sendEth(ethAmount);
        emit LiquidityRemoved(msg.sender, amount, tokenAmount, ethAmount);
    }

    function _checkTokens(uint256 required) internal view {
        uint256 balance = token.balanceOf(msg.sender);
        if (balance < required) revert InsufficientTokenBalance(balance, required);
        uint256 allowed = token.allowance(msg.sender, address(this));
        if (allowed < required) revert InsufficientTokenAllowance(allowed, required);
    }

    function _sendEth(uint256 amount) internal {
        (bool sent, ) = msg.sender.call{ value: amount }("");
        if (!sent) revert EthTransferFailed(msg.sender, amount);
    }
}
