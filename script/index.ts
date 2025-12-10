import { createPublicClient, createWalletClient, encodeFunctionData, http, parseAbi, parseEther } from "viem";
import { privateKeyToAccount } from "viem/accounts";
import { sepolia } from "viem/chains";
import "dotenv/config";

const LOGIC_ADDRESS = "0xd30bcdb6abb2ad4040045e84a726ee58226f92cc";
const MY_ACCOUNT = privateKeyToAccount(process.env.PRIVATE_KEY! as `0x${string}`);

async function main() {
  const publicClient = createPublicClient({
    chain: sepolia,
    transport: http(process.env.SEPOLIA_RPC_URL),
  });

  const walletClient = createWalletClient({
    account: MY_ACCOUNT,
    chain: sepolia,
    transport: http(process.env.SEPOLIA_RPC_URL),
  });

  // === ABI for function will be called ===
  const abi = parseAbi(["function initialize(address _owner)", "function execute((address to,uint256 value,bytes data)[] calls)"]);

  // === DELEGATE LOGIC CONTRACT TO EOA ===
  const authorizationForInit = await walletClient.signAuthorization({
    contractAddress: LOGIC_ADDRESS,
    executor: "self",
  });
  // === INIT ACCOUNT WITH DELEGATED CONTRACT - TRUST NEED ONE TIME ===
  const initCalldata = encodeFunctionData({
    abi,
    functionName: "initialize",
    args: [MY_ACCOUNT.address],
  });
  const initTxHash = await walletClient.sendTransaction({
    to: MY_ACCOUNT.address,
    data: initCalldata,
    authorizationList: [authorizationForInit],
  });
  const initReceipt = await publicClient.waitForTransactionReceipt({ hash: initTxHash });
  console.log("Initialized:", initReceipt);

    // === DELEGATE LOGIC CONTRACT TO EOA ===
  const authorizationForExecute = await walletClient.signAuthorization({
    contractAddress: LOGIC_ADDRESS,
    executor: "self",
  });
  // === BATCH EXECUTION ===
  const execCalldata = encodeFunctionData({
    abi,
    functionName: "execute",
    args: [
      [
        {
          to: "0x828e4c8e2d006c3653faf887b9444e9d219ce174",
          value: parseEther("0.1"),
          data: "0x",
        },
      ],
    ],
  });
  const execTxHash = await walletClient.sendTransaction({
    to: MY_ACCOUNT.address,
    data: execCalldata,
    authorizationList: [authorizationForExecute],
  });
  const executeReceipt = await publicClient.waitForTransactionReceipt({ hash: execTxHash });
  console.log("Execute:", executeReceipt);
}

main().catch(console.error);
