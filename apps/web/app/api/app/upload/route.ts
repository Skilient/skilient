import { upload } from "@/lib/app-gateway/upload";
import { appRoute } from "@/lib/app-gateway/http";

export const dynamic = "force-dynamic";

export const { GET, HEAD, POST, PUT, PATCH, DELETE, OPTIONS } = appRoute("app.upload", { POST: upload });
