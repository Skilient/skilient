import { resetRequest } from "@/lib/app-gateway/auth";
import { appRoute } from "@/lib/app-gateway/http";

export const dynamic = "force-dynamic";

export const { GET, HEAD, POST, PUT, PATCH, DELETE, OPTIONS } = appRoute("app.auth.reset_request", { POST: resetRequest });
