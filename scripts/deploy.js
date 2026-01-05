const hre = require("hardhat");
async function main() {
    const [deployer] = await hre.ethers.getSigners();
    console.log("Deploying contracts with the account:", deployer.address);

    // configuration
    const tokenAddress = "0xCF0a58C8E66E2D1f656DC1Cffa69FDb0f0871c7B";
    const beneficiaryAddress = "0xCEA09f1DCA24ba4bC916aa4bab5E12Dfa2950188";

    const startTime = Math.floor(Date.now() / 1000) + 60;
    const duration = 60 * 60 * 24 * 30; //30 days vesting

    const totalAmount = hre.ethers.parseUnits("1000.0", 18);


    // deploy TokenVesting contract
    const TokenVesting = await hre.ethers.getContractFactory("TokenVesting");

    const vesting = await TokenVesting.deploy(
        beneficiaryAddress,
        tokenAddress,
        startTime,
        duration,
        totalAmount
    );
    await vesting.waitForDeployment();

    console.log("TokenVesting deployed to:", await vesting.getAddress());

}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});