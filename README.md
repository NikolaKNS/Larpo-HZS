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
4. Write `mobile/.env` with `EXPO_PUBLIC_API_URL=http://localhost:4000`. An existing Google Maps key on that line is kept. The iOS app uses Apple Maps and does not need a key.
5. Install npm dependencies, then `npx expo run:ios` so the simulator gets a real Larpo `.app`. If that build fails, it falls back to `npx expo start --ios` (Expo Go).

Stop the API when you are done:

```bash
bash scripts/stop-mac.sh
```

`bash scripts/stop-mac.sh --postgres` also stops the Homebrew Postgres service. By default Postgres keeps running.

**Try the demo** on the login screen opens the bundled 2026 course, Ana Petrović (bib 1042), sample runners, a leaderboard, and a simulated run. The demo works offline.

## Šta je u repou

- `mobile/` — Expo (React Native, TypeScript), radi u Expo Go na iOS-u i Androidu
- `backend/` — Express API i PostgreSQL
- `shared/` — računanje distance i tempa, plus `route.json`
- [Dokumentacija](output/pdf/Larpo-dokumentacija.pdf) i [scenario za demo](docs/demo-scenario.md)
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

iOS prikazuje Apple Maps preko MapKit-a. Android i veb prikazuju OpenStreetMap. Za Android build sa sopstvenim Google Maps ključem koristite `EXPO_PUBLIC_GOOGLE_MAPS_API_KEY`.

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

Expo SDK 58 app in `mobile/` (Expo Router screens in `mobile/src/app/`). The UI is the Belgrade Marathon live tracker (login, Run / Leaderboard / Route, OSM maps, light/dark).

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

Run the backend first (port **4000**) with PostgreSQL 16 (`docker compose up --build` from the repo root, or a local `larpo` database). Runners sign in with their name, bib, and password. `POST /api/auth/register` and `POST /api/auth/login` return an opaque token for the `Authorization: Bearer` header. The Run tab posts its points to `/api/runs`, the leaderboard polls `/api/leaderboard`, and Friends in Account uses `/api/friends` and `ws://…/ws`.

Open in Expo Go (SDK 58) or the web preview.

### Existing runner accounts

Existing passwordless accounts need an organizer to set a password once. From the repository root, use the same `DATABASE_URL` as the API and replace `1042` with the runner’s bib.

```bash
read -rs -p 'New runner password: ' runner_password
printf '\n'
printf '%s' "$runner_password" | npm --prefix backend run runner-password -- 1042
unset runner_password
```

The command also resets passwords and signs the runner out of existing sessions.

### Friends and family tracking

On the Run tab, select **Start GPS run** and turn on **Share live location**. Guests can open **Friends & family** on the login page and enter the runner’s full name and bib. Guests see the runner's current map marker and the time of the last GPS fix. Sharing ends when the runner turns it off or stops the run, and the marker disappears if the GPS fix is more than 90 seconds old.

### Run history and feedback

Open **Account → Run history** and select a run to view its route and stats or change its title. Once a run is finished, its owner can delete it from that screen.

Signed-in runners can open **Settings → Send feedback** to report a bug or suggest an improvement. Submissions are stored in PostgreSQL. Operators using Docker Compose can review the latest entries from the repository root.

```bash
docker compose exec db psql -U larpo -d larpo -c \
  'SELECT created_at, runner_id, category, message FROM feedback_submissions ORDER BY created_at DESC LIMIT 50;'
```

## Demo nalog i snimak

Na prijavi izaberi **Try the demo**. Demo koristi lokalne podatke u aplikaciji.

Ona već ima dva treninga (prekjuče i juče) i dva prijatelja. Demo režim na ekranu Trka je uključen i ubrzan je 20 puta (tempo oko 5:00/km). Posle otprilike 75 sekundi pređe 5 km i otključa značke Prvih 5K, Serija i Lični rekord tempa.

Na tabu Ljudi traži startni broj **7** i ime **Marko**. To je Marko Jović. Treći prijatelj otvara značku Ekipa.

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

Priloženi [izvoz baze](db_export/larpo.sql) sadrži sintetičke podatke i migracije od 001 do 005. Proveren je vraćanjem u praznu PostgreSQL 16 bazu.

## Staza

Zvanični GPX nije objavljen. `shared/route.json` je približan trag spiska ulica sa sajta maratona, preko OpenStreetMap geometrije. Izmerene dužine nisu tačno 42,195 / 21,1 / 10 km. Okrepne stanice za 2026. još nisu objavljene i ravnomerno su raspoređene. Detalj je u `docs/dokumentacija.md`.

Ponovna izrada:

```bash
node scripts/build-routes.mjs
cd backend && npm run seed
```

## Dokumentacija

- [Dokumentacija za predaju](output/pdf/Larpo-dokumentacija.pdf)
- [Izvorni dokument](docs/dokumentacija.md)
- [Scenario za snimanje demonstracije](docs/demo-scenario.md)
