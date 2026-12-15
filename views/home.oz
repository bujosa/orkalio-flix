// OnzaFlix Main Experience: Full-Bleed Animated Hero Billboard, Horizontal Poster Rails,
// Signature Netflix Top-10 Numerals, 3D Interactive Coming Soon Showcase, Who's Watching Modal,
// Title Details + Live Reviews, and Multi-Episode Cinema Watch Player.
import "../models"
import "../services"
import "./posters"

view OnzaFlixHome() uses [ui, net] {
  state titles: List<Title> = []
  state profiles: List<Profile> = []
  state watch_entries: List<WatchEntry> = []
  state active_profile_id: String = "p-alex"
  state active_profile_name: String = "Alex"
  state kids_mode: Bool = false

  state active_tab: String = "Home"
  state active_genre: String = "All"
  state search_query: String = ""
  state status_banner: String = ""
  state loading: Bool = true

  state hero_index: Int = 0
  state hero_live_fx: Bool = true
  state vault_solid: String = "torus"
  state reminder_set: Bool = false

  state profiles_open: Bool = false
  state new_profile_name: String = ""
  state new_profile_kids: Bool = false

  state detail_open: Bool = false
  state detail_id: String = ""
  state detail_reviews: List<Review> = []
  state review_stars: String = "5"
  state review_comment: String = ""

  state player_open: Bool = false
  state player_title_id: String = ""
  state player_title_name: String = ""
  state player_title_kind: String = "Series"
  state player_scene: String = "aurora"
  state player_paused: Bool = false
  state player_sec: Int = 0
  state player_duration_sec: Int = 3600
  state player_episode: Int = 1
  state player_audio: String = "Dolby Atmos"
  state player_subs: String = "CC: English"

  derived hero_title = if titles.is_empty() {
    none
  } else {
    titles.skip(hero_index % titles.len()).first()
  }
  derived detail_title = titles.find((t) => t.id == detail_id)
  derived in_list_ids = watch_entries.filter((e) => e.in_list).map((e) => e.title_id)
  derived continue_entries = watch_entries.filter((e) => e.progress_sec > 0 && !e.completed)
  derived my_list_titles = titles.filter((t) => in_list_ids.contains(t.id))
  derived trending_titles = titles.filter((t) => t.trending_rank > 0 && t.trending_rank <= 10)
  derived scifi_titles = titles.filter((t) => t.genre == "Sci-Fi")
  derived thriller_action_titles = titles.filter((t) => t.genre == "Thriller" || t.genre == "Action")

  fn sync_catalog() uses [net] {
    let kind_filter = if active_tab == "Movies" {
      some("Movie")
    } else if active_tab == "Series" {
      some("Series")
    } else {
      none
    }
    let genre_filter = if active_genre == "All" { none } else { some(active_genre) }
    let q_filter = if search_query.trim().is_empty() { none } else { some(search_query.trim()) }
    titles = CatalogApi.list(genre_filter, kind_filter, q_filter, some(kids_mode))
    watch_entries = PlaybackApi.entries(active_profile_id)
    if titles.is_empty() {
      hero_index = 0
    } else if hero_index >= titles.len() {
      hero_index = 0
    }
    loading = false
  }

  fn boot() uses [net, ui] {
    profiles = ProfileApi.list()
    match ProfileApi.sign_in(active_profile_id) {
      Ok(session) => {
        ui.set_token(session.token)
        active_profile_name = session.profile_name
      }
      Err(_) => {}
    }
    sync_catalog()
  }

  fn next_spotlight() uses [ui] {
    if titles.len() > 1 {
      hero_index = (hero_index + 1) % titles.len()
    }
  }

  fn toggle_hero_fx() uses [ui] {
    hero_live_fx = !hero_live_fx
  }

  fn select_vault_solid(kind: String) uses [ui] {
    vault_solid = kind
  }

  fn toggle_reminder() uses [ui] {
    reminder_set = !reminder_set
    if reminder_set {
      ui.celebrate()
      ui.toast("Reminder set for Hyperion Fjord (4K Dolby Vision)!")
    } else {
      ui.toast("Reminder removed.")
    }
  }

  fn open_profiles() uses [ui] {
    profiles_open = true
  }

  fn close_profiles() uses [ui] {
    profiles_open = false
  }

  fn select_profile(p: Profile) uses [net, ui] {
    active_profile_id = p.id
    active_profile_name = p.name
    kids_mode = p.kids
    hero_index = 0
    profiles_open = false
    match ProfileApi.sign_in(p.id) {
      Ok(session) => { ui.set_token(session.token) }
      Err(_) => {}
    }
    status_banner = if p.kids {
      "Kids Mode active — family-friendly originals only."
    } else {
      "Watching as {p.name}"
    }
    ui.toast(status_banner)
    sync_catalog()
  }

  fn create_new_profile() uses [net, ui] {
    match ProfileApi.create(new_profile_name, "#9333EA", new_profile_kids) {
      Ok(created) => {
        new_profile_name = ""
        new_profile_kids = false
        profiles = ProfileApi.list()
        ui.celebrate()
        select_profile(created)
      }
      Err(msg) => {
        ui.toast(msg)
      }
    }
  }

  fn change_tab(tab: String) uses [net] {
    active_tab = tab
    hero_index = 0
    sync_catalog()
  }

  fn change_genre(genre: String) uses [net] {
    active_genre = genre
    hero_index = 0
    sync_catalog()
  }

  fn run_search() uses [net] {
    hero_index = 0
    sync_catalog()
  }

  fn clear_filters() uses [net] {
    active_tab = "Home"
    active_genre = "All"
    search_query = ""
    hero_index = 0
    sync_catalog()
  }

  fn toggle_list(tid: String) uses [net, ui] {
    match PlaybackApi.toggle_my_list(active_profile_id, tid) {
      Ok(entry) => {
        watch_entries = PlaybackApi.entries(active_profile_id)
        if entry.in_list {
          ui.burst()
          status_banner = "Saved to My List"
          ui.toast("Added to My List")
        } else {
          status_banner = "Removed from My List"
          ui.toast("Removed from My List")
        }
      }
      Err(msg) => { status_banner = msg }
    }
  }

  fn like_now(tid: String, label: String) uses [net, ui] {
    match PlaybackApi.like_title(tid) {
      Ok(updated) => {
        ui.celebrate()
        ui.toast("{label} · {updated.name} ({updated.likes_count} likes)")
        sync_catalog()
      }
      Err(msg) => { ui.toast(msg) }
    }
  }

  fn open_details(t: Title) uses [net] {
    detail_id = t.id
    detail_reviews = PlaybackApi.reviews(t.id)
    review_comment = ""
    review_stars = "5"
    detail_open = true
  }

  fn close_details() uses [ui] {
    detail_open = false
  }

  fn submit_review() uses [net, ui] {
    if detail_id == "" {
      return
    }
    let stars_num = review_stars.parse_int().unwrap_or(5)
    match PlaybackApi.add_review(detail_id, active_profile_name, stars_num, review_comment) {
      Ok(_) => {
        review_comment = ""
        detail_reviews = PlaybackApi.reviews(detail_id)
        ui.celebrate()
        ui.toast("Review published!")
      }
      Err(msg) => { ui.toast(msg) }
    }
  }

  fn start_watch(t: Title) uses [net, ui] {
    let existing = watch_entries.find((e) => e.title_id == t.id)
    let start_sec = match existing {
      some(e) => if e.completed { 0 } else { e.progress_sec }
      none => 0
    }
    let total_sec = if t.duration_min > 0 { t.duration_min * 60 } else { 3600 }
    let initial_pos = if start_sec == 0 { 45 } else { start_sec }

    player_title_id = t.id
    player_title_name = t.name
    player_title_kind = t.kind
    player_scene = t.trailer_scene
    player_duration_sec = total_sec
    player_sec = initial_pos
    player_episode = 1
    player_paused = false
    detail_open = false
    player_open = true
    ui.pulse()

    match PlaybackApi.save_progress(active_profile_id, t.id, initial_pos) {
      Ok(_) => { watch_entries = PlaybackApi.entries(active_profile_id) }
      Err(_) => {}
    }
  }

  fn toggle_pause() uses [ui] {
    player_paused = !player_paused
  }

  fn skip_intro() uses [net, ui] {
    let target = if player_sec < 120 { 120 } else { player_sec + 90 }
    let clamped = if target > player_duration_sec { player_duration_sec } else { target }
    player_sec = clamped
    ui.toast("Skipped Intro ⏭")
    if player_title_id != "" {
      let _ = PlaybackApi.save_progress(active_profile_id, player_title_id, clamped)
      watch_entries = PlaybackApi.entries(active_profile_id)
    }
  }

  fn switch_episode(ep: Int) uses [ui] {
    player_episode = ep
    player_sec = 30
    player_paused = false
    ui.toast("Switched to Episode {ep}")
  }

  fn cycle_audio() uses [ui] {
    player_audio = if player_audio == "Dolby Atmos" { "Spatial 5.1" } else { "Dolby Atmos" }
  }

  fn cycle_subs() uses [ui] {
    player_subs = if player_subs == "CC: English" {
      "CC: Español"
    } else if player_subs == "CC: Español" {
      "CC: Off"
    } else {
      "CC: English"
    }
  }

  fn seek_delta(delta: Int) uses [net] {
    let raw = player_sec + delta
    let clamped = if raw < 0 { 0 } else if raw > player_duration_sec { player_duration_sec } else { raw }
    player_sec = clamped
    if player_title_id != "" {
      match PlaybackApi.save_progress(active_profile_id, player_title_id, clamped) {
        Ok(_) => { watch_entries = PlaybackApi.entries(active_profile_id) }
        Err(_) => {}
      }
    }
  }

  fn close_player() uses [net] {
    if player_title_id != "" {
      let _ = PlaybackApi.save_progress(active_profile_id, player_title_id, player_sec)
      watch_entries = PlaybackApi.entries(active_profile_id)
    }
    player_open = false
  }

  fn reset_watch(tid: String) uses [net, ui] {
    let _ = PlaybackApi.reset_progress(active_profile_id, tid)
    watch_entries = PlaybackApi.entries(active_profile_id)
    ui.toast("Removed from Continue Watching")
  }

  on_mount { boot() }

  render {
    Page(title: "OnzaFlix — Stream 4K Originals", lang: "en", theme: "Netflix", class: "onza-page") {
      Column(gap: 22, width: "full") {
        // 1. Sticky Netflix Cinema Navbar
        Row(justify: "between", align: "center", gap: 16, compact: "wrap", class: "onza-nav") {
          Row(align: "center", gap: 16, compact: "wrap") {
            Text("ONZAFLIX", class: "onza-brand")
            Badge(text: "● 4K LIVE", tone: "danger", class: "onza-live-pill")
            Tabs(
              items: ["Home", "Movies", "Series", "My List"],
              active: active_tab,
              on_change: (tab) => change_tab(tab)
            )
          }

          Row(align: "center", gap: 10, compact: "wrap") {
            Input(
              value: bind search_query,
              kind: "search",
              placeholder: "Search titles, cast...",
              on_submit: run_search
            )
            Button(label: "Search", variant: "secondary", size: "sm", on_click: run_search)
            Button(
              label: "👤 {active_profile_name}",
              variant: "ghost",
              size: "sm",
              class: "onza-profile-chip onza-profile-chip-active",
              on_click: open_profiles
            )
            Link(to: "/studio", label: "Studio", variant: "button")
          }
        }

        // 2. Quick Profile Strip & Live Status
        Row(justify: "between", align: "center", gap: 12, compact: "wrap") {
          Row(align: "center", gap: 8, compact: "wrap") {
            Text("Who's watching:", class: "onza-meta-muted")
            for p in profiles {
              Button(
                key: p.id,
                label: if p.kids && p.name != "Kids" { "{p.name} (Kids)" } else { p.name },
                size: "sm",
                variant: if p.id == active_profile_id { "primary" } else { "ghost" },
                class: if p.id == active_profile_id { "onza-profile-chip onza-profile-chip-active" } else { "onza-profile-chip" },
                on_click: () => select_profile(p)
              )
            }
            Button(label: "+ Manage", variant: "ghost", size: "sm", on_click: open_profiles)
          }
          if status_banner != "" {
            Badge(text: status_banner, tone: "info")
          }
        }

        // 3. Full-Bleed Animated Netflix Hero Billboard
        if let some(hero) = hero_title {
          Motion(effect: "rise", duration: 420, key: hero.id) {
            Card(padding: 28, class: "onza-hero") {
              Split(gap: 28) {
                Column(gap: 13) {
                  Row(align: "center", gap: 8, compact: "wrap") {
                    if hero.original {
                      Badge(text: "O ORIGINAL", tone: "danger")
                    }
                    Badge(text: "4K HDR · ATMOS", tone: "info")
                    Badge(text: hero.maturity, tone: "warning")
                    if hero.trending_rank > 0 && hero.trending_rank <= 10 {
                      Badge(text: "#{hero.trending_rank} in Top 10 Today", tone: "accent", class: "onza-rank-badge")
                    }
                  }
                  Heading(hero.name, class: "onza-hero-title")
                  Row(align: "center", gap: 14, compact: "wrap") {
                    Text("{hero.match_score}% Match", class: "onza-match")
                    Text("{hero.year}", class: "onza-meta-muted")
                    Text(format_runtime(hero), class: "onza-meta-muted")
                    Text("❤️ {hero.likes_count}", class: "onza-meta-muted")
                  }
                  Text(hero.tagline, class: "onza-tagline")
                  Text(hero.synopsis, class: "onza-synopsis")
                  Row(align: "center", gap: 10, compact: "wrap") {
                    Button(
                      label: "▶  Play",
                      variant: "primary",
                      size: "lg",
                      class: "onza-btn-play",
                      on_click: () => start_watch(hero)
                    )
                    Button(
                      label: if in_list_ids.contains(hero.id) { "✓ My List" } else { "+ My List" },
                      variant: "secondary",
                      size: "lg",
                      class: "onza-btn-glass",
                      on_click: () => toggle_list(hero.id)
                    )
                    Button(
                      label: "👍 Like",
                      variant: "ghost",
                      size: "lg",
                      class: "onza-btn-glass",
                      on_click: () => like_now(hero.id, "Liked!")
                    )
                    Button(
                      label: "ⓘ More Info",
                      variant: "ghost",
                      size: "lg",
                      class: "onza-btn-glass",
                      on_click: () => open_details(hero)
                    )
                  }
                  Row(align: "center", gap: 10, compact: "wrap") {
                    Button(
                      label: "Next Spotlight →",
                      variant: "ghost",
                      size: "sm",
                      on_click: next_spotlight
                    )
                    Button(
                      label: if hero_live_fx { "Switch to Poster" } else { "Live 4K Trailer FX" },
                      variant: "ghost",
                      size: "sm",
                      on_click: toggle_hero_fx
                    )
                  }
                }
                Column(gap: 10) {
                  if hero_live_fx {
                    Column(class: "onza-hero-stage") {
                      Canvas(width: 640, height: 340, fps: 30, duration: 12000) {
                        Shader(
                          kind: if hero.trailer_scene == "plasma" { "plasma" } else if hero.trailer_scene == "ocean" { "ocean" } else { "aurora" },
                          speed: 135,
                          intensity: 94
                        )
                        Particles(
                          kind: if hero.trailer_scene == "plasma" { "sparks" } else { "stars" },
                          count: 55,
                          speed: 75
                        )
                        Circle(x: 320 + 130 * math.cos(seconds * 1.1), y: 170 + 44 * math.sin(seconds * 1.7), radius: 22, fill: hero.accent_primary)
                        Circle(x: 320 - 110 * math.sin(seconds * 0.9), y: 170 + 38 * math.cos(seconds * 1.3), radius: 12, fill: "#FFFFFF")
                      }
                    }
                  } else {
                    Image(
                      src: poster_uri(hero),
                      alt: hero.name,
                      class: "onza-hero-art",
                      on_click: () => start_watch(hero)
                    )
                  }
                  Row(justify: "between", align: "center") {
                    Text("Starring: {hero.cast_list}", class: "onza-meta-muted")
                    Badge(text: if hero_live_fx { "LIVE SHADER PREVIEW" } else { "HD POSTER" }, tone: "accent")
                  }
                }
              }
            }
          }
        }

        // 4. Continue Watching Horizontal Rail (Netflix Red Progress Bars!)
        if active_tab == "Home" && continue_entries.len() > 0 {
          Column(gap: 8) {
            Subheading("Continue Watching for {active_profile_name}", class: "onza-section-title")
            Row(gap: 18, class: "onza-rail") {
              for entry in continue_entries {
                if let some(t) = titles.find((item) => item.id == entry.title_id) {
                  Card(key: entry.id, padding: 12, class: "onza-poster-card onza-rail-card") {
                    Column(gap: 8, class: "onza-progress") {
                      Image(
                        src: poster_uri(t),
                        alt: t.name,
                        class: "onza-poster-img",
                        on_click: () => start_watch(t)
                      )
                      Row(justify: "between", align: "center") {
                        Text(t.name, class: "onza-card-title")
                        Text("{progress_pct(entry)}%", class: "onza-match")
                      }
                      ProgressBar(
                        value: progress_pct(entry),
                        max: 100,
                        label: "{format_clock(entry.progress_sec)} / {format_clock(entry.duration_sec)}"
                      )
                      Row(justify: "between", align: "center", gap: 8) {
                        Button(label: "▶ Resume", variant: "primary", size: "sm", on_click: () => start_watch(t))
                        Button(label: "Remove", variant: "ghost", size: "sm", on_click: () => reset_watch(t.id))
                      }
                    }
                  }
                }
              }
            }
          }
        }

        // 5. Signature Netflix TOP 10 Today Horizontal Rail (Giant Outlined Numerals!)
        if active_tab == "Home" && active_genre == "All" && search_query == "" && trending_titles.len() > 0 {
          Column(gap: 8) {
            Row(justify: "between", align: "center") {
              Subheading("Top 10 in OnzaFlix Today", class: "onza-section-title")
              Badge(text: "SCROLL HORIZONTALLY →", tone: "neutral")
            }
            Row(gap: 18, class: "onza-rail") {
              for t in trending_titles {
                Card(key: "top-{t.id}", padding: 12, class: "onza-poster-card onza-top10-card") {
                  Column(gap: 8) {
                    Image(
                      src: top10_poster_uri(t),
                      alt: "#{t.trending_rank} {t.name}",
                      class: "onza-top10-img",
                      on_click: () => open_details(t)
                    )
                    Row(justify: "between", align: "center") {
                      Text("{t.year} · {t.maturity} · {format_runtime(t)}", class: "onza-meta-muted")
                      Text("❤️ {t.likes_count}", class: "onza-meta-muted")
                    }
                    Row(gap: 8) {
                      Button(label: "▶ Play", variant: "primary", size: "sm", on_click: () => start_watch(t))
                      Button(
                        label: if in_list_ids.contains(t.id) { "✓ Saved" } else { "+ List" },
                        variant: "secondary",
                        size: "sm",
                        on_click: () => toggle_list(t.id)
                      )
                      Button(label: "Info", variant: "ghost", size: "sm", on_click: () => open_details(t))
                    }
                  }
                }
              }
            }
          }
        }

        // 6. Interactive 3D & Live Landscape "Coming Soon" OnzaFlix 4K Vault Banner
        if active_tab == "Home" && active_genre == "All" && search_query == "" {
          Card(padding: 24, class: "onza-3d-banner") {
            Column(gap: 16) {
              Row(justify: "between", align: "center", compact: "wrap") {
                Row(align: "center", gap: 10, compact: "wrap") {
                  Badge(text: "COMING SOON · SUMMER 2026", tone: "danger")
                  Subheading("Hyperion Fjord — Interactive 4K World & 3D Relic Preview", class: "onza-section-title")
                }
                Button(
                  label: if reminder_set { "✓ Reminder Active" } else { "🔔 Remind Me" },
                  variant: if reminder_set { "secondary" } else { "primary" },
                  size: "sm",
                  on_click: toggle_reminder
                )
              }
              Split(gap: 20) {
                Column(gap: 8) {
                  Column(class: "onza-3d-viewport") {
                    Landscape(
                      sky: "aurora",
                      terrain: "fjord",
                      wind: 46,
                      intensity: 90,
                      speed: 120,
                      village: true,
                      alt: "Hyperion Fjord animated aurora backdrop"
                    )
                  }
                  Text("Live procedural Nordic aurora cinematography rendered at 60fps in pure Onza.", class: "onza-meta-muted")
                }
                Column(gap: 10) {
                  Column(class: "onza-3d-viewport") {
                    Solid(
                      kind: vault_solid,
                      speed: 26,
                      particles: 110,
                      alt: "Interactive 3D holographic relic from Hyperion Fjord"
                    )
                  }
                  Row(justify: "between", align: "center", compact: "wrap") {
                    Text("Drag to spin 3D Relic:", class: "onza-meta-muted")
                    Row(gap: 6) {
                      Button(label: "Torus", size: "sm", variant: if vault_solid == "torus" { "primary" } else { "ghost" }, on_click: () => select_vault_solid("torus"))
                      Button(label: "Crystal", size: "sm", variant: if vault_solid == "crystal" { "primary" } else { "ghost" }, on_click: () => select_vault_solid("crystal"))
                      Button(label: "Diamond", size: "sm", variant: if vault_solid == "diamond" { "primary" } else { "ghost" }, on_click: () => select_vault_solid("diamond"))
                      Button(label: "Cube", size: "sm", variant: if vault_solid == "cube" { "primary" } else { "ghost" }, on_click: () => select_vault_solid("cube"))
                    }
                  }
                }
              }
            }
          }
        }

        // 7. Genre Filter Strip
        Row(justify: "between", align: "center", gap: 12, compact: "wrap") {
          Tabs(
            items: ["All", "Sci-Fi", "Thriller", "Action", "Drama", "Documentary"],
            active: active_genre,
            on_change: (g) => change_genre(g)
          )
          if active_genre != "All" || search_query != "" || active_tab != "Home" {
            Button(label: "Reset Filters", variant: "ghost", size: "sm", on_click: clear_filters)
          }
        }

        // 8. My List View vs. Curated Horizontal Rails & Filtered Catalog
        if loading {
          Spinner(label: "Loading OnzaFlix catalog...", size: "lg")
        } else if active_tab == "My List" {
          Column(gap: 12) {
            Subheading("My List ({my_list_titles.len()})", class: "onza-section-title")
            if my_list_titles.is_empty() {
              EmptyState(
                title: "Your list is empty",
                subtitle: "Tap '+ My List' on any movie or series to save it for later."
              )
            } else {
              Grid(columns: 3, gap: 18) {
                for t in my_list_titles {
                  Card(key: t.id, padding: 12, class: "onza-poster-card") {
                    Column(gap: 8) {
                      Image(src: poster_uri(t), alt: t.name, class: "onza-poster-img", on_click: () => open_details(t))
                      Row(justify: "between", align: "center") {
                        Text(t.name, class: "onza-card-title")
                        Badge(text: t.maturity, tone: "neutral")
                      }
                      Text("{t.match_score}% Match · {t.genre} · {t.year}", class: "onza-meta-muted")
                      Row(gap: 8) {
                        Button(label: "▶ Play", variant: "primary", size: "sm", on_click: () => start_watch(t))
                        Button(label: "Remove", variant: "ghost", size: "sm", on_click: () => toggle_list(t.id))
                      }
                    }
                  }
                }
              }
            }
          }
        } else if titles.is_empty() {
          EmptyState(
            title: "No titles match your search",
            subtitle: "Try clearing filters or switching out of Kids mode."
          )
        } else {
          Column(gap: 24) {
            if active_tab == "Home" && active_genre == "All" && search_query == "" && scifi_titles.len() > 0 {
              Column(gap: 8) {
                Subheading("Sci-Fi & Space Originals", class: "onza-section-title")
                Row(gap: 18, class: "onza-rail") {
                  for t in scifi_titles {
                    Card(key: "sf-{t.id}", padding: 12, class: "onza-poster-card onza-rail-card") {
                      Column(gap: 8) {
                        Image(src: poster_uri(t), alt: t.name, class: "onza-poster-img", on_click: () => open_details(t))
                        Row(justify: "between", align: "center") {
                          Text(t.name, class: "onza-card-title")
                          Text("{t.match_score}% Match", class: "onza-match")
                        }
                        Text("{t.year} · {t.maturity} · {format_runtime(t)}", class: "onza-meta-muted")
                        Row(gap: 8) {
                          Button(label: "▶ Play", variant: "primary", size: "sm", on_click: () => start_watch(t))
                          Button(label: "👍 {t.likes_count}", variant: "ghost", size: "sm", on_click: () => like_now(t.id, "Liked!"))
                          Button(label: "Info", variant: "ghost", size: "sm", on_click: () => open_details(t))
                        }
                      }
                    }
                  }
                }
              }
            }

            if active_tab == "Home" && active_genre == "All" && search_query == "" && thriller_action_titles.len() > 0 {
              Column(gap: 8) {
                Subheading("Edge-of-Your-Seat Thrillers & Action", class: "onza-section-title")
                Row(gap: 18, class: "onza-rail") {
                  for t in thriller_action_titles {
                    Card(key: "ta-{t.id}", padding: 12, class: "onza-poster-card onza-rail-card") {
                      Column(gap: 8) {
                        Image(src: poster_uri(t), alt: t.name, class: "onza-poster-img", on_click: () => open_details(t))
                        Row(justify: "between", align: "center") {
                          Text(t.name, class: "onza-card-title")
                          Badge(text: t.genre, tone: "danger")
                        }
                        Text("{t.year} · {t.maturity} · {format_runtime(t)}", class: "onza-meta-muted")
                        Row(gap: 8) {
                          Button(label: "▶ Play", variant: "primary", size: "sm", on_click: () => start_watch(t))
                          Button(
                            label: if in_list_ids.contains(t.id) { "✓ Saved" } else { "+ List" },
                            variant: "secondary",
                            size: "sm",
                            on_click: () => toggle_list(t.id)
                          )
                          Button(label: "Info", variant: "ghost", size: "sm", on_click: () => open_details(t))
                        }
                      }
                    }
                  }
                }
              }
            }

            Column(gap: 12) {
              Subheading(
                if active_genre == "All" { "Browse Full Catalog ({titles.len()})" } else { "{active_genre} ({titles.len()})" },
                class: "onza-section-title"
              )
              Grid(columns: 3, gap: 18) {
                for t in titles {
                  Card(key: t.id, padding: 12, class: "onza-poster-card") {
                    Column(gap: 8) {
                      Image(src: poster_uri(t), alt: t.name, class: "onza-poster-img", on_click: () => open_details(t))
                      Row(justify: "between", align: "center") {
                        Text(t.name, class: "onza-card-title")
                        Badge(text: t.kind, tone: "neutral")
                      }
                      Text("{t.year} · {t.maturity} · {format_runtime(t)}", class: "onza-meta-muted")
                      Text(t.tagline, class: "onza-meta-muted")
                      Row(gap: 8) {
                        Button(label: "▶ Play", variant: "primary", size: "sm", on_click: () => start_watch(t))
                        Button(
                          label: if in_list_ids.contains(t.id) { "✓ Saved" } else { "+ List" },
                          variant: "secondary",
                          size: "sm",
                          on_click: () => toggle_list(t.id)
                        )
                        Button(label: "Info", variant: "ghost", size: "sm", on_click: () => open_details(t))
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }

      // 9. Netflix "Who's Watching?" Profile Picker & Creator Modal
      Modal(
        open: profiles_open,
        title: "Who's Watching?",
        subtitle: "Switch profiles for personalized Continue Watching, My List, and Kids Mode filtering.",
        on_close: close_profiles
      ) {
        Column(gap: 16) {
          Grid(columns: 3, gap: 14) {
            for p in profiles {
              Card(key: "tile-{p.id}", padding: 16, class: "onza-profile-tile") {
                Column(gap: 10) {
                  Row(justify: "between", align: "center") {
                    Avatar(name: p.name, size: "lg", tone: if p.kids { "success" } else { "danger" })
                    if p.kids {
                      Badge(text: "KIDS", tone: "success")
                    } else if p.id == active_profile_id {
                      Badge(text: "ACTIVE", tone: "danger")
                    }
                  }
                  Text(p.name, class: "onza-card-title")
                  Button(
                    label: if p.id == active_profile_id { "Watching Now" } else { "Switch Profile" },
                    variant: if p.id == active_profile_id { "secondary" } else { "primary" },
                    size: "sm",
                    on_click: () => select_profile(p)
                  )
                }
              }
            }
          }
          Divider()
          Subheading("Add New Profile")
          Row(gap: 10, align: "end", compact: "wrap") {
            Input(
              value: bind new_profile_name,
              label: "Profile Name",
              placeholder: "e.g. Sofia",
              grow: true,
              on_submit: create_new_profile
            )
            Checkbox(checked: bind new_profile_kids, label: "Kids Safe Mode")
            Text("Kids Safe", muted: true)
            Button(label: "+ Create", variant: "primary", on_click: create_new_profile)
          }
        }
      }

      // 10. Title Details + Community Reviews Modal
      Modal(
        open: detail_open,
        title: match detail_title { some(t) => t.name none => "Title Details" },
        subtitle: match detail_title { some(t) => "{t.match_score}% Match · {t.year} · {t.maturity} · {format_runtime(t)}" none => "" },
        on_close: close_details
      ) {
        if let some(t) = detail_title {
          Column(gap: 14) {
            Image(src: poster_uri(t), alt: t.name, class: "onza-hero-art", on_click: () => start_watch(t))
            Text(t.tagline, class: "onza-tagline")
            Text(t.synopsis, class: "onza-synopsis")
            Text("Cast: {t.cast_list}", class: "onza-meta-muted")
            Row(gap: 10, compact: "wrap") {
              Button(label: "▶ Play Now", variant: "primary", class: "onza-btn-play", on_click: () => start_watch(t))
              Button(
                label: if in_list_ids.contains(t.id) { "✓ In My List" } else { "+ My List" },
                variant: "secondary",
                on_click: () => toggle_list(t.id)
              )
              Button(label: "❤️ Like ({t.likes_count})", variant: "ghost", on_click: () => like_now(t.id, "Loved it!"))
            }
            Divider()
            Subheading("Viewer Reviews ({detail_reviews.len()})")
            Row(gap: 8, align: "end", compact: "wrap") {
              Select(
                value: bind review_stars,
                label: "Rating",
                options: ["5", "4", "3", "2", "1"]
              )
              Input(
                value: bind review_comment,
                label: "Write a review",
                placeholder: "Share your thoughts...",
                grow: true,
                on_submit: submit_review
              )
              Button(label: "Post", variant: "primary", on_click: submit_review)
            }
            if detail_reviews.is_empty() {
              Text("No reviews yet. Be the first to rate {t.name}!", class: "onza-meta-muted")
            } else {
              Column(gap: 8) {
                for rev in detail_reviews {
                  Card(key: rev.id, padding: 10, class: "onza-review-card") {
                    Column(gap: 4) {
                      Row(justify: "between", align: "center") {
                        Text(rev.profile_name, class: "onza-card-title")
                        Text(stars_text(rev.stars), class: "onza-match")
                      }
                      Text(rev.comment, class: "onza-synopsis")
                    }
                  }
                }
              }
            }
          }
        }
      }

      // 11. Interactive Cinema Watch Player Modal (4K Shader + Particles + Skip Intro + Episodes + Reactions)
      Modal(
        open: player_open,
        title: "Now Playing — {player_title_name}",
        subtitle: if player_paused {
          "Paused · {format_clock(player_sec)} · {player_audio} · {player_subs}"
        } else {
          "4K HDR · {player_audio} · {player_subs} · {format_clock(player_sec)} / {format_clock(player_duration_sec)}"
        },
        on_close: close_player
      ) {
        Column(gap: 14, class: "onza-progress") {
          Column(class: "onza-player-stage") {
            Canvas(width: 840, height: 340, fps: 30, duration: 12000, paused: player_paused) {
              Shader(
                kind: if player_scene == "plasma" { "plasma" } else if player_scene == "ocean" { "ocean" } else { "aurora" },
                speed: 140,
                intensity: 96
              )
              Particles(
                kind: if player_scene == "plasma" { "sparks" } else { "stars" },
                count: 64,
                speed: 80
              )
              Circle(x: 420 + 210 * math.cos(seconds * 1.1), y: 170 + 62 * math.sin(seconds * 1.6), radius: 26, fill: "#E50914")
              Circle(x: 420 - 160 * math.sin(seconds * 0.8), y: 170 + 48 * math.cos(seconds * 1.4), radius: 14, fill: "#FFFFFF")
            }
          }
          Row(justify: "between", align: "center", compact: "wrap") {
            Row(gap: 8, align: "center", compact: "wrap") {
              if player_title_kind == "Series" {
                Button(label: "Ep 1", size: "sm", variant: if player_episode == 1 { "primary" } else { "ghost" }, on_click: () => switch_episode(1))
                Button(label: "Ep 2", size: "sm", variant: if player_episode == 2 { "primary" } else { "ghost" }, on_click: () => switch_episode(2))
                Button(label: "Ep 3", size: "sm", variant: if player_episode == 3 { "primary" } else { "ghost" }, on_click: () => switch_episode(3))
              }
              Button(label: player_audio, size: "sm", variant: "ghost", on_click: cycle_audio)
              Button(label: player_subs, size: "sm", variant: "ghost", on_click: cycle_subs)
            }
            Button(label: "Skip Intro ⏭", size: "sm", variant: "secondary", class: "onza-skip-intro", on_click: skip_intro)
          }
          ProgressBar(
            value: if player_duration_sec > 0 { floor((player_sec * 100) / player_duration_sec) } else { 0 },
            max: 100,
            label: "{format_clock(player_sec)} / {format_clock(player_duration_sec)}"
          )
          Row(justify: "between", align: "center", gap: 10, compact: "wrap") {
            Row(gap: 8, compact: "wrap") {
              Button(
                label: if player_paused { "▶ Resume" } else { "❚❚ Pause" },
                variant: "primary",
                on_click: toggle_pause
              )
              Button(label: "-5m", variant: "secondary", on_click: () => seek_delta(-300))
              Button(label: "+10m", variant: "secondary", on_click: () => seek_delta(600))
              Button(label: "🔥 Love", variant: "ghost", on_click: () => like_now(player_title_id, "🔥 Mind Blown!"))
            }
            Button(label: "Save & Exit", variant: "danger", on_click: close_player)
          }
        }
      }
    }
  }
}
