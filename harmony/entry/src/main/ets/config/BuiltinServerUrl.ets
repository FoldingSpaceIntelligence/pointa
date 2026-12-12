import { util } from '@kit.ArkTS';

const ENCODED_SERVER_URL = '';
const KEY: number[] = [
  0x50, 0x4f, 0x49, 0x4e, 0x54, 0x41, 0x2e, 0x57,
  0x53, 0x53, 0x2e, 0x56, 0x31, 0x2e, 0x32, 0x30
];

function decodeServerUrl(encoded: string): string {
  if (encoded.length === 0) {
    return '';
  }
  const encodedBytes = new util.Base64Helper().decodeSync(encoded, util.Type.BASIC);
  const decodedBytes = new Uint8Array(encodedBytes.length);
  for (let index = 0; index < encodedBytes.length; index++) {
    decodedBytes[index] = encodedBytes[index] ^ KEY[index % KEY.length] ^ ((index * 29) & 0xff);
  }
  return util.TextDecoder.create('utf-8').decodeToString(decodedBytes).trim();
}

export const BUILTIN_SERVER_URL: string = decodeServerUrl(ENCODED_SERVER_URL);
