#!/usr/bin/env node
/**
 * Zero-dependency Azure Blob Storage uploader for the load-runner Container Apps job.
 * Acquires an Entra access token via Container Apps' Managed Identity endpoint
 * (`IDENTITY_ENDPOINT` + `IDENTITY_HEADER`, or VM IMDS `169.254.169.254` fallback)
 * and PUTs each given file as a BlockBlob to:
 *   https://${STORAGE_ACCOUNT_NAME}.blob.core.windows.net/${RESULTS_CONTAINER}/${LOAD_RUN_ID}/<filename>
 */
import { existsSync, readFileSync } from "node:fs";
import { basename, extname } from "node:path";

const STORAGE_RESOURCE = "https://storage.azure.com/";
const STORAGE_API_VERSION = "2023-11-03";
const MAX_ATTEMPTS = 3;

function requireEnv(name) {
  const value = process.env[name]?.trim();
  if (!value) throw new Error(`upload-results: ${name} is required`);
  return value;
}

function contentTypeFor(filePath) {
  const ext = extname(filePath).toLowerCase();
  if (ext === ".json") return "application/json; charset=utf-8";
  if (ext === ".csv") return "text/csv; charset=utf-8";
  return "text/plain; charset=utf-8";
}

async function getStorageToken() {
  const endpoint = process.env.IDENTITY_ENDPOINT?.trim();
  const header = process.env.IDENTITY_HEADER?.trim();
  const clientId = process.env.AZURE_CLIENT_ID?.trim();

  let url;
  let headers;
  if (endpoint && header) {
    // Azure Container Apps managed identity endpoint.
    url = new URL(endpoint);
    url.searchParams.set("api-version", "2019-08-01");
    url.searchParams.set("resource", STORAGE_RESOURCE);
    if (clientId) url.searchParams.set("client_id", clientId);
    headers = { "X-IDENTITY-HEADER": header };
  } else {
    // Azure VM / IMDS fallback.
    url = new URL("http://169.254.169.254/metadata/identity/oauth2/token");
    url.searchParams.set("api-version", "2018-02-01");
    url.searchParams.set("resource", STORAGE_RESOURCE);
    if (clientId) url.searchParams.set("client_id", clientId);
    headers = { Metadata: "true" };
  }

  const res = await fetch(url, { headers });
  if (!res.ok) {
    const body = await res.text().catch(() => "");
    throw new Error(`managed identity token request failed (${res.status}): ${body.slice(0, 200)}`);
  }
  const data = await res.json();
  if (!data?.access_token) throw new Error("managed identity token response missing access_token");
  return data.access_token;
}

async function uploadBlob(blobUrl, token, body, contentType) {
  let lastError;
  for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
    try {
      const res = await fetch(blobUrl, {
        method: "PUT",
        headers: {
          Authorization: `Bearer ${token}`,
          "x-ms-blob-type": "BlockBlob",
          "x-ms-version": STORAGE_API_VERSION,
          "x-ms-date": new Date().toUTCString(),
          "Content-Type": contentType,
          "Content-Length": String(body.byteLength),
        },
        body,
      });
      if (res.ok) return;
      const errText = await res.text().catch(() => "");
      lastError = new Error(`PUT ${blobUrl} failed (${res.status}): ${errText.slice(0, 300)}`);
      if (res.status < 500 && res.status !== 429) throw lastError;
    } catch (err) {
      lastError = err;
      if (attempt === MAX_ATTEMPTS) throw lastError;
    }
    await new Promise((resolve) => setTimeout(resolve, attempt * 1000));
  }
  throw lastError;
}

async function main() {
  const files = process.argv.slice(2);
  if (files.length === 0) {
    console.error("usage: upload-results.mjs <file> [<file> ...]");
    process.exit(2);
  }

  const account = requireEnv("STORAGE_ACCOUNT_NAME");
  const container = (process.env.RESULTS_CONTAINER || "load-results").trim();
  const runId = requireEnv("LOAD_RUN_ID");
  const token = await getStorageToken();

  let uploaded = 0;
  for (const filePath of files) {
    if (!existsSync(filePath)) {
      console.warn(`[upload] skipping missing file: ${filePath}`);
      continue;
    }
    const name = basename(filePath);
    const body = readFileSync(filePath);
    const blobPath = `${encodeURIComponent(runId)}/${encodeURIComponent(name)}`;
    const blobUrl = `https://${account}.blob.core.windows.net/${encodeURIComponent(container)}/${blobPath}`;
    await uploadBlob(blobUrl, token, body, contentTypeFor(filePath));
    console.log(`[upload] uploaded ${name} (${body.byteLength} bytes) -> ${container}/${runId}/${name}`);
    uploaded++;
  }

  if (uploaded === 0) {
    throw new Error("upload-results: none of the requested artifact files existed");
  }
}

main().catch((err) => {
  console.error(`[upload] error: ${err instanceof Error ? err.message : String(err)}`);
  process.exit(1);
});
