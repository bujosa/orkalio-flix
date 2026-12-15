// OnzaFlix — Full-Stack Netflix-Style Streaming Platform in Modular Onza.
import "./styles/cinema.css"
import "./models"
import "./middleware" as mw
import "./services"
import "./views"

route "/" -> OnzaFlixHome
route "/studio" -> OnzaFlixStudio

test "catalog seeding, filtering, kids mode, and studio stats" {
  let count = CatalogApi.seed()
  assert count == 10

  let scifi = CatalogApi.list(some("Sci-Fi"), none, none, some(false))
  assert scifi.len() == 3

  let movies = CatalogApi.list(none, some("Movie"), none, some(false))
  assert movies.len() == 5

  let kids = CatalogApi.list(none, none, none, some(true))
  assert kids.len() == 3
  assert kids.all((t) => is_kids_safe(t.maturity))

  let search = CatalogApi.list(none, none, some("jupiter"), some(false))
  assert search.len() == 1
  assert search.first().unwrap().id == "t-solaris"

  let trending = CatalogApi.trending()
  assert trending.len() == 10
  assert trending.first().unwrap().id == "t-nebula"

  let stats = CatalogApi.stats()
  assert stats.total_titles == 10
  assert stats.total_profiles == 3
}

test "playback progress, my list toggle, and community reviews" {
  let _ = CatalogApi.seed()

  let toggled = PlaybackApi.toggle_my_list("p-maya", "t-solaris").unwrap()
  assert toggled.in_list == true

  let removed = PlaybackApi.toggle_my_list("p-maya", "t-solaris").unwrap()
  assert removed.in_list == false

  let prog = PlaybackApi.save_progress("p-maya", "t-solaris", 2400).unwrap()
  assert prog.progress_sec == 2400
  assert prog.completed == false

  let finished = PlaybackApi.save_progress("p-maya", "t-solaris", 8000).unwrap()
  assert finished.completed == true

  let rev = PlaybackApi.add_review("t-solaris", "Maya", 5, "Stunning cinematography!").unwrap()
  assert rev.stars == 5
  assert PlaybackApi.reviews("t-solaris").len() == 1
  assert PlaybackApi.add_review("t-solaris", "Maya", 6, "Invalid stars").is_err()

  let liked = PlaybackApi.like_title("t-solaris").unwrap()
  assert liked.likes_count == 2151

  let new_prof = ProfileApi.create("Sofia", "#9333EA", false).unwrap()
  assert new_prof.name == "Sofia"
  assert ProfileApi.list().len() == 4
}

test "middleware guards, auth sessions, and studio admin publishing" {
  let _ = CatalogApi.seed()

  http.set_header("x-onzaflix-region", "eu-west")
  mw.attach_cinema_context()
  assert http.ctx("region") == some("eu-west")

  // Studio Admin middleware blocks missing/wrong key
  assert mw.require_studio_key().is_err()
  http.set_header("x-studio-key", "studio-demo-2026")
  assert mw.require_studio_key().is_ok()
  assert http.ctx("studio_actor") == some("director")

  // Profile sign-in issues HMAC bearer token
  let session = ProfileApi.sign_in("p-alex").unwrap()
  assert session.profile_name == "Alex"
  assert session.token.len() > 20

  // Authenticated Studio creation & deletion
  assert CatalogApi.create_title("Unauthorized Film", "", "", "Drama", "Movie", 2026, "PG-13", 100, "#E50914", "aurora").is_err()
  auth.act_as("p-alex", "admin")
  let created = CatalogApi.create_title(
    "Midnight Meridian",
    "Time bends at the equator.",
    "A navigator charts a hidden meridian.",
    "Sci-Fi",
    "Movie",
    2026,
    "PG-13",
    115,
    "#2563EB",
    "aurora"
  ).unwrap()
  assert created.name == "Midnight Meridian"
  assert CatalogApi.delete_title(created.id).unwrap()

  // Uniform error envelope
  let err_body = mw.format_api_error(401, "Missing key", "/api/studio/titles")
  assert err_body.status == 401
  assert err_body.region == "eu-west"
}
