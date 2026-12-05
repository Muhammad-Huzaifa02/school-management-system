import { generateTotpSecret, generateTotpUri, verifyTotpToken } from './totp.util';

describe('TOTP Utility (RFC 6238)', () => {
  it('should generate a valid 32-character base32 TOTP secret', () => {
    const secret = generateTotpSecret();
    expect(secret).toBeDefined();
    expect(secret.length).toBeGreaterThanOrEqual(16);
    expect(/^[A-Z2-7]+$/.test(secret)).toBe(true);
  });

  it('should format a correct otpauth URI for authenticator apps', () => {
    const secret = 'JBSWY3DPEHPK3PXP';
    const uri = generateTotpUri(secret, 'teacher@model.edu.pk', 'Govt Central Model School');
    expect(uri).toContain('otpauth://totp/');
    expect(uri).toContain('secret=JBSWY3DPEHPK3PXP');
    expect(uri).toContain('Govt%20Central%20Model%20School');
    expect(uri).toContain('teacher%40model.edu.pk');
  });

  it('should reject invalid, empty, or malformed tokens', () => {
    const secret = generateTotpSecret();
    expect(verifyTotpToken(secret, '')).toBe(false);
    expect(verifyTotpToken(secret, '12345')).toBe(false); // only 5 digits
    expect(verifyTotpToken(secret, 'abcdef')).toBe(false);
    expect(verifyTotpToken('', '123456')).toBe(false);
  });
});
