# Larpo

Mobilna aplikacija za **39. Powerade Beogradski maraton** (18–19. april 2026). Projekat je za FONIS hakaton HZS, rok je 7. decembar 2026. u 23:59 po beogradskom vremenu.

Larpo prati trku (GPS, tempo, brzina, koraci), pokazuje drugare uživo, rang listu, značke i stazu. Ima demo režim da se snimak od 5–10 minuta uradi bez pravog trčanja.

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

Google Maps ključ **nije** u repou. Čita se samo iz `EXPO_PUBLIC_GOOGLE_MAPS_API_KEY`. Bez ključa iOS u Expo Go koristi Apple mape, a pešačke rute i dalje idu preko OSRM-a. Ključ treba za sopstveni Android build i za opcioni sloj `react-native-maps-directions`.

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

```bash
cd mobile
cp .env.example .env
npm install
npx expo start
```

U `.env` podesi adresu API-ja onako kako je telefon vidi:

- iOS simulator: `http://localhost:4000`
- Android emulator: `http://10.0.2.2:4000`
- fizički telefon (isti Wi‑Fi): `http://<IP-računara>:4000`

Za USB Android može i `adb reverse tcp:4000 tcp:4000`, pa ostaje `localhost`.

Otvori projekat u Expo Go (SDK 58).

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
