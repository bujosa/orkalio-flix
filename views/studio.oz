// Creator & Catalog Studio dashboard (/studio) — live stats, publish originals, and manage catalog.
import "../models"
import "../services"
import "./posters"

view OnzaFlixStudio() uses [ui, net] {
  state stats: StudioStats = StudioStats(
    total_titles: 0,
    total_movies: 0,
    total_series: 0,
    total_profiles: 0,
    total_reviews: 0,
    total_views: 0,
    region: "us-east"
  )
  state titles: List<Title> = []
  state signed_in: Bool = false
  state message: String = ""
  state error: String = ""

  state form_name: String = ""
  state form_tagline: String = ""
  state form_synopsis: String = ""
  state form_genre: String = "Sci-Fi"
  state form_kind: String = "Movie"
  state form_year: String = "2026"
  state form_maturity: String = "PG-13"
  state form_duration: String = "112"
  state form_accent: String = "#E50914"
  state form_scene: String = "aurora"

  fn reload() uses [net] {
    stats = CatalogApi.stats()
    titles = CatalogApi.list(none, none, none, some(false))
  }

  fn sign_in_director() uses [net, ui] {
    match ProfileApi.sign_in("p-alex") {
      Ok(session) => {
        ui.set_token(session.token)
        signed_in = true
        error = ""
        message = "Authenticated as {session.profile_name} ({session.role}) via HMAC-SHA256 bearer token."
      }
      Err(msg) => { error = msg }
    }
  }

  fn publish_title() uses [net] {
    error = ""
    message = ""
    let yr = form_year.parse_int().unwrap_or(2026)
    let dur = form_duration.parse_int().unwrap_or(110)
    match CatalogApi.create_title(
      form_name,
      form_tagline,
      form_synopsis,
      form_genre,
      form_kind,
      yr,
      form_maturity,
      dur,
      form_accent,
      form_scene
    ) {
      Ok(created) => {
        form_name = ""
        form_tagline = ""
        form_synopsis = ""
        message = "Published '{created.name}' to the live catalog!"
        reload()
      }
      Err(msg) => { error = msg }
    }
  }

  fn remove_title(id: String) uses [net] {
    error = ""
    match CatalogApi.delete_title(id) {
      Ok(_) => {
        message = "Removed title from catalog."
        reload()
      }
      Err(msg) => { error = msg }
    }
  }

  on_mount {
    sign_in_director()
    reload()
  }

  render {
    Page(title: "OnzaFlix Studio — Catalog Admin", lang: "en", theme: "Netflix", class: "onza-page") {
      Column(gap: 20, width: "full") {
        Row(justify: "between", align: "center", gap: 16, compact: "wrap", class: "onza-nav") {
          Row(align: "center", gap: 14) {
            Text("ONZAFLIX STUDIO", class: "onza-brand")
            Badge(text: "Region: {stats.region}", tone: "info")
          }
          Row(align: "center", gap: 10) {
            Link(to: "/", label: "← Back to Browse", variant: "button")
            if !signed_in {
              Button(label: "Sign In", variant: "primary", size: "sm", on_click: sign_in_director)
            } else {
              Badge(text: "Director Token Active", tone: "success")
            }
          }
        }

        if message != "" {
          Banner(text: message, tone: "success")
        }
        if error != "" {
          Banner(text: error, tone: "error")
        }

        // Live Studio KPIs
        Grid(columns: 4, gap: 14) {
          Stat(label: "Total Titles", value: "{stats.total_titles}", tone: "accent")
          Stat(label: "Movies / Series", value: "{stats.total_movies} / {stats.total_series}", tone: "info")
          Stat(label: "Total Streams", value: "{stats.total_views}", tone: "success")
          Stat(label: "Reviews & Profiles", value: "{stats.total_reviews} / {stats.total_profiles}", tone: "neutral")
        }

        // Publish New Original Form
        Card(padding: 20, class: "onza-studio-card") {
          Column(gap: 14) {
            Subheading("Publish New OnzaFlix Original")
            Row(gap: 12, compact: "wrap") {
              Input(value: bind form_name, label: "Title Name", placeholder: "e.g. Quantum Horizon", grow: true)
              Input(value: bind form_tagline, label: "Tagline", placeholder: "One unforgettable line...", grow: true)
            }
            Textarea(value: bind form_synopsis, label: "Synopsis", placeholder: "Describe the story...")
            Row(gap: 12, compact: "wrap") {
              Select(value: bind form_genre, label: "Genre", options: ["Sci-Fi", "Thriller", "Action", "Drama", "Documentary"])
              Select(value: bind form_kind, label: "Format", options: ["Movie", "Series"])
              Select(value: bind form_maturity, label: "Maturity", options: ["TV-MA", "R", "PG-13", "TV-14", "PG", "TV-G"])
              Select(value: bind form_scene, label: "Player Shader", options: ["aurora", "plasma", "ocean"])
            }
            Row(gap: 12, align: "end", compact: "wrap") {
              Input(value: bind form_year, label: "Year", kind: "number")
              Input(value: bind form_duration, label: "Duration (min)", kind: "number")
              Select(value: bind form_accent, label: "Poster Accent", options: ["#E50914", "#2563EB", "#7C3AED", "#0D9488", "#EA580C", "#D97706"])
              Button(label: "+ Publish Title", variant: "primary", on_click: publish_title)
            }
          }
        }

        // Catalog Management Grid
        Column(gap: 12) {
          Subheading("Live Catalog ({titles.len()} titles)")
          Grid(columns: 3, gap: 14) {
            for t in titles {
              Card(key: t.id, padding: 12, class: "onza-poster-card") {
                Column(gap: 8) {
                  Image(src: poster_uri(t), alt: t.name, height: 145, class: "onza-poster-img")
                  Row(justify: "between", align: "center") {
                    Text(t.name, class: "onza-card-title")
                    Badge(text: "{t.views_count} views", tone: "info")
                  }
                  Text("{t.genre} · {t.kind} · {t.year} · {t.maturity}", class: "onza-meta-muted")
                  Button(label: "Delete Title", variant: "danger", size: "sm", on_click: () => remove_title(t.id))
                }
              }
            }
          }
        }
      }
    }
  }
}
