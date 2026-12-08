import { createHmac, randomBytes } from 'crypto';

const BASE32_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

export function generateTotpSecret(length = 20): string {
  const bytes = randomBytes(length);
  let secret = '';
  let buffer = 0;
  let bitsLeft = 0;

  for (let i = 0; i < bytes.length; i++) {
    buffer = (buffer << 8) | bytes[i];
    bitsLeft += 8;
    while (bitsLeft >= 5) {
      bitsLeft -= 5;
      secret += BASE32_ALPHABET[(buffer >> bitsLeft) & 31];
    }
  }

  return secret;
}

export function generateTotpUri(
  secret: string,
  accountEmail: string,
  issuer = 'Swiss Science School',
): string {
  const encodedEmail = encodeURIComponent(accountEmail);
  const encodedIssuer = encodeURIComponent(issuer);
  return `otpauth://totp/${encodedIssuer}:${encodedEmail}?secret=${secret}&issuer=${encodedIssuer}&algorithm=SHA1&digits=6&period=30`;
}

export function verifyTotpToken(
  secret: string,
  token: string,
  window = 1,
  timeStepMs = 30000,
): boolean {
  if (!secret || !token || !/^\d{6}$/.test(token.trim())) {
    return false;
  }

  const cleanToken = token.trim();
  const currentStep = Math.floor(Date.now() / timeStepMs);

  for (let errorWindow = -window; errorWindow <= window; errorWindow++) {
    const expectedToken = computeTotp(secret, currentStep + errorWindow);
    if (expectedToken === cleanToken) {
      return true;
    }
  }

  return false;
}

function computeTotp(secret: string, timeStep: number): string {
  const key = base32Decode(secret);
  const buffer = Buffer.alloc(8);

  // Write 64-bit integer counter in big-endian format
  let step = timeStep;
  for (let i = 7; i >= 0; i--) {
    buffer[i] = step & 0xff;
    step = Math.floor(step / 256);
  }

  const hmac = createHmac('sha1', key).update(buffer).digest();
  const offset = hmac[hmac.length - 1] & 0x0f;
  const binary =
    ((hmac[offset] & 0x7f) << 24) |
    ((hmac[offset + 1] & 0xff) << 16) |
    ((hmac[offset + 2] & 0xff) << 8) |
    (hmac[offset + 3] & 0xff);

  const otp = (binary % 1000000).toString().padStart(6, '0');
  return otp;
}

function base32Decode(base32Str: string): Buffer {
  const clean = base32Str.toUpperCase().replace(/[^A-Z2-7]/g, '');
  let bits = 0;
  let value = 0;
  const bytes: number[] = [];

  for (let i = 0; i < clean.length; i++) {
    const charIndex = BASE32_ALPHABET.indexOf(clean[i]);
    if (charIndex === -1) continue;
    value = (value << 5) | charIndex;
    bits += 5;

    if (bits >= 8) {
      bits -= 8;
      bytes.push((value >> bits) & 0xff);
    }
  }

  return Buffer.from(bytes);
}
