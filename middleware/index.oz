// Declarative HTTP filters, route middleware, and uniform error formatting.
import "../models"

let DEMO_STUDIO_KEY = "studio-demo-2026"

@before "/api/*"
fn attach_cinema_context() {
  let region = http.header("x-onzaflix-region").unwrap_or("us-east")
  let profile = http.header("x-profile-id").unwrap_or("p-alex")
  http.set_ctx("region", region)
  http.set_ctx("profile_id", profile)
  http.set_response_header("X-Powered-By", "OnzaFlix / Onza")
  http.set_response_header("X-OnzaFlix-Region", region)
}

@middleware
fn require_studio_key() -> Result<Bool, String> {
  match http.header("x-studio-key") {
    some(key) => if key == DEMO_STUDIO_KEY {
      http.set_ctx("studio_actor", "director")
      ok(true)
    } else {
      err("401: Invalid x-studio-key header")
    }
    none => err("401: Missing x-studio-key header for Studio Admin API")
  }
}

@after "/api/*"
fn tag_api_response(status: Int) {
  http.set_response_header("X-OnzaFlix-Status", "{status}")
}

@on_error
fn format_api_error(status: Int, message: String, path: String) -> ErrorBody {
  let region = http.ctx("region").unwrap_or("us-east")
  ErrorBody(status: status, error: message, path: path, region: region)
}
