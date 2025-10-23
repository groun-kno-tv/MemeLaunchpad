// scripts/deploy.js
async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);
  const MemeToken = await ethers.getContractFactory("MemeToken");
  const token = await MemeToken.deploy(ethers.utils.parseUnits("1000000", 18));
  await token.deployed();
  console.log("MemeToken deployed at:", token.address);

  const Launchpad = await ethers.getContractFactory("Launchpad");
  const now = Math.floor(Date.now()/1000);
  const launch = await Launchpad.deploy(token.address, ethers.utils.parseUnits("0.001", 18), now, now + 3600*24, ethers.utils.parseEther("10"), ethers.utils.parseEther("1"));
  await launch.deployed();
  console.log("Launchpad deployed at:", launch.address);
}

main().catch(console.error);
