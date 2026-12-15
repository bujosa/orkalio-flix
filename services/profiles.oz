// Netflix-style profile management and HMAC bearer token session API.
import "../models"
import "./catalog"

service ProfileApi {
  @get "/api/profiles"
  fn list() -> List<Profile> uses [db.read, db.write] {
    ensure_seeded()
    db.all("Profile")
  }

  @post "/api/profiles"
  fn create(name: String, avatar_color: String, kids: Bool) -> Result<Profile, String> uses [db.read, db.write] {
    ensure_seeded()
    let clean = name.trim()
    if clean.is_empty() {
      return err("400: Profile name is required")
    }
    if db.count("Profile") >= 8 {
      return err("400: Maximum of 8 profiles reached")
    }
    let color = if avatar_color.trim().is_empty() { "#E50914" } else { avatar_color.trim() }
    let profile = Profile(id: uid(), name: clean, avatar_color: color, kids: kids)
    ok(db.insert("Profile", profile))
  }

  @post "/api/auth/session"
  fn sign_in(profile_id: String) -> Result<AuthSession, String> uses [db.read, db.write, secrets] {
    ensure_seeded()
    let profile = db.find("Profile", profile_id).ok_or("404: Profile not found")?
    let role = if profile.kids { "viewer" } else { "admin" }
    let token = auth.issue_token(profile.id, role)
    http.set_cookie("onzaflix_profile", profile.id)
    ok(AuthSession(token: token, profile_id: profile.id, profile_name: profile.name, role: role))
  }
}
