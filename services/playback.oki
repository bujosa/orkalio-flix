// Playback progress, My List management, and community reviews APIs.
import "../models"
import "./catalog"

service PlaybackApi {
  @get "/api/profiles/:profile_id/watch"
  fn entries(profile_id: String) -> List<WatchEntry> uses [db.read, db.write] {
    ensure_seeded()
    db.where("WatchEntry", profile_id: profile_id, order_by: "-updated_at")
  }

  @post "/api/profiles/:profile_id/mylist/:title_id"
  fn toggle_my_list(profile_id: String, title_id: String) -> Result<WatchEntry, String> uses [db.read, db.write] {
    ensure_seeded()
    let title = db.find("Title", title_id).ok_or("404: Title not found")?
    let entry_id = "{profile_id}:{title_id}"
    let total_sec = title.duration_min * 60
    let next = match db.find("WatchEntry", entry_id) {
      some(existing) => existing.with(in_list: !existing.in_list, updated_at: now())
      none => WatchEntry(
        id: entry_id,
        profile_id: profile_id,
        title_id: title_id,
        in_list: true,
        progress_sec: 0,
        duration_sec: total_sec,
        completed: false,
        updated_at: now()
      )
    }
    ok(db.upsert("WatchEntry", next))
  }

  @post "/api/profiles/:profile_id/progress/:title_id"
  fn save_progress(profile_id: String, title_id: String, seconds: Int) -> Result<WatchEntry, String> uses [db.read, db.write] {
    ensure_seeded()
    let title = db.find("Title", title_id).ok_or("404: Title not found")?
    let total_sec = if title.duration_min > 0 { title.duration_min * 60 } else { 3600 }
    let clamped = if seconds < 0 { 0 } else if seconds > total_sec { total_sec } else { seconds }
    let done = clamped * 100 >= total_sec * 92
    let entry_id = "{profile_id}:{title_id}"

    let existing = db.find("WatchEntry", entry_id)
    let first_play = match existing {
      some(e) => e.progress_sec == 0 && clamped > 0
      none => clamped > 0
    }
    if first_play {
      db.update("Title", title.id, title.with(views_count: title.views_count + 1))
    }

    let next = match existing {
      some(e) => e.with(progress_sec: clamped, duration_sec: total_sec, completed: done, updated_at: now())
      none => WatchEntry(
        id: entry_id,
        profile_id: profile_id,
        title_id: title_id,
        in_list: false,
        progress_sec: clamped,
        duration_sec: total_sec,
        completed: done,
        updated_at: now()
      )
    }
    ok(db.upsert("WatchEntry", next))
  }

  @delete "/api/profiles/:profile_id/progress/:title_id"
  fn reset_progress(profile_id: String, title_id: String) -> Result<Bool, String> uses [db.read, db.write] {
    let entry_id = "{profile_id}:{title_id}"
    match db.find("WatchEntry", entry_id) {
      some(e) => {
        db.upsert("WatchEntry", e.with(progress_sec: 0, completed: false, updated_at: now()))
        ok(true)
      }
      none => ok(false)
    }
  }

  @get "/api/titles/:title_id/reviews"
  fn reviews(title_id: String) -> List<Review> uses [db.read, db.write] {
    ensure_seeded()
    db.where("Review", title_id: title_id, order_by: "-created_at")
  }

  @post "/api/titles/:title_id/reviews"
  @rate_limit 30
  fn add_review(title_id: String, profile_name: String, stars: Int, comment: String) -> Result<Review, String> uses [db.read, db.write] {
    ensure_seeded()
    if !db.exists("Title", title_id) {
      return err("404: Title not found")
    }
    let clean_comment = comment.trim()
    if clean_comment.is_empty() {
      return err("400: Please write a short review comment")
    }
    if stars < 1 || stars > 5 {
      return err("400: Rating must be between 1 and 5 stars")
    }
    let author = if profile_name.trim().is_empty() { "Viewer" } else { profile_name.trim() }
    let review = Review(
      id: uid(),
      title_id: title_id,
      profile_name: author,
      stars: stars,
      comment: clean_comment,
      created_at: now()
    )
    ok(db.insert("Review", review))
  }

  @post "/api/titles/:title_id/like"
  fn like_title(title_id: String) -> Result<Title, String> uses [db.read, db.write] {
    ensure_seeded()
    let title = db.find("Title", title_id).ok_or("404: Title not found")?
    let updated = title.with(likes_count: title.likes_count + 1)
    ok(db.update("Title", title.id, updated))
  }
}
