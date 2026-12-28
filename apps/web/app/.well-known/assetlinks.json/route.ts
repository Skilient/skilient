import { assetLinks } from "@/lib/app-gateway/asset-links";
import { appRoute } from "@/lib/app-gateway/http";

export const dynamic = "force-dynamic";

export const { GET, HEAD, POST, PUT, PATCH, DELETE, OPTIONS } = appRoute("app.asset_links", {
  GET: async () => Response.json(assetLinks(), { headers: { "cache-control": "public, max-age=3600" } }),
});
