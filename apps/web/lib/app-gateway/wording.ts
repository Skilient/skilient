/**
 * What the app shows when a sign-in route refuses: web's own words for the same case (lib/actions/auth.ts and, for
 * Google, the sign-in page). tests/unit/app-gateway-wording.test.ts fails when a sentence here is no longer in those
 * files, so a change there is copied here.
 */
export const UNAVAILABLE = "Something went wrong on our side. Try again in a minute.";
export const SESSION_ENDED = "Your session expired. Sign in again to continue.";

const BREACHED = "This password has appeared in a data breach. Choose a different one.";
const CAPTCHA = "Complete the check that you're human, then try again.";
const SUSPENDED = "This account is suspended. Check your email for the reason and how to appeal.";
const CODE = "Enter the 6-digit code from the email.";
const FIELDS = "Check the highlighted fields.";

/** By route, then by reason. A reason that isn't here is an outage: `UNAVAILABLE`. */
export const AUTH_WORDING = {
  password: {
    invalid_input: "Enter your email and password.",
    invalid_credentials: "That email and password don't match.",
    account_banned: SUSPENDED,
    captcha_required: "Complete the check that you're human, then sign in.",
    rate_limited: "Too many attempts. Wait a few minutes, or sign in with an emailed code.",
  },
  codeRequest: {
    invalid_input: "Enter a valid email address.",
    captcha_required: CAPTCHA,
    rate_limited: "We've sent 5 codes to this address in the last hour. Use the newest one, or try again later.",
  },
  codeResend: {
    invalid_input: "Enter a valid email address.",
    captcha_required: CAPTCHA,
    rate_limited: "You can resend the code 3 times an hour. Try again later.",
  },
  codeConfirm: {
    invalid_input: CODE,
    invalid_code: "That code is wrong or has expired. Check the newest email, or ask for a new code.",
    too_many_attempts: "Too many wrong codes. Ask for a new code.",
    account_banned: SUSPENDED,
  },
  signup: {
    invalid_input: FIELDS,
    breached_password: BREACHED,
    already_registered: "This email already has an account.",
    choose_university: "Choose your university.",
    captcha_required: CAPTCHA,
    rate_limited: "Too many attempts. Wait a few minutes and try again.",
    invalid_email: "Enter a valid email address.",
    personal_email: "Use your university email.",
    university_not_on_skilient: "Your university isn't on Skilient yet.",
    wrong_university: "That university doesn't use this email domain.",
    role_not_open: "This kind of account can't sign up here yet.",
    signup_refused: "Start again from the Skilient signup page.",
  },
  verifyEmail: {
    invalid_input: CODE,
    invalid_code: "That code isn't right. Check the email and try again.",
    too_many_attempts: "Too many attempts. Send a new code or wait 15 minutes.",
    account_banned: SUSPENDED,
  },
  google: {
    invalid_input: "Google sign-in didn't finish. Try again, or use your email and password.",
    google_failed: "Google sign-in didn't finish. Try again, or use your email and password.",
    google_domain: "Use your university Google account.",
    google_unavailable: "Google sign-in isn't available right now. Use your email and password.",
    account_banned: SUSPENDED,
  },
  resetRequest: {
    invalid_input: "Enter a valid email address.",
    captcha_required: CAPTCHA,
    rate_limited: "Too many reset emails. Try again in an hour.",
  },
  resetConfirm: {
    invalid_input: FIELDS,
    breached_password: BREACHED,
    same_password: "Choose a password you haven't used here before.",
    reset_link_expired: "This reset link has expired. Ask for a new one.",
  },
} as const satisfies Record<string, Record<string, string>>;

/** Web's `waitMessage`: never a lockout, only a wait of seconds. */
export const slowDown = (seconds: number) =>
  `Too many wrong passwords. Wait ${seconds} second${seconds === 1 ? "" : "s"} and try again, or sign in with an emailed code.`;

/** Signing in before the address is confirmed: the gateway has just asked for a new code, unless that was refused. */
export const confirmEmail = (email: string, sent: boolean) =>
  sent ? `Confirm your email first. We sent a new code to ${email}.` : "Confirm your email first. Use the code in your inbox or request a new one shortly.";

/** The gateway's own refusals on its JSON routes. */
export const GATE_WORDING = {
  token_invalid: SESSION_ENDED,
  use_website: "This kind of account works on skilient.com. Open it in your browser.",
  gate: "Finish setting up your account first.",
} as const;

/** Uploads, for one image; web's composer and profile settings say the same (lib/images/store-images.ts, lib/actions/profile.ts). */
export const UPLOAD_WORDING = {
  not_an_image: "That file isn't an image we can read. Use JPEG, PNG or WebP.",
  too_many_pixels: "That image is too big (max 6,000 × 6,000 pixels).",
  upload_failed: "Couldn't upload your image. Try again.",
} as const;

export const tooLarge = (maxBytes: number) => `Images must be under ${maxBytes / 1024 / 1024} MB.`;
