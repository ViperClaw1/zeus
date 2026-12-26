/** SMS texts (spec notifications). Language comes from the app (`OtpRequest.language`), default ru. */
export const SMS_LANGUAGES = ['ru', 'kk'] as const;
export type SmsLanguage = (typeof SMS_LANGUAGES)[number];

const OTP: Record<SmsLanguage, (code: string) => string> = {
  ru: (code) => `ZEUS: код входа ${code}`,
  kk: (code) => `ZEUS: кіру коды ${code}`,
};

export const otpText = (language: SmsLanguage, code: string): string => OTP[language](code);
