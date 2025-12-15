// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";


contract ERC20VoteSystem is Ownable, ReentrancyGuard {
    IERC20 public immutable marchToken;

    struct Candidate {
        string name;    // 候选人名称
        uint256 voteCount; // 票数
        bool exists;    // 是否存在
    }

    // 候选人列表（ID => 候选人）
    mapping(uint256 => Candidate) public candidates;
    // 已投票地址（地址 => 是否投票）
    mapping(address => bool) public hasVoted;
    // 候选人ID自增器
    uint256 public nextCandidateId;
    // 投票期状态
    bool public votingActive;
    // 投票开始/结束时间
    uint256 public votingStartTime;
    uint256 public votingEndTime;

    // 事件定义
    event CandidateAdded(uint256 indexed candidateId, string name);
    event Voted(address indexed voter, uint256 indexed candidateId);
    event VotingStarted(uint256 startTime, uint256 endTime);
    event VotingEnded(uint256 endTime);

    // 错误定义
    error NoTokenBalance();
    error AlreadyVoted();
    error VotingNotActive();
    error VotingExpired();
    error CandidateDoesNotExist();
    error EmptyCandidateName();
    error VotingAlreadyActive();
    error VotingNotExpired();

    /**
     * @dev 构造函数：绑定MarchToken合约地址
     * @param _marchTokenAddress MarchToken合约地址
     */
    constructor(address _marchTokenAddress) Ownable(msg.sender) {
        marchToken = IERC20(_marchTokenAddress);
        votingActive = false;
        nextCandidateId = 1; // 候选人ID从1开始
    }

    /**
     * @dev 添加候选人（仅Owner可操作，投票期内不可添加）
     * @param _name 候选人名称
     */
    function addCandidate(string calldata _name) external onlyOwner {
        if (votingActive) revert VotingAlreadyActive();
        if (bytes(_name).length == 0) revert EmptyCandidateName();

        candidates[nextCandidateId] = Candidate({
            name: _name,
            voteCount: 0,
            exists: true
        });

        emit CandidateAdded(nextCandidateId, _name);
        nextCandidateId++;
    }

    /**
     * @dev 启动投票期（仅Owner可操作）
     * @param _duration 投票持续时间（秒）
     */
    function startVoting(uint256 _duration) external onlyOwner {
        if (votingActive) revert VotingAlreadyActive();
        if (nextCandidateId < 3) revert("Error! At least 2 candidaters"); // 强制至少2个候选人

        votingActive = true;
        votingStartTime = block.timestamp;
        votingEndTime = block.timestamp + _duration;

        emit VotingStarted(votingStartTime, votingEndTime);
    }

    /**
     * @dev 结束投票期（仅Owner可操作，投票期结束后才可结束）
     */
    function endVoting() external onlyOwner {
        if (!votingActive) revert VotingNotActive();
        if (block.timestamp < votingEndTime) revert VotingNotExpired();

        votingActive = false;
        emit VotingEnded(block.timestamp);
    }

    /**
     * @dev 核心投票功能（持币地址可调用，单地址仅一次）
     * @param _candidateId 候选人ID
     */
    function vote(uint256 _candidateId) external nonReentrant {
        // 1. 检查投票期状态
        if (!votingActive) revert VotingNotActive();
        if (block.timestamp > votingEndTime) revert VotingExpired();

        // 2. 检查用户是否持币
        uint256 balance = marchToken.balanceOf(msg.sender);
        if (balance == 0) revert NoTokenBalance();

        // 3. 检查是否已投票
        if (hasVoted[msg.sender]) revert AlreadyVoted();

        // 4. 检查候选人是否存在
        if (!candidates[_candidateId].exists) revert CandidateDoesNotExist();

        // 5. 记录投票
        hasVoted[msg.sender] = true;
        candidates[_candidateId].voteCount++;

        emit Voted(msg.sender, _candidateId);
    }

    /**
     * @dev 查询单个候选人详情
     * @param _candidateId 候选人ID
     * @return name 名称
     * @return voteCount 票数
     */
    function getCandidateDetails(uint256 _candidateId) external view returns (string memory name, uint256 voteCount) {
        if (!candidates[_candidateId].exists) revert CandidateDoesNotExist();
        Candidate memory candidate = candidates[_candidateId];
        return (candidate.name, candidate.voteCount);
    }

    /**
     * @dev 查询所有候选人列表（前N个，避免gas超限）
     * @param _limit 查询数量（建议≤100）
     * @return ids 候选人ID数组
     * @return names 名称数组
     * @return voteCounts 票数数组
     */
    function getAllCandidates(uint256 _limit) external view returns (uint256[] memory ids, string[] memory names, uint256[] memory voteCounts) {
        uint256 count = _limit > nextCandidateId - 1 ? nextCandidateId - 1 : _limit;
        ids = new uint256[](count);
        names = new string[](count);
        voteCounts = new uint256[](count);

        for (uint256 i = 1; i <= count; i++) {
            if (candidates[i].exists) {
                ids[i - 1] = i;
                names[i - 1] = candidates[i].name;
                voteCounts[i - 1] = candidates[i].voteCount;
            }
        }
        return (ids, names, voteCounts);
    }

    /**
     * @dev 查询投票结果（返回得票最高的候选人）
     * @return winnerId 获胜者ID
     * @return winnerName 获胜者名称
     * @return maxVotes 最高票数
     */
    function getVotingResult() external view returns (uint256 winnerId, string memory winnerName, uint256 maxVotes) {
        if (votingActive) revert VotingNotActive();

        maxVotes = 0;
        winnerId = 0;

        for (uint256 i = 1; i < nextCandidateId; i++) {
            if (candidates[i].exists && candidates[i].voteCount > maxVotes) {
                maxVotes = candidates[i].voteCount;
                winnerId = i;
                winnerName = candidates[i].name;
            }
        }

        // 无候选人/无投票的情况
        if (winnerId == 0) {
            return (0, "Do not have winner", 0);
        }
        return (winnerId, winnerName, maxVotes);
    }

    /**
     * @dev 重置投票系统（仅Owner可操作，用于下一轮投票）
     */
    function resetVoting() external onlyOwner {
        if (votingActive) revert VotingNotActive();

        // 清空候选人
        for (uint256 i = 1; i < nextCandidateId; i++) {
            delete candidates[i];
        }
        // 清空已投票记录
        // 注：映射无法批量删除，生产环境可改用投票轮次设计，此处简化为仅重置ID
        nextCandidateId = 1;
        votingStartTime = 0;
        votingEndTime = 0;
    }
}
//0x17A541Cd3d5C956cE403D298b1A9ECF658650254