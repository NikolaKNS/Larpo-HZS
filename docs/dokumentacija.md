# Larpo - dokumentacija

Hakaton za srednjoškolce 9.0 · Beogradski maraton

- **Tim** Larpo
- **Članovi** Nikola Kolarović, Miloš Vuksan, Nikola Gnjatović
- [GitHub repozitorijum](https://github.com/NikolaKNS/Larpo-HZS)

## Ideja

Larpo je mobilna aplikacija za Beogradski maraton. Na jednom mestu prikazuje kretanje trkača, trasu i napredak, a istorija čuva podatke o završenim trkama. Prijatelji i porodica mogu da prate trkača koji je uključio deljenje lokacije.

## Funkcionalnosti

### 1. Prijava i profil

Obrazac za prijavu i registraciju ima tekstualno polje za ime, brojčano polje za startni broj i polje za lozinku. Pri registraciji trkač bira i distancu. Ime, startni broj i lozinka validiraju se na klijentu i na serveru. Serverska sesija omogućava pristup podacima trkača.

![Snimak koda za prijava i profil](screenshots/kod-nalog.png)

Snimak iz [`mobile/src/context/AuthContext.tsx`](../mobile/src/context/AuthContext.tsx).

### 2. Trka i statistika

Na ekranu Run trkač pokreće i završava GPS trku. Aplikacija šalje tačke serveru, a iz njih prikazuje putanju, distancu i tempo. Lokalni demo simulira kretanje duž staze.

![Snimak koda za trka i statistika](screenshots/kod-trka.png)

Snimak iz [`mobile/src/state/run.tsx`](../mobile/src/state/run.tsx).

### 3. Praćenje prijatelja i porodice

Trkač uključuje deljenje tokom aktivne GPS trke. Gost unosi puno ime i startni broj. Dobija samo trenutnu iglu i vreme poslednjeg očitavanja dok se lokacija deli.

![Snimak koda za praćenje prijatelja i porodice](screenshots/kod-gosti.png)

Snimak iz [`backend/src/spectator.ts`](../backend/src/spectator.ts).

### 4. Istorija trčanja

**CRUD** nad trkama obuhvata kreiranje trke pokretanjem GPS praćenja, čitanje istorije i detalja trke, izmenu naziva i brisanje završene trke uz potvrdu. Detalji prikazuju mapu i statistiku sačuvane trke.

![Snimak koda za istorija trčanja](screenshots/kod-istorija.png)

Snimak iz [`mobile/src/lib/api.ts`](../mobile/src/lib/api.ts).

### 5. Prijatelji na stazi

Prijavljeni trkač preko profila traži druge trkače po imenu ili broju i dodaje ih među prijatelje. Ekran zasebno prikazuje prijatelje sa svežom lokacijom.

![Snimak koda za prijatelji na stazi](screenshots/kod-prijatelji.png)

Snimak iz [`mobile/src/app/friends.tsx`](../mobile/src/app/friends.tsx).

### 6. Rang lista i napredak

Rang lista prikazuje redosled trkača, distancu i tempo. Profil prikazuje nivo, XP i osvojene značke na osnovu sačuvanih aktivnosti.

![Snimak koda za rang lista i napredak](screenshots/kod-rang.png)

Snimak iz [`mobile/src/app/(tabs)/leaderboard.tsx`](../mobile/src/app/%28tabs%29/leaderboard.tsx).

### 7. Pregled staze i prikaz mape

Ekran Route prikazuje trasu i preostalu distancu. iOS koristi Apple Maps preko MapKit-a. Android i veb koriste OpenStreetMap. Prikaz pomoćnih oznaka prilagođava se nivou zumiranja.

![Snimak koda za pregled staze i prikaz mape](screenshots/kod-mapa.png)

Snimak iz [`mobile/src/components/NativeMapSurface.tsx`](../mobile/src/components/NativeMapSurface.tsx).

### 8. Podešavanja i raspored ekrana

U podešavanjima trkač bira svetlu ili tamnu temu. Na kratkom ekranu sadržaj se pomera vertikalno, a orijentacija može da se promeni na iOS-u i Androidu.

![Snimak koda za podešavanja i raspored ekrana](screenshots/kod-podesavanja.png)

Snimak iz [`mobile/src/app/settings.tsx`](../mobile/src/app/settings.tsx).

### 9. Povratne informacije

Prijavljeni trkač može da prijavi grešku ili predloži unapređenje. Validna poruka se čuva u PostgreSQL-u, a ponovljeni isti zahtev ne pravi duplikat.

![Snimak koda za povratne informacije](screenshots/kod-povratne-informacije.png)

Snimak iz [`backend/src/feedback.ts`](../backend/src/feedback.ts).

### 10. Lokalna demonstracija

Opcija **Try the demo** otvara lokalnu demonstracionu sesiju sa primerima trkača i kretanja. Za ovaj režim nisu potrebni GPS, nalog trkača ni veza sa API-jem.

![Snimak koda za lokalna demonstracija](screenshots/kod-demo.png)

Snimak iz [`mobile/src/context/AuthContext.tsx`](../mobile/src/context/AuthContext.tsx).

## Arhitektura i podaci

Aplikacija koristi Expo, React Native, TypeScript i Expo Router. Express API razmenjuje JSON sa klijentom i čuva trkače, trke, GPS tačke, prijateljstva, rezultate i staze u PostgreSQL-u. PostgreSQL baza ima 14 tabela, uključujući tabelu migracija. Glavne tabele su `users` (trkači), `runs` (trke), `run_points` (GPS tačke), `friendships` (prijateljstva), `courses` (staze) i `feedback_submissions` (povratne informacije).

Trasa u projektu prati približnu geometriju ulica. Izvoz `db_export/larpo.sql` sadrži demonstracione podatke za PostgreSQL 16. Kreiraj novu bazu `larpo_demo_restore` pa uvezi podatke komandom `psql -X -v ON_ERROR_STOP=1 -d larpo_demo_restore -f db_export/larpo.sql`.

## Pokretanje i demonstracija

1. Iz korena projekta pokreni `docker compose up --build` za API i bazu.
2. U direktorijumu `mobile` pokreni `npm ci`, pripremi `.env` iz `.env.example` i pokreni `npx expo start`.
3. U iOS simulatoru API je na `http://localhost:4000`. Na fizičkom telefonu koristi dostupnu mrežnu adresu računara.
4. Za prikaz bez GPS-a izaberi **Try the demo**. Priprema i redosled kadrova su u scenariju za snimanje.
5. Provera Apple Maps na uređaju traži Xcode i iOS Simulator. Postupak je naveden u scenariju.

- [Scenario za snimanje](demo-scenario.md)
- [PDF za predaju](../output/pdf/Larpo-dokumentacija.pdf)
