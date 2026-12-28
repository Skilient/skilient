import { rpc } from "@/lib/app-gateway/rpc";
import { appRoute } from "@/lib/app-gateway/http";

export const dynamic = "force-dynamic";

export const { GET, HEAD, POST, PUT, PATCH, DELETE, OPTIONS } = appRoute("app.rpc", { POST: rpc });
