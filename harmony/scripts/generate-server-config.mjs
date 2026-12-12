import { readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

const key = [
  0x50, 0x4f, 0x49, 0x4e, 0x54, 0x41, 0x2e, 0x57,
  0x53, 0x53, 0x2e, 0x56, 0x31, 0x2e, 0x32, 0x30,
];
const configPath = resolve(
  import.meta.dirname,
  '../entry/src/main/ets/config/BuiltinServerUrl.ets',
);
const clear = process.argv.includes('--clear');
const serverUrl = process.env.POINTAT_SERVER_URL?.trim() ?? '';

if (!clear && serverUrl.length > 0 && !serverUrl.startsWith('wss://')) {
  throw new Error('POINTAT_SERVER_URL must start with wss://');
}

const sourceBytes = Buffer.from(clear ? '' : serverUrl, 'utf8');
const encoded = Buffer.from(
  sourceBytes.map((value, index) => value ^ key[index % key.length] ^ ((index * 29) & 0xff)),
).toString('base64');
const template = readFileSync(configPath, 'utf8');
const generated = template.replace(
  /const ENCODED_SERVER_URL = '[^']*';/,
  `const ENCODED_SERVER_URL = '${encoded}';`,
);
writeFileSync(configPath, generated);
