pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    /////////////////
    /// Errors //////
    /////////////////

    error InvalidEthAmount();
    error InsufficientVendorTokenBalance(uint256 available, uint256 required);
    error EthTransferFailed(address to, uint256 amount);
    error InvalidTokenAmount();
    error InsufficientVendorEthBalance(uint256 available, uint256 required);
    error TokenTransferFailed();

    //////////////////////
    /// State Variables //
    //////////////////////

    YourToken public immutable yourToken;
    uint256 public constant tokensPerEth = 100;

    ////////////////
    /// Events /////
    ////////////////

    event BuyTokens(address indexed buyer, uint256 amountOfETH, uint256 amountOfTokens);
    event SellTokens(address indexed seller, uint256 amountOfTokens, uint256 amountOfETH);

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    /// ETH và token cùng có 18 chữ số thập phân nên chỉ cần nhân với tỷ giá.
    function buyTokens() external payable {
        if (msg.value == 0) revert InvalidEthAmount();

        uint256 amountOfTokens = msg.value * tokensPerEth;
        uint256 available = yourToken.balanceOf(address(this));
        if (available < amountOfTokens) revert InsufficientVendorTokenBalance(available, amountOfTokens);

        if (!yourToken.transfer(msg.sender, amountOfTokens)) revert TokenTransferFailed();
        emit BuyTokens(msg.sender, msg.value, amountOfTokens);
    }

    function withdraw() public onlyOwner {
        uint256 amount = address(this).balance;
        (bool sent, ) = owner().call{ value: amount }("");
        if (!sent) revert EthTransferFailed(owner(), amount);
    }

    /// Người bán phải approve cho Vendor trước.
    function sellTokens(uint256 amount) public {
        if (amount == 0) revert InvalidTokenAmount();

        uint256 amountOfETH = amount / tokensPerEth;
        uint256 available = address(this).balance;
        if (available < amountOfETH) revert InsufficientVendorEthBalance(available, amountOfETH);

        // Thu token xong mới trả ETH
        if (!yourToken.transferFrom(msg.sender, address(this), amount)) revert TokenTransferFailed();
        (bool sent, ) = msg.sender.call{ value: amountOfETH }("");
        if (!sent) revert EthTransferFailed(msg.sender, amountOfETH);

        emit SellTokens(msg.sender, amount, amountOfETH);
    }
}
