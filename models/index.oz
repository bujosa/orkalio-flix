// Domain models and API response contracts for OnzaFlix.

model Title {
  id: String
  @unique slug: String
  name: String
  tagline: String
  synopsis: String
  @index genre: String
  @index kind: String
  year: Int
  maturity: String
  duration_min: Int
  seasons: Int = 1
  match_score: Int = 96
  featured: Bool = false
  trending_rank: Int = 0
  original: Bool = true
  accent_primary: String = "#E50914"
  accent_secondary: String = "#141414"
  cast_list: String = ""
  trailer_scene: String = "aurora"
  views_count: Int = 0
  likes_count: Int = 0
}

model Profile {
  id: String
  name: String
  avatar_color: String = "#E50914"
  kids: Bool = false
}

model WatchEntry {
  id: String
  @index profile_id: String
  @index title_id: String
  in_list: Bool = false
  progress_sec: Int = 0
  duration_sec: Int = 3600
  completed: Bool = false
  updated_at: Int = 0
}

model Review {
  id: String
  @index title_id: String
  profile_name: String
  stars: Int where stars >= 1 && stars <= 5
  comment: String
  created_at: Int = 0
}

model StudioStats {
  total_titles: Int
  total_movies: Int
  total_series: Int
  total_profiles: Int
  total_reviews: Int
  total_views: Int
  region: String
}

model AuthSession {
  token: String
  profile_id: String
  profile_name: String
  role: String
}

model ErrorBody {
  status: Int
  error: String
  path: String
  region: String
}
