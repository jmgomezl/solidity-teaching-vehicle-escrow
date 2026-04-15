import { network } from "hardhat";

const { ethers } = await network.connect();

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying con:", deployer.address);

  // 1. Deploy del token COP
  const COP = await ethers.getContractFactory("COPToken");
  const cop = await COP.deploy();
  await cop.waitForDeployment();
  console.log("COP Token:", cop.target);

  // 2. Deploy del escrow (pasando address del COP)
  const Escrow = await ethers.getContractFactory("VehicleEscrow");
  const escrow = await Escrow.deploy(cop.target);
  await escrow.waitForDeployment();
  console.log("VehicleEscrow:", escrow.target);
}

main().catch((e) => { console.error(e); process.exit(1); });
