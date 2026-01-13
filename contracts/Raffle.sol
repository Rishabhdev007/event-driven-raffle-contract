// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract Raffle {
    uint256 public immutable entryFee;
    address payable[] public players;
    address public lastWinner;

    event RaffleEntered(address indexed player);
    event WinnerPicked(address indexed winner, uint256 prize);

    constructor(uint256 _entryFee) {
        entryFee = _entryFee;
    }

    function enterRaffle() external payable {
        require(msg.value >= entryFee, "Not enough ETH to enter");
        players.push(payable(msg.sender));
        emit RaffleEntered(msg.sender);
    }

    function pickWinner() external {
        require(players.length > 0, "No players");

        uint256 randomIndex =
            uint256(
                keccak256(
                    abi.encodePacked(block.timestamp, block.prevrandao, players.length)
                )
            ) % players.length;

        address payable winner = players[randomIndex];
        uint256 prize = address(this).balance;

        players = [];
        lastWinner = winner;

        (bool success, ) = winner.call{value: prize}("");
        require(success, "Transfer failed");

        emit WinnerPicked(winner, prize);
    }

    function getPlayersCount() external view returns (uint256) {
        return players.length;
    }
}
