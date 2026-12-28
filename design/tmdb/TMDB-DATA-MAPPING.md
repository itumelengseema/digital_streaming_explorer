# TMDB Data Mapping - Phase 3 (Home, Movie Detail, TV Detail, Account & Settings)

Design reference for how every Phase 3 EpicStream screen maps to TMDB. The same contract is stored in the plugin as `ES_TMDB_MAPPING` (`src/55-data.js`) and is rendered on the Design System board.

> **Scope and provenance.** The plugin embeds a curated, offline design snapshot read from official TMDB pages/documentation in December 2026. It contains no API key, token or credential and makes **no network requests** (`networkAccess.allowedDomains: ["none"]`). Titles, artwork, credits, certifications, providers and episodes in the mock are real TMDB records for review only. Production code must call the live endpoints below and handle null/empty fields as described in [Graceful edge cases](#graceful-edge-cases).

## Global conventions

- **API base:** `https://api.themoviedb.org/3` (append `?language=en-US`; use `region=ZA` / `watch_region=ZA` where noted). Authentication is server-side only and never shipped in design assets or client bundles.
- **Market:** South Africa (`ZA`). ZA age certification and watch-provider availability go through `region=ZA` / `watch_region=ZA`.
- **Image base:** `https://image.tmdb.org/t/p/` + size + `file_path`.

| Surface | Asset | TMDB size | Notes |
| --- | --- | --- | --- |
| Home hero, detail hero, editorial feature, gallery backdrops | `backdrop_path` / `backdrops[].file_path` | `w533_and_h300_face` | Full-bleed; legibility scrims are drawn in Figma, never baked into the image. |
| Movie / TV poster rails, recommendation cards | `poster_path` | `w220_and_h330_face` (cards), `w342` (higher-density cards) | 2:3. Never generate a placeholder poster. |
| Episode card stills, TV teasers | `still_path` | `w227_and_h127_face` | 16:9. Missing still → neutral placeholder label. |
| Cast / crew / actor portraits | `profile_path` | `w138_and_h175_face` | Circular portrait crop; missing → neutral people glyph. |
| Provider logos | `logo_path` | TMDB provider logo sizes (`w185` / `w300`) | Missing → neutral TV glyph + `provider_name`. |
| Official video thumbnails | YouTube `key` | `https://img.youtube.com/vi/{key}/hqdefault.jpg` | Stored locally as stills for the design mock; production derives from the returned `key`. |

## Home

The 393 × 852 viewport and the full-length review frame both consume `ES_DATA.home`. The approved Phase 2 first screen is preserved: hero, Continue watching header and the three-card poster rail; discovery sections from the curated snapshot continue below the fold (all are in the full-length Home frame).

| Section | Source endpoint | Fields used | Snapshot example |
| --- | --- | --- | --- |
| Featured hero | `GET /movie/693134` | `title`, `backdrop_path`, `genres`, `runtime`, `vote_average` | Dune: Part Two — 2024 · Science Fiction · 2h 47m · 13, score 8.5 |
| Continue watching | **Not TMDB** — local EpicStream viewing state | Local progress percentages only | Oppenheimer 58%, Interstellar 32%, Arrival 84%; posters are real TMDB poster art |
| Trending now | `GET /trending/all/day?language=en-US` | `results[].id`, `title`/`name`, `backdrop_path`, `media_type`, `vote_average` | Deadpool & Wolverine, The Last of Us, Inside Out 2 |
| Now playing in cinemas | `GET /movie/now_playing?language=en-US&region=ZA` | `results[].title`, `poster_path`, `release_date`, `vote_average` | Avengers: Doomsday, Dune: Part Three, The Hunger Games: Sunrise on the Reaping |
| Popular movies | `GET /movie/popular?language=en-US&region=ZA` | `results[].title`, `poster_path`, `release_date`, `genre_ids`, `vote_average` | Spider-Man: Brand New Day, The Odyssey, War of the Worlds |
| Editorial feature (Shōgun) | `GET /tv/126308?language=en-US` | `name`, `overview`, `backdrop_path`, `first_air_date`, `vote_average` | Shōgun — 2024 · Drama · Returning Series |
| Popular TV shows | `GET /tv/popular?language=en-US` | `results[].name`, `poster_path`, `first_air_date`, `vote_average` | Game of Thrones, Only Murders in the Building, Grey's Anatomy |
| Upcoming releases | `GET /movie/upcoming?language=en-US&region=ZA` | `results[].title`, `poster_path`, `release_date` | The Beekeeper 2, Artificial, Children of Blood and Bone |
| Top-rated movies | `GET /movie/top_rated?language=en-US&region=ZA` | `results[].title`, `poster_path`, `vote_average`, `release_date` | The Shawshank Redemption 8.7, The Godfather 8.7, The Dark Knight 8.5 |
| Top-rated TV shows | `GET /tv/top_rated?language=en-US` | `results[].name`, `poster_path`, `vote_average`, `first_air_date` | Breaking Bad 8.9, Chernobyl 8.7, Arcane 8.8 |
| TV shows airing today | `GET /tv/airing_today?language=en-US` | `results[].name`, `poster_path`, `first_air_date`, `vote_average` | Emily in Paris, Jeopardy!, The Bold and the Beautiful |
| Browse by genre | `GET /genre/movie/list?language=en-US` + `GET /genre/tv/list?language=en-US` | `genres[].id`, `genres[].name` | Science Fiction 878, Drama 18, Action & Adventure 10759, Animation 16, Thriller 53, Comedy 35 |
| Popular actors | `GET /person/popular?language=en-US` | `results[].id`, `name`, `profile_path`, `known_for_department` | Timothée Chalamet, Zendaya, Florence Pugh, Pedro Pascal, Bella Ramsey, Austin Butler |

## Movie detail — Dune: Part Two (TMDB 693134)

Viewport and full-length frames consume `ES_DATA.movie`; the full-length frame contains every numbered section.

| Design section | Source endpoint(s) | Fields used |
| --- | --- | --- |
| Hero + identity (`01 · Identity & actions`) | `GET /movie/693134` | `title`, `original_title`, `tagline`, `overview`, `runtime`, `genres[]`, `release_date`, `status`, `backdrop_path`, `poster_path`, `vote_average`, `vote_count`, `original_language`, `budget`, `revenue`, `production_companies[]` |
| ZA age certification | `GET /movie/693134/release_dates` | `results[]` where `iso_3166_1 = "ZA"` → `release_dates[].certification`, `release_dates[].type` and note |
| Where to watch (`02 · Where to watch`) | `GET /movie/693134/watch/providers` | `results.ZA.link`, `flatrate[]`, `rent[]`, `buy[]`, `free[]` → `display_priority`, `logo_path`, `provider_name`, `provider_id` |
| Cast & crew (`03 · Cast & crew`) | `GET /movie/693134/credits` | `cast[].name`, `cast[].character`, `cast[].profile_path`, `cast[].order`; `crew[].name`, `crew[].job`, `crew[].profile_path` |
| Official videos (`04 · Official videos`) | `GET /movie/693134/videos` | `results[].key` (YouTube), `name`, `type` (Trailer/Teaser), `site`, `official`, `published_at`, `size` |
| Backdrop gallery (`05 · Backdrop gallery`) | `GET /movie/693134/images` | `backdrops[].file_path`, `aspect_ratio`, `vote_average`; `posters[].file_path` |
| Similar & recommendations (`06`) | `GET /movie/693134/similar`, `GET /movie/693134/recommendations` | `results[].id`, `title`, `poster_path`, `backdrop_path`, `release_date`, `vote_average` |
| Production, box office & reviews (`07 · Production & reviews`) | Movie details + `GET /movie/693134/reviews` | `production_companies[]`, `original_language`, `budget`, `revenue`; `results[].author`, `author_details.rating`, `created_at`, `content`, `url` |

**Real snapshot values used in the design**

- Metadata: original title *Dune: Part Two*, tagline “Long live the fighters.”, status Released 01 Mar 2024 (US), 2h 47m, Science Fiction / Adventure, original language English, original release “South Africa: 13 · ZA theatrical limited re-release, 11 Dec 2026”, score 8.5 with 8,000+ votes.
- Production: *Legendary Pictures · Warner Bros. Pictures*; budget `$190,000,000`; box office `$714,844,358` (hidden when TMDB returns zero/null).
- Crew: director Denis Villeneuve; screenplay Denis Villeneuve, Jon Spaihts (Jon Spaihts’s missing `profile_path` renders the neutral people glyph); castrail uses the first 7 ordered cast members (Timothée Chalamet as Paul Atreides, Zendaya as Chani, Rebecca Ferguson as Jessica, Javier Bardem as Stilgar, Josh Brolin as Gurney Halleck, Austin Butler as Feyd-Rautha, Florence Pugh as Princess Irulan) from 9 curated credits.
- **Where to watch (ZA):** Netflix (`flatrate` → Subscription · Included with provider), Apple TV Store (`rent` → Rent · Opens external service), Apple TV Store (`buy` → Buy · Opens external service). **No prices are returned by TMDB and none are shown.** Copy reads “Data provided by JustWatch” and “EpicStream does not host or play this title.”
- Trailers: Official Trailer 3 (YouTube key `U2Qp5pL3ovA`, thumbnail `hqdefault.jpg` stored locally as a still), Official Trailer 2, In IMAX One Week Only.
- Reviews: real example review by `Muhammad_Algabrouny`, rating 40%, dated October 15, 2025.
- Similar: Blade Runner 2049, Arrival, Interstellar. Recommendations: The Lord of the Rings: The Fellowship of the Ring, Oppenheimer, Interstellar.

## TV detail — The Last of Us (TMDB 100088)

| Design section | Source endpoint(s) | Fields used |
| --- | --- | --- |
| Hero + identity (`01 · Identity & actions`) | `GET /tv/100088` | `name`, `original_name`, `tagline`, `overview`, `first_air_date`, `last_air_date`, `status`, `type`, `number_of_seasons`, `number_of_episodes`, `genres[]`, `networks[]`, `created_by[]`, `backdrop_path`, `poster_path`, `vote_average`, `vote_count`, `original_language` |
| ZA age certification | `GET /tv/100088/content_ratings` | `results[]` where `iso_3166_1 = "ZA"` → `rating` |
| Where to watch | `GET /tv/100088/watch/providers` | `results.ZA.flatrate[]`, `rent[]`, `buy[]`, `free[]` — **intentionally omitted** (see edge cases) |
| Seasons & episodes (`03 · Seasons & episodes`) | `GET /tv/100088/seasons`, `GET /tv/100088/season/{season_number}` | `seasons[].season_number`, `name`, `episode_count`, `air_date`, `poster_path`; `episodes[].episode_number`, `name`, `still_path`, `runtime`, `air_date`, `overview`, `vote_average` |
| Cast (`04 · Cast`) | `GET /tv/100088/credits` or `GET /tv/100088/aggregate_credits` | `cast[].name`, `character`/`roles[].character`, `profile_path`, `order`, `roles[].episode_count` |
| Official videos (`05 · Official videos`) | `GET /tv/100088/videos` | `results[].key`, `name`, `type`, `site`, `official`, `published_at`, `size` |
| Similar & recommendations (`06`) | `GET /tv/100088/similar`, `GET /tv/100088/recommendations` | `results[].id`, `name`, `poster_path`, `backdrop_path`, `first_air_date`, `vote_average` |
| Series notes (`07 · Series notes`) | — | Attribution and provider edge-case note |

**Real snapshot values used in the design**

- Identity: original title *The Last of Us*, tagline “Every path has a price.”, first aired 15 Jan 2023, latest season aired 2025, status Returning Series, type Scripted, 2 seasons · 9 episodes (Season 2), Drama, South Africa 18+, original language English, HBO, created by Neil Druckmann and Craig Mazin, score 8.6.
- Cast: Bella Ramsey (Ellie Williams), Pedro Pascal (Joel Miller), Gabriel Luna (Tommy Miller), Isabela Merced (Dina), with real profile photos; missing `profile_path` falls back to the neutral people glyph.
- Seasons: selector shows `Season 1` with `Season 1` / `Season 2` chips. Three real Season 1 episodes are shown: E1 “When You're Lost in the Darkness” (1h 21m · Jan 15, 2023), E2 “Infected” (53m · Jan 22, 2023), E3 “Long, Long Time” (1h 17m · Jan 29, 2023), each with a real TMDB still and overview. The viewport shows the collapsed season selector plus the episode peek; the full-length frame shows the open selector and the episode list.
- **No episode playback, progress, or airing rights are implied.** Episode rows are metadata only; “Mark season as watched” is explicitly local EpicStream state (not from TMDB).
- **Where to watch is absent:** TMDB `results.ZA` returns “There are no offers for The Last of Us” (JustWatch attribution). The section is hidden on both TV frames rather than inventing providers. The edge-case note is shown in `07 · Series notes`.

## Graceful edge cases

| Condition | TMDB signal | Design / implementation rule |
| --- | --- | --- |
| Missing poster / backdrop / still / profile photo | `poster_path`, `backdrop_path`, `still_path`, `profile_path` is `null` or empty | Keep the layout; render the neutral elevated surface with a short label, or the neutral people/still glyph. Never substitute AI art or another title’s artwork. |
| Missing provider logo | `logo_path` absent in `watch/providers` | Neutral TV glyph + `provider_name`; keep the access copy. |
| Missing ZA certification, runtime, vote count or score | No matching ZA entry / `null` / zero vote count | Omit the affected chip or caption; never show “N/A”, “0.0” or a fabricated age rating. |
| Unreleased movie (e.g. Avengers: Doomsday, 12 Dec 2026 US) | `status` not Released / future `release_date` | No Watch Now / play CTA before release; show trailer and Watchlist only, with a disabled “Unreleased” state where an action is needed. Hide runtime and box office when null/zero. |
| Upcoming TV episode | Future `air_date`; `runtime`, `overview`, `still_path` may be null | Show `UPCOMING` badge and episode number; omit null runtime/overview; never imply playback or progress. |
| No ZA offers (The Last of Us, 100088) | `results.ZA` has no `flatrate`, `rent`, `buy` or `free` arrays | Hide the entire Where to watch section; keep the TMDB/JustWatch attribution only where offers exist, and note the no-offers case in series notes/edge-case docs. |
| Empty videos / recommendations / images | `results[]` or `backdrops[]` empty | Hide the rail entirely; no blank carousel or filler cards. |
| Budget / revenue absent or not meaningful | `budget` / `revenue` is `0` or null | Hide the fact; only show non-zero meaningful theatrical figures. |
| Long title / localised copy / overview | Long `title`/`name`/`overview` | Text boxes fill available width and hug height; wrap without mid-word ellipsis in production; collapsed synopsis offers More/Less. |
| Missing crew photo (e.g. writer Jon Spaihts) | `profile_path == null` | Neutral people glyph while keeping name and role from `/credits`. |

## Never invented / unsupported by TMDB

- **Watch-provider prices or currency.** TMDB `/watch/providers` returns availability only. Copy is qualitative:
  - `Subscription · Included with provider`
  - `Rent · Opens external service`
  - `Buy · Opens external service`
  - `Free with ads · Where offered`
- **Playback or streaming rights.** EpicStream is a discovery/watchlist companion in this phase. “Watch trailer” opens a trailer; “Watchlist” and “Mark as watched / Mark season as watched” are local EpicStream state. “Rent / Buy” opens an external service. No “Watch now” or “Play” control over title media.
- **Episode- or title-level viewing progress from TMDB.** Continue watching percentages and watchlist state are local-only.
- **Artificial artwork.** All artwork is real TMDB imagery; missing imagery uses neutral placeholders. Official EpicStream branding assets are never redrawn or recoloured.
- **Credentials.** No API keys/tokens appear in the plugin, assets or documentation.

## Attribution copy in the design

- Movie detail: “Data and imagery from TMDB · Watch-provider availability and attribution via JustWatch. EpicStream does not host this title.” and “Data provided by JustWatch · Availability changes by region. Rent / Buy opens an external service; EpicStream does not host or play this title.”
- TV detail: “Series data and imagery from TMDB. Episode metadata does not provide EpicStream watch progress or playback rights.” Plus the ZA no-offers note.
- Home footer: “End of Home · Curated real TMDB catalogue and imagery embedded offline. Watch-provider availability and attribution via JustWatch where shown.”
- Production must also display TMDB’s required attribution notice (“This product uses the TMDB API but is not endorsed or certified by TMDB.”) in the app’s legal/credits surface, and comply with JustWatch/TMDB terms for live usage.

## Contract reference (`ES_TMDB_MAPPING`)

| Section | Endpoint | Fields |
| --- | --- | --- |
| Home hero & Movie detail header | `GET /movie/{movie_id}?language=en-US` | `title, original_title, tagline, overview, runtime, genres[], release_date, status, backdrop_path, poster_path, vote_average, vote_count, original_language, budget, revenue, production_companies[]` |
| Home hero / TV header | `GET /tv/{series_id}?language=en-US` | `name, original_name, tagline, overview, first_air_date, last_air_date, status, type, number_of_seasons, number_of_episodes, genres[], networks[], created_by[], backdrop_path, poster_path, vote_average, vote_count, original_language` |
| Home discovery rails | `/trending/all/day`, `/movie/now_playing`, `/movie/popular`, `/tv/popular`, `/movie/upcoming`, `/movie/top_rated`, `/tv/top_rated`, `/tv/airing_today` | `results[].id, title/name, poster_path, backdrop_path, release_date/first_air_date, genre_ids[], media_type, vote_average, vote_count` (`region=ZA` where applicable) |
| Browse by genre | `GET /genre/movie/list`, `GET /genre/tv/list` | `genres[].id, genres[].name` |
| Popular actors | `GET /person/popular` | `results[].id, name, profile_path, known_for_department` |
| ZA age certification | `GET /movie/{movie_id}/release_dates`, `GET /tv/{series_id}/content_ratings` | `results[].iso_3166_1="ZA"`, `release_dates[].certification` / `ratings[].rating`, `release_dates[].type` |
| Cast & crew | `GET /movie/{movie_id}/credits`, `GET /tv/{series_id}/credits`, `GET /tv/{series_id}/aggregate_credits` | `cast[].name, character, profile_path, order`; `crew[].name, job, profile_path`; `roles[].episode_count` |
| Trailers & teasers | `GET /movie/{movie_id}/videos`, `GET /tv/{series_id}/videos` | `results[].key, name, type, site, official, published_at, size`; thumbnail `https://img.youtube.com/vi/{key}/hqdefault.jpg` |
| Where to watch (ZA) | `GET /movie/{movie_id}/watch/providers`, `GET /tv/{series_id}/watch/providers` | `results.ZA.link`; `flatrate[]`, `rent[]`, `buy[]`, `free[]` → `display_priority, logo_path, provider_name, provider_id`. Prices are **not** returned. Attribution: “Data provided by JustWatch”. |
| Seasons & episode list | `GET /tv/{series_id}/seasons`, `GET /tv/{series_id}/season/{season_number}` | `seasons[].season_number, name, episode_count, air_date, poster_path`; `episodes[].episode_number, name, still_path, runtime, air_date, overview, vote_average` |
| Recommendations & similar | `/movie/{id}/recommendations`, `/movie/{id}/similar`, `/tv/{id}/recommendations`, `/tv/{id}/similar` | `results[].id, title/name, poster_path, backdrop_path, release_date/first_air_date, vote_average` |
| Reviews & gallery | `/movie/{id}/reviews`, `/movie/{id}/images`, `/tv/{id}/images` | `results[].author, content, url, author_details.rating`; `backdrops[].file_path, aspect_ratio, vote_average`; `posters[].file_path` |

## Account & Settings - initial scope vs TMDB-auth scope

The Account experience (tickets #32-#37, shell/theme #5) is designed so that everything that does not need a TMDB session ships first, and the TMDB-authenticated pieces (#14) can be switched on later without changing layout. The Figma prototype uses placeholder profile data and simulates the sign-in hand-off; it makes no network calls and holds no credentials.

| Surface | Data source | Ticket | Initial or auth-dependent |
| --- | --- | --- | --- |
| Dark mode toggle | Local device preference (`shared_preferences` or equivalent), default on, applies app-wide. Not a TMDB setting. | #32 | Initial |
| Language | Local UI language preference. Initial options: System default, English. Afrikaans and isiZulu are planned and are only mentioned in the "coming soon" note, never listed as selectable. Content language sent to TMDB (`language` parameter) is a separate concern; titles stay in their original language in the design copy. | #33 | Initial |
| Guest profile card | Static copy + a "Sign in with TMDB" action that starts #14. Guest browsing works with no account and no network identity. | #32, #14 | Initial UI; sign-in is auth-dependent (planned) |
| Signed-in profile card | TMDB account display name, `@username`, avatar/initials and a "Connected to TMDB" indication. Design sample values `Alex Morgan`, `@alexmorgan`, `AM` are placeholders. | #32, #14 | Auth-dependent (planned) |
| Help & Feedback | Static FAQ, troubleshooting and quick actions. Report a problem / Send feedback / Email developer use the device mail app with the support address prefilled; Copy email address copies it and is the fallback when no mail app exists. The design address `support@epicstream.example` is a labelled placeholder and must be replaced with the verified EpicStream inbox before release. | #36 | Initial |
| About EpicStream | Local app identity, description, version and build from `pubspec.yaml` (`1.0.0+1`), developer info, official TMDB logo and required attribution notice. | #35 | Initial |
| Legal information | Local static documents shown in the shared in-app reader: Privacy Policy, Terms of Use, Open-source licences, Third-party acknowledgements. Design copy is marked as a design reference and must be reviewed/replaced by EpicStream's final legal text before release. | #34 | Initial |
| Sign out | Destructive row (signed-in only) -> confirmation dialog -> loading -> success or failure. Removes the local TMDB session and returns to the Guest Account state. | #37, #14 | UI initial; real session removal is auth-dependent (planned) |
| Android Internet permission | Declared in the Android manifest. It is a platform permission, not an in-app settings toggle; Help & Feedback explains this. | #5, #36 | Initial (platform config) |

### Planned TMDB account calls (#14 - not implemented in the plugin or app yet)

The rows below describe the intended TMDB v3 authentication flow the Account UI is designed for. None of these calls are made by the Figma plugin, the offline mock snapshot or the current app; they are documented here so the future implementation has a contract. API credentials (v3 API key or v4 read access token) stay on the server or in secure build configuration and never appear in design assets, documentation or client bundles.

| Step | Endpoint / host | Fields | UI consequence |
| --- | --- | --- | --- |
| 1. Create request token | `GET https://api.themoviedb.org/3/authentication/token/new` | `request_token`, `expires_at`, `success` | Starts the "Sign in with TMDB" hand-off from the guest card. |
| 2. User approves | `https://www.themoviedb.org/authenticate/{request_token}` (browser / web view, optional `redirect_to`) | - | User authenticates on TMDB; EpicStream never sees the password. |
| 3. Exchange for session | `POST /authentication/session/new` with `request_token` (or v4 `POST /auth/access_token` followed by `POST /auth/session`) | `session_id` / `access_token`, `success` | Session stored in secure device storage; Account switches to Signed in. |
| 4. Load account profile | `GET /account?session_id={session_id}` | `id`, `username`, `name`, `avatar.gravatar.hash`, `include_adult`, `iso_639_1`, `iso_3166_1` | `ProfileHeader`: display `name` (fallback `username`), `@username`, initials or Gravatar avatar (`https://www.gravatar.com/avatar/{hash}?s=104&d=mp`), status "Connected to TMDB". |
| 5. Optional list sync (later) | `/account/{account_id}/favorite`, `/account/{account_id}/watchlist` | `media_type`, `media_id`, `favorite` / `watchlist` | Watchlist currently stays on-device; syncing it to TMDB is a later decision, not assumed by this phase. |
| 6. Sign out | `DELETE /authentication/session` with `session_id` | `success` | Confirmation -> Loading -> Success ("Signed out. Your Watchlist stays on this device.") or Error ("Couldn't sign out. You're still signed in on this device." with Try again). Clear local session/tokens; return to Guest Account. |

**Account edge cases and rules**

- **Guest state:** no Sign out row, no Session section; guest card explains the benefit and offers "Sign in with TMDB". Everything else (Dark mode, Language, Help & Feedback, About, Legal, footer) works signed out.
- **Auth failure / expired request token:** remain in Guest state and surface a retry message on the Account screen; never show a partially signed-in profile.
- **Sign-out failure:** keep the session intact and show the Error dialog with Cancel and Try again, matching the prototype.
- **Missing avatar:** fall back to initials in the circular avatar well; never generate a face or artwork.
- **Missing name or username:** fall back to the other; never show a blank profile card.
- **Offline:** profile editing and account changes are out of scope; the signed-in card is read-only, and Help & Feedback explains offline troubleshooting.
- **No email app:** "Copy email address" and the visible address remain available as the fallback path for feedback and problem reports.

_Last updated for Phase 3 (Home, Movie Detail, TV Detail, Account & Settings). Visual verification in Figma Desktop is still pending; see the plugin `README.md`._
