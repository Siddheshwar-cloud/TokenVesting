# Token Vesting Contract

<div align="center">
  <a href="https://docs.soliditylang.org/en/v0.8.20/"><img src="https://img.shields.io/badge/Solidity-0.8.20-363636?style=for-the-badge&logo=solidity" alt="Solidity"></a>
  <a href="https://hardhat.org/"><img src="https://img.shields.io/badge/Hardhat-Framework-yellow?style=for-the-badge&logo=hardhat" alt="Hardhat"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge" alt="License"></a>
  <a href="https://hardhat.org/hardhat-network/docs"><img src="https://img.shields.io/badge/Network-Local-green?style=for-the-badge" alt="Network"></a>
  <a href="https://eips.ethereum.org/EIPS/eip-20"><img src="https://img.shields.io/badge/Standard-ERC20-purple?style=for-the-badge" alt="ERC20"></a>
  <a href="https://ethereum.org/"><img src="https://img.shields.io/badge/Ethereum-Blockchain-627EEA?style=for-the-badge&logo=ethereum" alt="Ethereum"></a>
</div>

<div align="center">
  <h3>Linear token vesting contract for scheduled token releases</h3>
  <p>Perfect for team tokens, advisor allocations, and long-term token distribution schedules</p>
  
  <br>
  
  <a href="#overview">Overview</a> •
  <a href="#features">Features</a> •
  <a href="#getting-started">Getting Started</a> •
  <a href="#deployment">Deployment</a> •
  <a href="#usage-examples">Usage</a> •
  <a href="#vesting-mechanism">Vesting</a> •
  <a href="#author">Author</a>
  
  <br><br>
  
  <img src="https://img.shields.io/github/last-commit/Siddheshwar-cloud/TokenVesting?style=flat-square" alt="Last Commit">
  <img src="https://img.shields.io/github/languages/code-size/Siddheshwar-cloud/TokenVesting?style=flat-square" alt="Code Size">
  <img src="https://img.shields.io/github/languages/top/Siddheshwar-cloud/TokenVesting?style=flat-square" alt="Top Language">
</div>

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Vesting Mechanism](#vesting-mechanism)
- [Architecture](#architecture)
- [Workflow](#workflow)
- [Getting Started](#getting-started)
- [Contract Details](#contract-details)
- [Deployment](#deployment)
- [Usage Examples](#usage-examples)
- [Use Cases](#use-cases)
- [Author](#author)

---

## Overview

TokenVesting implements a linear vesting schedule for ERC20 tokens. Tokens are locked at deployment and gradually become available over a specified duration. The beneficiary can claim unlocked tokens at any time, making it perfect for team allocations, advisor tokens, and structured token distribution.

### Key Highlights

- **Linear Vesting**: Tokens unlock gradually over time
- **Flexible Duration**: Custom vesting periods
- **Claim Anytime**: Beneficiary claims when ready
- **ERC20 Compatible**: Works with any ERC20 token
- **Transparent**: On-chain vesting schedule
- **Immutable**: Terms set at deployment

---

## Features

| Feature | Description |
|---------|-------------|
| **Linear Release** | Tokens unlock proportionally over time |
| **Custom Duration** | Set any vesting period (days, months, years) |
| **Delayed Start** | Optional cliff or future start date |
| **Partial Claims** | Claim unlocked tokens at any time |
| **Automatic Calculation** | Vested amount calculated automatically |
| **Immutable Schedule** | Cannot be changed after deployment |
| **Gas Efficient** | Minimal storage and computation |

---

## Vesting Mechanism

### How Linear Vesting Works

<div align="center">

```mermaid
gantt
    title Token Vesting Timeline (30 Days)
    dateFormat X
    axisFormat %d
    
    section Vesting
    0% Unlocked    :0, 1
    25% Unlocked   :7, 8
    50% Unlocked   :14, 15
    75% Unlocked   :21, 22
    100% Unlocked  :30, 31
```

</div>

### Vesting Formula

```solidity
if (current time < start time)
    vested = 0
else if (current time >= start time + duration)
    vested = total amount
else
    vested = (total amount × elapsed time) / duration
```

### Example: 1000 Tokens over 30 Days

| Day | Elapsed | Vested | Released | Available |
|-----|---------|--------|----------|-----------|
| 0 | 0% | 0 | 0 | 0 |
| 7 | 23% | 233 | 0 | 233 |
| 14 | 47% | 467 | 233 | 234 |
| 21 | 70% | 700 | 467 | 233 |
| 30 | 100% | 1000 | 700 | 300 |

---

## Architecture

<div align="center">

```mermaid
graph TB
    A[TokenVesting Contract] --> B[State Variables]
    B --> C[beneficiary]
    B --> D[token ERC20]
    B --> E[start time]
    B --> F[duration]
    B --> G[totalAmount]
    B --> H[released]
    
    A --> I[Functions]
    I --> J[vestedAmount view]
    I --> K[release]
    
    L[Beneficiary] -->|Calls| K
    K -->|Transfers| M[ERC20 Token]
    M -->|To| L
    
    style A fill:#4CAF50
    style B fill:#2196F3
    style L fill:#FF9800
```

</div>

### Contract Structure

```
TokenVesting
├── State Variables
│   ├── beneficiary (address)
│   ├── token (address)
│   ├── start (uint256)
│   ├── duration (uint256)
│   ├── totalAmount (uint256)
│   └── released (uint256)
├── Constructor
│   └── Sets immutable vesting parameters
├── Functions
│   ├── vestedAmount() view - Calculate unlocked tokens
│   └── release() - Claim vested tokens
└── Interface
    └── IERC20 - Minimal ERC20 interface
```

---

## Workflow

### Vesting Lifecycle

<div align="center">

```mermaid
sequenceDiagram
    participant Deployer
    participant Vesting
    participant Token
    participant Beneficiary
    
    Note over Deployer,Beneficiary: Setup Phase
    Deployer->>Vesting: Deploy(beneficiary, token, start, duration, total)
    Deployer->>Token: transfer(vesting, 1000 tokens)
    Note over Vesting: Tokens locked in contract
    
    Note over Deployer,Beneficiary: Day 7 - First Claim
    Beneficiary->>Vesting: vestedAmount()
    Vesting-->>Beneficiary: 233 tokens
    Beneficiary->>Vesting: release()
    Vesting->>Vesting: Calculate: 233 - 0 = 233
    Vesting->>Token: transfer(beneficiary, 233)
    Token->>Beneficiary: 233 tokens
    
    Note over Deployer,Beneficiary: Day 30 - Final Claim
    Beneficiary->>Vesting: vestedAmount()
    Vesting-->>Beneficiary: 1000 tokens
    Beneficiary->>Vesting: release()
    Vesting->>Vesting: Calculate: 1000 - 233 = 767
    Vesting->>Token: transfer(beneficiary, 767)
    Token->>Beneficiary: 767 tokens
```

</div>

### Release Process

<div align="center">

```mermaid
flowchart TD
    Start([Beneficiary Calls release]) --> A[Calculate vestedAmount]
    A --> B[Get current time]
    B --> C{Time < start?}
    
    C -->|Yes| D[vested = 0]
    C -->|No| E{Time >= start + duration?}
    
    E -->|Yes| F[vested = totalAmount]
    E -->|No| G[vested = totalAmount × elapsed / duration]
    
    D --> H[unreleased = vested - released]
    F --> H
    G --> H
    
    H --> I{unreleased > 0?}
    
    I -->|No| J[Revert: No tokens to release]
    I -->|Yes| K[released += unreleased]
    
    K --> L[Transfer unreleased to beneficiary]
    L --> M{Transfer success?}
    
    M -->|Yes| N([Complete])
    M -->|No| O[Revert: Transfer failed]
    
    style K fill:#4CAF50
    style L fill:#2196F3
    style J fill:#F44336
    style O fill:#F44336
```

</div>

---

## Getting Started

### Prerequisites

- Node.js v16+
- npm or yarn
- Git
- Hardhat
- ERC20 token deployed

### Installation

```bash
# Clone repository
git clone https://github.com/Siddheshwar-cloud/TokenVesting.git
cd TokenVesting

# Install dependencies
npm install
```

### Project Structure

```
TokenVesting/
├── contracts/
│   └── TokenVesting.sol
├── scripts/
│   └── deploy.js
├── hardhat.config.js
└── README.md
```

---

## Contract Details

### State Variables

```solidity
address public beneficiary;      // Who receives tokens
address public token;            // ERC20 token address
uint256 public start;            // Vesting start timestamp
uint256 public duration;         // Vesting duration in seconds
uint256 public totalAmount;      // Total tokens to vest
uint256 public released;         // Already released tokens
```

---

### Constructor

```solidity
constructor(
    address _beneficiary,
    address _token,
    uint256 _start,
    uint256 _duration,
    uint256 _totalAmount
)
```

**Parameters:**
- `_beneficiary`: Address that will receive vested tokens
- `_token`: ERC20 token contract address
- `_start`: Unix timestamp when vesting starts
- `_duration`: Vesting period in seconds
- `_totalAmount`: Total tokens to vest (with decimals)

**Requirements:**
- Beneficiary must not be zero address
- Token must not be zero address
- Duration must be > 0
- Total amount must be > 0

---

### Functions

#### vestedAmount()

```solidity
function vestedAmount() public view returns (uint256)
```

Calculates how many tokens have vested so far.

**Returns:** Amount of tokens that have vested (including already released)

**Formula:**
- Before start: 0
- After start + duration: totalAmount
- During vesting: (totalAmount × elapsed) / duration

**Example:**
```javascript
const vested = await vesting.vestedAmount();
console.log("Vested:", ethers.formatUnits(vested, 18));
```

---

#### release()

```solidity
function release() external
```

Transfers all vested but unreleased tokens to beneficiary.

**Requirements:**
- Must have unreleased tokens available

**Effects:**
- Calculates unreleased amount
- Updates `released` counter
- Transfers tokens to beneficiary

**Example:**
```javascript
await vesting.release();
console.log("Tokens claimed!");
```

---

## Deployment

### Local Network

```bash
# Terminal 1: Start node
npx hardhat node

# Terminal 2: Deploy
npx hardhat run scripts/deploy.js --network localhost
```

### Configuration

Update in `deploy.js`:

```javascript
// Your ERC20 token address
const tokenAddress = "0xYourTokenAddress";

// Who receives the vested tokens
const beneficiaryAddress = "0xBeneficiaryAddress";

// Start time (60 seconds from now)
const startTime = Math.floor(Date.now() / 1000) + 60;

// Duration (30 days in seconds)
const duration = 60 * 60 * 24 * 30;

// Total amount to vest (1000 tokens)
const totalAmount = ethers.parseUnits("1000", 18);
```

### Important: Fund the Contract

After deployment, transfer tokens to the vesting contract:

```javascript
await token.transfer(vestingContractAddress, totalAmount);
```

---

## Usage Examples

### Complete Vesting Setup

```javascript
const { ethers } = require("hardhat");

async function main() {
  const [deployer, beneficiary] = await ethers.getSigners();
  
  // Deploy mock ERC20 token
  const Token = await ethers.getContractFactory("ERC20Mock");
  const token = await Token.deploy("VestToken", "VEST", ethers.parseUnits("10000", 18));
  await token.waitForDeployment();
  
  console.log("Token deployed:", await token.getAddress());
  
  // Deploy vesting contract
  const startTime = Math.floor(Date.now() / 1000) + 60; // Start in 1 min
  const duration = 60 * 60 * 24 * 30; // 30 days
  const totalAmount = ethers.parseUnits("1000", 18);
  
  const Vesting = await ethers.getContractFactory("TokenVesting");
  const vesting = await Vesting.deploy(
    beneficiary.address,
    await token.getAddress(),
    startTime,
    duration,
    totalAmount
  );
  await vesting.waitForDeployment();
  
  console.log("Vesting deployed:", await vesting.getAddress());
  
  // Transfer tokens to vesting contract
  await token.transfer(await vesting.getAddress(), totalAmount);
  console.log("Tokens transferred to vesting contract");
  
  // Check vesting info
  console.log("\n=== Vesting Info ===");
  console.log("Beneficiary:", await vesting.beneficiary());
  console.log("Total Amount:", ethers.formatUnits(await vesting.totalAmount(), 18));
  console.log("Duration:", (await vesting.duration()).toString(), "seconds");
  console.log("Start:", new Date((await vesting.start()) * 1000));
}

main();
```

---

### Claim Vested Tokens

```javascript
async function claimTokens() {
  const vesting = await ethers.getContractAt("TokenVesting", "VESTING_ADDRESS");
  const [, beneficiary] = await ethers.getSigners();
  
  console.log("=== Claiming Vested Tokens ===\n");
  
  // Check vested amount
  const vested = await vesting.vestedAmount();
  console.log("Total Vested:", ethers.formatUnits(vested, 18));
  
  // Check already released
  const released = await vesting.released();
  console.log("Already Released:", ethers.formatUnits(released, 18));
  
  // Calculate available
  const available = vested - released;
  console.log("Available to Claim:", ethers.formatUnits(available, 18));
  
  if (available > 0) {
    // Claim tokens
    const tx = await vesting.connect(beneficiary).release();
    await tx.wait();
    console.log("\n✅ Tokens claimed successfully!");
  } else {
    console.log("\n❌ No tokens available to claim yet");
  }
}

claimTokens();
```

---

### Monitor Vesting Progress

```javascript
async function monitorVesting() {
  const vesting = await ethers.getContractAt("TokenVesting", "VESTING_ADDRESS");
  
  const start = await vesting.start();
  const duration = await vesting.duration();
  const totalAmount = await vesting.totalAmount();
  const released = await vesting.released();
  
  const now = Math.floor(Date.now() / 1000);
  const elapsed = now - Number(start);
  const remaining = Number(duration) - elapsed;
  
  console.log("=== Vesting Progress ===\n");
  
  if (now < Number(start)) {
    console.log("Status: Not Started");
    console.log("Starts in:", Math.floor((Number(start) - now) / 60), "minutes");
  } else if (elapsed >= Number(duration)) {
    console.log("Status: Fully Vested");
  } else {
    const progress = (elapsed / Number(duration)) * 100;
    console.log("Status: Vesting in Progress");
    console.log("Progress:", progress.toFixed(2) + "%");
    console.log("Time Remaining:", Math.floor(remaining / 86400), "days");
  }
  
  const vested = await vesting.vestedAmount();
  const available = vested - released;
  
  console.log("\nTotal Amount:", ethers.formatUnits(totalAmount, 18));
  console.log("Vested:", ethers.formatUnits(vested, 18));
  console.log("Released:", ethers.formatUnits(released, 18));
  console.log("Available:", ethers.formatUnits(available, 18));
}

monitorVesting();
```

---

### Calculate Future Vesting

```javascript
async function calculateFutureVesting() {
  const vesting = await ethers.getContractAt("TokenVesting", "VESTING_ADDRESS");
  
  const start = await vesting.start();
  const duration = await vesting.duration();
  const totalAmount = await vesting.totalAmount();
  
  console.log("=== Future Vesting Schedule ===\n");
  
  // Calculate vesting at different points
  const milestones = [7, 14, 21, 30]; // Days
  
  for (const days of milestones) {
    const futureTime = Number(start) + (days * 86400);
    const elapsed = futureTime - Number(start);
    
    let vested;
    if (elapsed >= Number(duration)) {
      vested = totalAmount;
    } else {
      vested = (totalAmount * BigInt(elapsed)) / duration;
    }
    
    const percentage = (Number(vested) / Number(totalAmount)) * 100;
    
    console.log(`Day ${days}:`);
    console.log(`  Vested: ${ethers.formatUnits(vested, 18)} (${percentage.toFixed(2)}%)`);
  }
}

calculateFutureVesting();
```

---

### Multi-Beneficiary Setup

```javascript
async function setupMultipleVesting() {
  const [deployer] = await ethers.getSigners();
  
  const token = await ethers.getContractAt("IERC20", "TOKEN_ADDRESS");
  const Vesting = await ethers.getContractFactory("TokenVesting");
  
  const beneficiaries = [
    { address: "0xBeneficiary1", amount: "5000", duration: 365 }, // 1 year
    { address: "0xBeneficiary2", amount: "3000", duration: 730 }, // 2 years
    { address: "0xBeneficiary3", amount: "2000", duration: 180 }  // 6 months
  ];
  
  const startTime = Math.floor(Date.now() / 1000) + 3600; // Start in 1 hour
  
  for (const ben of beneficiaries) {
    const amount = ethers.parseUnits(ben.amount, 18);
    const duration = ben.duration * 86400; // Convert days to seconds
    
    // Deploy vesting contract
    const vesting = await Vesting.deploy(
      ben.address,
      await token.getAddress(),
      startTime,
      duration,
      amount
    );
    await vesting.waitForDeployment();
    
    // Transfer tokens
    await token.transfer(await vesting.getAddress(), amount);
    
    console.log(`\nVesting for ${ben.address}:`);
    console.log(`  Contract: ${await vesting.getAddress()}`);
    console.log(`  Amount: ${ben.amount} tokens`);
    console.log(`  Duration: ${ben.duration} days`);
  }
}

setupMultipleVesting();
```

---

## Use Cases

### 1. Team Token Allocation

Lock team tokens with 1-2 year vesting to align long-term interests.

```javascript
// 2 year vesting for team member
const duration = 60 * 60 * 24 * 365 * 2; // 2 years
const amount = ethers.parseUnits("50000", 18);
```

---

### 2. Advisor Compensation

Vest advisor tokens over 12-18 months with optional cliff.

```javascript
// 18 month vesting starting in 3 months (cliff)
const startTime = Math.floor(Date.now() / 1000) + (90 * 86400);
const duration = 60 * 60 * 24 * 365 * 1.5; // 18 months
```

---

### 3. Early Investor Tokens

Lock early investor allocations with gradual release.

```javascript
// 3 year vesting for early investor
const duration = 60 * 60 * 24 * 365 * 3;
const amount = ethers.parseUnits("100000", 18);
```

---

### 4. Employee Stock Options

Implement employee token grants with standard vesting.

```javascript
// Standard 4-year vest with 1-year cliff
const startTime = Math.floor(Date.now() / 1000) + (365 * 86400); // 1 year cliff
const duration = 60 * 60 * 24 * 365 * 3; // Remaining 3 years
```

---

### 5. Strategic Partnership

Vest partnership tokens to ensure long-term commitment.

```javascript
// 2 year vesting for strategic partner
const duration = 60 * 60 * 24 * 365 * 2;
const amount = ethers.parseUnits("75000", 18);
```

---

## Vesting Schedule Examples

### Standard 4-Year Vest

```
Total: 40,000 tokens
Duration: 4 years (1,460 days)
Release: ~27.4 tokens per day

Year 1: 10,000 tokens
Year 2: 10,000 tokens
Year 3: 10,000 tokens
Year 4: 10,000 tokens
```

### 1-Year Cliff + 3-Year Vest

```
Total: 40,000 tokens
Cliff: 1 year (10,000 tokens)
Remaining: 3 years (30,000 tokens)
Release: ~82.2 tokens per day after cliff
```

---

## Security Features

### Immutable Parameters

All vesting terms are set at deployment and cannot be changed.

### Beneficiary Control

Only the beneficiary can claim tokens - no admin override.

### Accurate Calculation

Linear vesting formula ensures fair token distribution.

### ERC20 Safety

Uses minimal interface to reduce attack surface.

---

## Common Patterns

### Cliff Period

```javascript
// Start vesting 6 months in the future (cliff)
const startTime = Math.floor(Date.now() / 1000) + (180 * 86400);
```

### Immediate Start

```javascript
// Start vesting immediately
const startTime = Math.floor(Date.now() / 1000);
```

### Long-Term Vesting

```javascript
// 5 year vesting
const duration = 60 * 60 * 24 * 365 * 5;
```

---

## Troubleshooting

**"No tokens to release"**
- Not enough time has passed
- All vested tokens already claimed
- Check with `vestedAmount()` and `released`

**"Token transfer failed"**
- Vesting contract doesn't have enough tokens
- Token contract has transfer restrictions
- Check contract token balance

**Wrong vested amount**
- Verify start time is correct
- Check duration is in seconds
- Ensure current time > start time

---

## FAQ

**Q: Can vesting schedule be changed?**
A: No, all parameters are immutable after deployment.

**Q: Can beneficiary change?**
A: No, beneficiary is fixed at deployment.

**Q: What if beneficiary doesn't claim?**
A: Tokens remain in contract until claimed. No expiry.

**Q: Can partial claims be made?**
A: Yes, beneficiary can claim at any time. Unclaimed tokens remain vested.

**Q: What happens after full vesting?**
A: All tokens are available for claim immediately.

**Q: Can I have multiple vesting contracts?**
A: Yes, deploy separate contracts for each beneficiary.

---

## Technology Stack

| Technology | Version | Purpose |
|------------|---------|---------|
| Solidity | ^0.8.20 | Contract language |
| Hardhat | Latest | Development |
| Ethers.js | v6 | Interactions |
| Node.js | v16+ | Runtime |

---

## Author

<div align="center">
  
  <img src="https://img.shields.io/badge/Crafted%20with-❤️-red?style=for-the-badge" alt="Made with Love">
  <img src="https://img.shields.io/badge/Built%20by-Sidheshwar%20Yengudle-blue?style=for-the-badge" alt="Author">
  
</div>

<br>

<div align="center">
  <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=28&pause=1000&color=2E9EF7&center=true&vCenter=true&width=600&lines=Blockchain+Developer;Smart+Contract+Engineer;Tokenomics+Expert;Vesting+Specialist" alt="Typing SVG" />
</div>

<br>

<table align="center">
  <tr>
    <td align="center" width="200">
      <img src="https://img.icons8.com/fluency/96/000000/github.png" width="50" alt="GitHub"/>
      <br><strong>GitHub</strong>
      <br><a href="https://github.com/Siddheshwar-cloud">@Siddheshwar-cloud</a>
    </td>
    <td align="center" width="200">
      <img src="https://img.icons8.com/fluency/96/000000/linkedin.png" width="50" alt="LinkedIn"/>
      <br><strong>LinkedIn</strong>
      <br><a href="https://www.linkedin.com/in/sidheshwar-yengudle-113882241/">Connect</a>
    </td>
    <td align="center" width="200">
      <img src="https://img.icons8.com/fluency/96/000000/twitter.png" width="50" alt="Twitter"/>
      <br><strong>Twitter</strong>
      <br><a href="https://x.com/SYangudale">@SYangudale</a>
    </td>
  </tr>
</table>

<div align="center">
  
  <br>
  
  [![GitHub](https://img.shields.io/badge/GitHub-Siddheshwar--cloud-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Siddheshwar-cloud)
  [![LinkedIn](https://img.shields.io/badge/LinkedIn-Sidheshwar%20Yengudle-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/sidheshwar-yengudle-113882241/)
  [![Twitter](https://img.shields.io/badge/Twitter-@SYangudale-1DA1F2?style=for-the-badge&logo=twitter&logoColor=white)](https://x.com/SYangudale)

</div>

<div align="center">

### Skills & Expertise

<img src="https://skillicons.dev/icons?i=solidity,ethereum,nodejs,javascript,typescript,git,github,vscode&theme=dark" alt="Skills"/>

</div>

---

## Show Your Support

<div align="center">
  
[![GitHub Star](https://img.shields.io/github/stars/Siddheshwar-cloud/TokenVesting?style=social)](https://github.com/Siddheshwar-cloud/TokenVesting)

<a href="https://github.com/Siddheshwar-cloud/TokenVesting/stargazers">
  <img src="https://img.shields.io/badge/⭐_Star_This_Repository-100000?style=for-the-badge&logo=github&logoColor=white" alt="Star">
</a>

**Your star helps others discover token vesting solutions!**

</div>

<br>

### Repository Links

<div align="center">

[![View](https://img.shields.io/badge/View-Repository-black?style=for-the-badge&logo=github)](https://github.com/Siddheshwar-cloud/TokenVesting)
[![Fork](https://img.shields.io/badge/Fork-Repository-green?style=for-the-badge&logo=github)](https://github.com/Siddheshwar-cloud/TokenVesting/fork)
[![Issues](https://img.shields.io/badge/Report-Issues-red?style=for-the-badge&logo=github)](https://github.com/Siddheshwar-cloud/TokenVesting/issues)
[![PRs](https://img.shields.io/badge/Submit-PR-orange?style=for-the-badge&logo=github)](https://github.com/Siddheshwar-cloud/TokenVesting/pulls)

</div>

---

## Buy Me A Coffee

<div align="center">

If this project helped you, consider supporting my work!

<br>

### Crypto Donations

**Solana Wallet:**
```
G9LUNsQfMgcRqWS2X9mcNf4kNhRWoxcZZri3p2ay7Yaf
```

<a href="https://solscan.io/account/G9LUNsQfMgcRqWS2X9mcNf4kNhRWoxcZZri3p2ay7Yaf">
  <img src="https://img.shields.io/badge/Donate-Crypto-orange?style=for-the-badge&logo=solana" alt="Crypto">
</a>

<br><br>

### UPI Payment (India)

**UPI ID:** `shidheshoryangudale-2@okicici`

<br>

<a href="upi://pay?pa=shidheshoryangudale-2@okicici&pn=Sidheshwar%20Yengudle&cu=INR">
  <img src="https://img.shields.io/badge/Pay-UPI-green?style=for-the-badge&logo=googlepay" alt="UPI">
</a>

<br><br>

**Every contribution is appreciated!** 🙏

</div>

---

## Contributing

Ideas welcome:
- Add revocable vesting
- Implement multiple beneficiaries
- Create batch vesting deployment
- Add cliff periods separately
- Implement vesting pause mechanism

---

## License

MIT License

```
Copyright (c) 2026 Sidheshwar Yengudle
```

---

<div align="center">
  <p>Made with dedication to fair token distribution</p>
  
  <br>
  
  <a href="https://github.com/Siddheshwar-cloud/TokenVesting#token-vesting-contract">
    <img src="https://img.shields.io/badge/⏱️-Linear%20Vesting-4CAF50?style=for-the-badge" alt="Vesting">
  </a>
  <a href="https://github.com/Siddheshwar-cloud/TokenVesting#vesting-mechanism">
    <img src="https://img.shields.io/badge/🔒-Time%20Locked-2196F3?style=for-the-badge" alt="Locked">
  </a>
  <a href="https://github.com/Siddheshwar-cloud/TokenVesting#use-cases">
    <img src="https://img.shields.io/badge/💎-Team%20Tokens-FF9800?style=for-the-badge" alt="Team">
  </a>
  
  <br><br>
  
  **Fair Vesting, Aligned Incentives!**
  
  <br>
  
  <a href="https://github.com/Siddheshwar-cloud/TokenVesting#token-vesting-contract">
    <img src="https://img.shields.io/badge/⬆️_Back_to_Top-100000?style=for-the-badge&logo=github&logoColor=white" alt="Top">
  </a>
  
  <br><br>
  
  Made with ❤️ and ☕ by Sidheshwar Yengudle © 2026
  
  <br><br>
  
  <a href="https://github.com/Siddheshwar-cloud">
    <img src="https://img.shields.io/badge/More_Projects-Explore-blue?style=for-the-badge&logo=github" alt="More">
  </a>
  
</div>
