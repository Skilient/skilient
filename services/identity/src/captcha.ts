export { requireCaptcha } from "@skilient/platform";

/** The address identity's emails link to (the web app), from IDENTITY_APP_URL or APP_URL. */
export function appUrl(): string {
  return (process.env["IDENTITY_APP_URL"] ?? process.env["APP_URL"] ?? "http://127.0.0.1:3000").replace(/\/$/, "");
}
