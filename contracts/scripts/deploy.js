const hre = require("hardhat");

async function main() {
  await hre.run("compile");
  const Contract = await hre.ethers.getContractFactory("PrivacyEmail");
  const contract = await Contract.deploy();
  await contract.waitForDeployment();
  const addr = await contract.getAddress();
  console.log("PrivacyEmail deployed to:", addr);
}

main().catch((e) => { 
  console.error(e); 
  process.exit(1); 
});
