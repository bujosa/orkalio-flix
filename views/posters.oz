// Netflix-inspired dark cinema theme, bespoke genre SVG poster artwork, and signature Top-10 cards.
import "../models"

theme Netflix {
  primary: "#E50914"
  on_primary: "#FFFFFF"
  background: "#0A0A0E"
  surface: "#14141C"
  border: "#262634"
  text: "#F5F5F7"
  muted: "#A1A1AA"
  radius: 10
  spacing: 16
  motion: "rise"
  duration: 360
}

fn xml_safe(raw: String) -> String {
  raw.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;")
}

fn format_runtime(t: Title) -> String {
  if t.kind == "Series" {
    if t.seasons == 1 {
      "1 Season · {t.duration_min}m"
    } else {
      "{t.seasons} Seasons · {t.duration_min}m"
    }
  } else {
    let hrs = floor(t.duration_min / 60)
    let rem = t.duration_min % 60
    if hrs > 0 { "{hrs}h {rem}m" } else { "{rem}m" }
  }
}

fn format_clock(total_sec: Int) -> String {
  let clamped = if total_sec < 0 { 0 } else { total_sec }
  let mins = floor(clamped / 60)
  let secs = clamped % 60
  let s_pad = if secs < 10 { "0{secs}" } else { "{secs}" }
  "{mins}:{s_pad}"
}

fn progress_pct(entry: WatchEntry) -> Int {
  if entry.duration_sec <= 0 {
    return 0
  }
  let pct = floor((entry.progress_sec * 100) / entry.duration_sec)
  if pct > 100 { 100 } else if pct < 0 { 0 } else { pct }
}

fn episode_title(t: Title, ep: Int) -> String {
  if t.kind != "Series" {
    "Feature Presentation · 4K HDR"
  } else if ep == 1 {
    "S1:E1 · The Signal"
  } else if ep == 2 {
    "S1:E2 · Ghost Frequency"
  } else {
    "S1:E3 · Event Horizon"
  }
}

fn genre_artwork(t: Title) -> String {
  if t.genre == "Sci-Fi" {
    "<circle cx='355' cy='95' r='92' fill='none' stroke='{t.accent_primary}' stroke-width='2.5' opacity='0.65'/><circle cx='355' cy='95' r='64' fill='{t.accent_primary}' opacity='0.24'/><ellipse cx='355' cy='95' rx='136' ry='28' fill='none' stroke='#FFFFFF' stroke-width='1.5' opacity='0.38' transform='rotate(-16 355 95)'/><circle cx='92' cy='58' r='2.5' fill='#FFFFFF' opacity='0.85'/><circle cx='146' cy='42' r='1.8' fill='#FFFFFF' opacity='0.6'/><circle cx='228' cy='72' r='2' fill='#FFFFFF' opacity='0.75'/><circle cx='424' cy='50' r='2.2' fill='#FFFFFF' opacity='0.9'/><path d='M0 205 Q160 150 310 192 T480 165 L480 270 L0 270 Z' fill='#06060A' opacity='0.78'/>"
  } else if t.genre == "Thriller" {
    "<polygon points='260,0 480,0 380,270 140,270' fill='{t.accent_primary}' opacity='0.18'/><rect x='250' y='88' width='6' height='46' rx='3' fill='#FFFFFF' opacity='0.32'/><rect x='266' y='64' width='6' height='94' rx='3' fill='{t.accent_primary}' opacity='0.85'/><rect x='282' y='44' width='6' height='134' rx='3' fill='#FFFFFF' opacity='0.58'/><rect x='298' y='72' width='6' height='78' rx='3' fill='{t.accent_primary}' opacity='0.75'/><rect x='314' y='54' width='6' height='114' rx='3' fill='#FFFFFF' opacity='0.45'/><rect x='330' y='82' width='6' height='58' rx='3' fill='{t.accent_primary}' opacity='0.65'/><rect x='346' y='96' width='6' height='30' rx='3' fill='#FFFFFF' opacity='0.35'/><circle cx='285' cy='111' r='86' fill='none' stroke='{t.accent_primary}' stroke-width='1.5' opacity='0.35'/>"
  } else if t.genre == "Action" {
    "<polygon points='190,270 250,115 290,115 390,270' fill='{t.accent_primary}' opacity='0.24'/><line x1='310' y1='18' x2='252' y2='156' stroke='#FFFFFF' stroke-width='1.4' opacity='0.3'/><line x1='362' y1='10' x2='304' y2='148' stroke='{t.accent_primary}' stroke-width='2.2' opacity='0.68'/><line x1='418' y1='22' x2='360' y2='160' stroke='#FFFFFF' stroke-width='1.4' opacity='0.28'/><rect x='296' y='78' width='28' height='130' fill='#09090F' opacity='0.72'/><rect x='332' y='52' width='36' height='156' fill='#09090F' opacity='0.82'/><rect x='376' y='92' width='26' height='116' fill='#09090F' opacity='0.7'/><rect x='410' y='64' width='40' height='144' fill='#09090F' opacity='0.85'/>"
  } else if t.genre == "Drama" {
    "<circle cx='362' cy='76' r='34' fill='#FFFFFF' opacity='0.2'/><circle cx='362' cy='76' r='54' fill='{t.accent_primary}' opacity='0.22'/><path d='M0 182 L120 112 L220 162 L345 96 L480 170 L480 270 L0 270 Z' fill='#070A12' opacity='0.82'/><line x1='310' y1='190' x2='415' y2='190' stroke='#FFFFFF' stroke-width='2' opacity='0.22'/><line x1='330' y1='204' x2='395' y2='204' stroke='{t.accent_primary}' stroke-width='2' opacity='0.45'/>"
  } else {
    "<circle cx='348' cy='112' r='108' fill='none' stroke='{t.accent_primary}' stroke-width='1.5' opacity='0.35'/><circle cx='348' cy='112' r='74' fill='none' stroke='#FFFFFF' stroke-width='1.5' opacity='0.25'/><circle cx='348' cy='112' r='40' fill='{t.accent_primary}' opacity='0.32'/><polygon points='280,0 355,0 415,270 220,270' fill='#FFFFFF' opacity='0.06'/><circle cx='316' cy='82' r='4' fill='#FFFFFF' opacity='0.72'/><circle cx='382' cy='132' r='3' fill='#FFFFFF' opacity='0.62'/><circle cx='352' cy='158' r='2.5' fill='{t.accent_primary}' opacity='0.9'/>"
  }
}

fn poster_uri(t: Title) -> String {
  let title_txt = xml_safe(t.name)
  let genre_txt = xml_safe(t.genre.to_upper())
  let tag_txt = xml_safe(t.tagline)
  let art = genre_artwork(t)
  let kind_label = if t.kind == "Series" { "SERIES" } else { "FILM" }
  let badge = if t.original {
    "<rect x='22' y='18' width='18' height='22' rx='3' fill='#E50914'/><text x='31' y='34' text-anchor='middle' font-family='system-ui,sans-serif' font-size='14' font-weight='900' fill='#FFFFFF'>O</text><text x='48' y='34' font-family='system-ui,sans-serif' font-size='11' font-weight='800' letter-spacing='3.2' fill='#E4E4E7'>{kind_label}</text>"
  } else {
    "<text x='22' y='34' font-family='system-ui,sans-serif' font-size='11' font-weight='800' letter-spacing='3' fill='#E50914'>ONZAFLIX</text>"
  }
  let rank_pill = if t.trending_rank > 0 && t.trending_rank <= 10 {
    "<rect x='392' y='18' width='66' height='26' rx='5' fill='#E50914'/><text x='425' y='35' text-anchor='middle' font-family='system-ui,sans-serif' font-size='11' font-weight='900' letter-spacing='1' fill='#FFFFFF'>TOP {t.trending_rank}</text>"
  } else {
    ""
  }
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 480 270'><defs><linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='{t.accent_primary}' stop-opacity='0.88'/><stop offset='48%' stop-color='{t.accent_secondary}'/><stop offset='100%' stop-color='#08080C'/></linearGradient><linearGradient id='fade' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#08080C' stop-opacity='0.12'/><stop offset='54%' stop-color='#08080C' stop-opacity='0.48'/><stop offset='100%' stop-color='#08080C' stop-opacity='0.96'/></linearGradient></defs><rect width='480' height='270' fill='url(#bg)'/>{art}<rect width='480' height='270' fill='url(#fade)'/>{badge}{rank_pill}<text x='22' y='194' font-family='system-ui,sans-serif' font-size='11' font-weight='700' letter-spacing='2' fill='#D4D4D8'>{genre_txt} · {t.year} · {t.maturity}</text><text x='22' y='228' font-family='system-ui,sans-serif' font-size='28' font-weight='900' fill='#FFFFFF'>{title_txt}</text><text x='22' y='250' font-family='system-ui,sans-serif' font-size='12' fill='#A1A1AA'>{tag_txt}</text></svg>"
  "data:image/svg+xml;base64,{crypto.base64_encode(svg)}"
}

fn top10_poster_uri(t: Title) -> String {
  let title_txt = xml_safe(t.name)
  let genre_txt = xml_safe(t.genre.to_upper())
  let art = genre_artwork(t)
  let rank_str = "{t.trending_rank}"
  let svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 560 270'><defs><linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='{t.accent_primary}' stop-opacity='0.92'/><stop offset='52%' stop-color='{t.accent_secondary}'/><stop offset='100%' stop-color='#08080C'/></linearGradient><linearGradient id='numfill' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#272732'/><stop offset='100%' stop-color='#09090D'/></linearGradient><linearGradient id='fade' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#08080C' stop-opacity='0.08'/><stop offset='60%' stop-color='#08080C' stop-opacity='0.5'/><stop offset='100%' stop-color='#08080C' stop-opacity='0.96'/></linearGradient><clipPath id='card'><rect x='118' y='8' width='434' height='254' rx='14'/></clipPath></defs><rect width='560' height='270' fill='#0D0D13'/><text x='10' y='236' font-family='system-ui,sans-serif' font-size='228' font-weight='900' fill='url(#numfill)' stroke='#71717A' stroke-width='4.5'>{rank_str}</text><g clip-path='url(#card)' transform='translate(118,8) scale(0.904,0.94)'><rect width='480' height='270' fill='url(#bg)'/>{art}<rect width='480' height='270' fill='url(#fade)'/><rect x='22' y='18' width='18' height='22' rx='3' fill='#E50914'/><text x='31' y='34' text-anchor='middle' font-family='system-ui,sans-serif' font-size='14' font-weight='900' fill='#FFFFFF'>O</text><text x='48' y='34' font-family='system-ui,sans-serif' font-size='11' font-weight='800' letter-spacing='3' fill='#E4E4E7'>TOP 10</text><text x='22' y='204' font-family='system-ui,sans-serif' font-size='11' font-weight='700' letter-spacing='2' fill='#46D369'>{t.match_score}% MATCH · {genre_txt}</text><text x='22' y='238' font-family='system-ui,sans-serif' font-size='29' font-weight='900' fill='#FFFFFF'>{title_txt}</text></g><rect x='118' y='8' width='434' height='254' rx='14' fill='none' stroke='rgba(255,255,255,0.14)' stroke-width='1.5'/></svg>"
  "data:image/svg+xml;base64,{crypto.base64_encode(svg)}"
}

fn stars_text(n: Int) -> String {
  if n >= 5 { "★★★★★" }
  else if n == 4 { "★★★★☆" }
  else if n == 3 { "★★★☆☆" }
  else if n == 2 { "★★☆☆☆" }
  else { "★☆☆☆☆" }
}
