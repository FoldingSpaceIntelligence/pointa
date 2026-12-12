import { writeFileSync } from "node:fs";
import { resolve } from "node:path";

const key = [
  0x50, 0x4f, 0x49, 0x4e, 0x54, 0x41, 0x2e, 0x57,
  0x53, 0x53, 0x2e, 0x56, 0x31, 0x2e, 0x32, 0x30,
];
const serverUrl = process.env.POINTAT_SERVER_URL?.trim() ?? "";

if (!serverUrl.startsWith("wss://")) {
  throw new Error("POINTAT_SERVER_URL must start with wss://");
}

const encoded = Buffer.from(
  Buffer.from(serverUrl, "utf8").map(
    (value, index) =>
      value ^ key[index % key.length] ^ ((index * 29) & 0xff),
  ),
).toString("hex");
const target = resolve(
  import.meta.dirname,
  "../Config/ServerSecrets.xcconfig",
);
writeFileSync(
  target,
  `POINTA_SERVER_URL_OBFUSCATED = ${encoded}\n`,
);
