// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

/**
 * @title AdvancedNFT
 * @dev 带元数据的NFT铸造合约，支持白名单、铸造上限、价格设置、元数据更新等扩展功能
 * @author 自定义作者名
 */
contract MarchNFT is ERC721, ERC721URIStorage, Ownable, ReentrancyGuard {
    // 安全计数器：生成唯一TokenID
    using Counters for Counters.Counter;
    Counters.Counter private _tokenIdCounter;

    uint256 public immutable MAX_SUPPLY; // NFT总铸造上限
    uint256 public mintPrice; // 铸造单价
    uint256 public maxMintPerWallet; // 单钱包最大铸造数量

    mapping(address => bool) public whitelist; // 白名单地址
    mapping(address => uint256) public mintedPerWallet; // 单钱包已铸造数量

    event MintPriceUpdated(uint256 newPrice);
    event WhitelistAdded(address indexed user);
    event WhitelistRemoved(address indexed user);
    event NFTMinted(address indexed minter, uint256 indexed tokenId, string tokenURI);
    event TokenURIUpdated(uint256 indexed tokenId, string newURI);

    /**
     * @dev 构造函数初始化核心参数
     * @param name NFT名称
     * @param symbol NFT符号
     * @param _maxSupply 总铸造上限
     * @param _mintPrice 初始铸造价格（单位：wei）
     * @param _maxMintPerWallet 单钱包最大铸造数
     */
    constructor(
        string memory name,
        string memory symbol,
        uint256 _maxSupply,
        uint256 _mintPrice,
        uint256 _maxMintPerWallet
    ) ERC721(name, symbol) Ownable(msg.sender) {
        MAX_SUPPLY = _maxSupply;
        mintPrice = _mintPrice;
        maxMintPerWallet = _maxMintPerWallet;
    }

    /**
     * @dev 添加白名单（仅拥有者）
     * @param users 待添加的地址列表
     */
    function addToWhitelist(address[] calldata users) external onlyOwner {
        for (uint256 i = 0; i < users.length; i++) {
            require(users[i] != address(0), "Invalid address");
            whitelist[users[i]] = true;
            emit WhitelistAdded(users[i]);
        }
    }

    /**
     * @dev 移除白名单（仅拥有者）
     * @param user 待移除的地址
     */
    function removeFromWhitelist(address user) external onlyOwner {
        whitelist[user] = false;
        emit WhitelistRemoved(user);
    }

    /**
     * @dev 更新铸造价格（仅owner）
     * @param newPrice 新价格（单位：wei）
     */
    function updateMintPrice(uint256 newPrice) external onlyOwner {
        mintPrice = newPrice;
        emit MintPriceUpdated(newPrice);
    }

    /**
     * @dev 更新单钱包最大铸造数量（仅拥有者）
     * @param newMax 新的最大数量
     */
    function updateMaxMintPerWallet(uint256 newMax) external onlyOwner {
        maxMintPerWallet = newMax;
    }

    /**
     * @dev 白名单铸造（仅白名单用户，需支付铸造费）
     * @param tokenURI NFT元数据URI（IPFS链接）
     */
    function mintNFT(string calldata tokenURI) external payable nonReentrant {
        // 1. 基础校验
        require(_tokenIdCounter.current() < MAX_SUPPLY, "Max supply reached");
        require(whitelist[msg.sender], "Not in whitelist");
        require(mintedPerWallet[msg.sender] < maxMintPerWallet, "Exceed max mint per wallet");
        require(msg.value >= mintPrice, "Insufficient payment");

        // 2. 生成唯一TokenID
        uint256 tokenId = _tokenIdCounter.current();

        // 3. 安全铸造+设置元数据
        _safeMint(msg.sender, tokenId);
        _setTokenURI(tokenId, tokenURI);

        // 4. 更新状态
        _tokenIdCounter.increment();
        mintedPerWallet[msg.sender]++;

        emit NFTMinted(msg.sender, tokenId, tokenURI);
    }

    /**
     * @dev 拥有者免费铸造（用于团队预留/空投）
     * @param to 接收地址
     * @param tokenURI NFT元数据URI
     */
    function ownerMint(address to, string calldata tokenURI) external onlyOwner nonReentrant {
        require(_tokenIdCounter.current() < MAX_SUPPLY, "Max supply reached");
        require(to != address(0), "Invalid recipient");

        uint256 tokenId = _tokenIdCounter.current();
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, tokenURI);

        _tokenIdCounter.increment();
        emit NFTMinted(to, tokenId, tokenURI);
    }

    /**
     * @dev 更新NFT元数据（仅拥有者，用于修复错误URI）
     * @param tokenId NFT ID
     * @param newURI 新的元数据URI
     */
    function updateTokenURI(uint256 tokenId, string calldata newURI) external onlyOwner {
        // require(_exists(tokenId), "Token does not exist");
        _setTokenURI(tokenId, newURI);
        emit TokenURIUpdated(tokenId, newURI);
    }

    /**
     * @dev 提取合约内ETH（仅拥有者）
     */
    function withdrawFunds() external onlyOwner nonReentrant {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        (bool success, ) = payable(owner()).call{value: balance}("");
        require(success, "Withdrawal failed");
    }

    /**
     * @dev 查询已铸造总数
     */
    function totalSupply() external view returns (uint256) {
        return _tokenIdCounter.current();
    }

    /**
     * @dev 查询地址已铸造数量
     * @param user 目标地址
     */
    function getUserMintedCount(address user) external view returns (uint256) {
        return mintedPerWallet[user];
    }

    // ========== 重写必要函数（ERC721URIStorage要求） ==========
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
//0xc2280f8d4236A87F1248c52b73109C02427C2C10