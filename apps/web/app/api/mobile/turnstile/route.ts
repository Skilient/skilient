import { REQUEST_ID_HEADER } from "@/lib/request-id";
import { NONCE_HEADER } from "@/lib/security/headers";
import { buildMobileHealth, extractRequestId } from "@/lib/services/mobile-gateway";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const NONCE_RE = /^[A-Za-z0-9+/=]{1,64}$/;
const ACTION_RE = /^[a-z0-9_-]{1,32}$/i;

function safeJsonForScript(value: unknown): string {
  return JSON.stringify(value).replace(/</g, "\\u003c").replace(/>/g, "\\u003e").replace(/&/g, "\\u0026");
}

/**
 * Minimal Cloudflare Turnstile host page on the real skilient.com origin for mobile WebViews.
 * Cloudflare Turnstile validates the host domain against the site key, so rendering from
 * https://skilient.com/api/mobile/turnstile avoids domain-mismatch errors while posting the
 * single-use token to the Flutter JavaScriptChannel (`window.SkilientTurnstile`).
 */
export async function GET(request: Request) {
  const requestId = extractRequestId(request.headers);
  const url = new URL(request.url);
  const theme = url.searchParams.get("theme") === "light" ? "light" : "dark";
  const rawAction = url.searchParams.get("action") ?? "signin";
  const action = ACTION_RE.test(rawAction) ? rawAction : "signin";
  const rawNonce = request.headers.get(NONCE_HEADER)?.trim() ?? "";
  const nonce = NONCE_RE.test(rawNonce) ? rawNonce : "";
  const nonceAttr = nonce ? ` nonce="${nonce}"` : "";

  const siteKey = buildMobileHealth().turnstileSiteKey;
  const bg = theme === "light" ? "#F3F5FA" : "#09090D";
  const fg = theme === "light" ? "#475066" : "#9EA6BD";

  const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<title>Verification</title>
<style>
html,body{margin:0;padding:0;width:100%;height:100%;overflow:hidden;background:${bg};color:${fg};font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;}
.wrap{display:flex;align-items:center;justify-content:center;width:100%;min-height:72px;padding:4px 0;box-sizing:border-box;}
.msg{font-size:13px;line-height:1.4;text-align:center;padding:8px 12px;}
</style>
</head>
<body>
<div class="wrap">
  <div id="ts"></div>
  <div id="msg" class="msg" style="display:none"></div>
</div>
<script${nonceAttr}>
(function(){
  var siteKey = ${safeJsonForScript(siteKey)};
  var theme = ${safeJsonForScript(theme)};
  var action = ${safeJsonForScript(action)};
  var nonce = ${safeJsonForScript(nonce)};
  function emit(type, value) {
    try {
      if (window.SkilientTurnstile && typeof window.SkilientTurnstile.postMessage === "function") {
        window.SkilientTurnstile.postMessage(JSON.stringify({ type: type, value: value || null }));
      }
    } catch (_) {}
  }
  function showMsg(text) {
    var el = document.getElementById("msg");
    if (el) { el.textContent = text; el.style.display = "block"; }
  }
  if (!siteKey) {
    showMsg("Human verification is not configured in this environment.");
    emit("error", "not_configured");
    return;
  }
  var script = document.createElement("script");
  script.src = "https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit";
  script.async = true;
  if (nonce) script.nonce = nonce;
  var timedOut = false;
  var timer = window.setTimeout(function() {
    timedOut = true;
    showMsg("Verification timed out. Tap retry.");
    emit("error", "timeout");
  }, 15000);
  script.onload = function() {
    if (timedOut) return;
    window.clearTimeout(timer);
    if (!window.turnstile) {
      showMsg("Verification unavailable. Tap retry.");
      emit("error", "load_failed");
      return;
    }
    try {
      window.turnstile.render("#ts", {
        sitekey: siteKey,
        action: action,
        theme: theme,
        appearance: "always",
        size: "flexible",
        callback: function(token) { emit("token", token); },
        "expired-callback": function() { emit("expired", null); },
        "timeout-callback": function() { emit("error", "timeout"); },
        "error-callback": function(code) { emit("error", String(code || "challenge_error")); }
      });
    } catch (_) {
      showMsg("Verification failed to start. Tap retry.");
      emit("error", "render_failed");
    }
  };
  script.onerror = function() {
    if (timedOut) return;
    window.clearTimeout(timer);
    showMsg("Unable to reach verification service.");
    emit("error", "load_failed");
  };
  document.head.appendChild(script);
})();
</script>
</body>
</html>`;

  return new Response(html, {
    status: 200,
    headers: {
      "Content-Type": "text/html; charset=utf-8",
      "Cache-Control": "no-store",
      [REQUEST_ID_HEADER]: requestId,
    },
  });
}
