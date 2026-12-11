import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { verifyBundleOffline } from "@tatastu/mark/verify/offline";

const [filePath, bundlePath] = process.argv.slice(2);
if (!filePath || !bundlePath) {
  console.error("Usage: node examples/verify-offline.mjs <file> <bundle.json>");
  process.exit(1);
}

const fileHash = createHash("sha256").update(readFileSync(filePath)).digest("hex");
const bundle = JSON.parse(readFileSync(bundlePath, "utf8"));
const result = await verifyBundleOffline(bundle, { expectedContentHash: fileHash });
console.log(JSON.stringify(result, null, 2));
if (!result.valid) process.exit(1);
