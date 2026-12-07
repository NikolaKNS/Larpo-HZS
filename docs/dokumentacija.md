# Larpo — dokumentacija

Aplikacija za 39. Powerade Beogradski maraton. Dokument je na srpskom, latinicom, i može da se izveze u PDF (naslovi, tabele, slike).

## 1. Problem i ciljni korisnici

Beogradski maraton traje dva dana i ima maraton, polumaraton i trku na 10 km. Start i cilj 2026. su na Trgu Republike. Trkač hoće da vidi tempo i stazu dok trči. Prijatelj i gledalac hoće da nađu nekoga po startnom broju i da vide gde je. Posle trke treba rang i osećaj napretka, ne samo jedna tabela vremena.

Larpo je mobilna aplikacija za tri grupe:

- **Trkač.** Meri trening ili trku: distanca, tempo, brzina, vreme, koraci. Čuva istoriju.
- **Prijatelj na stazi.** Traži drugog trkača po broju i imenu i prati ga uživo.
- **Gledalac.** Gleda zvaničnu stazu, okrepne stanice i tačke gledanja, i dobija pešački put od sebe do starta ili do te tačke.

Hakaton tim snima demo bez da stvarno trči. Zato postoji demo režim.

## 2. Funkcionalnosti

1. **Praćenje trke.** Start, pauza, nastavak, kraj. GPS tačke, distanca, trenutna brzina, tempo u min/km, vreme u pokretu, koraci sa pedometra. Trka se čuva na serveru. Istorija crta rutu na mapi.
2. **Prijatelji uživo.** Pretraga po startnom broju i imenu, dodavanje, mapa. Klijent pita server na 4 sekunde i sluša WebSocket na `/ws`. Simulirani trkači se pomeraju na 3 sekunde.
3. **Rang lista.** Ukupna distanca, posebno maraton, polumaraton, 10K i 5K (po najbržem vremenu), i presek prijatelja.
4. **Igra.** XP, nivo na svakih 200 XP, značke (prva trka, 5K, 10K, polumaraton, maraton, lični rekord tempa, serija od tri dana, tri prijatelja) i tri izazova za poslednjih 7 dana.
5. **Staza.** Maraton, polumaraton, 10K i prvih 5 km maratona. Kilometarske oznake, okrepne stanice, cilj. 3D prelet je animacija kamere mape: nagib i rotacija duž linije.
6. **Pravac.** Pretraga mesta na stazi i preko Nominatim-a (OpenStreetMap). Pešačka ruta je OSRM. Ako postoji Google ključ, može i `react-native-maps-directions`.

Demo režim na ekranu Trka ne koristi GPS. Kreće se duž maratonske linije 20 puta brže od tempa 5:00/km i sam broji korake.

## 3. Arhitektura

Telefon drži Expo aplikaciju. Ona zove REST API. API drži PostgreSQL. Javni OSRM računa pešačke rute. Nominatim traži adrese. Simulacija trkača radi u procesu API-ja.

![Arhitektura](arhitektura.svg)

```mermaid
flowchart LR
  telefon[Expo Go]
  api[Express API]
  db[(PostgreSQL)]
  osrm[OSRM]
  nominatim[Nominatim]
  telefon -->|REST i WebSocket| api
  api --> db
  telefon -->|pešačka ruta| osrm
  api -->|pretraga mesta| nominatim
```

Docker Compose diže `db` i `api`. API na startu pušta migracije, učitava stazu i, ako je baza prazna, demo trkače.

Prijava nema lozinku. Identitet je startni broj plus ime, a klijent šalje `Authorization: Bearer <uuid>`. To je svesno demo rešenje, nije proizvodna autentikacija.

## 4. Šema baze

Relaciona šema je u `backend/migrations/001_init.sql`. Izvoz je `db_export/larpo.sql`.

![ER dijagram](er-dijagram.svg)

```mermaid
erDiagram
  users ||--o{ runs : trci
  runs ||--o{ run_points : ima
  users ||--o| live_positions : javlja
  users ||--o{ friendships : prati
  users ||--o{ user_badges : osvaja
  badges ||--o{ user_badges : definise
  users ||--o{ user_challenges : radi
  challenges ||--o{ user_challenges : meri
  courses ||--o{ pois : sadrzi
```

| Tabela | Svrha |
| --- | --- |
| `users` | Ime, startni broj, XP, nivo, ukupna distanca, da li je simuliran |
| `friendships` | Oba smera prijateljstva |
| `runs` | Trka: status, kategorija, vreme u pokretu, distanca, tempo, koraci |
| `run_points` | GPS tačke redom |
| `live_positions` | Poslednja poznata tačka |
| `badges`, `user_badges` | Katalog znački i ko ih ima |
| `challenges`, `user_challenges` | Izazovi za poslednjih 7 dana |
| `courses` | GeoJSON linija staze |
| `pois` | Start, cilj, kilometar, voda, tačka gledanja |

Distanca i tempo se ne veruju klijentu na slepo. Server sabira Haversine rastojanje između tačaka i deli vreme u pokretu sa kilometrima. Tempo je u sekundama po kilometru.

Nivo je `1 + floor(XP / 200)`. XP je 1 po 100 m, plus nagrada značke i izazova.

## 5. Tehnološki stek

| Deo | Izbor |
| --- | --- |
| Aplikacija | Expo SDK 58, React Native, TypeScript, Expo Router |
| Mape | `react-native-maps` — iOS Apple Maps (MapKit), Android OSM raster, web Leaflet OSM |
| Google sloj | `react-native-maps-directions`, samo ako postoji ključ |
| Rute | OSRM, URL iz `EXPO_PUBLIC_OSRM_URL` / `OSRM_URL` |
| Senzori | `expo-location`, `expo-sensors` Pedometer |
| API | Node.js, Express |
| Baza | PostgreSQL 16 |
| Hostovanje | Docker Compose |
| Testovi | `node:test`, Supertest |

Ključ za Google mape čita se samo iz okruženja. Primer je u `mobile/.env.example`. U repou nema pravog ključa.

## 6. Pokretanje

Detaljna komanda je u `README.md`. Ukratko:

```bash
docker compose up --build
cd mobile && cp .env.example .env && npm install && npx expo start
```

Bez Dockera: PostgreSQL, pa u `backend` folderu `npm install`, `npm run seed`, `npm run dev`.

Telefon mora da vidi API. Na istom računaru to je `localhost` (iOS simulator) ili `10.0.2.2` (Android emulator). Na pravom telefonu upisuje se IP računara u `EXPO_PUBLIC_API_URL`.

Izvoz baze:

```bash
bash scripts/export-db.sh
```

## 7. Demo režim

1. Prijava: Ana Petrović, broj 1042.
2. Trka, demo uključen, distanca 5K, Start. Posle oko 75 sekundi ima 5 km, tempo 5:00 i nove značke.
3. Ljudi: broj 7, ime Marko, Dodaj. Marker se pomera.
4. Rang: Svi, Maraton, Prijatelji.
5. Staza: Maraton, 3D prelet, „Do starta“ ili tačka gledanja. Demo lokacija gledaoca je Beograd na vodi.
6. Profil: XP, značke, izazovi, istorija.

Simulirani brojevi osim 7: 221, 1001, 77, 256, 640.

## 8. Staza — šta je približno

Izvor spiska ulica: [39. Powerade Beogradski maraton](https://bgdmarathon.org/39-powerade-beogradski-maraton-2026/). Start i cilj su Trg Republike, 19. april 2026. u 8 h za maraton.

Organizador nije objavio GPX. Skripta `scripts/build-routes.mjs` uzima geometriju imenovanih ulica sa OpenStreetMap-a (Overpass) i spaja rupe kratkim pozivom javnog OSRM-a. Zato linija prati objavljeni redosled ulica, ali nije zvanična merna staza.

Izmereno u ovoj verziji fajla `shared/route.json`:

| Trka | Zvanično | Izmereno na tragu |
| --- | --- | --- |
| Maraton | 42,195 m | 43,6 km (centarlinija ulica) |
| Polumaraton | 21,0975 km | 21,0 km |
| 10K | 10 km | 10,0 km |
| 5K | nema posebne trke 2026. | prvih 5,0 km maratonskog traga |

Polumaraton i trka na 10 km poklapaju se sa zvaničnom dužinom. Maratonska linija je oko 1,4 km duža od sertifikovanih 42,195 km jer prati sredinu kolovoza na OpenStreetMap-u, a ne tangente kojima se meri sertifikovana staza. Javni GPX na MarathonMap je staza iz 2024. i ima drugi start, pa nije korišćen. Obilasci koji su ranije razvlačili trag na 54 km više se ne ubacuju: OSRM spaja samo kratku rupu, i samo ako taj spoj nije duži od prave linije. Na kartici staze pišu i izmerena i zvanična dužina.

Okrepne stanice: na sajtu za 2026. piše „uskoro više informacija“. U aplikaciji ih ima ravnomerno duž traga (maraton 2025. imao je 13). To su orijentiri, ne objavljene koordinate.

Deonica od 5 km postoji jer je rang tražio 5K. Zvanična kratka trka 2026. je 10K, i ona je posebna linija.

## 9. Testovi

`backend`: `npm test` i `npm run typecheck`.

- Haversine, zbir putanje, tempo, brzina, format, nivo, serija od tri dana
- `GET /api/health`
- prijava i sukob startnog broja
- start, tačke, pauza, nastavak, kraj; distanca oko 5 km i tempo oko 5:00
- značke Prvih 5K i lični rekord
- pretraga prijatelja i uživo tačka
- OSRM URL i `GET /api/directions` sa zamenjenim ruterom, da test ne zavisi od mreže

`mobile`: `npm run typecheck`.

## 10. Mesta za snimke ekrana

Pre izvoza u PDF zameni SVG fajlove pravim snimcima istog imena (ili ih ubaci pored).

### Praćenje trke

![Praćenje trke](screenshots/01-trka.svg)

Aktivna demo trka: vreme, distanca, tempo, brzina, koraci i mapa.

### Staza i 3D prelet

![Staza](screenshots/02-staza.svg)

Maratonska linija, kilometar, okrepna stanica, dugme 3D prelet.

### Prijatelji

![Prijatelji](screenshots/03-prijatelji.svg)

Pretraga broja 7 i Marko na mapi.

### Rang i profil

![Rang](screenshots/04-rang.svg)

![Profil](screenshots/05-profil.svg)

## 11. Ograničenja

- Zahtevi organizatora još nisu stigli kao PDF. Struktura je podeljena na aplikaciju, API, šemu i dokument, da se dopuna doda bez rušenja demo toka.
- Demo prijava nije bezbedna za produkciju.
- Javni OSRM je demo servis. Za pravu trku treba sopstveni ili ograničen ruter. URL je podešiv.
- Pedometar u simulatoru često ne radi. Demo režim tada sam broji korake. Prava trka traži dozvolu za kretanje.
- iOS koristi Apple Maps (MapKit). OSM raster pločice više ne prekrivaju MapKit, jer OSM često ne šalje tile-ove u native klijentu i mapa ostane prazna. Android i dalje crta OSM preko `UrlTile`. Sopstveni Google ključ ulazi samo u Android build, nikad kao `iosGoogleMapsApiKey`.
- 3D prikaz je prelet kamere (nagib i kurs), ne three.js model. To radi u Expo Go bez dodatnog native modula.
- Dužine staza su približne, kako je objašnjeno u odeljku 8.
