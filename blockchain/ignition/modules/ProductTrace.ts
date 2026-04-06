import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("ProductTraceModule", (m) => {
  const productTrace = m.contract("ProductTrace");

  return { productTrace };
});
