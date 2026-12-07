# Larpo

Mobilna aplikacija za **39. Powerade Beogradski maraton** (18–19. april 2026). Projekat je za FONIS hakaton HZS, rok je 7. decembar 2026. u 23:59 po beogradskom vremenu.

Larpo prati trku (GPS, tempo, brzina, koraci), pokazuje drugare uživo, rang listu, značke i stazu. Ima demo režim da se snimak od 5–10 minuta uradi bez pravog trčanja.

## Run on Mac

One command on Apple Silicon, with Xcode and Homebrew, and without Docker or an existing Postgres:

```bash
bash scripts/run-mac.sh
```

The script is safe to run again. It will:

1. Install `postgresql@16` with Homebrew if it is missing, and CocoaPods if a native iOS build needs `pod`.
2. Start Postgres, create the `larpo` role and database, migrate, and seed.
3. Start the API in the background on port 4000 (log: `.larpo-api.log`).
4. Write `mobile/.env` with `EXPO_PUBLIC_API_URL=http://localhost:4000`. An existing Google Maps key on that line is kept. Native iOS uses Apple Maps (MapKit) and does not need a key. OSM tiles stay on Android and web only.
5. Install npm dependencies, then `npx expo run:ios` so the simulator gets a real Larpo `.app`. If that build fails, it falls back to `npx expo start --ios` (Expo Go).

Stop the API when you are done:

```bash
bash scripts/stop-mac.sh
```

`bash scripts/stop-mac.sh --postgres` also stops the Homebrew Postgres service. By default Postgres keeps running.

If the API is down, the app does not open on a blank screen. It switches to an offline demo bundled in the client: the 2026 course, Ana Petrović (bib 1042), the seeded runners, the leaderboard, and a demo run you can still start.

## Šta je u repou

- `mobile/` — Expo (React Native, TypeScript), radi u Expo Go na iOS-u i Androidu
- `backend/` — Express API i PostgreSQL
- `shared/` — računanje distance i tempa, plus `route.json`
- `docs/dokumentacija.md` — dokumentacija na srpskom, latinica, spremna za PDF
- `docker-compose.yml` — baza i API za sopstveni server
- `db_export/larpo.sql` — izvoz baze (`pg_dump`)
- `scripts/build-routes.mjs` — ponovo crta stazu iz OpenStreetMap-a
- `scripts/export-db.sh` — pravi novi izvoz

## Preduslovi

- Node.js 22
- Docker, ako dižete sve preko Compose-a
- ili lokalni PostgreSQL 16
- Expo Go na telefonu (SDK 58)
- nalog nije potreban za OSRM (javni `router.project-osrm.org`)

Google Maps ključ **nije** u repou. Čita se samo iz `EXPO_PUBLIC_GOOGLE_MAPS_API_KEY`. iOS uvek koristi Apple Maps (MapKit), bez Google ključa i bez OSM raster sloja. Pešačke rute i dalje idu preko OSRM-a. Ključ treba za sopstveni Android build i za opcioni sloj `react-native-maps-directions`.

## Pokretanje preko Dockera

Iz korena repoa:

```bash
docker compose up --build
```

API je na `http://localhost:4000`. Baza je `postgres://larpo:larpo@localhost:5432/larpo`. Pri prvom startu API primenjuje migracije i ubacuje demo podatke.

## Pokretanje bez Dockera

```bash
# baza, jednom
sudo -u postgres psql -c "CREATE USER larpo WITH PASSWORD 'larpo' SUPERUSER;"
sudo -u postgres psql -c "CREATE DATABASE larpo OWNER larpo;"
sudo -u postgres psql -c "CREATE DATABASE larpo_test OWNER larpo;"

cd backend
cp .env.example .env
npm install
npm run seed
npm run dev
```

`npm run seed` može da se ponovi: ne duplira trkače koji već imaju trke.

## Mobilna aplikacija

Expo SDK 58 app in `mobile/` (Expo Router screens in `mobile/src/app/`). The UI is the Belgrade Marathon live tracker (login, Run / Leaderboard / Route, OSM maps, light/dark). It talks to this repo’s API — not an in-memory demo.

```bash
cd mobile
cp .env.example .env
npm install
npx expo start
```

Web (same phone-frame UI):

```bash
npx expo start --web
```

In `mobile/.env` set `EXPO_PUBLIC_API_URL` to the API as the client sees it:

- Expo web / iOS simulator: `http://localhost:4000`
- Android emulator: `http://10.0.2.2:4000`
- physical phone (same Wi‑Fi): `http://<LAN-IP>:4000`

USB Android: `adb reverse tcp:4000 tcp:4000`, then `localhost` is fine.

Run backend first (port **4000**). That needs PostgreSQL 16 (`docker compose up --build` from the repo root, or a local `larpo` database). CORS is open. Auth is **name + bib** (`POST /api/auth/login`); the user UUID is sent as `Authorization: Bearer` (stored in AsyncStorage). Demo: **Ana Petrović / 1042**. After login the Run tab starts a demo GPS trace and posts points to `/api/runs`. Leaderboard polls `/api/leaderboard`. Friends (from Account) use `/api/friends` and `ws://…/ws`.

If the API is down, the app keeps the same UI and falls back to the bundled offline adapter (same routes, seeded runners) so login/run/leaderboard still work.

Open in Expo Go (SDK 58) or the web preview.

## Demo nalog i snimak

Na prijavi: **Demo nalog · Ana Petrović 1042**.

Ona već ima dva treninga (prekjuče i juče) i dva prijatelja. Demo režim na ekranu Trka je uključen i ubrzan je 20 puta (tempo oko 5:00/km). Posle otprilike 75 sekundi pređe 5 km i otključa značke Prvih 5K, Serija i Lični rekord tempa.

Na tabu Ljudi traži startni broj **7** i ime **Marko**. To je Marko Jović. Posle dodavanja vidiš ga na mapi; server mu pomera poziciju duž staze na svake 3 sekunde. Treći prijatelj otvara značku Ekipa.

Drugi simulirani brojevi: 221, 1001, 77, 256, 640.

## Testovi

```bash
cd backend
npm test
npm run typecheck
```

Testovi baze koriste `larpo_test`. Pokrivaju tempo, distancu, health, prijavu, upis trke, značke, prijatelje i OSRM URL. Mobilni typecheck:

```bash
cd mobile
npm run typecheck
```

## Izvoz baze

```bash
DATABASE_URL=postgres://larpo:larpo@127.0.0.1:5432/larpo bash scripts/export-db.sh
```

Fajl je `db_export/larpo.sql`.

## Staza

Zvanični GPX nije objavljen. `shared/route.json` je približan trag spiska ulica sa sajta maratona, preko OpenStreetMap geometrije. Izmerene dužine nisu tačno 42,195 / 21,1 / 10 km. Okrepne stanice za 2026. još nisu objavljene i ravnomerno su raspoređene. Detalj je u `docs/dokumentacija.md`.

Ponovna izrada:

```bash
node scripts/build-routes.mjs
cd backend && npm run seed
```

## Dokumentacija

`docs/dokumentacija.md` — problem, korisnici, funkcije, arhitektura, ER dijagram, stek, pokretanje i mesta za snimke ekrana.
