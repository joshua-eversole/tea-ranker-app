# Tea Ranker

A personal Pokédex diary for boba and tea. Log each drink (shop, sugar, ice, toppings, tea type, letter grade), then see taste insights **grouped by shop**.

This repo is a **Flutter PWA** (web first). The live app is:

**https://joshua-eversole.github.io/tea-ranker-app/**

On a phone, open that link in Safari or Chrome, then **Add to Home Screen**. Routes use hash URLs (`/#/login`, `/#/shops/…`) so a static host does not 404 on refresh.

## What it is

Tea Ranker is Joshua Eversole’s drink log. One save = one drink bought. Home lists shops you have visited. Shop details hold the chronological cards. Taste Profile lives on **Profile**.

- **Logger** — date, shop, drink name, price (NT$), tea type, milk/fruit base, sugar/ice (or **Fixed**), toppings, overall grade **S A B C D F**, optional subratings (Tea, Taste, Price, Toppings). **With anyone?** tags accepted friends.
- **Home** — welcome + shop-grouped feed (list or logo grid). Chain logos, Home-row tint, and shop notes live on shop details.
- **Social** — search usernames, friend requests, friend cards, compact taste + last 3 drinks.
- **Hangouts** — tag friends on a drink and invite them to log theirs. No trip table.
- **Map** — still brewing (no pins yet).
- **Language** — Profile **English / 繁體中文 / Mix**. Mix (default) shows `English / 中文` when a shop has both names.

The diary is per-user in Supabase until you accept a friend.

## Stack

| Piece | Choice |
| --- | --- |
| App | Flutter (Dart), Material 3, web PWA first |
| Backend | Supabase (`supabase_flutter`, publishable key + user JWT) |
| Host | GitHub Pages from `main` |

Never use or commit `service_role`. Missing URL or publishable key shows an in-app setup screen instead of crashing.

## Run locally

You need the [Flutter SDK](https://docs.flutter.dev/install) with the **web** device enabled (`sdk: ^3.12.2` in `pubspec.yaml`).

1. Copy `dart_defines.example.json` to `dart_defines.json` (gitignored).
2. Put the **publishable** (anon) key in `SUPABASE_PUBLISHABLE_KEY`.

```bash
flutter pub get
flutter run -d chrome \
  --dart-define-from-file=dart_defines.json
```

Or pass flags:

```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://lqedlqatzlrrmkheoqbr.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-publishable-key \
  --dart-define=APP_URL=https://joshua-eversole.github.io/tea-ranker-app/
```

Web server (uncommon port):

```bash
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 43147 \
  --dart-define-from-file=dart_defines.json
```

Release build (same defines the Pages workflow uses):

```bash
flutter build web --release \
  --base-href /tea-ranker-app/ \
  --dart-define=SUPABASE_URL=https://lqedlqatzlrrmkheoqbr.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-publishable-key \
  --dart-define=APP_URL=https://joshua-eversole.github.io/tea-ranker-app/
```

Email confirmation is **on**. Confirm the inbox link, then sign in. Existing logs stay in your account.

The app passes `emailRedirectTo` from the compile-time **`APP_URL`** dart-define (default `https://joshua-eversole.github.io/tea-ranker-app/`, no hash). Do **not** default `APP_URL` or the dashboard Site URL to localhost.

### Supabase Dashboard → Authentication → URL Configuration

Set these on the live project (`https://lqedlqatzlrrmkheoqbr.supabase.co`). Dashboard only.

| Field | Value |
| --- | --- |
| **Site URL** | `https://joshua-eversole.github.io/tea-ranker-app/` |
| **Redirect URLs** | `https://joshua-eversole.github.io/tea-ranker-app/` **and** `https://joshua-eversole.github.io/tea-ranker-app/**` |

Add a localhost redirect only if you are testing confirmation against a local `flutter run`. Leave **Site URL** on the GitHub Pages origin so live signups do not email `localhost` links.

## How Joshua ships

GitHub (`joshua-eversole/tea-ranker-app`) is the sole source of truth, and GitHub Pages builds directly from `main`.

1. Create a feature branch from `main` and push it to `origin`.
2. Open a Pull Request on GitHub, review the changes, and merge into `main`.
3. GitHub Actions **Deploy web PWA** automatically publishes to **https://joshua-eversole.github.io/tea-ranker-app/**.

The web build sets `--base-href /tea-ranker-app/` to match this project site.

### Supabase keep-alive

Supabase Free Tier pauses projects after 7 days of database inactivity. To prevent that without paid services or `service_role`:

1. Paste [`supabase/keep_alive_rpc.sql`](supabase/keep_alive_rpc.sql) once in the Supabase SQL Editor. It adds a no-op `public.keep_alive()` function that returns `now()` and exposes zero user data.
2. [`.github/workflows/supabase-keep-alive.yml`](.github/workflows/supabase-keep-alive.yml) calls that RPC every 4 days using the existing `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` secrets (and can be triggered manually via **Actions → Supabase keep-alive → Run workflow**).

> Note: GitHub automatically disables scheduled workflows if a repository has no commits for 60 days; re-enable it from the Actions tab if you take a longer break from committing.

### GitHub Pages (one-time)

On GitHub `joshua-eversole/tea-ranker-app`:

1. **Settings → Secrets and variables → Actions** — add these **repository secrets** (publishable/anon only; never `service_role`):

   | Secret name | Value |
   | --- | --- |
   | `SUPABASE_URL` | `https://lqedlqatzlrrmkheoqbr.supabase.co` |
   | `SUPABASE_PUBLISHABLE_KEY` | the project’s **publishable** key (same as local `dart_defines.json`) |

2. **Settings → Pages** — **Source: GitHub Actions** (not “Deploy from a branch”).
3. If GitHub asks to approve the **github-pages** environment, approve it.

Every later push to GitHub `main` republishes. If the workflow fails with “secret is empty,” the names above are missing or misspelled.

## Additive SQL

Paste files in [`supabase/`](supabase/) in the Supabase SQL editor (project owner) when a feature needs a new column or policy. Scripts are additive. They do not wipe Joshua’s log. RLS stays JWT/`authenticated`. No `service_role`.
