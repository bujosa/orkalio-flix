// Catalog seeding, browsing, search, trending, and Studio publishing APIs.
import "../models"
import "../middleware" as mw

fn slugify(raw: String) -> String {
  raw.trim().to_lower().replace(" ", "-").replace(":", "").replace("'", "")
}

fn is_kids_safe(maturity: String) -> Bool {
  maturity == "G" || maturity == "PG" || maturity == "TV-G" || maturity == "TV-PG"
}

fn ensure_seeded() uses [db.read, db.write] {
  if db.count("Title") > 0 {
    return
  }

  let catalog = [
    Title(
      id: "t-nebula",
      slug: "nebula-protocol",
      name: "Nebula Protocol",
      tagline: "When the star-gate closes, memory is the only map home.",
      synopsis: "In 2094, a deep-space cartographer intercepts a ghost transmission from a colony erased from Earth's archives forty years ago.",
      genre: "Sci-Fi",
      kind: "Series",
      year: 2026,
      maturity: "TV-MA",
      duration_min: 54,
      seasons: 2,
      match_score: 99,
      featured: true,
      trending_rank: 1,
      original: true,
      accent_primary: "#E50914",
      accent_secondary: "#0B162C",
      cast_list: "Elena Vance, Marcus Thorne, Suki Park",
      trailer_scene: "aurora",
      views_count: 14820,
      likes_count: 4210
    ),
    Title(
      id: "t-velvet",
      slug: "velvet-cipher",
      name: "Velvet Cipher",
      tagline: "Every alibi has a frequency.",
      synopsis: "A sound designer working on a Vienna opera broadcast uncovers a hidden diplomatic code buried inside the orchestra's bassline.",
      genre: "Thriller",
      kind: "Movie",
      year: 2026,
      maturity: "R",
      duration_min: 118,
      seasons: 1,
      match_score: 97,
      featured: false,
      trending_rank: 2,
      original: true,
      accent_primary: "#B91C1C",
      accent_secondary: "#18181B",
      cast_list: "Clara Lindholm, Mateo Silva, Henrik Vogel",
      trailer_scene: "plasma",
      views_count: 11340,
      likes_count: 3180
    ),
    Title(
      id: "t-monsoon",
      slug: "monsoon-drift",
      name: "Monsoon Drift",
      tagline: "Zero visibility. Maximum velocity.",
      synopsis: "Under the neon rain of 2041 Neo-Manila, a retired courier agrees to one final coastal run carrying an unencrypted quantum core.",
      genre: "Action",
      kind: "Movie",
      year: 2025,
      maturity: "PG-13",
      duration_min: 126,
      seasons: 1,
      match_score: 95,
      featured: false,
      trending_rank: 3,
      original: true,
      accent_primary: "#EA580C",
      accent_secondary: "#0F172A",
      cast_list: "Kai Reyes, Nadia Okafor, Kenji Sato",
      trailer_scene: "plasma",
      views_count: 9820,
      likes_count: 2790
    ),
    Title(
      id: "t-glass",
      slug: "the-glass-harbor",
      name: "The Glass Harbor",
      tagline: "Some tides never return what they borrow.",
      synopsis: "Three generations of shipbuilders in an isolated Nordic fjord confront a century-old ledger that threatens to sink their town.",
      genre: "Drama",
      kind: "Series",
      year: 2025,
      maturity: "TV-14",
      duration_min: 48,
      seasons: 3,
      match_score: 94,
      featured: false,
      trending_rank: 4,
      original: true,
      accent_primary: "#0284C7",
      accent_secondary: "#082F49",
      cast_list: "Astrid Solberg, Liam Gallagher, Freja Holm",
      trailer_scene: "ocean",
      views_count: 8650,
      likes_count: 2340
    ),
    Title(
      id: "t-abyss",
      slug: "blue-abyss-4000",
      name: "Blue Abyss: 4000m",
      tagline: "Life thrives where sunlight has never reached.",
      synopsis: "Shot over two years aboard silent autonomous submersibles, this 4K natural-history landmark reveals bioluminescent cities on the ocean floor.",
      genre: "Documentary",
      kind: "Movie",
      year: 2026,
      maturity: "TV-G",
      duration_min: 92,
      seasons: 1,
      match_score: 98,
      featured: false,
      trending_rank: 5,
      original: true,
      accent_primary: "#0D9488",
      accent_secondary: "#042F2E",
      cast_list: "Narrated by Dr. Maya Lin",
      trailer_scene: "ocean",
      views_count: 10210,
      likes_count: 3560
    ),
    Title(
      id: "t-starlight",
      slug: "starlight-express",
      name: "Starlight Express",
      tagline: "Next stop: the rings of Saturn.",
      synopsis: "Two curious siblings sneak aboard a friendly cosmic mail train and help deliver constellations across the galaxy before sunrise.",
      genre: "Sci-Fi",
      kind: "Movie",
      year: 2026,
      maturity: "PG",
      duration_min: 88,
      seasons: 1,
      match_score: 96,
      featured: false,
      trending_rank: 6,
      original: true,
      accent_primary: "#7C3AED",
      accent_secondary: "#1E1B4B",
      cast_list: "Zoe Kim, Leo Morales, Samira Patel",
      trailer_scene: "aurora",
      views_count: 7940,
      likes_count: 2910
    ),
    Title(
      id: "t-obsidian",
      slug: "obsidian-crown",
      name: "Obsidian Crown",
      tagline: "A throne forged in silence breaks the loudest.",
      synopsis: "Inside a high-stakes architectural dynasty, a prodigy inherits a half-finished desert megacity and a boardroom full of rivals.",
      genre: "Drama",
      kind: "Series",
      year: 2026,
      maturity: "TV-MA",
      duration_min: 58,
      seasons: 1,
      match_score: 93,
      featured: false,
      trending_rank: 7,
      original: true,
      accent_primary: "#D97706",
      accent_secondary: "#1C1917",
      cast_list: "Julian Mercer, Amara Diallo, Victor Chen",
      trailer_scene: "plasma",
      views_count: 6810,
      likes_count: 1840
    ),
    Title(
      id: "t-echo",
      slug: "echo-chamber",
      name: "Echo Chamber",
      tagline: "Do not trust the voice that knows your name.",
      synopsis: "A forensic linguist auditing an experimental AI voice archive realizes the model is predicting crimes before they happen.",
      genre: "Thriller",
      kind: "Series",
      year: 2025,
      maturity: "TV-MA",
      duration_min: 50,
      seasons: 2,
      match_score: 97,
      featured: false,
      trending_rank: 8,
      original: true,
      accent_primary: "#DC2626",
      accent_secondary: "#171717",
      cast_list: "Hannah Brooks, Dev Patel, Nora Al-Mansoor",
      trailer_scene: "aurora",
      views_count: 9120,
      likes_count: 2670
    ),
    Title(
      id: "t-apex",
      slug: "apex-telemetry",
      name: "Apex Telemetry",
      tagline: "Milliseconds separate glory from the wall.",
      synopsis: "Unfiltered paddock access following four underdog racing engineers building an electric endurance prototype for Le Mans.",
      genre: "Documentary",
      kind: "Series",
      year: 2025,
      maturity: "TV-PG",
      duration_min: 44,
      seasons: 2,
      match_score: 92,
      featured: false,
      trending_rank: 9,
      original: false,
      accent_primary: "#E11D48",
      accent_secondary: "#09090B",
      cast_list: "Team Helios Racing",
      trailer_scene: "plasma",
      views_count: 5430,
      likes_count: 1620
    ),
    Title(
      id: "t-solaris",
      slug: "solaris-nine",
      name: "Solaris Nine",
      tagline: "Nine astronauts. One impossible orbit.",
      synopsis: "When a solar flare disables long-range navigation, an international crew must sling-shot around Jupiter using manual optical charts.",
      genre: "Sci-Fi",
      kind: "Movie",
      year: 2025,
      maturity: "PG-13",
      duration_min: 134,
      seasons: 1,
      match_score: 95,
      featured: false,
      trending_rank: 10,
      original: true,
      accent_primary: "#2563EB",
      accent_secondary: "#090D1F",
      cast_list: "Sofia Laurent, Tariq Hassan, Mei-Ling Zhou",
      trailer_scene: "aurora",
      views_count: 7210,
      likes_count: 2150
    )
  ]

  for t in catalog {
    db.upsert("Title", t)
  }

  if db.count("Profile") == 0 {
    db.upsert("Profile", Profile(id: "p-alex", name: "Alex", avatar_color: "#E50914", kids: false))
    db.upsert("Profile", Profile(id: "p-maya", name: "Maya", avatar_color: "#2563EB", kids: false))
    db.upsert("Profile", Profile(id: "p-kids", name: "Kids", avatar_color: "#16A34A", kids: true))
  }

  if db.count("WatchEntry") == 0 {
    db.upsert(
      "WatchEntry",
      WatchEntry(
        id: "p-alex:t-nebula",
        profile_id: "p-alex",
        title_id: "t-nebula",
        in_list: true,
        progress_sec: 1860,
        duration_sec: 3240,
        completed: false,
        updated_at: now()
      )
    )
    db.upsert(
      "WatchEntry",
      WatchEntry(
        id: "p-alex:t-velvet",
        profile_id: "p-alex",
        title_id: "t-velvet",
        in_list: true,
        progress_sec: 4320,
        duration_sec: 7080,
        completed: false,
        updated_at: now() - 1000
      )
    )
    db.upsert(
      "WatchEntry",
      WatchEntry(
        id: "p-alex:t-echo",
        profile_id: "p-alex",
        title_id: "t-echo",
        in_list: true,
        progress_sec: 0,
        duration_sec: 3000,
        completed: false,
        updated_at: now() - 2000
      )
    )
  }

  if db.count("Review") == 0 {
    db.upsert(
      "Review",
      Review(
        id: "r-1",
        title_id: "t-nebula",
        profile_name: "Alex",
        stars: 5,
        comment: "Incredible sound design and an unforgettable finale.",
        created_at: now() - 5000
      )
    )
    db.upsert(
      "Review",
      Review(
        id: "r-2",
        title_id: "t-velvet",
        profile_name: "Maya",
        stars: 5,
        comment: "Taut Hitchcockian suspense from the opening bar.",
        created_at: now() - 4000
      )
    )
  }
}

service CatalogApi {
  @post "/api/seed"
  fn seed() -> Int uses [db.read, db.write] {
    ensure_seeded()
    db.count("Title")
  }

  @get "/api/titles"
  @cache 15
  fn list(genre: Option<String>, kind: Option<String>, q: Option<String>, kids: Option<Bool>) -> List<Title> uses [db.read, db.write] {
    ensure_seeded()
    let g = genre.unwrap_or("All").trim()
    let k = kind.unwrap_or("All").trim()
    let needle = q.unwrap_or("").trim().to_lower()
    let kids_only = kids.unwrap_or(false)

    let all = db.all("Title")
    let mut out: List<Title> = []
    for t in all {
      if g != "" && g != "All" && t.genre != g {
        continue
      }
      if k != "" && k != "All" && t.kind != k {
        continue
      }
      if kids_only && !is_kids_safe(t.maturity) {
        continue
      }
      if needle != "" {
        let hit_name = t.name.to_lower().contains(needle)
        let hit_syn = t.synopsis.to_lower().contains(needle)
        let hit_cast = t.cast_list.to_lower().contains(needle)
        let hit_genre = t.genre.to_lower().contains(needle)
        if !hit_name && !hit_syn && !hit_cast && !hit_genre {
          continue
        }
      }
      out.push(t)
    }
    out
  }

  @get "/api/titles/featured"
  fn featured() -> Option<Title> uses [db.read, db.write] {
    ensure_seeded()
    match db.first("Title", featured: true) {
      some(t) => some(t)
      none => db.all("Title").first()
    }
  }

  @get "/api/titles/trending"
  fn trending() -> List<Title> uses [db.read, db.write] {
    ensure_seeded()
    db.where("Title", trending_rank_gt: 0, order_by: "trending_rank", limit: 10)
  }

  @get "/api/titles/:id"
  fn by_id(id: String) -> Option<Title> uses [db.read, db.write] {
    ensure_seeded()
    db.find("Title", id)
  }

  @get "/api/studio/stats"
  fn stats() -> StudioStats uses [db.read, db.write] {
    ensure_seeded()
    let titles = db.all("Title")
    let mut movies = 0
    let mut series = 0
    let mut views = 0
    for t in titles {
      if t.kind == "Movie" {
        movies += 1
      } else {
        series += 1
      }
      views += t.views_count
    }
    StudioStats(
      total_titles: titles.len(),
      total_movies: movies,
      total_series: series,
      total_profiles: db.count("Profile"),
      total_reviews: db.count("Review"),
      total_views: views,
      region: http.ctx("region").unwrap_or("us-east")
    )
  }

  @post "/api/titles"
  fn create_title(
    name: String,
    tagline: String,
    synopsis: String,
    genre: String,
    kind: String,
    year: Int,
    maturity: String,
    duration_min: Int,
    accent_primary: String,
    trailer_scene: String
  ) -> Result<Title, String> uses [auth.user, db.read, db.write] {
    let clean_name = name.trim()
    if clean_name.is_empty() {
      return err("400: Title name is required")
    }
    if year < 1920 || year > 2035 {
      return err("400: Release year must be between 1920 and 2035")
    }
    if duration_min < 5 || duration_min > 480 {
      return err("400: Duration must be between 5 and 480 minutes")
    }
    let clean_slug = "{slugify(clean_name)}-{year}"
    let title = Title(
      id: uid(),
      slug: clean_slug,
      name: clean_name,
      tagline: if tagline.trim().is_empty() { "An OnzaFlix Original." } else { tagline.trim() },
      synopsis: if synopsis.trim().is_empty() { "Now streaming exclusively on OnzaFlix." } else { synopsis.trim() },
      genre: if genre.trim().is_empty() { "Sci-Fi" } else { genre.trim() },
      kind: if kind == "Series" { "Series" } else { "Movie" },
      year: year,
      maturity: if maturity.trim().is_empty() { "TV-14" } else { maturity.trim() },
      duration_min: duration_min,
      seasons: 1,
      match_score: 96,
      featured: false,
      trending_rank: db.count("Title") + 1,
      original: true,
      accent_primary: if accent_primary.trim().is_empty() { "#E50914" } else { accent_primary.trim() },
      accent_secondary: "#141414",
      cast_list: "OnzaFlix Ensemble",
      trailer_scene: if trailer_scene == "plasma" || trailer_scene == "ocean" { trailer_scene } else { "aurora" },
      views_count: 1
    )
    ok(db.insert("Title", title))
  }

  @delete "/api/titles/:id"
  fn delete_title(id: String) -> Result<Bool, String> uses [auth.user, db.read, db.write] {
    if !db.exists("Title", id) {
      return err("404: Title not found")
    }
    ok(db.delete("Title", id))
  }
}

// External Studio Partner API protected via declarative @middleware (@use)
@use(mw.require_studio_key)
service StudioAdminApi {
  @post "/api/studio/titles"
  fn publish(
    name: String,
    tagline: String,
    synopsis: String,
    genre: String,
    kind: String,
    year: Int,
    maturity: String,
    duration_min: Int
  ) -> Result<Title, String> uses [db.read, db.write] {
    let clean_name = name.trim()
    if clean_name.is_empty() {
      return err("400: Title name is required")
    }
    let clean_slug = "{slugify(clean_name)}-{year}"
    let title = Title(
      id: uid(),
      slug: clean_slug,
      name: clean_name,
      tagline: tagline.trim(),
      synopsis: synopsis.trim(),
      genre: genre.trim(),
      kind: if kind == "Series" { "Series" } else { "Movie" },
      year: year,
      maturity: maturity.trim(),
      duration_min: duration_min,
      seasons: 1,
      match_score: 98,
      featured: false,
      trending_rank: db.count("Title") + 1,
      original: true,
      accent_primary: "#E50914",
      accent_secondary: "#111827",
      cast_list: "Studio Partner Release",
      trailer_scene: "aurora",
      views_count: 0
    )
    ok(db.insert("Title", title))
  }

  @delete "/api/studio/titles/:id"
  fn remove(id: String) -> Result<Bool, String> uses [db.read, db.write] {
    if !db.exists("Title", id) {
      return err("404: Title not found")
    }
    ok(db.delete("Title", id))
  }
}
